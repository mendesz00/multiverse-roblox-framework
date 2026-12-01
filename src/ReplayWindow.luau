-- Monotonic sequence acceptance per trusted session; not authentication.
local Window = {}
Window.__index = Window
local MAX = 9007199254740991
local function sequence(n) return type(n) == "number" and n >= 0 and n <= MAX and n % 1 == 0 end
function Window.new(maxAdvance)
    assert(sequence(maxAdvance) and maxAdvance >= 1,"invalid sequence gap")
    return setmetatable({last=0,maxAdvance=maxAdvance},Window)
end
function Window:accept(n)
    if not sequence(n) or n <= self.last or n-self.last > self.maxAdvance then return false end
    self.last = n
    return true
end
return Window
