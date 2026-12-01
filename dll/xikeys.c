/* xikeys for Windower 4: the little the addon needs that Windower's Lua cannot do (plain Lua 5.1, no ffi, no way to read
 * the game's memory): find the game's menus and read their names, and ask Windows for the keyboard's layout. Ashita's
 * build needs none of this (ashita.memory and ffi do it there); this is only ever built into
 * xikeys-<version>-windower.dll, the Lua C module windower/lua_module.c makes of it (build.sh).
 * The exports, as the addon declares them (windower/xikeys/xk_cdef.lua; tests/test_wmodule.lua checks each is here):
 *   xk_mem_find(pat, off)      the address of pat in FFXiMain.dll's code, plus off, when it is there exactly once
 *                              (xi_find, the suite's search: hex bytes, ?? any; spaces or none, as Ashita's patterns);
 *                              0 none, or more than one
 *   xk_mem_read(addr, out, n)  n bytes at addr into out (1 read, 0 not readable: out left as it was)
 *   xk_vk_scan(ch)             VkKeyScanExA(ch) in the game window's layout: the key in its low byte, Shift etc.
 *                              above; -1 none
 *   xk_map_vk(code, type)      MapVirtualKeyExA(code, type) in the game window's layout
 *   xk_layout()                the game window's keyboard layout (its HKL, a number that changes when it does)
 *   xk_key_down(vk)            1 while Windows has that key down (GetAsyncKeyState), else 0
 *   xk_focused()               1 while the window in front is this process's (the game's), else 0 */
#include <windows.h>
#include <stdint.h>
#include <string.h>
#include "xi_find.h"                       /* (the suite's search: xihdui's, copied here by its tools/suite.py sync) */

#define EXPORT __declspec(dllexport)

EXPORT unsigned xk_mem_find(const char *pat, int off) {
    uint8_t *p = pat ? xi_find((uint8_t *)GetModuleHandleA("FFXiMain.dll"), pat) : NULL;
    return p ? (unsigned)(uintptr_t)(p + off) : 0;
}

EXPORT int xk_mem_read(unsigned addr, void *out, int n) {
    const void *p = (const void *)(uintptr_t)addr;
    if (!addr || !out || n <= 0 || n > 4096 || IsBadReadPtr(p, (UINT_PTR)n)) return 0;
    memcpy(out, p, (size_t)n);
    return 1;
}

/* whether a window is this process's: the game's own, or one of its dialogs (Windower runs inside the game's process) */
static int own_window(HWND h) {
    DWORD pid = 0;
    return h && GetWindowThreadProcessId(h, &pid) && pid == GetCurrentProcessId();
}
static BOOL CALLBACK find_own(HWND h, LPARAM out) {
    if (own_window(h) && IsWindowVisible(h) && !GetWindow(h, GW_OWNER)) { *(HWND *)out = h; return FALSE; }
    return TRUE;
}
/* the game's window: the one in front when it is this process's, else this process's visible top-level one */
static HWND game_window(void) {
    HWND h = GetForegroundWindow();
    if (own_window(h)) return h;
    h = NULL;
    EnumWindows(find_own, (LPARAM)&h);
    return h;
}
/* the layout the game's window types with. Windows keeps one for each thread, and Windower's Lua does not run on the
 * window's thread: VkKeyScanA there would read the Lua thread's, which can be another (two layouts, the game's
 * window switched with Alt+Shift). The calling thread's where no window is found. */
static HKL game_layout(void) {
    HWND h = game_window();
    return GetKeyboardLayout(h ? GetWindowThreadProcessId(h, NULL) : 0);
}

EXPORT int xk_vk_scan(int ch) { return (int)VkKeyScanExA((CHAR)ch, game_layout()); }
EXPORT unsigned xk_map_vk(unsigned code, unsigned type) { return MapVirtualKeyExA(code, type, game_layout()); }
EXPORT unsigned xk_layout(void) { return (unsigned)(uintptr_t)game_layout(); }
EXPORT int xk_key_down(int vk) { return vk > 0 && vk < 256 && (GetAsyncKeyState(vk) & 0x8000) ? 1 : 0; }
EXPORT int xk_focused(void) { return own_window(GetForegroundWindow()); }

/* (for tests/test_wmodule.lua, outside the game: a pattern found in a buffer the test makes, the same search) */
EXPORT unsigned xk_test_find(const char *pat, const void *in, int len) {
    uint8_t *p = pat && in && len >= 0 ? xi_find_in((uint8_t *)in, (size_t)len, pat) : NULL;
    return p ? (unsigned)(p - (const uint8_t *)in) + 1 : 0;   /* (1-based: 0 none) */
}
