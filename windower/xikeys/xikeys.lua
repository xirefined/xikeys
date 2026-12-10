--[[
* xikeys for Windower 4 - the game's + and 5 shortcuts on a keyboard without a numeric keypad. The game's hints say "+",
* and the top row's works in none of them: it takes the keypad's only. With xikeys the top row's + (=) and 5 count as the
* keypad's where a hint asks for them. The same addon as on Ashita (xk_app.lua, xikeys_core.lua); this file is
* Windower's: its events, commands and settings file. Windower has no settings window: every setting is a command.
*
*   //xk                 its status, as //xk status
*   //xk help            its main commands
*   //xk on | off        on or off (remembered, in data\settings.xml)
*   //xk status          the build running and when it loaded; whether it is on, and what isn't working
*   //xk status all      the same, then what it sees: the DLL, the menu, the + key, the presses
*   //xk report          what a bug report needs (no names), in data\report.txt
*
* One press of yours is one press of the key the game listens for: while the top row's key is down where it counts,
* the keypad's is held down too (Windower's setkey), and let go with it. Nothing is pressed for you. See TECHNICAL.md.
* Files beside it: xk_app.lua, xikeys_core.lua (the same as Ashita's), xk_host_windower.lua and xk_cdef.lua (the game,
* through Windower and the DLL), xikeys-<version>-windower.dll.
--]]

_addon.name     = 'xikeys';
_addon.author   = 'xirefined';
_addon.version  = '1.2.0';
_addon.commands = { 'xikeys', 'xk' };

-- (the files beside this one first: xk_app.lua and the rest)
package.path = windower.addon_path .. '?.lua;' .. package.path;

local config = require('config');
local xapp   = require('xk_app');
local host   = require('xk_host_windower');

local s = config.load({ on = true });
local function say(m) windower.add_to_chat(207, '[xikeys] ' .. m); end
-- (saved for all characters: config.save(s) alone saves for the character logged in, and nothing at all before you
-- log in, so //xk off on the character list or in the creator, where xikeys matters most, was not kept)
host.say, host.save, host.version = say, function () config.save(s, 'all'); end, _addon.version;
local A = xapp.new(host, s);
config.register(s, function () A.s = s; end);     -- (another character's settings: read again by Windower's config)

-- The keyboard as Windower hears it (DirectInput's numbers): the keys xikeys follows, 0x80 while down; and the keypad's
-- keys it holds down now
local keys, held = {}, { plus = false, five = false };

-- the keypad's keys held as they should be now: pressed when the top row's is (where it counts), let go with it, or as
-- soon as it stops counting (a menu closed, a line typed)
local function sync()
    local p, f = A.wanted(keys);
    for k, want in pairs({ plus = p, five = f }) do
        if (held[k] ~= want) then held[k] = want; host.press(host.PAD[k], want); end
    end
end
local function let_go() for k in pairs(held) do if (held[k]) then held[k] = false; host.press(host.PAD[k], false); end end end

windower.register_event('load', function ()
    host.open(windower.addon_path, _addon.version);   -- (host.why set when it fails: the load line says so)
    A.start();
    say(A.load_line());
end);

windower.register_event('unload', let_go);

windower.register_event('keyboard', function (dik, down)
    keys[dik] = down and 0x80 or 0;
    local ok, e = pcall(sync);
    if (not ok) then A.st.failed = tostring(e); let_go(); end
    return false;                                 -- (the key itself is the game's, as it was)
end);

-- A key-up Windower never passed on (the game's window lost focus while the key was down) would leave the keypad's key
-- held. Two signs of one, each trusted only once it has shown it can see the game, since a Windows call blind to it
-- would otherwise cut every press short (GetAsyncKeyState saw no key in game on Ashita, in another of the suite's
-- addons; whether it does on Windower is not measured):
--   the window in front is not the game's: every key here counts as up (no key-up comes while it is away). Trusted
--     once the game's has been seen in front since loading.
--   Windows has had the key up for two frames running: it counts as up. Trusted for a key once Windows has had it
--     down during this press.
local up_for, seen_down, seen_focus = {}, {}, false;
local seen_presses = 0;                           -- (presses Windows was seen to have down: for //xk report)
local function lost_ups()
    local f = host.focused();
    if (f == true) then seen_focus = true; end
    if (f == false and seen_focus) then
        for k, v in pairs(keys) do if (v >= 0x80) then keys[k] = 0; end end
        up_for, seen_down = {}, {};
        return;
    end
    for k, v in pairs(keys) do
        local d = nil;
        if (v >= 0x80) then d = host.key_down(k); end
        if (v < 0x80) then up_for[k], seen_down[k] = nil, nil;
        elseif (d == true) then
            if (not seen_down[k]) then seen_presses = seen_presses + 1; end
            seen_down[k], up_for[k] = true, nil;
        elseif (d == false and seen_down[k]) then
            up_for[k] = (up_for[k] or 0) + 1;
            if (up_for[k] >= 2) then keys[k], up_for[k], seen_down[k] = 0, nil, nil; end
        else
            up_for[k] = nil;
        end
    end
end

-- Each frame: what the game shows; the keypad's keys follow it
windower.register_event('prerender', function ()
    A.look();
    lost_ups();
    local ok, e = pcall(sync);
    if (not ok) then A.st.failed = tostring(e); let_go(); end
end);

-- Windower's own lines for the report and //xk status all: the DLL, the keypad's keys held, and whether the two signs
-- of a lost key-up can see the game here (GetAsyncKeyState's and the window in front)
function host.more()
    return { host.why and ('DLL: ' .. host.why) or ('DLL: xikeys-' .. _addon.version .. '-windower.dll loaded'),
             ('held: numpad+ %s, numpad5 %s'):format(tostring(held.plus), tostring(held.five)),
             ('windows saw: %d presses down'):format(seen_presses),
             ('game window seen in front: %s'):format(tostring(seen_focus)) };
end

windower.register_event('addon command', function (...)
    local args = { ... };
    local a = (args[1] or ''):lower();
    if (a == 'report') then
        local f = io.open(windower.addon_path .. 'data/report.txt', 'w');
        if (f == nil) then say('Couldn\'t write data\\report.txt.'); return; end
        f:write(('xikeys %s on Windower 4\n'):format(_addon.version));
        -- (every line with its paths cut to file names: a caught error starts with its file's, which can hold a name)
        local more = host.more();
        f:write(xapp.scrub(more[1]), '\n');
        for _, l in ipairs(A.report_lines()) do f:write(xapp.scrub(l), '\n'); end
        for i = 2, #more do f:write(xapp.scrub(more[i]), '\n'); end
        f:close();
        say('Report written to Windower\\addons\\xikeys\\data\\report.txt (no names in it). Attach it to the issue.');
        return;
    end
    if (not A.command(a, (args[2] or ''):lower())) then A.unknown(a); end
end);
