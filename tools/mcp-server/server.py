#!/usr/bin/env python3
"""Small, read-only MCP stdio server targeting the 2025-11-25 handshake family."""
import json
import re
import sys
from pathlib import Path

VERSION="0.1.0"
PROTOCOLS=("2024-11-05","2025-03-26","2025-06-18","2025-11-25")
MAX_LINE=65536
CATALOG=json.loads(Path(__file__).with_name("catalog.json").read_text(encoding="utf-8"))
def schema(properties,required=()):
    return {"type":"object","properties":properties,"required":list(required),"additionalProperties":False}
def tool(name,description,properties=None,required=()):
    return {"name":name,"description":description,"inputSchema":schema(properties or {},required),
            "annotations":{"readOnlyHint":True,"destructiveHint":False,"idempotentHint":True,"openWorldHint":False}}
TOOLS=[
    tool("catalog_overview","List the public framework modules, adaptive factory IDs and prototype presets."),
    tool("search_factories","Search the public adaptive skill catalog. Keyword match, not AI diagnosis.",
         {"query":{"type":"string","minLength":1,"maxLength":200},"limit":{"type":"integer","minimum":1,"maximum":10}},("query",)),
    tool("factory_details","Read a public factory's procedure, diagnostic inputs and test cases. Does not install skills.",
         {"id":{"type":"string","enum":sorted(CATALOG["factories"])}},("id",)),
    tool("project_preset","Read a starter prototype description and its recommended skill IDs; no files generated.",
         {"id":{"type":"string","enum":sorted(CATALOG["presets"])}},("id",)),
    tool("recommend_factories","Recommend candidate factories from caller-supplied structural counts; no project access.",
         {"remotes":{"type":"integer","minimum":0,"maximum":1000000},
          "gui":{"type":"integer","minimum":0,"maximum":1000000},
          "parts":{"type":"integer","minimum":0,"maximum":1000000},
          "scripts":{"type":"integer","minimum":0,"maximum":1000000}},
         ("remotes","gui","parts","scripts"))
]
BY_NAME={t["name"]:t for t in TOOLS}

def validate_args(name,args):
    if name not in BY_NAME or type(args) is not dict: raise ValueError("Unknown tool or invalid arguments")
    spec=BY_NAME[name]["inputSchema"]
    if set(args)-set(spec["properties"]) or set(spec["required"])-set(args):
        raise ValueError("Unexpected or missing arguments")
    for key,value in args.items():
        rule=spec["properties"][key]
        if rule["type"]=="integer":
            if type(value) is not int or not rule["minimum"]<=value<=rule["maximum"]: raise ValueError("Invalid integer")
        elif type(value) is not str or ("enum" in rule and value not in rule["enum"]) or not rule.get("minLength",0)<=len(value)<=rule.get("maxLength",200):
            raise ValueError("Invalid string")
    return args

def call(name,args):
    a=validate_args(name,args)
    if name=="catalog_overview":
        return {"modules":CATALOG["modules"],"factories":sorted(CATALOG["factories"]),"presets":sorted(CATALOG["presets"]),"status":"experimental"}
    if name=="factory_details": return {"id":a["id"],**CATALOG["factories"][a["id"]]}
    if name=="project_preset": return {"id":a["id"],**CATALOG["presets"][a["id"]],"studio":"not evaluated"}
    if name=="search_factories":
        terms=set(re.findall(r"[\w-]+",a["query"].casefold()))
        if not terms: raise ValueError("Query must contain a word")
        hits=[]
        for key,entry in CATALOG["factories"].items():
            text=" ".join([key,entry["goal"],entry["inputs"]," ".join(entry["steps"]), " ".join(entry["tests"])]).casefold()
            score=sum(1 for term in terms if term in text)
            if score: hits.append((score,key,entry["goal"]))
        hits.sort(key=lambda x:(-x[0],x[1]))
        return {"results":[{"id":k,"title":t,"matched_terms":s} for s,k,t in hits[:a.get("limit",5)]],"method":"keyword-only"}
    selected=[]
    for field,ids in (("remotes",("security","network")),("gui",("ui","mobile")),("parts",("world","performance")),("scripts",("qa","studio"))):
        if a[field]>0: selected.extend(ids)
    return {"candidates":selected,"warning":"Counts are structural hints, not evidence of defects."}

def result(i,value): return {"jsonrpc":"2.0","id":i,"result":value}
def error(i,code,message): return {"jsonrpc":"2.0","id":i,"error":{"code":code,"message":message}}
class Session:
    def __init__(self): self.state="new"
    def dispatch(self,msg):
        if type(msg) is not dict or msg.get("jsonrpc")!="2.0" or type(msg.get("method")) is not str:
            return error(None,-32600,"Invalid Request")
        method=msg["method"]
        has_id="id" in msg
        i=msg.get("id")
        if has_id and type(i) not in (str,int): return error(None,-32600,"Invalid request ID")
        params=msg.get("params",{})
        if type(params) is not dict: return error(i,-32602,"Invalid params") if has_id else None
        if not has_id:
            if method=="notifications/initialized" and self.state=="initializing": self.state="ready"
            return None
        if method=="ping": return result(i,{})
        if method=="initialize":
            if self.state!="new": return error(i,-32600,"Already initialized")
            if not isinstance(params.get("protocolVersion"),str) or not isinstance(params.get("capabilities"),dict) or not isinstance(params.get("clientInfo"),dict):
                return error(i,-32602,"Invalid initialize parameters")
            requested=params["protocolVersion"]
            self.state="initializing"
            return result(i,{"protocolVersion":requested if requested in PROTOCOLS else PROTOCOLS[-1],
                "capabilities":{"tools":{"listChanged":False}},"serverInfo":{"name":"multiverse-roblox","version":VERSION},
                "instructions":"Read-only public catalog. No project access, execution, publication or installation."})
        if self.state!="ready": return error(i,-32002,"Server not initialized")
        if method=="tools/list":
            if params.get("cursor") is not None: return error(i,-32602,"No pagination cursor")
            return result(i,{"tools":TOOLS})
        if method=="tools/call":
            try:
                name=params.get("name")
                if not isinstance(name,str) or name not in BY_NAME: return error(i,-32602,"Unknown tool")
                value=call(name,params.get("arguments",{}))
                return result(i,{"content":[{"type":"text","text":json.dumps(value,ensure_ascii=False,sort_keys=True)}],"isError":False})
            except (ValueError,TypeError,KeyError):
                return result(i,{"content":[{"type":"text","text":"Invalid tool arguments. Consult tools/list."}],"isError":True})
        return error(i,-32601,"Method not found")

def reject_constant(_):
    raise ValueError("Non-JSON constant")
def serve(source,sink):
    session=Session()
    while True:
        line=source.readline(MAX_LINE+1)
        if not line: return
        if len(line)>MAX_LINE:
            # Fail closed instead of draining an unbounded input stream.
            sink.write((json.dumps(error(None,-32700,"Message exceeds limit"))+"\n").encode()); sink.flush(); return
        try:
            message=json.loads(line.decode("utf-8"),parse_constant=reject_constant)
            response=session.dispatch(message)
        except (UnicodeError,ValueError,RecursionError):
            response=error(None,-32700,"Parse error")
        if response is not None:
            sink.write((json.dumps(response,ensure_ascii=False,separators=(",",":"))+"\n").encode("utf-8"))
            sink.flush()
if __name__=="__main__":
    serve(sys.stdin.buffer,sys.stdout.buffer)
