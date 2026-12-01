-- Bounded ring-buffer FIFO. Memory and indices stay bounded even under sustained traffic.
local Queue = {}
Queue.__index = Queue
local function valid(n) return type(n) == "number" and n >= 1 and n <= 1000000 and n % 1 == 0 end
function Queue.new(capacity)
    assert(valid(capacity), "invalid capacity")
    return setmetatable({capacity=capacity,jobs={},head=1,tail=1,count=0,draining=false},Queue)
end
function Queue:size() return self.count end
function Queue:push(job)
    assert(type(job) == "function","job must be a function")
    if self.count >= self.capacity then return false end
    self.jobs[self.tail] = job
    self.tail = self.tail % self.capacity + 1
    self.count += 1
    return true
end
function Queue:drain(limit)
    assert(valid(limit) and not self.draining,"invalid or reentrant drain")
    self.draining = true
    local processed,errors = 0,{}
    -- New work scheduled by a job is deferred to the next drain.
    local budget = math.min(limit,self.count)
    while processed < budget do
        local job = self.jobs[self.head]
        self.jobs[self.head] = nil
        self.head = self.head % self.capacity + 1
        self.count -= 1
        processed += 1
        local ok,err = pcall(job)
        if not ok then table.insert(errors,err) end
    end
    self.draining = false
    return processed,errors
end
return Queue
