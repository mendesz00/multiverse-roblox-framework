-- Bounded 2D spatial index for server-owned point locations.
local Hash = {}
Hash.__index = Hash
local function coord(n) return type(n) == "number" and math.abs(n) <= 1000000 end
local function idValid(id) return type(id) == "string" and #id > 0 and #id <= 128 end
local function key(x,z) return tostring(x)..":"..tostring(z) end
function Hash.new(cellSize, capacity)
    assert(coord(cellSize) and cellSize >= 1, "invalid cell size")
    assert(type(capacity) == "number" and capacity >= 1 and capacity <= 100000 and capacity % 1 == 0, "invalid capacity")
    return setmetatable({cellSize=cellSize,capacity=capacity,count=0,points={},cells={}},Hash)
end
function Hash:remove(id)
    local old = self.points[id]
    if not old then return false end
    local cell = self.cells[old.cell]
    cell[id] = nil
    if next(cell) == nil then self.cells[old.cell] = nil end
    self.points[id] = nil
    self.count -= 1
    return true
end
function Hash:upsert(id,x,z)
    assert(idValid(id) and coord(x) and coord(z),"invalid point")
    local k = key(math.floor(x/self.cellSize),math.floor(z/self.cellSize))
    local old = self.points[id]
    if old and old.cell == k then old.x,old.z=x,z; return true end
    if not old and self.count >= self.capacity then return false end
    if old then self:remove(id) end
    self.cells[k] = self.cells[k] or {}
    self.cells[k][id] = true
    self.points[id] = {x=x,z=z,cell=k}
    self.count += 1
    return true
end
function Hash:query(x,z,radius)
    assert(coord(x) and coord(z) and coord(radius) and radius >= 0,"invalid query")
    local x0,x1 = math.floor((x-radius)/self.cellSize),math.floor((x+radius)/self.cellSize)
    local z0,z1 = math.floor((z-radius)/self.cellSize),math.floor((z+radius)/self.cellSize)
    assert((x1-x0+1)*(z1-z0+1) <= 4096,"query exceeds cell budget")
    local result = {}
    for cx=x0,x1 do
        for cz=z0,z1 do
            for id in pairs(self.cells[key(cx,cz)] or {}) do
                local p = self.points[id]
                local dx,dz=p.x-x,p.z-z
                if dx*dx+dz*dz <= radius*radius then table.insert(result,id) end
            end
        end
    end
    table.sort(result)
    return result
end
return Hash
