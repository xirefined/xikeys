/* xikeys for Windower 4: the little the addon needs that Windower's Lua cannot do (plain Lua 5.1, no ffi, no way to read
 * the game's memory): find the game's menus and read their names, and ask Windows for the keyboard's layout. Ashita's
 * build needs none of this (ashita.memory and ffi do it there); this is only ever built into
 * xikeys-<version>-windower.dll, the Lua C module windower/lua_module.c makes of it (build.sh).
 * The exports, as the addon declares them (windower/xikeys/xk_cdef.lua; tests/test_wmodule.lua checks each is here):
 *   xk_mem_find(pat, off)      the address of the first match of pat in FFXiMain.dll's image (hex bytes, ?? any; spaces
 *                              or none, as Ashita's patterns), plus off; 0 none
 *   xk_mem_read(addr, out, n)  n bytes at addr into out (1 read, 0 not readable: out left as it was)
 *   xk_vk_scan(ch)             VkKeyScanA(ch): the key in its low byte, Shift etc. above; -1 none
 *   xk_map_vk(code, type)      MapVirtualKeyA(code, type) */
#include <windows.h>
#include <stdint.h>
#include <string.h>

#define EXPORT __declspec(dllexport)

static int hexval(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

/* pat into bytes and a mask (0 a byte that is any); the count, -1 a pattern it cannot read */
static int parse(const char *pat, uint8_t *b, uint8_t *m, int max) {
    int n = 0;
    for (const char *c = pat; *c; ) {
        if (*c == ' ') { c++; continue; }
        if (!c[1] || n >= max) return -1;
        if (c[0] == '?' && c[1] == '?') { b[n] = 0; m[n] = 0; }
        else {
            int h = hexval(c[0]), l = hexval(c[1]);
            if (h < 0 || l < 0) return -1;
            b[n] = (uint8_t)(h * 16 + l); m[n] = 1;
        }
        n++; c += 2;
    }
    return n;
}

/* the first place in p[0..len) that matches, or NULL */
static const uint8_t *match(const uint8_t *b, const uint8_t *m, int n, const uint8_t *p, size_t len) {
    if (len < (size_t)n) return NULL;
    for (const uint8_t *end = p + len - n; p <= end; p++) {
        int i = 0;
        while (i < n && (!m[i] || p[i] == b[i])) i++;
        if (i == n) return p;
    }
    return NULL;
}

EXPORT unsigned xk_mem_find(const char *pat, int off) {
    uint8_t b[128], m[128];
    int n = pat ? parse(pat, b, m, (int)sizeof b) : -1;
    HMODULE game = GetModuleHandleA("FFXiMain.dll");
    if (n <= 0 || !game) return 0;
    const uint8_t *base = (const uint8_t *)game;
    const IMAGE_DOS_HEADER *dos = (const IMAGE_DOS_HEADER *)base;
    const IMAGE_NT_HEADERS *nt = (const IMAGE_NT_HEADERS *)(base + dos->e_lfanew);
    if (dos->e_magic != IMAGE_DOS_SIGNATURE || nt->Signature != IMAGE_NT_SIGNATURE) return 0;
    size_t size = nt->OptionalHeader.SizeOfImage;
    /* (the image's sections only: what is mapped there is readable, the gaps between them are not checked) */
    const IMAGE_SECTION_HEADER *sec = IMAGE_FIRST_SECTION(nt);
    for (int s = 0; s < nt->FileHeader.NumberOfSections; s++, sec++) {
        if (!(sec->Characteristics & IMAGE_SCN_MEM_EXECUTE)) continue;   /* (the game's code: where its patterns are) */
        size_t at = sec->VirtualAddress, len = sec->Misc.VirtualSize;
        if (at + len > size) continue;
        const uint8_t *p = match(b, m, n, base + at, len);
        if (p) return (unsigned)(uintptr_t)(p + off);
    }
    return 0;
}

EXPORT int xk_mem_read(unsigned addr, void *out, int n) {
    const void *p = (const void *)(uintptr_t)addr;
    if (!addr || !out || n <= 0 || n > 4096 || IsBadReadPtr(p, (UINT_PTR)n)) return 0;
    memcpy(out, p, (size_t)n);
    return 1;
}

EXPORT int xk_vk_scan(int ch) { return (int)VkKeyScanA((CHAR)ch); }
EXPORT unsigned xk_map_vk(unsigned code, unsigned type) { return MapVirtualKeyA(code, type); }

/* (for tests/test_wmodule.lua, outside the game: a pattern found in a buffer the test makes, the same search) */
EXPORT unsigned xk_test_find(const char *pat, const void *in, int len) {
    uint8_t b[128], m[128];
    int n = pat ? parse(pat, b, m, (int)sizeof b) : -1;
    if (n <= 0 || !in || len < 0) return 0;
    const uint8_t *p = match(b, m, n, in, (size_t)len);
    return p ? (unsigned)(p - (const uint8_t *)in) + 1 : 0;   /* (1-based: 0 none) */
}
