-- Token bucket. Instantiate on the server; never trust a client-supplied key or clock.
local Limiter = {}
Limiter.__index = Limiter

local function positive(x)
    return type(x) == "number" and x > 0 and x < math.huge
end

function Limiter.new(capacity, refillPerSecond, clock)
    assert(positive(capacity) and capacity >= 1 and positive(refillPerSecond), "invalid bucket configuration")
    assert(clock == nil or type(clock) == "function", "invalid clock")
    return setmetatable({
        capacity = capacity, refill = refillPerSecond,
        clock = clock or os.clock, buckets = {}
    }, Limiter)
end

function Limiter:allow(key, cost)
    assert(key ~= nil, "key required")
    if cost == nil then cost = 1 end
    assert(positive(cost) and cost <= self.capacity, "invalid cost")
    local now = self.clock()
    assert(type(now) == "number" and now == now and math.abs(now) < math.huge, "invalid time")
    local bucket = self.buckets[key]
    if not bucket then
        bucket = {tokens = self.capacity, last = now}
        self.buckets[key] = bucket
    end
    local elapsed = math.max(0, now - bucket.last)
    bucket.tokens = math.min(self.capacity, bucket.tokens + elapsed * self.refill)
    bucket.last = math.max(bucket.last, now)
    if bucket.tokens < cost then
        return false, (cost - bucket.tokens) / self.refill + math.max(0, bucket.last - now)
    end
    bucket.tokens -= cost
    return true, 0
end

function Limiter:clear(key)
    assert(key ~= nil, "key required")
    self.buckets[key] = nil
end

return Limiter
