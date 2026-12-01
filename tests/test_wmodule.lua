-- Windower's build of the DLL through its Lua module, in Windower's own Lua 5.1 (run by build/test_wmodule.exe; DLL: the
-- module's path): every declared export bound, and each called through the module's one caller.
package.path = '../windower/xikeys/?.lua;' .. package.path
local fails = 0
local function check(what, ok, extra)
    if ok then print('ok   ' .. what) else fails = fails + 1; print('FAIL ' .. what .. (extra and ('  (' .. tostring(extra) .. ')') or '')) end
end
check('Lua 5.1, no ffi (as Windower\'s)', _VERSION == 'Lua 5.1' and not pcall(require, 'ffi'), _VERSION)

local open, err = package.loadlib(DLL, 'luaopen_xikeys')
check('the module loads with package.loadlib', open ~= nil, err)
if open == nil then return '1 failed' end
local m = open()
check('... as a table of bind, buf, str', type(m.bind) == 'function' and type(m.buf) == 'function' and type(m.str) == 'function')

local cdef = require('xk_cdef')
local lib, unbound = {}, {}
for name, sig in pairs(cdef.signatures()) do lib[name] = m.bind(name, sig); if lib[name] == nil then unbound[#unbound + 1] = name end end
check('every declared export bound', #unbound == 0, table.concat(unbound, ', '))
check('a name not exported: nil', m.bind('xk_no_such', 'v') == nil)

-- the search, in a buffer made here (outside the game there is no FFXiMain.dll: xk_mem_find says 0)
local b = m.buf('c', 32)
for i, v in ipairs({ 0x55, 0x8B, 0x48, 0x0C, 0x85, 0xC9, 0x74, 0x10, 0x8B, 0x51 }) do b[i + 3] = v >= 128 and v - 256 or v end
check('a pattern found, ?? any byte (at 6, 1-based: after the 0x55 at 5)', lib.xk_test_find('8B480C85C974??8B51', b, 32) == 6, lib.xk_test_find('8B480C85C974??8B51', b, 32))
check('... spaced as Ashita\'s', lib.xk_test_find('8B 48 0C 85 ?? 74', b, 32) == 6)
check('... not there: 0', lib.xk_test_find('8B480C85C975', b, 32) == 0)
for i, v in ipairs({ 0x8B, 0x48, 0x0C }) do b[i + 19] = v >= 128 and v - 256 or v end
check('... there twice: 0 (not sure which)', lib.xk_test_find('8B480C', b, 32) == 0)
check('... the longer one still once', lib.xk_test_find('8B480C85C974??8B51', b, 32) == 6)
check('... a pattern it cannot read: 0', lib.xk_test_find('8B4', b, 32) == 0 and lib.xk_test_find('ZZ', b, 32) == 0)
check('no game here: xk_mem_find 0', lib.xk_mem_find('8B480C85C974??8B510885D274??3B05', 16) == 0)

-- memory read: a buffer's own bytes, through its address? (none given to Lua): what cannot be read says 0, out kept
local w = m.buf('u', 1); w[0] = 7
check('reading address 0: 0, the buffer kept', lib.xk_mem_read(0, w, 4) == 0 and w[0] == 7)
check('reading an unmapped address: 0', lib.xk_mem_read(16, w, 4) == 0 and w[0] == 7)

check('xk_key_down: 0 for no key, 0 or 1 for a key', lib.xk_key_down(0) == 0 and lib.xk_key_down(300) == 0 and (lib.xk_key_down(0x41) == 0 or lib.xk_key_down(0x41) == 1))
check('xk_focused: 0 or 1', lib.xk_focused() == 0 or lib.xk_focused() == 1, lib.xk_focused())

-- the keyboard's layout, from Windows (no game window here: this thread's)
check('xk_layout: a layout (not 0)', lib.xk_layout() ~= 0, lib.xk_layout())
local vk = lib.xk_vk_scan(0x2B)
check('VkKeyScan(\'+\'): a key, or -1', vk == -1 or (vk > 0 and vk < 0x10000), vk)
if vk > 0 then check('MapVirtualKey: its scan code (1..0x7F)', lib.xk_map_vk(vk % 256, 0) > 0 and lib.xk_map_vk(vk % 256, 0) < 0x80, lib.xk_map_vk(vk % 256, 0)) end

return fails == 0 and 'all passed' or (fails .. ' failed')
