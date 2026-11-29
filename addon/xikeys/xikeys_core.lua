--[[
* xikeys_core - which keys count as the numeric keypad's, where (no game, no Ashita: tested by tests\test_core.lua)
--]]

local core = {};

-- DirectInput's numbers for the keys
core.TOP_5, core.PAD_5, core.PAD_PLUS, core.US_PLUS, core.LSHIFT, core.RSHIFT = 0x06, 0x4C, 0x4E, 0x0D, 0x2A, 0x36;

-- The menu the game has open, from its name in memory ('menu    loby2win'): 'loby2win', or '' for none.
function core.menu(name)
    return ((name or ''):gsub('%z.*', ''):gsub('^menu%s*', ''):gsub('%s+$', ''));
end

-- What counts as a keypad key now: plus, five (true or false). menu: core.menu's; typing: a line of text is being typed.
--   +  in any menu, but not while typing (it is a letter there); on the character creator's name screen too, which types,
--      and whose + makes up a name
--   5  in the character creator (its menus are chmk...: race, face, hair, size, jobs): changes the view. Not on its name
--      screen, where the game does not.
function core.active(menu, typing)
    if (menu == '') then return false, false; end
    local name = menu == 'chmkname';
    return name or not typing, not typing and not name and menu:sub(1, 4) == 'chmk';
end

-- The keyboard's state (256 bytes, by DirectInput's numbers, the top bit set while a key is down) with the keypad's keys
-- down for those that count as them. plus_key: the top row's + on this keyboard; shifted: its + is a digit's key with Shift
-- (Swiss, Hungarian...): the digit alone does not count. Returns whether anything was set.
function core.apply(st, plus_key, plus, five, shifted)
    local p, f = core.wanted(st, plus_key, plus, five, shifted);
    if (p) then st[core.PAD_PLUS] = 0x80; end
    if (f) then st[core.PAD_5] = 0x80; end
    return p or f;
end

-- Which of the keypad's keys should be down: plus, five (true or false), from the same state (any table by DirectInput's
-- numbers, 0x80 or more while down; a key not in it is up). core.apply's rule; Windower's build, which hears keys as
-- events, keeps such a table and presses the keypad's keys as these change.
function core.wanted(st, plus_key, plus, five, shifted)
    local function down(k) return (st[k] or 0) >= 0x80; end
    return (plus and down(plus_key) and (not shifted or down(core.LSHIFT) or down(core.RSHIFT))) == true,
           (five and down(core.TOP_5)) == true;
end

-- The top row's + on this keyboard's layout, from what Windows says of '+': vk, VkKeyScan's answer (the key in its low
-- byte, Shift as 1 in its high byte; -1 none), and sc, MapVirtualKey's scan code for that key (DirectInput's number).
-- Returns the key, and whether it is a digit's key whose + needs Shift; the US layout's (=) when Windows has no answer.
function core.plus_from(vk, sc)
    vk, sc = tonumber(vk) or -1, tonumber(sc) or 0;
    if (vk < 0 or sc <= 0 or sc >= 0x80 or sc == core.PAD_PLUS) then return core.US_PLUS, false; end
    local shift = math.floor(vk / 256) % 2 == 1;
    return sc, shift and sc >= 0x02 and sc <= 0x0B;
end

return core;
