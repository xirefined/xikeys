-- xikeys's Ashita build run with a stand-in Ashita (no game): load, the menu read through ashita.memory, the keypad's
-- keys set in the keyboard's state (key_state) where they count, typing, the commands. Run: luajit test_addon.lua
-- (from tests\; LuaJIT, for Ashita's ffi).
package.path = '../addon/xikeys/?.lua;' .. package.path
local ffi = require('ffi')
local fails, n = 0, 0
local function check(c, msg) n = n + 1; if not c then fails = fails + 1; io.write('FAIL  ', msg, '\n') end end

-- Ashita's libraries the entry uses
T = function (t) return t end
package.loaded.common = true
package.loaded.chat = { header = function () return { append = function (_, m) return m end } end, message = function (m) return m end }
local saved = 0
package.loaded.settings = { load = function (d) local o = {} for k, v in pairs(d) do o[k] = v end return o end,
                            save = function () saved = saved + 1 end, register = function () end }
package.loaded.xiupdate = { start = function () end, step = function () end, command = function (a) return a[1] == 'update' end }
local reported = nil
package.loaded.xireport = { run = function (r) reported = r; return 'report copied' end }
local text_input = false                         -- (an ImGui text field has the keys: ImGui's WantTextInput)
package.loaded.imgui = { GetIO = function () return { WantTextInput = text_input } end }

local menu_text, input_open, unpacked, twice = '', 0, true, false
local events, said = {}, {}
print = function (m) said[#said + 1] = m end
ashita = {
    events = { register = function (ev, _, fn) events[ev] = fn end },
    memory = {
        find = function (mod, _, pat, off, n) return (unpacked and mod == 'FFXiMain.dll' and pat == '8B480C85C974??8B510885D274??3B05' and (n == 0 or twice)) and 0x1000 + off + n or 0 end,
        read_uint32 = function (a) return ({ [0x1010] = 0x2000, [0x2000] = 0x3000, [0x3004] = 0x4000 })[a] or 0 end,
        read_string = function (a, k) return a == 0x4046 and menu_text:sub(1, k) or '' end,
    },
}
AshitaCore = { GetChatManager = function () return { IsInputOpen = function () return input_open end } end }
addon = { path = '/tmp/' }
dofile('../addon/xikeys/xikeys.lua')
local loaded_at, date = '10:41', os.date      -- (the clock as it loads; /xk status asks later)
os.date = function () return loaded_at end; events['load'](); os.date = date
check(addon.name == 'xikeys' and addon.version ~= nil and addon.author == 'xirefined', 'the addon names itself, by xirefined')
check(#said == 1 and said[1] == addon.version .. ' on. /xk for its status.', 'one line at load: ' .. table.concat(said, ' / '))

local function frame() events['d3d_present']() end
local function state(...) local st = ffi.new('uint8_t[256]'); for _, k in ipairs({ ... }) do st[k] = 0x80 end return st end
local function read(st) events['key_state']({ data_raw = st }); return st end
local function cmd(c) local e = { command = c, blocked = false }
    e.command = { args = function () local t = {} for w in c:gmatch('%S+') do t[#t + 1] = w end return t end }
    events['command'](e); return e.blocked end

-- (this is not Windows: VkKeyScan is not there, so the US key, 0x0D)
frame(); check(read(state(0x0D))[0x4E] == 0, 'no menu: the keypad\'s + not set')
menu_text = 'menu    inventor'; frame()
local st = read(state(0x0D)); check(st[0x4E] == 0x80 and st[0x0D] == 0x80, 'items: the keypad\'s + set, the key\'s own left')
check(read(state(0x06))[0x4C] == 0, 'items: 5 not')
menu_text = 'menu    chmkhair'; frame(); check(read(state(0x06))[0x4C] == 0x80, 'the creator: 5')
menu_text = 'menu    inline  '; input_open = 17; frame(); check(read(state(0x0D))[0x4E] == 0, 'typing: nothing')
menu_text = 'menu    chmkname'; input_open = 33; frame(); check(read(state(0x0D))[0x4E] == 0x80, 'the creator\'s name: + though it types')
input_open = 0; menu_text = 'menu    inventor'; frame()
-- typing in another addon's ImGui box (a settings field, a command box): nothing, the creator's name screen too
text_input = true; frame(); check(read(state(0x0D))[0x4E] == 0, 'typing in an ImGui box: nothing')
menu_text = 'menu    chmkname'; frame(); check(read(state(0x0D))[0x4E] == 0, '... on the creator\'s name screen too')
menu_text = 'menu    chmkhair'; frame(); check(read(state(0x06))[0x4C] == 0, '... and no 5 in the creator')
text_input = false; menu_text = 'menu    inventor'; frame(); check(read(state(0x0D))[0x4E] == 0x80, '... the box left: + again')

check(cmd('/xk off') and said[#said]:find('Off', 1, true) and saved == 1, '/xk off')
check(read(state(0x0D))[0x4E] == 0, 'off: nothing set')
cmd('/xk on'); check(read(state(0x0D))[0x4E] == 0x80, '/xk on')
said = {}; cmd('/xk help'); check(#said == 1 and said[1]:find('Type /xk on, off, status or report.', 1, true), '/xk help: one line, its commands: ' .. tostring(said[1]))
said = {}; cmd('/xk'); check(said[1] == ('%s, loaded at %s.'):format(addon.version, loaded_at)
    and said[2] == 'On: the top row\'s + and 5 work as the keypad\'s.', '/xk: its status: ' .. table.concat(said, ' / '))
said = {}; cmd('/xk status bogus'); check(#said == 1 and said[1] == '/xk status takes all, or nothing.', '/xk status <word>: refused: ' .. table.concat(said, ' / '))
-- (its first line: the build running and the time it loaded, not the time asked: a picture of a fix is of that build)
os.date = function () return '23:59:59' end
said = {}; cmd('/xk status'); os.date = date
check(#said >= 2 and #said <= 6 and said[2]:find('On:', 1, true) and not table.concat(said):find('menu "', 1, true), '/xk status: short, the menu only in status all: ' .. table.concat(said, ' / '))
check(said[1] == ('%s, loaded at %s.'):format(addon.version, loaded_at), '/xk status: the build and when it loaded first: ' .. tostring(said[1]))
said = {}; cmd('/xk status all')
check(said[1] == ('%s, loaded at %s.'):format(addon.version, loaded_at) and table.concat(said, '\n'):find('menu: "inventor"', 1, true)
    and table.concat(said, '\n'):find('the game\'s menus: found', 1, true), '/xk status all: the report\'s lines too: ' .. table.concat(said, ' / '))
cmd('/xk report'); check(reported and reported.name == 'xikeys' and #reported.lines == 6 and reported.lines[5]:find('found', 1, true), '/xk report: the lines')
said = {}; cmd('/xk bogus'); check(#said == 1 and said[1]:find('Type /xk on, off, status or report.', 1, true), 'a mistyped command: the help line')
check(cmd('/xk update now') and #said == 1, '/xk update: xiupdate\'s')
check(not cmd('/other'), 'another addon\'s command passes')

-- loaded before the game's code was unpacked (the pattern not there yet): looked for again every 120 frames
unpacked = false; events['load'](); menu_text = 'menu    inventor'
for _ = 1, 119 do frame() end; check(read(state(0x0D))[0x4E] == 0, 'not unpacked yet: nothing set')
unpacked = true; frame(); check(read(state(0x0D))[0x4E] == 0x80, '... found on the next look: + set')

-- a game update that matches the pattern twice: not taken (as Windower's xi_find), nothing set
twice = true; events['load'](); for _ = 1, 120 do frame() end
check(read(state(0x0D))[0x4E] == 0, 'the pattern twice in the game\'s code: not taken, nothing set')
twice = false

io.write(('test_addon.lua: %d checks, %d failed\n'):format(n, fails))
os.exit(fails == 0 and 0 or 1)
