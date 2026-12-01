-- Choose a named animation intent; loading and playing AnimationTracks is external.
local Plan = {}
local function finite(n) return type(n) == "number" and n == n and math.abs(n) < math.huge end
function Plan.select(intents)
    assert(type(intents) == "table", "intents required")
    local chosen, priority
    for _, intent in ipairs(intents) do
        assert(type(intent.name) == "string" and #intent.name > 0 and finite(intent.priority), "invalid intent")
        if intent.active == true and (priority == nil or intent.priority > priority) then
            chosen, priority = intent.name, intent.priority
        end
    end
    return chosen, priority
end
return table.freeze(Plan)
