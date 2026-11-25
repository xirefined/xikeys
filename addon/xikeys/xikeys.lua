--[[
* xikeys - the game's + and 5 shortcuts on a keyboard without a numeric keypad. The game's hints say "+", and the top row's
* works in none of them: it takes the keypad's only. (Its "-" is taken from both.) With xikeys the top row's + (=) and 5
* count as the keypad's where a hint asks for them.
*
*   /xk                  what it is doing
*   /xk on | off         on or off (remembered)
*   /xk report           what a bug report needs (no paths or names), on the clipboard and in report.txt
*   /xk update [on|off|now]  the once-a-day check for a newer release on GitHub (it only tells you)
*
* One press of yours is one press of the key the game listens for: nothing is pressed for you. See TECHNICAL.md.
--]]

addon.name      = 'xikeys';
addon.author    = 'petreman';
addon.version   = '1.0.2';
addon.desc      = 'The game\'s + and 5 shortcuts on keyboards without a numeric keypad.';
addon.link      = 'https://github.com/petreman/xikeys';

require 'common';
local ffi       = require 'ffi';
local chat      = require 'chat';
local settings  = require 'settings';
local core      = require 'xikeys_core';
local update    = require 'xiupdate';
local report    = require 'xireport';   -- (the suite's report: what an issue needs, on the clipboard)

ffi.cdef[[
    short __stdcall VkKeyScanA(char ch);
    unsigned int __stdcall MapVirtualKeyA(unsigned int code, unsigned int type);
]]

local defaults = T{ on = true, };
local state = T{ settings = nil, menu = '', typing = false, plus = false, five = false, plus_key = core.US_PLUS, presses = 0, down = false, failed = nil, };

local function say(m) print(chat.header(addon.name):append(chat.message(m))); end

-- The top row's + on this keyboard's layout (US: the = key, with Shift or not), by its scan code, DirectInput's number for it;
-- and whether it is a digit's key, whose + then needs Shift.
local function plus_key()
    local shift = false;
    local ok, k = pcall(function ()
        local vk = ffi.C.VkKeyScanA(0x2B);                     -- '+'
        if (vk == -1) then return 0; end
        shift = bit.band(bit.rshift(vk, 8), 1) == 1;
        return ffi.C.MapVirtualKeyA(bit.band(vk, 0xFF), 0);
    end);
    k = ok and tonumber(k) or 0;
    if (k > 0 and k < 0x80 and k ~= core.PAD_PLUS) then return k, shift and k >= 0x02 and k <= 0x0B; end
    return core.US_PLUS, false;
end

-- The menu the game has open (the pattern other addons use: minimapcontrol, ximap)
local menu_at = ashita.memory.find('FFXiMain.dll', 0, '8B480C85C974??8B510885D274??3B05', 16, 0);
local function menu_name()
    if (menu_at == nil or menu_at == 0) then return ''; end
    local p = ashita.memory.read_uint32(menu_at);
    local v = p ~= 0 and ashita.memory.read_uint32(p) or 0;
    local head = v ~= 0 and ashita.memory.read_uint32(v + 4) or 0;
    if (head == 0) then return ''; end
    return core.menu(ashita.memory.read_string(head + 0x46, 16));
end

local function look()
    state.menu = menu_name();
    local n = AshitaCore:GetChatManager():IsInputOpen();
    state.typing = n ~= nil and n ~= 0 and n ~= false;
    state.plus, state.five = core.active(state.menu, state.typing);
end

settings.register('settings', 'settings_update', function (s)
    if (s ~= nil) then state.settings = s; end
    settings.save();
end);

ashita.events.register('load', 'load_cb', function ()
    update.start('petreman/xikeys');
    state.settings = settings.load(defaults);
    state.plus_key, state.shifted = plus_key();
end);

-- Each frame: what the game shows. (The keys follow it, a frame later at most.)
ashita.events.register('d3d_present', 'present_cb', function ()
    update.step();
    local ok, why = pcall(look);
    if (not ok) then state.plus, state.five, state.failed = false, false, tostring(why); end
end);

-- The keyboard's state as the game reads it.
ashita.events.register('key_state', 'key_state_cb', function (e)
    if (state.settings == nil or not state.settings.on or not (state.plus or state.five) or e.data_raw == nil) then return; end
    local did = core.apply(ffi.cast('uint8_t*', e.data_raw), state.plus_key, state.plus, state.five, state.shifted);
    if (did and not state.down) then state.presses = state.presses + 1; end
    state.down = did;
end);

ashita.events.register('command', 'command_cb', function (e)
    local args = e.command:args();
    local c = #args > 0 and args[1]:lower() or '';
    if (c ~= '/xk' and c ~= '/xikeys') then return; end
    e.blocked = true;
    local a = (args[2] or ''):lower();
    if (update.command({ a, args[3] and args[3]:lower() }, say)) then return; end
    if (a == 'report') then
        say(report.run({ name = 'xikeys', short = 'xk', version = addon.version, dir = addon.path, lines = {
            ('%s; + is key 0x%02X; presses %d'):fmt(state.settings.on and 'on' or 'off', state.plus_key, state.presses),
            ('menu "%s"%s; +: %s, 5: %s'):fmt(state.menu, state.typing and ', typing' or '', tostring(state.plus), tostring(state.five)),
            menu_at ~= nil and menu_at ~= 0 and 'the game\'s menu: found' or 'the game\'s menu: NOT FOUND (this version of the game)',
            state.failed and ('failed: ' .. state.failed) or 'no errors' } }));
        return;
    end
    if (a == 'on' or a == 'off') then
        state.settings.on = a == 'on';
        settings.save();
        say(a == 'on' and 'On: the top row\'s + and 5 count as the numeric keypad\'s where the game asks for them.' or 'Off: the keys are as the game has them.');
        return;
    end
    if (a ~= '') then say(('"%s" is not one of its commands: /xk | on | off | report | update [on|off|now]'):fmt(a)); return; end
    if (menu_at == nil or menu_at == 0) then say('It could not find the game\'s menus (the game may have been updated): the keys are as the game has them.'); return; end
    say(('%s: the top row\'s + works in menus (and makes up a name in the character creator), 5 changes the creator\'s view. Commands: /xk on | off | report | update [on|off|now]'):fmt(state.settings.on and 'On' or 'Off'));
end);
