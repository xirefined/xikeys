--[[
* xikeys - the Windower DLL's exports the addon calls (dll/xikeys.c), declared once: cdef.signatures() makes each
* declaration a signature for the DLL's Lua module, whose one caller calls any of them (dll/windower/lua_module.c, the
* same module as ximap's). Every argument is four bytes and every result an int, an unsigned or nothing
* (tests/test_wmodule.lua binds each one in the DLL). Plain Lua 5.1.
--]]

local cdef = {};

cdef.text = [[
    unsigned xk_mem_find(const char* pat, int off);
    int xk_mem_read(unsigned addr, void* out, int n);
    int xk_vk_scan(int ch);
    unsigned xk_map_vk(unsigned code, unsigned type);
    unsigned xk_layout(void);
    int xk_key_down(int vk);
    int xk_focused(void);
    unsigned xk_test_find(const char* pat, const void* in, int len);
]];

-- a C type as the module takes it: i an integer, f a float, s a string, b a buffer (any array), p a pointer; nil not
-- one it can take
local function arg_kind(t)
    t = t:gsub('^%s+', ''):gsub('%s+$', ''):gsub('^const%s+', ''):gsub('%s+', ' '):gsub(' %*', '*');
    if (t == 'int' or t == 'unsigned' or t == 'unsigned int' or t == 'uint32_t' or t == 'int32_t' or t == 'uintptr_t' or t == 'short'
        or t == 'DWORD' or t == 'BOOL') then return 'i'; end
    if (t == 'float') then return 'f'; end
    if (t == 'char*') then return 's'; end   -- (const char*: a string in; char*: a buffer out, told apart below)
    if (t == 'void*') then return 'p'; end
    if (t:match('^%a[%w_]*%*$')) then return 'b'; end
    return nil;
end
local RESULT = { void = 'v', int = 'i', unsigned = 'u', float = 'f', short = 'i', DWORD = 'u', BOOL = 'i' };

-- { name = signature } for every declaration (Windower's module: bind(name, signature)); error names the one it cannot
function cdef.signatures(text)
    local out = {};
    for line in (text or cdef.text):gmatch('[^\n]+') do
        local ret, name, args = line:match('^%s*([%w_]+)%s+([%w_]+)%((.-)%);%s*$');
        if (name ~= nil) then
            local sig = RESULT[ret];
            if (sig == nil) then error(('cdef: %s returns %s'):format(name, ret)); end
            if (args ~= 'void' and args ~= '') then
                for a in (args .. ','):gmatch('([^,]+),') do
                    local ty = a:gsub('[%w_]+%s*$', '');   -- (its name dropped)
                    local k = arg_kind(ty);
                    if (k == 's' and not ty:match('const')) then k = 'b'; end
                    if (k == nil) then error(('cdef: %s takes %s'):format(name, a)); end
                    sig = sig .. k;
                end
            end
            out[name] = sig;
        end
    end
    return out;
end

return cdef;
