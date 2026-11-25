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
    local did = false;
    if (plus and st[plus_key] >= 0x80 and (not shifted or st[core.LSHIFT] >= 0x80 or st[core.RSHIFT] >= 0x80)) then st[core.PAD_PLUS] = 0x80; did = true; end
    if (five and st[core.TOP_5] >= 0x80) then st[core.PAD_5] = 0x80; did = true; end
    return did;
end

return core;
