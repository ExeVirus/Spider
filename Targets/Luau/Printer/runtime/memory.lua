-- SECTION memory_new
local function rt_memory_new(initializer, minimum, maximum)
    local data = {}
    -- Fill with 0
    for i = 1, minimum do data[i] = 0 end
    
    for offset, content in pairs(initializer) do
        -- content is a string, copy bytes to table
        for i = 1, #content do
            data[offset + i] = string.byte(content, i)
        end
    end

    return { data = data, maximum = maximum, size = minimum }
end

-- SECTION load_i32_from_s8
-- NEEDS bit_or
local function rt_load_i32_from_s8(source, offset)
    local v = source.data[offset + 1] or 0
    if v > 127 then v = v - 256 end
    return bit_or(v, 0)
end

-- SECTION load_i32_from_u8
local function rt_load_i32_from_u8(source, offset)
    return source.data[offset + 1] or 0
end

-- SECTION load_i32
local function rt_load_i32(source, offset)
    local d = source.data
    local o = offset
    -- Little endian manual reconstruction for speed or use string.unpack
    -- Manual is often faster than string.unpack for single reads in LuaJIT if not FFI
    local b1, b2, b3, b4 = d[o+1] or 0, d[o+2] or 0, d[o+3] or 0, d[o+4] or 0
    local val = bit.bor(b1, bit.lshift(b2, 8), bit.lshift(b3, 16), bit.lshift(b4, 24))
    return val
end

-- SECTION load_i64
-- NEEDS create_i64_from_u32
local function rt_load_i64(source, offset)
    local d = source.data
    local o = offset
    local b1, b2, b3, b4 = d[o+1] or 0, d[o+2] or 0, d[o+3] or 0, d[o+4] or 0
    local b5, b6, b7, b8 = d[o+5] or 0, d[o+6] or 0, d[o+7] or 0, d[o+8] or 0
    
    local low = bit.bor(b1, bit.lshift(b2, 8), bit.lshift(b3, 16), bit.lshift(b4, 24))
    local high = bit.bor(b5, bit.lshift(b6, 8), bit.lshift(b7, 16), bit.lshift(b8, 24))
    
    return rt_create_i64_from_u32(low, high)
end

-- SECTION load_f32
-- NEEDS vector_create
local function rt_load_f32(source, offset)
    local d = source.data
    local s = string.char(d[offset+1] or 0, d[offset+2] or 0, d[offset+3] or 0, d[offset+4] or 0)
    return vector_create(string.unpack("<f", s), 0, 0)
end

-- SECTION load_f64
local function rt_load_f64(source, offset)
    local d = source.data
    local o = offset
    local s = string.char(d[o+1] or 0, d[o+2] or 0, d[o+3] or 0, d[o+4] or 0, d[o+5] or 0, d[o+6] or 0, d[o+7] or 0, d[o+8] or 0)
    return string.unpack("<d", s)
end

-- SECTION store_i32_into_i8
local function rt_store_i32_into_i8(destination, offset, source)
    destination.data[offset + 1] = bit.band(source, 0xFF)
end

-- SECTION store_i32
local function rt_store_i32(destination, offset, source)
    local d = destination.data
    d[offset+1] = bit.band(source, 0xFF)
    d[offset+2] = bit.band(bit.rshift(source, 8), 0xFF)
    d[offset+3] = bit.band(bit.rshift(source, 16), 0xFF)
    d[offset+4] = bit.band(bit.rshift(source, 24), 0xFF)
end

-- SECTION store_i64
-- NEEDS create_u32_from_i64
local function rt_store_i64(destination, offset, source)
    local low, high = rt_create_u32_from_i64(source)
    rt_store_i32(destination, offset, low)
    rt_store_i32(destination, offset + 4, high)
end

-- SECTION store_f32
local function rt_store_f32(destination, offset, source)
    local s = string.pack("<f", source.x)
    local d = destination.data
    d[offset+1], d[offset+2], d[offset+3], d[offset+4] = string.byte(s, 1, 4)
end

-- SECTION store_f64
local function rt_store_f64(destination, offset, source)
    local s = string.pack("<d", source)
    local d = destination.data
    d[offset+1], d[offset+2], d[offset+3], d[offset+4], d[offset+5], d[offset+6], d[offset+7], d[offset+8] = string.byte(s, 1, 8)
end

-- SECTION memory_size
local function rt_memory_size(source)
    return source.size
end

-- SECTION memory_grow
local function rt_memory_grow(destination, size)
    local old_size = destination.size
    local new_size = old_size + size
    
    if new_size > destination.maximum then
        return -1
    end

    local d = destination.data
    for i = old_size + 1, new_size do
        d[i] = 0
    end
    
    destination.size = new_size
    return old_size
end

-- SECTION memory_fill
local function rt_memory_fill(destination, offset, source, size)
    -- LuaJIT table fill optimization could be done here if needed
    local d = destination.data
    local val = bit.band(source, 0xFF)
    for i = 0, size - 1 do
        d[offset + i + 1] = val
    end
end

-- SECTION memory_copy
local function rt_memory_copy(destination, offset_1, source, offset_2, size)
    -- Handle overlapping copies safely
    local dest_d = destination.data
    local src_d = source.data
    
    if destination == source and offset_1 > offset_2 then
        -- Copy backwards
        for i = size - 1, 0, -1 do
            dest_d[offset_1 + i + 1] = src_d[offset_2 + i + 1]
        end
    else
        -- Copy forwards
        for i = 0, size - 1 do
            dest_d[offset_1 + i + 1] = src_d[offset_2 + i + 1]
        end
    end
end

-- SECTION memory_drop
local function rt_memory_drop(destination)
    destination.data = {}
    destination.size = 0
end