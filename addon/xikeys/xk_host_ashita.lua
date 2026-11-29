--[[
* xikeys - Ashita v4's side of what xk_app.lua asks (its host's fields are listed there): the game's memory through
* ashita.memory, the chat line through Ashita's chat manager, the keyboard's layout through ffi (LuaJIT).
--]]

local ffi = require('ffi');

ffi.cdef[[
    short __stdcall VkKeyScanA(char ch);
    unsigned int __stdcall MapVirtualKeyA(unsigned int code, unsigned int type);
]]

local H = { prefix = '/xk' };

function H.find(pat, off)
    local a = ashita.memory.find('FFXiMain.dll', 0, pat, off or 0, 0);
    return a or 0;
end
function H.u32(a) return ashita.memory.read_uint32(a) or 0; end
function H.str(a, n) return ashita.memory.read_string(a, n) or ''; end
function H.typing()
    local n = AshitaCore:GetChatManager():IsInputOpen();
    return n ~= nil and n ~= 0 and n ~= false;
end
function H.vk_scan(ch) return tonumber(ffi.C.VkKeyScanA(ch)); end
function H.map_vk(code) return tonumber(ffi.C.MapVirtualKeyA(code, 0)); end

return H;
