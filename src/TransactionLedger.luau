-- In-memory integer balances and bounded idempotent transfers.
-- Server-owned inputs only; not a durable payment or DataStore system.
local Ledger = {}
Ledger.__index = Ledger
local MAX = 1000000000
local function integer(n, min, max)
    return type(n)=="number" and n>=min and n<=max and n%1==0
end
local function id(s)
    return type(s)=="string" and #s>=1 and #s<=128
end
function Ledger.new(initial, receiptLimit)
    assert(type(initial)=="table" and integer(receiptLimit,1,10000),"invalid ledger")
    local balances,count={},0
    for key,value in pairs(initial) do
        assert(id(key) and integer(value,0,MAX),"invalid initial account")
        count+=1
        assert(count<=1000,"too many accounts")
        balances[key]=value
    end
    return setmetatable({balances=balances,receipts={},receiptCount=0,receiptLimit=receiptLimit},Ledger)
end
function Ledger:balance(account)
    assert(id(account),"invalid account")
    return self.balances[account]
end
function Ledger:snapshot()
    return table.clone(self.balances)
end
function Ledger:transfer(receipt,from,to,amount)
    assert(id(receipt) and id(from) and id(to) and integer(amount,1,MAX),"invalid transfer")
    local old=self.receipts[receipt]
    if old then
        if old.from~=from or old.to~=to or old.amount~=amount then return false,"conflict" end
        return true,"duplicate"
    end
    if from==to or self.balances[from]==nil or self.balances[to]==nil then return false,"invalid-account" end
    if self.receiptCount>=self.receiptLimit then return false,"receipt-capacity" end
    if self.balances[from]<amount then return false,"insufficient" end
    if self.balances[to]>MAX-amount then return false,"balance-capacity" end
    -- No callbacks, yields or partial writes between debit and credit.
    self.balances[from]-=amount
    self.balances[to]+=amount
    self.receipts[receipt]={from=from,to=to,amount=amount}
    self.receiptCount+=1
    return true,"applied"
end
return Ledger
