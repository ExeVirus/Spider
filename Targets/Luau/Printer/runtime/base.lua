-- SECTION bit_and
local bit_and = bit.band

-- SECTION bit_or
local bit_or = bit.bor

-- SECTION bit_xor
local bit_xor = bit.bxor

-- SECTION bit_lshift
local bit_lshift = bit.lshift

-- SECTION bit_rshift
local bit_rshift = bit.rshift

-- SECTION bit_arshift
local bit_arshift = bit.arshift

-- SECTION bit_lrotate
local bit_lrotate = bit.rol

-- SECTION bit_rrotate
local bit_rrotate = bit.ror

-- SECTION bit_not
local bit_not = bit.bnot

-- SECTION bit_replace
-- LuaJIT bit lib doesn't have replace, implement manually
local function bit_replace(n, v, field, width)
    local mask = bit.lshift(bit.lshift(1, width) - 1, field)
    return bit.bor(bit.band(n, bit.bnot(mask)), bit.lshift(v, field))
end

-- SECTION bit_countlz
-- LuaJIT bit lib usually doesn't expose clz/ctz directly, polyfill:
local function bit_countlz(x)
    if x < 0 then return 0 end
    if x == 0 then return 32 end
    local n = 0
    if x <= 0x0000FFFF then n = n + 16; x = bit.lshift(x, 16) end
    if x <= 0x00FFFFFF then n = n + 8;  x = bit.lshift(x, 8) end
    if x <= 0x0FFFFFFF then n = n + 4;  x = bit.lshift(x, 4) end
    if x <= 0x3FFFFFFF then n = n + 2;  x = bit.lshift(x, 2) end
    if x <= 0x7FFFFFFF then n = n + 1 end
    return n
end

-- SECTION bit_countrz
local function bit_countrz(x)
    if x == 0 then return 32 end
    return bit_countlz(bit.band(bit.bnot(x), x - 1))
end

-- SECTION math_abs
local math_abs = math.abs

-- SECTION math_sqrt
local math_sqrt = math.sqrt

-- SECTION math_ceil
local math_ceil = math.ceil

-- SECTION math_floor
local math_floor = math.floor

-- SECTION math_round
-- Lua 5.1 math.round doesn't exist standardly
local function math_round(x)
    return math.floor(x + 0.5)
end

-- SECTION math_min
local math_min = math.min

-- SECTION math_max
local math_max = math.max

-- SECTION math_fmod
local math_fmod = math.fmod

-- SECTION vector_create
-- Luanti uses vector.new
local vector_create = vector.new

-- SECTION raw_memory
-- Simulate buffer using a table in 5.1/LuaJIT environment
local RAW_MEMORY = {0, 0, 0, 0, 0, 0, 0, 0}

-- SECTION buffer_read_i8
local function buffer_read_i8(b, o)
    local v = b[o + 1] or 0
    if v > 127 then return v - 256 end
    return v
end

-- SECTION buffer_read_u8
local function buffer_read_u8(b, o) return b[o + 1] or 0 end

-- SECTION buffer_read_i32
local function buffer_read_i32(b, o)
    -- string.unpack is available in Luanti
    local s = string.char(b[o+1] or 0, b[o+2] or 0, b[o+3] or 0, b[o+4] or 0)
    return string.unpack("<i4", s)
end

-- SECTION buffer_read_u32
local function buffer_read_u32(b, o)
    local s = string.char(b[o+1] or 0, b[o+2] or 0, b[o+3] or 0, b[o+4] or 0)
    return string.unpack("<I4", s)
end

-- SECTION buffer_read_f32
local function buffer_read_f32(b, o)
    local s = string.char(b[o+1] or 0, b[o+2] or 0, b[o+3] or 0, b[o+4] or 0)
    return string.unpack("<f", s)
end

-- SECTION buffer_read_f64
local function buffer_read_f64(b, o)
    local s = string.char(b[o+1] or 0, b[o+2] or 0, b[o+3] or 0, b[o+4] or 0, b[o+5] or 0, b[o+6] or 0, b[o+7] or 0, b[o+8] or 0)
    return string.unpack("<d", s)
end

-- SECTION buffer_write_u32
local function buffer_write_u32(b, o, v)
    local s = string.pack("<I4", v)
    b[o+1], b[o+2], b[o+3], b[o+4] = string.byte(s, 1, 4)
end

-- SECTION buffer_write_f32
local function buffer_write_f32(b, o, v)
    local s = string.pack("<f", v)
    b[o+1], b[o+2], b[o+3], b[o+4] = string.byte(s, 1, 4)
end

-- SECTION buffer_write_f64
local function buffer_write_f64(b, o, v)
    local s = string.pack("<d", v)
    b[o+1], b[o+2], b[o+3], b[o+4], b[o+5], b[o+6], b[o+7], b[o+8] = string.byte(s, 1, 8)
end

-- SECTION is_positive
-- NEEDS buffer_read_i8
-- NEEDS buffer_write_f64
-- NEEDS raw_memory
local function is_positive(source)
    buffer_write_f64(RAW_MEMORY, 0, source)
    return buffer_read_i8(RAW_MEMORY, 7) >= 0
end