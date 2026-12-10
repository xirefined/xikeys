--[[
* xikeys - the game's + and 5 shortcuts on a keyboard without a numeric keypad. The game's hints say "+", and the top row's
* works in none of them: it takes the keypad's only. (Its "-" is taken from both.) With xikeys the top row's + (=) and 5
* count as the keypad's where a hint asks for them.
*
*   /xk                  its status, as /xk status
*   /xk help             its main commands
*   /xk on | off         on or off (remembered)
*   /xk status           the build running and when it loaded; whether it is on, and what isn't working
*   /xk status all       the same, then what it sees: the menu, the + key, the presses
*   /xk report           what a bug report needs (no paths or names), on the clipboard and in report.txt
*   /xk update [on|off|now]  the once-a-day check for a newer release on GitHub (it only tells you)
*
* One press of yours is one press of the key the game listens for: nothing is pressed for you. See TECHNICAL.md.
* This file is Ashita's: its events and settings. What both loaders share is in xk_app.lua and xikeys_core.lua;
* xk_host_ashita.lua answers what only Ashita can (the game's memory, the chat line, the keyboard's layout).
--]]

addon.name      = 'xikeys';
addon.author    = 'xirefined';
addon.version   = '1.2.0';
addon.desc      = 'The game\'s + and 5 shortcuts on keyboards without a numeric keypad.';
addon.link      = 'https://github.com/xirefined/xikeys';

require 'common';
local ffi       = require 'ffi';
local chat      = require 'chat';
local settings  = require 'settings';
local core      = require 'xikeys_core';
local xapp      = require 'xk_app';
local host      = require 'xk_host_ashita';
local update    = require 'xiupdate';
local report    = require 'xireport';   -- (the suite's report: what an issue needs, on the clipboard)

local defaults = T{ on = true, };
local A = nil;

local function say(m) print(chat.header(addon.name):append(chat.message(m))); end
host.say, host.save, host.version = say, function () settings.save(); end, addon.version;

settings.register('settings', 'settings_update', function (s)
    if (s ~= nil and A ~= nil) then A.s = s; end
    settings.save();
end);

ashita.events.register('load', 'load_cb', function ()
    update.start('xirefined/xikeys');
    A = xapp.new(host, settings.load(defaults));
    A.start();
    say(A.load_line());
end);

-- Each frame: what the game shows. (The keys follow it, a frame later at most.)
ashita.events.register('d3d_present', 'present_cb', function ()
    update.step();
    if (A ~= nil) then A.look(); end
end);

-- The keyboard's state as the game reads it.
ashita.events.register('key_state', 'key_state_cb', function (e)
    if (A == nil or not A.on() or e.data_raw == nil) then return; end
    local st = A.st;
    A.counted(core.apply(ffi.cast('uint8_t*', e.data_raw), st.plus_key, st.plus, st.five, st.shifted));
end);

ashita.events.register('command', 'command_cb', function (e)
    local args = e.command:args();
    local c = #args > 0 and args[1]:lower() or '';
    if (c ~= '/xk' and c ~= '/xikeys') then return; end
    e.blocked = true;
    if (A == nil) then return; end
    local a = (args[2] or ''):lower();
    if (update.command({ a, args[3] and args[3]:lower() }, say)) then return; end
    if (a == 'report') then
        say(report.run({ name = 'xikeys', short = 'xk', version = addon.version, dir = addon.path, lines = A.report_lines() }));
        return;
    end
    if (not A.command(a, (args[3] or ''):lower())) then A.unknown(a); end
end);
