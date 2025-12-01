-- SECTION table_new
local function rt_table_new(initializer, minimum, maximum)
    -- LuaJIT tables don't need explicit sizing but we respect the interface
    local result = {}
    
    for offset, element in pairs(initializer) do
        result[offset] = element
    end

    -- Store metadata on the table itself
    result._minimum = minimum
    result._maximum = maximum
    return result
end

-- SECTION table_get
local function rt_table_get(source, offset)
    -- Check bounds? Wasm is unchecked usually, but Spider adds assertions
    -- assert(offset < source._minimum, "out of bounds table access")
    return source[offset]
end

-- SECTION table_set
local function rt_table_set(destination, offset, source)
    destination[offset] = source
end

-- SECTION table_size
local function rt_table_size(source)
    return source._minimum
end

-- SECTION table_grow
local function rt_table_grow(destination, source, size)
    local old = destination._minimum
    local new = old + size

    if new > destination._maximum then
        return -1 -- UINT32_MAX in signed i32 representation
    end

    for offset = old, new do
        destination[offset] = source
    end

    destination._minimum = new
    return old
end

-- SECTION table_fill
local function rt_table_fill(destination, offset, source, size)
    for i = 0, size - 1 do
        destination[offset + i] = source
    end
end

-- SECTION table_copy
local function rt_table_copy(destination, offset_1, source, offset_2, size)
    -- Lua 5.1/JIT doesn't have table.move, implement manually
    if destination == source and offset_1 > offset_2 then
        for i = size - 1, 0, -1 do
            destination[offset_1 + i] = source[offset_2 + i]
        end
    else
        for i = 0, size - 1 do
            destination[offset_1 + i] = source[offset_2 + i]
        end
    end
end

-- SECTION table_drop
local function rt_table_drop(destination)
    -- Clear table
    for k in pairs(destination) do destination[k] = nil end
    destination._minimum = 0
    destination._maximum = 0
end