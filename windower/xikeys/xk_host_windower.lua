--[[
* xikeys - Windower 4's side of what xk_app.lua asks (its host's fields are listed there). Windower's Lua is plain Lua
* 5.1 with no ffi and no way to read the game's memory: the DLL beside this file does that (xikeys-<version>-
* windower.dll, a Lua C module: dll/windower/lua_module.c), every export bound from its declaration (xk_cdef.lua).
* The chat line comes from Windower's get_info(); the keypad's keys are pressed with Windower's own setkey.
--]]

local cdef = require('xk_cdef');

local H = { prefix = '//xk', why = nil };
local N, lib, w, c = nil, nil, nil, nil;         -- (the module; the bound exports; a word buffer; a char buffer)

-- the DLL, loaded and its exports bound; false with H.why set when it is missing or not this version's
function H.open(dir, version)
    local file = ('%sxikeys-%s-windower.dll'):format(dir, version);
    local open, err = package.loadlib(file, 'luaopen_xikeys');
    if (open == nil) then H.why = ('xikeys-%s-windower.dll not loaded (%s)'):format(version, tostring(err):gsub('%s+$', '')); return false; end
    local ok, m = pcall(open);
    if (not ok or type(m) ~= 'table') then H.why = 'its DLL did not start: ' .. tostring(m); return false; end
    N, lib = m, {};
    for name, sig in pairs(cdef.signatures()) do
        lib[name] = N.bind(name, sig);
        if (lib[name] == nil) then H.why = ('its DLL has no %s (an older one?)'):format(name); N, lib = nil, nil; return false; end
    end
    w, c = N.buf('u', 1), N.buf('c', 64);
    return true;
end

function H.find(pat, off) if (lib == nil) then return 0; end return lib.xk_mem_find(pat, off or 0); end
function H.u32(a)
    if (lib == nil or a == nil or a == 0 or lib.xk_mem_read(a, w, 4) == 0) then return 0; end
    return w[0];
end
function H.str(a, n)
    n = math.min(n or 16, 64);
    if (lib == nil or a == nil or a == 0 or lib.xk_mem_read(a, c, n) == 0) then return ''; end
    local t = {};
    for i = 0, n - 1 do t[#t + 1] = string.char(c[i] % 256); end   -- (core.menu cuts it at its first 0)
    return table.concat(t);
end
function H.typing() local i = windower.ffxi.get_info(); return i ~= nil and i.chat_open == true; end
function H.vk_scan(ch) if (lib == nil) then return nil; end return lib.xk_vk_scan(ch); end
function H.map_vk(code) if (lib == nil) then return nil; end return lib.xk_map_vk(code, 0); end
function H.layout() if (lib == nil) then return nil; end return lib.xk_layout(); end
-- whether Windows has the key with that DirectInput number down: true, false, or nil when it cannot tell
function H.key_down(dik)
    if (lib == nil) then return nil; end
    local vk = lib.xk_map_vk(dik, 1);               -- (MAPVK_VSC_TO_VK)
    if (vk <= 0) then return nil; end
    return lib.xk_key_down(vk) ~= 0;
end
-- whether the window in front is the game's: true, false, or nil when it cannot tell
function H.focused() if (lib == nil) then return nil; end return lib.xk_focused() ~= 0; end

-- the keypad's keys, by Windower's names for them (its setkey command)
H.PAD = { plus = 'numpad+', five = 'numpad5' };
function H.press(name, down) windower.send_command(('setkey %s %s'):format(name, down and 'down' or 'up')); end

return H;
