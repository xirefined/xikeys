--[[
* xikeys - Ashita v4's side of what xk_app.lua asks (its host's fields are listed there): the game's memory through
* ashita.memory, the chat line through Ashita's chat manager, the keyboard's layout through ffi (LuaJIT).
--]]

local ffi = require('ffi');
local ok_imgui, imgui = pcall(require, 'imgui');

ffi.cdef[[
    short __stdcall VkKeyScanExA(char ch, void* hkl);
    unsigned int __stdcall MapVirtualKeyExA(unsigned int code, unsigned int type, void* hkl);
    void* __stdcall GetKeyboardLayout(uint32_t thread);
    uint32_t __stdcall GetWindowThreadProcessId(void* hwnd, uint32_t* pid);
]]

local H = { prefix = '/xk' };

-- (the pattern only where it is exactly once, as Windower's xi_find takes it: after a game update that matches it
-- twice, xikeys stays off rather than follow whichever comes first. The last argument is which match, from 0)
function H.find(pat, off)
    local a = ashita.memory.find('FFXiMain.dll', 0, pat, off or 0, 0) or 0;
    if (a ~= 0 and (ashita.memory.find('FFXiMain.dll', 0, pat, off or 0, 1) or 0) ~= 0) then return 0; end
    return a;
end
function H.u32(a) return ashita.memory.read_uint32(a) or 0; end
function H.str(a, n) return ashita.memory.read_string(a, n) or ''; end
function H.typing()
    local n = AshitaCore:GetChatManager():IsInputOpen();
    return n ~= nil and n ~= 0 and n ~= false;
end
-- an ImGui text field has the keys (another addon's: a settings field, a command box), which the game's flag above
-- does not see. Read in d3d_present, where xk_app's look runs, the thread that draws ImGui.
function H.text_box()
    if (not ok_imgui) then return false; end
    local ok, want = pcall(function () return imgui.GetIO().WantTextInput; end);
    return ok and want == true;
end
-- the layout the game's window types with. Windows keeps one for each thread, and Ashita runs addons' load on a thread
-- of its own: VkKeyScanA there would read that thread's, which can be another (two layouts, the game's window switched
-- with Alt+Shift). The calling thread's where the window is not known.
local function hkl()
    local hwnd = AshitaCore:GetProperties():GetFinalFantasyHwnd();
    local tid = (hwnd ~= nil and hwnd ~= 0) and ffi.C.GetWindowThreadProcessId(ffi.cast('void*', hwnd), nil) or 0;
    return ffi.C.GetKeyboardLayout(tid);
end
function H.vk_scan(ch) return tonumber(ffi.C.VkKeyScanExA(ch, hkl())); end
function H.map_vk(code) return tonumber(ffi.C.MapVirtualKeyExA(code, 0, hkl())); end
function H.layout() return tonumber(ffi.cast('uintptr_t', hkl())); end

return H;
