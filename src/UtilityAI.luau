-- Select the best eligible action; first entry wins ties.
local AI = {}
function AI.choose(actions, context)
    assert(type(actions) == "table", "actions required")
    local best, score
    for _, action in ipairs(actions) do
        assert(type(action.id) == "string" and type(action.score) == "function", "invalid action")
        if not action.eligible or action.eligible(context) then
            local value = action.score(context)
            assert(type(value) == "number" and value == value and math.abs(value) < math.huge, "invalid score")
            if score == nil or value > score then best, score = action.id, value end
        end
    end
    return best, score
end
return table.freeze(AI)
