--[[
* xk_app - xikeys for either loader: what the game shows, what counts, the commands and the report's lines. The loader's
* entry (Ashita's xikeys.lua, Windower's windower/xikeys/xikeys.lua) hands it a host with what only that loader can do:
*   host.find(pat, off)        the address of pat in FFXiMain.dll (hex, ?? any), plus off; 0 none
*   host.u32(addr), host.str(addr, n)   the game's memory (0 or '' where it cannot be read)
*   host.typing()              a line of text is being typed in the game
*   host.text_box()            (optional) the keys go to a text box that is not the game's (another addon's): nothing
*                              counts, the creator's name screen included
*   host.vk_scan(ch), host.map_vk(code)  Windows' VkKeyScan and MapVirtualKey in the game window's keyboard layout;
*                              nil: unknown
*   host.layout()              that layout (a number that changes when it does); nil: unknown
*   host.say(msg), host.save()  a line in the chat; the settings kept
*   host.prefix                '/xk' or '//xk' (for the commands it names)
*   host.version               the entry's version: the build installed (tools\install.ps1 stamps it)
*   host.why                   (optional) why the loader's DLL didn't load (Windower's); nil when it did
*   host.more()                (optional) the loader's own lines for /xk status all, as its report has them
* and the settings (s.on). Plain Lua 5.1: no ffi, no bit library, nothing of either loader's.
--]]

local core = require('xikeys_core');

local app = {};

