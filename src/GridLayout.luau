-- Compute a responsive grid for UI adapters; does not create GUI instances.
local Layout = {}
local function valid(n) return type(n) == "number" and n >= 0 and n <= 1000000 end
function Layout.columns(width, minCell, gap, maxColumns)
    assert(valid(width) and valid(minCell) and minCell > 0 and valid(gap)
        and valid(maxColumns) and maxColumns >= 1 and maxColumns % 1 == 0, "invalid layout")
    local columns = math.clamp(math.floor((width + gap) / (minCell + gap)), 1, maxColumns)
    local cell = math.max(0, (width - (columns - 1) * gap) / columns)
    return columns, cell
end
return table.freeze(Layout)
