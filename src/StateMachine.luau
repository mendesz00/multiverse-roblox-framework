-- Deterministic finite-state machine with explicit transition rules.
local Machine = {}
Machine.__index = Machine

function Machine.new(initial, transitions)
    assert(type(initial) == "string" and type(transitions) == "table", "invalid configuration")
    assert(type(transitions[initial]) == "table", "unknown initial state")
    local rules = {}
    for state, events in pairs(transitions) do
        assert(type(state) == "string" and type(events) == "table", "invalid state")
        rules[state] = {}
        for event, target in pairs(events) do
            assert(type(event) == "string" and type(target) == "string"
                and type(transitions[target]) == "table", "invalid transition")
            rules[state][event] = target
        end
        table.freeze(rules[state])
    end
    return setmetatable({state = initial, rules = table.freeze(rules)}, Machine)
end

function Machine:getState()
    return self.state
end

function Machine:dispatch(event)
    if type(event) ~= "string" then return false, self.state end
    local nextState = self.rules[self.state][event]
    if not nextState then return false, self.state end
    local previous = self.state
    self.state = nextState
    return true, nextState, previous
end

return Machine