-- The menu the game has open: the pattern other addons use (minimapcontrol, ximap); its name 0x46 into the window object
app.MENU_PATTERN, app.MENU_OFF = '8B480C85C974??8B510885D274??3B05', 16;
app.RETRY = 120;                                    -- (frames between looks for it while it is not found, and at the
                                                    -- keyboard's layout: about 2 s)

-- A line with every path in it cut to its last part, a file's name ('xk_app.lua:51: ...'): a caught Lua error starts
-- with its file's path, which can hold the Windows user's name. Lua 5.1 cuts a long one from the front ('...me\addons\
-- xikeys\xk_app.lua'). Windower's report goes through this; Ashita's through the suite's xireport.scrub.
local HEADS = { '%a:[\\/]', '\\\\', '%.%.%.' };   -- (a drive, a share, Lua's cut-down path)
function app.scrub(s)
    s = tostring(s);
    local out, at = {}, 1;
    while true do
        local i, j;
        for _, h in ipairs(HEADS) do
            local a, b = s:find(h, at);
            if (a ~= nil and (i == nil or a < i)) then i, j = a, b; end
        end
        if (i == nil) then break; end
        -- (its folders, spaces allowed, up to what a path cannot hold; then its last part)
        local e, dirs = j, 0;
        while true do
            local _, n = s:find('^[^\\/:*?"<>|\'\n;,]*[\\/]', e + 1);
            if (n == nil) then break; end
            e, dirs = n, dirs + 1;
        end
        local _, n = s:find('^[^\\/:*?"<>|\'\n;,%s]*', e + 1);
        if (dirs == 0 and s:sub(i, j) == '...') then      -- (three dots, not a path)
            out[#out + 1] = s:sub(at, j); at = j + 1;
        else
            local last = s:sub(e + 1, n);
            out[#out + 1] = s:sub(at, i - 1) .. (last ~= '' and last or '<path>'); at = n + 1;
        end
    end
    out[#out + 1] = s:sub(at);
    return table.concat(out);
end

function app.new(host, s)
    local A = { s = s, st = { menu = '', typing = false, plus = false, five = false, plus_key = core.US_PLUS,
                              shifted = false, presses = 0, down = false, failed = nil } };
    local st = A.st;
    local menu_at = nil;

    -- the + key of the game window's keyboard layout: as it loads, and again whenever that layout changes (another one
    -- picked with Alt+Shift; host.layout, looked at every RETRY frames)
    function A.read_plus()
        local ok, k, sh = pcall(function ()
            local vk = host.vk_scan(0x2B);                    -- '+'
            if (vk == nil or vk < 0) then return core.plus_from(-1, 0); end
            return core.plus_from(vk, host.map_vk(vk % 256));
        end);
        if (ok) then st.plus_key, st.shifted = k, sh; else st.plus_key, st.shifted, st.failed = core.US_PLUS, false, tostring(k); end
    end
    local function layout()
        if (host.layout == nil) then return nil; end
        local ok, l = pcall(host.layout);
        return ok and tonumber(l) or nil;
    end
    -- (once, as it loads: the + key, and where the game keeps its menus)
    function A.start()
        st.loaded_at = os.date('%H:%M');
        st.layout = layout();
        A.read_plus();
        A.find();
    end
    -- where the game keeps its menus; looked for again every RETRY frames while not found (loaded before the game's
    -- code was unpacked, as a loader's start-up script can)
    local looks = 0;
    function A.find()
        local ok, at = pcall(host.find, app.MENU_PATTERN, app.MENU_OFF);
        menu_at = ok and tonumber(at) or 0;
        if (not ok) then st.failed = tostring(at); end
    end
    function A.menu_found() return menu_at ~= nil and menu_at ~= 0; end

    function A.menu_name()
        if (not A.menu_found()) then return ''; end
        local p = host.u32(menu_at);
        local v = p ~= 0 and host.u32(p) or 0;
        local head = v ~= 0 and host.u32(v + 4) or 0;
        if (head == 0) then return ''; end
        return core.menu(host.str(head + 0x46, 16));
    end

    -- Each frame: what the game shows (a failure leaves the keys as the game has them)
    function A.look()
        looks = looks + 1;
        if (looks >= app.RETRY) then
            looks = 0;
            if (not A.menu_found()) then A.find(); end
            local l = layout();
            if (l ~= nil and l ~= st.layout) then st.layout = l; A.read_plus(); end
        end
        local ok, why = pcall(function ()
            st.menu = A.menu_name();
            st.typing = host.typing() == true;
            st.text_box = host.text_box ~= nil and host.text_box() == true;
            if (st.text_box) then st.plus, st.five = false, false;
            else st.plus, st.five = core.active(st.menu, st.typing); end
        end);
        if (not ok) then st.plus, st.five, st.failed = false, false, tostring(why); end
        return A.on();
    end
    -- whether anything can count now (on, and a menu where + or 5 does)
    function A.on() return A.s.on == true and (st.plus or st.five); end

    -- the keypad's keys wanted down, from the keyboard's state (core.wanted); a press of one counted
    function A.wanted(keys)
        if (not A.on()) then st.down = false; return false, false; end
        local p, f = core.wanted(keys, st.plus_key, st.plus, st.five, st.shifted);
        A.counted(p or f);
        return p, f;
    end
    function A.counted(did)
        if (did and not st.down) then st.presses = st.presses + 1; end
        st.down = did;
    end

    -- the report's lines, and status all's: a lowercase 'label: values' each
    function A.report_lines()
        return { ('setting: %s, presses counted %d'):format(A.s.on and 'on' or 'off', st.presses),
                 ('+ key: 0x%02X%s%s'):format(st.plus_key, st.shifted and ' with Shift' or '',
                     st.layout and (', layout %08X'):format(st.layout) or ''),
                 ('menu: "%s"%s%s'):format(st.menu, st.typing and ', typing' or '', st.text_box and ', typing in another addon\'s box' or ''),
                 ('counted now: + %s, 5 %s'):format(tostring(st.plus), tostring(st.five)),
                 A.menu_found() and 'the game\'s menus: found' or 'the game\'s menus: not found in this game version',
                 'errors: ' .. (st.failed or 'none') };
    end

    local P = host.prefix or '/xk';
    -- the one line at load (the suite's style): the build and whether it is on, or what went wrong in its place
    function A.load_line()
        if (host.why ~= nil) then return A.dll_line(); end
        return A.s.on and ('%s on. %s for its status.'):format(host.version or '?', P)
            or ('%s, switched off. %s on to switch it on.'):format(host.version or '?', P);
    end
    local ON = 'On: the top row\'s + and 5 work as the keypad\'s.';
    function A.dll_line() return ('Not working: its DLL didn\'t load. Type %s status all for why.'):format(P); end
    -- /xk status after its build line: what a player needs, a line each. On, or what keeps it from working in its
    -- place (on Windower the DLL, else the game's menus not found); off, and that too; a caught error.
    function A.status_lines()
        local why = (host.why ~= nil and A.dll_line())
            or (not A.menu_found() and 'Not working: the game\'s menus weren\'t found. The game may have been updated.') or nil;
        local t = {};
        if (not A.s.on) then t[1] = ('Off. Type %s on to switch it on.'):format(P); end
        t[#t + 1] = why or (A.s.on and ON) or nil;
        if (st.failed ~= nil) then t[#t + 1] = ('Caught an error. Type %s report for a bug report.'):format(P); end
        return t;
    end
    -- the commands both loaders take: true when it was one (the entry handles report, and update on Ashita). b: the
    -- word after it (status all)
    function A.command(a, b)
        if (a == 'on' or a == 'off') then
            A.s.on = a == 'on';
            host.save();
            host.say(a == 'on' and ON or 'Off. The keys are as the game has them.');
            return true;
        end
        if (a == 'status' or a == '') then
            if (a == 'status' and b ~= nil and b ~= '' and b ~= 'all') then host.say(('%s status takes all, or nothing.'):format(P)); return true; end
            -- (the build running, and since when: a picture or video checked against a change is of the build that has it)
            host.say(('%s, loaded at %s.'):format(host.version or '?', st.loaded_at or '?'));
            for _, l in ipairs(A.status_lines()) do host.say(l); end
            -- status all: the report's lines as well (the menu, the + key, the presses; the loader's own after them),
            -- with every path cut to its file's name as in Windower's report
            if (a == 'status' and b == 'all') then
                for _, l in ipairs(A.report_lines()) do host.say(app.scrub(l)); end
                for _, l in ipairs(host.more and host.more() or {}) do host.say(app.scrub(l)); end
            end
            return true;
        end
        if (a == 'help') then A.unknown(a); return true; end
        return false;
    end
    -- help: one line of the main commands, and where every one is
    function A.unknown() host.say(('Type %s on, off, status or report. Every command is in the README\'s Commands.'):format(P)); end

    return A;
end

return app;
