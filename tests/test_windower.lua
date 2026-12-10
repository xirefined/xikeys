-- xikeys's Windower 4 build run with a stand-in Windower and a stand-in for its DLL (no game): load, menus read from the
-- game's memory, the keypad's keys pressed and let go with the top row's (Windower's setkey), not while typing nor with
-- no menu, the creator's 5, a layout whose + is Shift and a digit, every command, the settings kept, the report, unload,
-- a missing DLL. ffi is taken away first, as Windower's Lua has none. Run: luajit test_windower.lua (from tests\).
package.loaded.ffi, package.preload.ffi = nil, function () error('no ffi on Windower') end
package.path = '../windower/xikeys/?.lua;../addon/xikeys/?.lua;' .. package.path
local tmp = os.getenv('TMPDIR') or '/tmp'
local addon_path = tmp .. '/xk_test_windower/'
os.execute(('rm -rf %s && mkdir -p %sdata'):format(addon_path, addon_path))

local fails, n = 0, 0
local function check(c, msg) n = n + 1; if not c then fails = fails + 1; io.write('FAIL  ', msg, '\n') end end

-- the game's memory: the menu pointer chain the pattern finds (at 0x1000 + 16), its name at the window object's head
local MENU_AT = 0x1010
local mem = { [MENU_AT] = 0x2000, [0x2000] = 0x3000, [0x3004] = 0x4000 }
local menu_text = ''
local function set_menu(name) menu_text = name == '' and '' or ('menu    ' .. name) end
local layout = { vk = 0x1BB, sc = 0x0D, hkl = 0x04090409 }   -- (US: + is Shift and =, scan code 0x0D)
local phys = {}                                 -- (the keys as Windows has them: what GetAsyncKeyState says)
local focus = true                              -- (the game's window in front: what GetForegroundWindow says)
local blind = { keys = false, focus = false }   -- (a Windows call that never sees the game: always up, never in front)
local unpacked = true                           -- (false: the game's code not unpacked yet, the pattern not there)
local read_error = nil                          -- (an error the memory read throws, as a caught Lua error reads)

-- the DLL's module: bind gives each export as a Lua function, buf a table indexed from 0
local bound = {}
local dll_present = true
local function module()
    return {
        buf = function (_, k) local b = {}; for i = 0, k - 1 do b[i] = 0 end return b end,
        str = function () return '' end,
        bind = function (name, sig)
            bound[name] = sig
            if name == 'xk_mem_find' then return function (pat, off) return unpacked and pat == '8B480C85C974??8B510885D274??3B05' and 0x1000 + off or 0 end end
            if name == 'xk_mem_read' then return function (a, out, k)
                if read_error then error(read_error, 0) end
                if a >= 0x4046 and a < 0x4046 + 16 then
                    for i = 0, k - 1 do local ch = menu_text:byte(a - 0x4046 + i + 1); out[i] = ch or 0 end
                    return 1
                end
                if mem[a] == nil then return 0 end
                out[0] = mem[a]; return 1
            end end
            if name == 'xk_layout' then return function () return layout.hkl end end
            if name == 'xk_vk_scan' then return function (ch) return ch == 0x2B and layout.vk or -1 end end
            if name == 'xk_map_vk' then return function (code, ty)
                if ty == 1 then return 0x100 + code end   -- (scan code to a stand-in virtual key)
                return code == layout.vk % 256 and layout.sc or 0
            end end
            if name == 'xk_key_down' then return function (vk) return (not blind.keys and phys[vk - 0x100]) and 1 or 0 end end
            if name == 'xk_focused' then return function () return (not blind.focus and focus) and 1 or 0 end end
            if name == 'xk_test_find' then return function () return 0 end end
            return nil
        end,
    }
end
local loaded_from = nil
package.loadlib = function (file, fn)
    loaded_from = file
    if not dll_present then return nil, 'The specified module could not be found.' end
    if fn ~= 'luaopen_xikeys' then return nil, 'no ' .. fn end
    return module
end

-- Windower's config library: the defaults, kept in a table; saving counted. As Windower's own (libs\config.lua), a
-- save for the character (no second argument) does nothing while no one is logged in; 'all' is saved any time.
local saved, kept = 0, nil
local info = { chat_open = false, logged_in = true }
package.loaded.config = {
    load = function (d) local o = {} for k, v in pairs(kept or d) do o[k] = v end return o end,
    save = function (s, char)
        if (char ~= 'all' and not info.logged_in) then return end
        saved = saved + 1; kept = { on = s.on, char = char }
    end,
    register = function () end,
}

local events, said, sent = {}, {}, {}
_addon = {}
windower = {
    addon_path = addon_path,
    register_event = function (ev, fn) events[ev] = fn end,
    add_to_chat = function (_, m) said[#said + 1] = m end,
    send_command = function (c) sent[#sent + 1] = c end,
    ffxi = { get_info = function () return info end },
}
local function last_said() return said[#said] or '' end
local function frame() events['prerender']() end
local function key(dik, down) phys[dik] = down; return events['keyboard'](dik, down, 0, false) end
local function cmds() local t = table.concat(sent, '|'); sent = {}; return t end
local loaded_at = '10:41'
local function load_addon()
    events, said, sent = {}, {}, {}
    package.loaded['xikeys'], package.loaded['xk_app'], package.loaded['xk_host_windower'], package.loaded['xikeys_core'], package.loaded['xk_cdef'] = nil, nil, nil, nil, nil
    dofile('../windower/xikeys/xikeys.lua')
    local date = os.date; os.date = function () return loaded_at end   -- (the clock as it loads; //xk status asks later)
    events['load']()
    os.date = date
end

load_addon()
check(_addon.name == 'xikeys' and _addon.commands[2] == 'xk' and _addon.author == 'xirefined', 'the addon names itself and //xk, by xirefined')
check(loaded_from == addon_path .. 'xikeys-' .. _addon.version .. '-windower.dll', 'its DLL, by its version, beside it: ' .. tostring(loaded_from))
for _, e in ipairs({ 'xk_mem_find', 'xk_mem_read', 'xk_vk_scan', 'xk_map_vk', 'xk_key_down', 'xk_focused', 'xk_layout' }) do check(bound[e] ~= nil, 'bound: ' .. e) end
check(bound.xk_mem_find == 'usi' and bound.xk_mem_read == 'iipi' and bound.xk_vk_scan == 'ii' and bound.xk_map_vk == 'uii' and bound.xk_key_down == 'ii'
    and bound.xk_focused == 'i' and bound.xk_layout == 'u', 'their signatures from xk_cdef')
check(#said == 1 and said[1] == '[xikeys] ' .. _addon.version .. ' on. //xk for its status.', 'one line at load: ' .. table.concat(said, ' / '))

-- no menu: the top row's + is the game's
set_menu(''); frame()
check(key(0x0D, true) == false and cmds() == '', 'no menu: + pressed, nothing held (the key itself passes)')
key(0x0D, false); check(cmds() == '', '... let go, nothing')

-- the item list: + held with the top row's, let go with it; one press is one press
set_menu('inventor'); frame()
key(0x0D, true); check(cmds() == 'setkey numpad+ down', 'items: + down holds the keypad\'s')
key(0x0D, true); frame(); frame(); check(cmds() == '', '... held (repeats, frames): nothing more')
key(0x0D, false); check(cmds() == 'setkey numpad+ up', '... let go with it')
key(0x06, true); check(cmds() == '', 'items: 5 is the game\'s')
key(0x06, false)

-- the menu closes while + is held: the keypad's let go at once
key(0x0D, true); cmds()
set_menu(''); frame(); check(cmds() == 'setkey numpad+ up', 'the menu closed while held: let go')
key(0x0D, false); check(cmds() == '', '... and nothing when the key comes up')

-- a key-up Windower never passes on (the window lost focus while + was down): let go once Windows has had it up for two
-- frames; one held for many frames stays held
set_menu('inventor'); frame()
key(0x0D, true); cmds(); for _ = 1, 30 do frame() end; check(cmds() == '', 'held for 30 frames: still held')
phys[0x0D] = false; frame(); check(cmds() == '', 'its key-up lost: one frame up, still held')
frame(); check(cmds() == 'setkey numpad+ up', '... two frames up: let go')
key(0x0D, true); check(cmds() == 'setkey numpad+ down', '... pressed again: held again')
phys[0x0D] = false; frame(); phys[0x0D] = true; frame(); frame(); check(cmds() == '', 'up for one frame only: still held')
key(0x0D, false); cmds()
-- the game's window no longer in front while + is down: let go at the next frame, its key-up never needed
key(0x0D, true); cmds(); frame(); focus = false; frame(); check(cmds() == 'setkey numpad+ up', 'the game\'s window left: let go')
focus = true; frame(); check(cmds() == '', '... back in front, the key still up here: nothing')
key(0x0D, false); key(0x0D, true); check(cmds() == 'setkey numpad+ down', '... pressed again: held again')
key(0x0D, false); cmds()
-- GetAsyncKeyState blind to the game (it never says down): a held + is never cut short by it
blind.keys = true
key(0x0D, true); cmds(); for _ = 1, 60 do frame() end; check(cmds() == '', 'GetAsyncKeyState blind: held for 60 frames, still held')
key(0x0D, false); check(cmds() == 'setkey numpad+ up', '... let go with its own key-up')
-- ... and a key-up lost then is still caught by the window leaving
key(0x0D, true); cmds(); focus = false; frame(); check(cmds() == 'setkey numpad+ up', '... its key-up lost as the window left: let go')
focus = true; blind.keys = false; frame(); cmds()

-- typing in the chat line: + is a letter
set_menu('inline'); info.chat_open = true; frame()
key(0x0D, true); key(0x0D, false); check(cmds() == '', 'typing: nothing')
info.chat_open = false

-- the creator: 5 changes the view; on its name screen only +
set_menu('chmkface'); frame()
key(0x06, true); check(cmds() == 'setkey numpad5 down', 'creator: 5 down')
key(0x06, false); check(cmds() == 'setkey numpad5 up', 'creator: 5 up')
set_menu('chmkname'); info.chat_open = true; frame()
key(0x06, true); key(0x06, false); check(cmds() == '', 'its name screen: no 5')
key(0x0D, true); key(0x0D, false); check(cmds() == 'setkey numpad+ down|setkey numpad+ up', 'its name screen: + though it types')
info.chat_open = false

-- the commands
set_menu('inventor'); frame()
events['addon command']('off'); check(last_said():find('Off', 1, true) and saved == 1, '//xk off: said and kept')
check(kept and kept.char == 'all', '//xk off: kept for all characters')
key(0x0D, true); key(0x0D, false); check(cmds() == '', 'off: nothing')
events['addon command']('on'); check(last_said():find('On:', 1, true) and saved == 2, '//xk on')
key(0x0D, true); check(cmds() == 'setkey numpad+ down', 'on again: held')
events['addon command']('off'); frame(); check(cmds() == 'setkey numpad+ up', 'off while held: let go')
key(0x0D, false); events['addon command']('on')
-- on the character list (no one logged in): kept all the same (saved for the character alone, it was lost)
info.logged_in = false
local before = saved
events['addon command']('off'); check(saved == before + 1 and kept.on == false and kept.char == 'all', '//xk off before logging in: kept')
events['addon command']('on'); check(saved == before + 2 and kept.on == true, '//xk on before logging in: kept')
info.logged_in = true
said = {}; events['addon command']('help')
check(#said == 1 and last_said():find('Type //xk on, off, status or report.', 1, true), '//xk help: one line, its commands: ' .. last_said())
check(not last_said():find('update', 1, true), '... no update check on Windower')
-- (its first line: the build running and the time it loaded, not the time asked: a picture of a fix is of that build)
local date = os.date; os.date = function () return '23:59:59' end
said = {}; events['addon command']('status'); os.date = date
check(said[1] == ('[xikeys] %s, loaded at %s.'):format(_addon.version, loaded_at), '//xk status: the build and when it loaded first: ' .. tostring(said[1]))
check(#said == 2 and said[2] == '[xikeys] On: the top row\'s + and 5 work as the keypad\'s.', '//xk status: healthy in two lines: ' .. table.concat(said, ' / '))
check(#said >= 2 and #said <= 6 and said[2]:find('On:', 1, true) and not table.concat(said):find('key 0x', 1, true), '//xk status: short, the key only in status all: ' .. table.concat(said, ' / '))
said = {}; events['addon command'](); check(#said == 2 and said[1] == ('[xikeys] %s, loaded at %s.'):format(_addon.version, loaded_at), '//xk: its status: ' .. table.concat(said, ' / '))
said = {}; events['addon command']('status', 'al'); check(#said == 1 and said[1] == '[xikeys] //xk status takes all, or nothing.', '//xk status <word>: refused: ' .. table.concat(said, ' / '))
said = {}; events['addon command']('status', 'all')
local all = table.concat(said, '\n')
check(all:find('menu: "inventor"', 1, true) and all:find('+ key: 0x0D', 1, true) and all:find('DLL: xikeys', 1, true), '//xk status all: the report\'s lines: ' .. all)
check(all:find('presses counted 11', 1, true), '... the presses counted (11 so far): ' .. all)
said = {}; events['addon command']('nonsense'); check(#said == 1 and last_said():find('Type //xk on, off, status or report.', 1, true), 'a mistyped command: the help line')
events['addon command']('report')
local f = io.open(addon_path .. 'data/report.txt'); local rep = f and f:read('*a') or ''; if f then f:close() end
check(rep:find('xikeys ' .. _addon.version .. ' on Windower 4', 1, true) and rep:find('DLL: xikeys', 1, true) and rep:find('the game\'s menus: found', 1, true), '//xk report writes data\\report.txt')
check(rep:find('windows saw: %d+ presses down') and rep:find('game window seen in front: true', 1, true), '... and whether Windows sees the game\'s keys and window: ' .. rep)
check(last_said():find('report.txt', 1, true), '... and says where')

-- the report holds no path: a caught error starts with its file's, which can hold the Windows user's name
read_error = [[C:\Users\John Smith\Windower\addons\xikeys\xk_app.lua:51: attempt to index a nil value]]
frame(); read_error = nil
events['addon command']('report')
f = io.open(addon_path .. 'data/report.txt'); rep = f and f:read('*a') or ''; if f then f:close() end
check(rep:find('errors: xk_app.lua:51: attempt to index a nil value', 1, true) and not rep:find('John', 1, true) and not rep:find('Users', 1, true),
    '//xk report: a caught error\'s path cut to its file\'s name: ' .. rep)
frame()
local scrub = require('xk_app').scrub
for _, c in ipairs({
    { [[...ers\John Smith\Windower\addons\xikeys\xk_app.lua:51: boom]], 'xk_app.lua:51: boom' },   -- (Lua 5.1's cut-down path)
    { [[\\server\share\bob\x.lua:3: y]], 'x.lua:3: y' },
    { [[no file 'D:/Win dower/addons/x.lua'; no file 'E:\a\b\']], [[no file 'x.lua'; no file '<path>']] },
    { [[the keys are as the game has them...]], [[the keys are as the game has them...]] },
    { [[menu "inventor"; +: true, 5: false]], [[menu "inventor"; +: true, 5: false]] },
}) do check(scrub(c[1]) == c[2], 'scrub: ' .. c[1] .. ' -> ' .. scrub(c[1])) end

-- unload while held: let go
key(0x0D, true); cmds(); events['unload'](); check(cmds() == 'setkey numpad+ up', 'unloaded while held: let go')

-- the settings kept: loaded again, off
events['addon command']('off'); load_addon(); set_menu('inventor'); frame()
key(0x0D, true); key(0x0D, false); check(cmds() == '', 'off is remembered')
events['addon command']('on')

-- a layout whose + is Shift and 1 (Swiss)
layout = { vk = 0x0131, sc = 0x02, hkl = 0x08070807 }; load_addon(); set_menu('inventor'); frame()
key(0x02, true); check(cmds() == '', 'Swiss: 1 alone is a 1')
key(0x2A, true); check(cmds() == 'setkey numpad+ down', '... with Shift, +')
key(0x2A, false); check(cmds() == 'setkey numpad+ up', '... Shift let go: + too')
key(0x02, false)
layout = { vk = 0x1BB, sc = 0x0D, hkl = 0x04090409 }

-- the game window's layout switched while loaded (Alt+Shift, US to German, whose + is its own key, 0x1B): followed
-- within RETRY frames, and back
load_addon(); set_menu('inventor'); frame()
layout = { vk = 0x0BB, sc = 0x1B, hkl = 0x04070407 }
for _ = 1, 100 do frame() end
key(0x1B, true); key(0x1B, false); check(cmds() == '', 'layout switched: not looked at every frame')
for _ = 1, 20 do frame() end
key(0x1B, true); check(cmds() == 'setkey numpad+ down', '... within 120 frames: German +, key 0x1B'); key(0x1B, false); cmds()
key(0x0D, true); key(0x0D, false); check(cmds() == '', '... the US key no longer')
said = {}; events['addon command']('status', 'all'); check(table.concat(said, '\n'):find('key: 0x1B, layout 04070407', 1, true), '//xk status all: the key and layout: ' .. table.concat(said, ' / '))
layout = { vk = 0x1BB, sc = 0x0D, hkl = 0x04090409 }
for _ = 1, 120 do frame() end
key(0x0D, true); check(cmds() == 'setkey numpad+ down', '... switched back: the US key again'); key(0x0D, false); cmds()

-- the game's menus not found (the game updated): nothing counts
local old = mem[MENU_AT]; mem[MENU_AT] = nil
load_addon(); frame(); key(0x0D, true); key(0x0D, false); check(cmds() == '', 'a menu chain that cannot be read: nothing')
mem[MENU_AT] = old

-- loaded before the game's code was unpacked: the menus looked for again until found
unpacked = false; load_addon(); set_menu('inventor')
for _ = 1, 119 do frame() end; key(0x0D, true); key(0x0D, false); check(cmds() == '', 'not unpacked yet: nothing')
unpacked = true; frame(); key(0x0D, true); check(cmds() == 'setkey numpad+ down', '... found on the next look (frame 120): + held')
key(0x0D, false); cmds()

-- no DLL: said once, the keys the game's, commands still answer
dll_present = false; load_addon(); set_menu('inventor'); frame()
check(#said == 1 and said[1]:find('its DLL didn\'t load', 1, true), 'no DLL: said on load, one line: ' .. table.concat(said, ' / '))
key(0x0D, true); key(0x0D, false); check(cmds() == '', 'no DLL: nothing pressed')
said = {}; events['addon command']('status'); check(table.concat(said, '\n'):find('Not working: its DLL didn\'t load.', 1, true) and #said <= 6, 'no DLL: //xk status says so')
said = {}; events['addon command']('status', 'all'); check(table.concat(said, '\n'):find('DLL: xikeys-' .. _addon.version .. '-windower.dll not loaded', 1, true), 'no DLL: //xk status all says why')
dll_present = true

-- GetForegroundWindow blind (never the game's, from the start): not trusted, so it never lets go of a held +
blind.focus = true; load_addon(); set_menu('inventor'); frame()
key(0x0D, true); cmds(); for _ = 1, 60 do frame() end; check(cmds() == '', 'never seen in front: held for 60 frames, still held')
key(0x0D, false); cmds(); blind.focus = false

os.execute(('rm -rf %s'):format(addon_path))
io.write(('test_windower.lua: %d checks, %d failed\n'):format(n, fails))
os.exit(fails == 0 and 0 or 1)
