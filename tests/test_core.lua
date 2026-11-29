-- which keys count as the keypad's, where (luajit test_core.lua)
package.path = '../addon/xikeys/?.lua;' .. package.path;
local core = require('xikeys_core');
local n, bad = 0, 0;
local function check(v, what) n = n + 1; if (not v) then bad = bad + 1; print('FAIL ' .. what); end end
check(core.menu('menu    loby2win') == 'loby2win', 'a menu\'s name');
check(core.menu('menu    inline   ') == 'inline', 'spaces after it');
check(core.menu('menu    item\0rubbish') == 'item', 'its end');
check(core.menu('') == '' and core.menu(nil) == '', 'no menu');
for _, t in ipairs({
    -- menu, typing, +, 5
    { '', false, false, false, 'no menu: the keys are the game\'s' },
    { '', true, false, false, 'typing, no menu' },
    { 'inline', true, false, false, 'the chat line: + is a letter' },
    { 'inventor', false, true, false, 'the item list' },
    { 'dbnamese', false, true, false, 'the character list' },
    { 'chmkrace', false, true, true, 'the creator' },
    { 'chmkjobs', false, true, true, 'the creator\'s jobs' },
    { 'chmkname', true, true, false, 'its name screen: + though it types, no 5' },
    { 'chmkface', true, false, false, 'typing elsewhere' },
}) do
    local p, f = core.active(t[1], t[2]);
    check(p == t[3] and f == t[4], t[5]);
end
local function keys(...) local st = {}; for i = 0, 255 do st[i] = 0; end for _, k in ipairs({ ... }) do st[k] = 0x80; end return st; end
local st = keys(0x0D);
check(core.apply(st, 0x0D, true, true) and st[core.PAD_PLUS] == 0x80 and st[0x0D] == 0x80, '+ pressed: the keypad\'s too, its own left');
st = keys(0x0D); check(not core.apply(st, 0x0D, false, true) and st[core.PAD_PLUS] == 0, '+ where it does not count');
st = keys(core.TOP_5); check(core.apply(st, 0x0D, true, true) and st[core.PAD_5] == 0x80, '5');
st = keys(core.TOP_5); check(not core.apply(st, 0x0D, true, false) and st[core.PAD_5] == 0, '5 where it does not count');
st = keys(0x1B); check(core.apply(st, 0x1B, true, false) and st[core.PAD_PLUS] == 0x80, 'another layout\'s +');
st = keys(0x02); check(not core.apply(st, 0x02, true, false, true) and st[core.PAD_PLUS] == 0, 'a + that is Shift and a digit: the digit alone does not count');
st = keys(0x02, 0x36); check(core.apply(st, 0x02, true, false, true) and st[core.PAD_PLUS] == 0x80, '... with Shift it does');
st = keys(0x1E); check(not core.apply(st, 0x0D, true, true) and st[core.PAD_PLUS] == 0 and st[core.PAD_5] == 0, 'other keys: nothing');
-- core.wanted: the same rule from a table of keys down (Windower's build), keys not in it up
local p, f = core.wanted({ [0x0D] = 0x80 }, 0x0D, true, true); check(p and not f, 'wanted: + down')
p, f = core.wanted({ [core.TOP_5] = 0x80 }, 0x0D, true, true); check(not p and f, 'wanted: 5 down')
p, f = core.wanted({ [0x0D] = 0x80, [core.TOP_5] = 0x80 }, 0x0D, false, false); check(not p and not f, 'wanted: where neither counts')
p, f = core.wanted({}, 0x0D, true, true); check(p == false and f == false, 'wanted: nothing down (false, not nil)')
p = core.wanted({ [0x02] = 0x80 }, 0x02, true, false, true); check(not p, 'wanted: a Shift +, the digit alone')
p = core.wanted({ [0x02] = 0x80, [core.LSHIFT] = 0x80 }, 0x02, true, false, true); check(p, 'wanted: ... with Shift')
p = core.wanted({ [0x0D] = 0 }, 0x0D, true, true); check(not p, 'wanted: a key let go')
-- core.plus_from: VkKeyScan's and MapVirtualKey's answers
local k, sh = core.plus_from(0x1BB, 0x0D); check(k == 0x0D and not sh, 'plus_from: US (= with Shift: not a digit)')
k, sh = core.plus_from(0x00BB, 0x1B); check(k == 0x1B and not sh, 'plus_from: German (its own key)')
k, sh = core.plus_from(0x0131, 0x02); check(k == 0x02 and sh, 'plus_from: Swiss (Shift and 1)')
k, sh = core.plus_from(-1, 0); check(k == core.US_PLUS and not sh, 'plus_from: no answer: the US key')
k, sh = core.plus_from(0x6B, 0x4E); check(k == core.US_PLUS, 'plus_from: the keypad own key: the US key')
k, sh = core.plus_from(nil, nil); check(k == core.US_PLUS, 'plus_from: nothing known')
print(('test_core.lua: %d checks, %d failed'):format(n, bad));
os.exit(bad == 0 and 0 or 1);
