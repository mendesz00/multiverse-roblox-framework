-- FIFO queue with bounded pending work and bounded drain per frame.
local Queue = {}
Queue.__index = Queue
local function valid(n) return type(n) == "number" and n >= 1 and n <= 1000000 and n % 1 == 0 end
function Queue.new(capacity)
    assert(valid(capacity), "invalid capacity")
    return setmetatable({capacity = capacity, jobs = {}, head = 1, tail = 0, draining = false}, Queue)
end
function Queue:size() return self.tail - self.head + 1 end
function Queue:push(job)
    assert(type(job) == "function", "job must be a function")
    if self:size() >= self.capacity then return false end
    self.tail += 1
    self.jobs[self.tail] = job
    return true
end
function Queue:drain(limit)
    assert(valid(limit) and not self.draining, "invalid or reentrant drain")
    self.draining = true
    local processed, errors = 0, {}
    while processed < limit and self.head <= self.tail do
        local job = self.jobs[self.head]
        self.jobs[self.head] = nil
        self.head += 1
        processed += 1
        local ok, err = pcall(job)
        if not ok then table.insert(errors, err) end
    end
    self.draining = false
    if self.head > self.tail then self.head, self.tail = 1, 0 end
    return processed, errors
end
return Queue
