#define _CRT_SECURE_NO_WARNINGS
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <ctype.h>
#include <wchar.h>

#define XD3_MAIN 0
#define SECONDARY_LZMA 1
#define SECONDARY_DJW 1
#define SECONDARY_FGK 1
#define EXTERNAL_COMPRESSION 0
#define XD3_USE_LARGEFILE64 1
#define XD3_WIN32 1
#define SIZEOF_SIZE_T 4
#define SIZEOF_UNSIGNED_LONG_LONG 8
#include "xdelta3.h"

#define STB_IMAGE_IMPLEMENTATION
#define STBI_ONLY_PNG
#define STBI_NO_STDIO
#include "stb_image.h"

#define STB_IMAGE_WRITE_IMPLEMENTATION
#define STBI_WRITE_NO_STDIO
#include "stb_image_write.h"

static char g_result[1024];

static const char* TRACKED_SPRITES[] = {
    "spr_maincharad", "spr_maincharau", "spr_maincharar", "spr_maincharal",
    "spr_maincharad_umbrella", "spr_maincharau_umbrella", "spr_maincharar_umbrella", "spr_maincharal_umbrella",
    "spr_maincharad_water", "spr_maincharau_water", "spr_maincharar_water", "spr_maincharal_water",
    "spr_maincharad_shadow", "spr_maincharau_shadow", "spr_maincharar_shadow", "spr_maincharal_shadow",
    "spr_maincharad_b", "spr_maincharau_b", "spr_maincharar_b", "spr_maincharal_b",
    "spr_f_maincharad", "spr_f_maincharau", "spr_f_maincharar", "spr_f_maincharal",
    "spr_heart"
};
#define NUM_TRACKED ((int)(sizeof(TRACKED_SPRITES) / sizeof(TRACKED_SPRITES[0])))

static uint32_t rd_u32(const uint8_t* p) {
    return (uint32_t)p[0] | ((uint32_t)p[1] << 8) | ((uint32_t)p[2] << 16) | ((uint32_t)p[3] << 24);
}
static uint16_t rd_u16(const uint8_t* p) {
    return (uint16_t)p[0] | ((uint16_t)p[1] << 8);
}

static void to_wide(const char* src, wchar_t* dst, int dst_cch) {
    if (!src || !src[0]) { dst[0] = 0; return; }
    int n = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, src, -1, dst, dst_cch);
    if (n <= 0) n = MultiByteToWideChar(CP_ACP, 0, src, -1, dst, dst_cch);
    if (n <= 0) dst[0] = 0;
}

static int file_exists_w(const wchar_t* path) {
    DWORD a = GetFileAttributesW(path);
    return (a != INVALID_FILE_ATTRIBUTES && !(a & FILE_ATTRIBUTE_DIRECTORY));
}

static void strip_trailing_sep_w(wchar_t* s) {
    size_t n = wcslen(s);
    while (n > 0 && (s[n - 1] == L'\\' || s[n - 1] == L'/')) s[--n] = L'\0';
}

static void ensure_dir_w(const wchar_t* path) {
    wchar_t tmp[MAX_PATH * 2];
    wcsncpy(tmp, path, MAX_PATH * 2 - 1);
    tmp[MAX_PATH * 2 - 1] = 0;
    strip_trailing_sep_w(tmp);
    for (wchar_t* p = tmp + 1; *p; p++) {
        if (*p == L'\\' || *p == L'/') {
            if (p > tmp && *(p - 1) == L':') continue;
            wchar_t c = *p;
            *p = 0;
            CreateDirectoryW(tmp, NULL);
            *p = c;
        }
    }
    CreateDirectoryW(tmp, NULL);
}

static void png_write_cb(void* ctx, void* data, int size) {
    FILE* f = (FILE*)ctx;
    if (f && data && size > 0) fwrite(data, 1, (size_t)size, f);
}

static int save_png_w(const wchar_t* path, int w, int h, const uint8_t* rgba) {
    FILE* f = _wfopen(path, L"wb");
    if (!f) return 0;
    int ok = stbi_write_png_to_func(png_write_cb, f, w, h, 4, rgba, w * 4);
    fclose(f);
    return ok;
}

/* 100% In-Process 32-bit VCDIFF + LZMA decoder (zero external exe / zero CreateProcess!) */
static int decode_xdelta_inproc_w(const wchar_t* base_win, const wchar_t* patch_path, const wchar_t* out_win, char* err_out, size_t err_sz) {
    FILE* f_src = _wfopen(base_win, L"rb");
    if (!f_src) { snprintf(err_out, err_sz, "Baz dosya acilamadi"); return -1; }
    FILE* f_in = _wfopen(patch_path, L"rb");
    if (!f_in) { fclose(f_src); snprintf(err_out, err_sz, "XDelta dosyasi acilamadi"); return -2; }
    FILE* f_out = _wfopen(out_win, L"wb");
    if (!f_out) { fclose(f_src); fclose(f_in); snprintf(err_out, err_sz, "Gecici dosya yazilamadi"); return -3; }

    const size_t IN_BUFSZ = 1 << 18;   /* 256 KB input buffer */
    const size_t SRC_BLKSZ = 1 << 20;  /* 1 MB source block cache */
    uint8_t* in_buf = (uint8_t*)malloc(IN_BUFSZ);
    uint8_t* src_buf = (uint8_t*)malloc(SRC_BLKSZ);
    if (!in_buf || !src_buf) {
        free(in_buf); free(src_buf);
        fclose(f_src); fclose(f_in); fclose(f_out);
        snprintf(err_out, err_sz, "Yetersiz bellek");
        return -4;
    }

    xd3_stream stream;
    xd3_config config;
    xd3_source source;
    memset(&stream, 0, sizeof(stream));
    memset(&config, 0, sizeof(config));
    memset(&source, 0, sizeof(source));

    xd3_init_config(&config, XD3_ADLER32);
    config.winsize = 1 << 23; /* 8 MB default window */
    if (xd3_config_stream(&stream, &config) != 0) {
        free(in_buf); free(src_buf);
        fclose(f_src); fclose(f_in); fclose(f_out);
        snprintf(err_out, err_sz, "xdelta3 baslatilamadi");
        return -5;
    }

    source.blksize = (usize_t)SRC_BLKSZ;
    source.curblk = src_buf;
    source.curblkno = 0;
    source.onblk = (usize_t)fread(src_buf, 1, SRC_BLKSZ, f_src);
    if (xd3_set_source(&stream, &source) != 0) {
        xd3_close_stream(&stream);
        xd3_free_stream(&stream);
        free(in_buf); free(src_buf);
        fclose(f_src); fclose(f_in); fclose(f_out);
        snprintf(err_out, err_sz, "xdelta3 kaynak ayarlanamadi");
        return -6;
    }

    int status = 0;
    size_t nread = 0;
    do {
        nread = fread(in_buf, 1, IN_BUFSZ, f_in);
        if (nread < IN_BUFSZ) {
            xd3_set_flags(&stream, XD3_FLUSH | stream.flags);
        }
        xd3_avail_input(&stream, in_buf, (usize_t)nread);

        for (;;) {
            int ret = xd3_decode_input(&stream);
            if (ret == XD3_INPUT) {
                break;
            } else if (ret == XD3_OUTPUT) {
                if (stream.avail_out > 0) {
                    if (fwrite(stream.next_out, 1, stream.avail_out, f_out) != stream.avail_out) {
                        status = -7;
                        snprintf(err_out, err_sz, "Disk yazma hatasi");
                        goto done;
                    }
                }
                xd3_consume_output(&stream);
            } else if (ret == XD3_GETSRCBLK) {
                int64_t off = (int64_t)source.blksize * (int64_t)source.getblkno;
                if (_fseeki64(f_src, off, SEEK_SET) != 0) {
                    source.onblk = 0;
                } else {
                    source.onblk = (usize_t)fread(src_buf, 1, SRC_BLKSZ, f_src);
                }
                source.curblkno = source.getblkno;
            } else if (ret == XD3_GOTHEADER || ret == XD3_WINSTART || ret == XD3_WINFINISH) {
                continue;
            } else {
                status = ret;
                if (stream.msg && stream.msg[0]) {
                    snprintf(err_out, err_sz, "%s", stream.msg);
                } else {
                    snprintf(err_out, err_sz, "xdelta hata kodu %d", ret);
                }
                goto done;
            }
        }
    } while (nread == IN_BUFSZ);

    if (xd3_close_stream(&stream) != 0) {
        status = -8;
        snprintf(err_out, err_sz, "xdelta akisi tamamlanamadi");
    }

done:
    xd3_free_stream(&stream);
    free(in_buf);
    free(src_buf);
    fclose(f_src);
    fclose(f_in);
    fclose(f_out);
    return status;
}

typedef struct {
    uint16_t sx, sy, sw, sh;
    uint16_t tx, ty, tw, th;
    uint16_t bw, bh, sid;
} TpagItem;

typedef struct {
    const char* name;
    uint32_t w, h;
    uint32_t tcnt;
    const uint8_t* tptrs_raw;
} SprtItem;

typedef struct {
    uint8_t* pixels;
    int w, h;
    int loaded;
} TxtrCache;

typedef struct {
    uint8_t* buf;
    size_t len;
    uint32_t txtr_cnt;
    uint32_t* txtr_blob_off;
    uint32_t* txtr_blob_len;
    TxtrCache* txtr_cache;
    uint32_t sprt_cnt;
    SprtItem* sprts;
    uint32_t tpag_cnt;
    uint32_t* tpag_ptrs;
    TpagItem* tpag_items;
} WinData;

static void windata_free(WinData* wd) {
    if (!wd) return;
    if (wd->txtr_cache) {
        for (uint32_t i = 0; i < wd->txtr_cnt; i++) {
            if (wd->txtr_cache[i].pixels) stbi_image_free(wd->txtr_cache[i].pixels);
        }
        free(wd->txtr_cache);
    }
    free(wd->txtr_blob_off);
    free(wd->txtr_blob_len);
    free(wd->sprts);
    free(wd->tpag_ptrs);
    free(wd->tpag_items);
    free(wd->buf);
    memset(wd, 0, sizeof(*wd));
}

static int find_png_end(const uint8_t* buf, size_t len, size_t start, size_t* out_end) {
    static const uint8_t sig[8] = {0x89, 'P', 'N', 'G', 0x0D, 0x0A, 0x1A, 0x0A};
    if (start + 8 > len || memcmp(buf + start, sig, 8) != 0) return 0;
    size_t pos = start + 8;
    while (pos + 12 <= len) {
        uint32_t clen = ((uint32_t)buf[pos] << 24) | ((uint32_t)buf[pos + 1] << 16) |
                        ((uint32_t)buf[pos + 2] << 8) | (uint32_t)buf[pos + 3];
        const uint8_t* ct = buf + pos + 4;
        if (pos + 12 + (size_t)clen > len) return 0;
        if (ct[0] == 'I' && ct[1] == 'E' && ct[2] == 'N' && ct[3] == 'D') {
            *out_end = pos + 12 + clen;
            return 1;
        }
        pos += 12 + (size_t)clen;
    }
    return 0;
}

static int windata_load_w(const wchar_t* path, WinData* wd) {
    memset(wd, 0, sizeof(*wd));
    FILE* f = _wfopen(path, L"rb");
    if (!f) return 0;
    uint8_t hdr8[8];
    if (fread(hdr8, 1, 8, f) != 8 || memcmp(hdr8, "FORM", 4) != 0) {
        fclose(f);
        return 0;
    }
    size_t read_limit = 8;
    uint32_t sprt_off = 0, tpag_off = 0, txtr_off = 0;
    while (1) {
        uint8_t ch[8];
        int64_t cur = _ftelli64(f);
        if (cur < 0 || fread(ch, 1, 8, f) != 8) break;
        uint32_t csz = rd_u32(ch + 4);
        if (memcmp(ch, "SPRT", 4) == 0) sprt_off = (uint32_t)(cur + 8);
        else if (memcmp(ch, "TPAG", 4) == 0) tpag_off = (uint32_t)(cur + 8);
        else if (memcmp(ch, "TXTR", 4) == 0) txtr_off = (uint32_t)(cur + 8);
        if (memcmp(ch, "AUDO", 4) != 0) {
            size_t end_pos = (size_t)cur + 8 + (size_t)csz;
            if (end_pos > read_limit) read_limit = end_pos;
        }
        if (_fseeki64(f, (int64_t)csz, SEEK_CUR) != 0) break;
    }
    if (!sprt_off || !tpag_off || !txtr_off || read_limit < 1024) {
        fclose(f);
        return 0;
    }
    wd->buf = (uint8_t*)malloc(read_limit);
    if (!wd->buf) { fclose(f); return 0; }
    _fseeki64(f, 0, SEEK_SET);
    size_t got = fread(wd->buf, 1, read_limit, f);
    fclose(f);
    if (got < read_limit) { windata_free(wd); return 0; }
    wd->len = read_limit;

    wd->txtr_cnt = rd_u32(wd->buf + txtr_off);
    if (wd->txtr_cnt > 4096) { windata_free(wd); return 0; }
    wd->txtr_blob_off = (uint32_t*)calloc(wd->txtr_cnt, sizeof(uint32_t));
    wd->txtr_blob_len = (uint32_t*)calloc(wd->txtr_cnt, sizeof(uint32_t));
    wd->txtr_cache = (TxtrCache*)calloc(wd->txtr_cnt, sizeof(TxtrCache));
    for (uint32_t i = 0; i < wd->txtr_cnt; i++) {
        uint32_t ep = rd_u32(wd->buf + txtr_off + 4 + 4 * i);
        if (ep + 8 > wd->len) continue;
        uint32_t bo = rd_u32(wd->buf + ep + 4);
        size_t bend = 0;
        if (find_png_end(wd->buf, wd->len, bo, &bend)) {
            wd->txtr_blob_off[i] = bo;
            wd->txtr_blob_len[i] = (uint32_t)(bend - bo);
        }
    }

    wd->tpag_cnt = rd_u32(wd->buf + tpag_off);
    if (wd->tpag_cnt > 200000) { windata_free(wd); return 0; }
    wd->tpag_ptrs = (uint32_t*)malloc(wd->tpag_cnt * sizeof(uint32_t));
    wd->tpag_items = (TpagItem*)malloc(wd->tpag_cnt * sizeof(TpagItem));
    for (uint32_t i = 0; i < wd->tpag_cnt; i++) {
        uint32_t p = rd_u32(wd->buf + tpag_off + 4 + 4 * i);
        wd->tpag_ptrs[i] = p;
        if (p + 22 <= wd->len) {
            TpagItem* it = &wd->tpag_items[i];
            it->sx = rd_u16(wd->buf + p + 0);
            it->sy = rd_u16(wd->buf + p + 2);
            it->sw = rd_u16(wd->buf + p + 4);
            it->sh = rd_u16(wd->buf + p + 6);
            it->tx = rd_u16(wd->buf + p + 8);
            it->ty = rd_u16(wd->buf + p + 10);
            it->tw = rd_u16(wd->buf + p + 12);
            it->th = rd_u16(wd->buf + p + 14);
            it->bw = rd_u16(wd->buf + p + 16);
            it->bh = rd_u16(wd->buf + p + 18);
            it->sid = rd_u16(wd->buf + p + 20);
        } else {
            memset(&wd->tpag_items[i], 0, sizeof(TpagItem));
        }
    }

    wd->sprt_cnt = rd_u32(wd->buf + sprt_off);
    if (wd->sprt_cnt > 100000) { windata_free(wd); return 0; }
    wd->sprts = (SprtItem*)calloc(wd->sprt_cnt, sizeof(SprtItem));
    for (uint32_t i = 0; i < wd->sprt_cnt; i++) {
        uint32_t p = rd_u32(wd->buf + sprt_off + 4 + 4 * i);
        if (p + 60 > wd->len) continue;
        uint32_t nptr = rd_u32(wd->buf + p + 0);
        if (nptr >= wd->len) continue;
        wd->sprts[i].name = (const char*)(wd->buf + nptr);
        wd->sprts[i].w = rd_u32(wd->buf + p + 4);
        wd->sprts[i].h = rd_u32(wd->buf + p + 8);
        wd->sprts[i].tcnt = rd_u32(wd->buf + p + 56);
        if (p + 60 + wd->sprts[i].tcnt * 4 <= wd->len) {
            wd->sprts[i].tptrs_raw = wd->buf + p + 60;
        } else {
            wd->sprts[i].tcnt = 0;
        }
    }
    return 1;
}

static const TpagItem* windata_find_tpag(const WinData* wd, uint32_t ptr) {
    uint32_t lo = 0, hi = wd->tpag_cnt;
    while (lo < hi) {
        uint32_t mid = lo + (hi - lo) / 2;
        if (wd->tpag_ptrs[mid] == ptr) return &wd->tpag_items[mid];
        if (wd->tpag_ptrs[mid] < ptr) lo = mid + 1;
        else hi = mid;
    }
    for (uint32_t i = 0; i < wd->tpag_cnt; i++) {
        if (wd->tpag_ptrs[i] == ptr) return &wd->tpag_items[i];
    }
    return NULL;
}

static const SprtItem* windata_find_sprt(const WinData* wd, const char* name) {
    for (uint32_t i = 0; i < wd->sprt_cnt; i++) {
        if (wd->sprts[i].name && strcmp(wd->sprts[i].name, name) == 0) return &wd->sprts[i];
    }
    return NULL;
}

static TxtrCache* windata_get_txtr(WinData* wd, uint16_t sid) {
    if (sid >= wd->txtr_cnt) return NULL;
    TxtrCache* tc = &wd->txtr_cache[sid];
    if (!tc->loaded) {
        tc->loaded = 1;
        if (wd->txtr_blob_len[sid] > 0) {
            int comp = 0;
            tc->pixels = stbi_load_from_memory(
                wd->buf + wd->txtr_blob_off[sid],
                (int)wd->txtr_blob_len[sid],
                &tc->w, &tc->h, &comp, 4
            );
        }
    }
    return tc->pixels ? tc : NULL;
}

static uint8_t* render_strip(WinData* wd, const SprtItem* sp, int* out_w, int* out_h) {
    if (!sp || sp->tcnt == 0 || sp->w == 0 || sp->h == 0 || sp->w > 512 || sp->h > 512 || sp->tcnt > 64) {
        return NULL;
    }
    int sw_total = (int)(sp->w * sp->tcnt);
    int sh_total = (int)sp->h;
    uint8_t* dst = (uint8_t*)calloc((size_t)sw_total * (size_t)sh_total * 4, 1);
    if (!dst) return NULL;

    for (uint32_t f = 0; f < sp->tcnt; f++) {
        uint32_t tp = rd_u32(sp->tptrs_raw + f * 4);
        const TpagItem* t = windata_find_tpag(wd, tp);
        if (!t || t->sw == 0 || t->sh == 0) continue;
        TxtrCache* sheet = windata_get_txtr(wd, t->sid);
        if (!sheet) { free(dst); return NULL; }
        int tw = t->tw > 0 ? t->tw : t->sw;
        int th = t->th > 0 ? t->th : t->sh;
        for (int dy = 0; dy < th; dy++) {
            int sy = t->sy + (dy * t->sh) / th;
            int oy = t->ty + dy;
            if (sy < 0 || sy >= sheet->h || oy < 0 || oy >= sh_total) continue;
            for (int dx = 0; dx < tw; dx++) {
                int sx = t->sx + (dx * t->sw) / tw;
                int ox = (int)(f * sp->w) + t->tx + dx;
                if (sx < 0 || sx >= sheet->w || ox < 0 || ox >= sw_total) continue;
                const uint8_t* src_px = sheet->pixels + ((size_t)sy * (size_t)sheet->w + (size_t)sx) * 4;
                uint8_t* dst_px = dst + ((size_t)oy * (size_t)sw_total + (size_t)ox) * 4;
                memcpy(dst_px, src_px, 4);
            }
        }
    }
    *out_w = sw_total;
    *out_h = sh_total;
    return dst;
}

static void derive_skin_name(const char* xdelta_path, char* out_name, size_t out_sz) {
    const char* slash = strrchr(xdelta_path, '\\');
    const char* fslash = strrchr(xdelta_path, '/');
    if (fslash && (!slash || fslash > slash)) slash = fslash;
    const char* fname = slash ? slash + 1 : xdelta_path;

    char base[128];
    strncpy(base, fname, sizeof(base) - 1);
    base[sizeof(base) - 1] = '\0';
    char* dot = strrchr(base, '.');
    if (dot) *dot = '\0';

    char low[128];
    size_t blen = strlen(base);
    for (size_t i = 0; i <= blen && i < sizeof(low) - 1; i++) low[i] = (char)tolower((unsigned char)base[i]);
    if ((strcmp(low, "patch") == 0 || strcmp(low, "mod") == 0 || strcmp(low, "skin") == 0 || strcmp(low, "data") == 0) && slash && slash > xdelta_path) {
        char pdir[MAX_PATH];
        size_t plen = (size_t)(slash - xdelta_path);
        if (plen >= sizeof(pdir)) plen = sizeof(pdir) - 1;
        memcpy(pdir, xdelta_path, plen);
        pdir[plen] = '\0';
        const char* ps = strrchr(pdir, '\\');
        const char* pfs = strrchr(pdir, '/');
        if (pfs && (!ps || pfs > ps)) ps = pfs;
        const char* pname = ps ? ps + 1 : pdir;
        if (_stricmp(pname, "skins") != 0 && strlen(pname) > 0) {
            strncpy(base, pname, sizeof(base) - 1);
            base[sizeof(base) - 1] = '\0';
        }
    }

    size_t j = 0;
    for (size_t i = 0; base[i] && j + 1 < out_sz; i++) {
        unsigned char c = (unsigned char)base[i];
        if (isalnum(c) || c == '_' || c == '-' || c == ' ') out_name[j++] = (char)c;
        else out_name[j++] = '_';
    }
    while (j > 0 && out_name[j - 1] == ' ') j--;
    out_name[j] = '\0';
    if (j == 0) strncpy(out_name, "XDelta_Skin", out_sz - 1);
}

static int find_custom_walk_set(const WinData* van, const WinData* mod, const SprtItem* out_dirs[4]) {
    for (uint32_t i = 0; i < mod->sprt_cnt; i++) {
        const SprtItem* s = &mod->sprts[i];
        if (!s->name || strncmp(s->name, "spr_", 4) != 0) continue;
        if (s->w < 10 || s->w > 80 || s->h < 16 || s->h > 96 || s->tcnt == 0) continue;
        if (windata_find_sprt(van, s->name) != NULL) continue;
        const char* nm = s->name;
        size_t nlen = strlen(nm);
        for (size_t pos = 4; pos < nlen; pos++) {
            if (nm[pos] == 'd' && (pos + 1 == nlen || nm[pos + 1] == '_')) {
                char u_nm[128], r_nm[128], l_nm[128];
                if (nlen >= sizeof(u_nm)) continue;
                strcpy(u_nm, nm); u_nm[pos] = 'u';
                strcpy(r_nm, nm); r_nm[pos] = 'r';
                strcpy(l_nm, nm); l_nm[pos] = 'l';
                const SprtItem* su = windata_find_sprt(mod, u_nm);
                const SprtItem* sr = windata_find_sprt(mod, r_nm);
                const SprtItem* sl = windata_find_sprt(mod, l_nm);
                if (su && sr && sl && !windata_find_sprt(van, u_nm)) {
                    out_dirs[0] = s;
                    out_dirs[1] = su;
                    out_dirs[2] = sr;
                    out_dirs[3] = sl;
                    return 1;
                }
            }
        }
    }
    return 0;
}

__declspec(dllexport) double __cdecl ut_xdelta_ping(void) {
    return 1.0;
}

__declspec(dllexport) const char* __cdecl ut_extract_xdelta_skin(
    const char* xdelta_path_in,
    const char* game_dir_in,
    const char* out_skins_dir_in
) {
    wchar_t w_xdelta[MAX_PATH * 2];
    wchar_t w_game[MAX_PATH * 2];
    wchar_t w_out[MAX_PATH * 2];
    to_wide(xdelta_path_in ? xdelta_path_in : "", w_xdelta, MAX_PATH * 2);
    to_wide(game_dir_in ? game_dir_in : ".", w_game, MAX_PATH * 2);
    to_wide(out_skins_dir_in ? out_skins_dir_in : "skins", w_out, MAX_PATH * 2);
    strip_trailing_sep_w(w_game);
    strip_trailing_sep_w(w_out);

    if (!w_xdelta[0] || !file_exists_w(w_xdelta)) {
        snprintf(g_result, sizeof(g_result), "ERR|XDelta dosyasi bulunamadi.");
        return g_result;
    }
    ensure_dir_w(w_out);

    /* 1. Collect candidate vanilla base .win files */
    wchar_t bases[16][MAX_PATH * 2];
    int base_cnt = 0;
    const wchar_t* fixed_bases[] = {
        L"%ls\\data.win.yedek",
        L"%ls\\temiz_v108.win",
        L"%ls\\data.win.bak"
    };
    for (int i = 0; i < 3 && base_cnt < 16; i++) {
        wchar_t cand[MAX_PATH * 2];
        swprintf(cand, MAX_PATH * 2, fixed_bases[i], w_game);
        if (file_exists_w(cand)) { wcsncpy(bases[base_cnt++], cand, MAX_PATH * 2 - 1); }
    }
    wchar_t base_dirs[2][MAX_PATH * 2];
    swprintf(base_dirs[0], MAX_PATH * 2, L"%ls\\skins\\base", w_game);
    swprintf(base_dirs[1], MAX_PATH * 2, L"%ls\\base", w_out);
    for (int bd = 0; bd < 2 && base_cnt < 16; bd++) {
        wchar_t pat[MAX_PATH * 2];
        swprintf(pat, MAX_PATH * 2, L"%ls\\*.win", base_dirs[bd]);
        WIN32_FIND_DATAW fd;
        HANDLE hf = FindFirstFileW(pat, &fd);
        if (hf != INVALID_HANDLE_VALUE) {
            do {
                if (!(fd.dwFileAttributes & FILE_ATTRIBUTE_DIRECTORY) && base_cnt < 16) {
                    swprintf(bases[base_cnt++], MAX_PATH * 2, L"%ls\\%ls", base_dirs[bd], fd.cFileName);
                }
            } while (FindNextFileW(hf, &fd));
            FindClose(hf);
        }
    }
    if (base_cnt == 0) {
        snprintf(g_result, sizeof(g_result), "ERR|Orijinal data.win.yedek bulunamadi!");
        return g_result;
    }

    /* 2. Decode xdelta directly IN-PROCESS against candidate base files */
    wchar_t tmp_win[MAX_PATH * 2];
    swprintf(tmp_win, MAX_PATH * 2, L"%ls\\_ut_xd_skin_tmp.win", w_out);
    {
        FILE* ft = _wfopen(tmp_win, L"wb");
        if (ft) {
            fclose(ft);
            DeleteFileW(tmp_win);
        } else {
            wchar_t tmp_dir[MAX_PATH];
            GetTempPathW(MAX_PATH, tmp_dir);
            strip_trailing_sep_w(tmp_dir);
            swprintf(tmp_win, MAX_PATH * 2, L"%ls\\_ut_xd_skin_tmp.win", tmp_dir);
        }
    }

    int matched_base = -1;
    char last_err[256] = "";
    for (int i = 0; i < base_cnt; i++) {
        DeleteFileW(tmp_win);
        if (decode_xdelta_inproc_w(bases[i], w_xdelta, tmp_win, last_err, sizeof(last_err)) == 0 && file_exists_w(tmp_win)) {
            matched_base = i;
            break;
        }
    }
    if (matched_base < 0) {
        DeleteFileW(tmp_win);
        if (strstr(last_err, "checksum") || strstr(last_err, "too short") || strstr(last_err, "invalid")) {
            snprintf(g_result, sizeof(g_result), "ERR|Uyumsuz surum! Bu .xdelta farkli bir Undertale surumu icin.");
        } else if (last_err[0]) {
            snprintf(g_result, sizeof(g_result), "ERR|XDelta hatasi: %s", last_err);
        } else {
            snprintf(g_result, sizeof(g_result), "ERR|Uyumsuz surum veya bozuk .xdelta dosyasi.");
        }
        return g_result;
    }

    /* 3. Parse vanilla & patched data.win */
    WinData van, mod;
    if (!windata_load_w(bases[matched_base], &van) || !windata_load_w(tmp_win, &mod)) {
        windata_free(&van);
        windata_free(&mod);
        DeleteFileW(tmp_win);
        snprintf(g_result, sizeof(g_result), "ERR|Yamalanan data.win okunamadi.");
        return g_result;
    }

    char skin_name[128];
    derive_skin_name(xdelta_path_in, skin_name, sizeof(skin_name));
    wchar_t w_sname[128];
    to_wide(skin_name, w_sname, 128);
    wchar_t w_skin_dir[MAX_PATH * 2];
    swprintf(w_skin_dir, MAX_PATH * 2, L"%ls\\%ls", w_out, w_sname);
    ensure_dir_w(w_skin_dir);

    int extracted_cnt = 0;
    int got_main_walk = 0;
    int fr_d = 0, fr_u = 0, fr_r = 0, fr_l = 0, fr_h = 0;

    for (int i = 0; i < NUM_TRACKED; i++) {
        const char* sn = TRACKED_SPRITES[i];
        const SprtItem* msp = windata_find_sprt(&mod, sn);
        if (!msp) continue;
        int mw = 0, mh = 0;
        uint8_t* mpx = render_strip(&mod, msp, &mw, &mh);
        if (!mpx) continue;

        int changed = 1;
        const SprtItem* vsp = windata_find_sprt(&van, sn);
        if (vsp) {
            int vw = 0, vh = 0;
            uint8_t* vpx = render_strip(&van, vsp, &vw, &vh);
            if (vpx) {
                if (vw == mw && vh == mh && memcmp(vpx, mpx, (size_t)mw * (size_t)mh * 4) == 0) {
                    changed = 0;
                }
                free(vpx);
            }
        }
        if (changed) {
            wchar_t w_sn[128], w_png[MAX_PATH * 2];
            to_wide(sn, w_sn, 128);
            swprintf(w_png, MAX_PATH * 2, L"%ls\\%ls.png", w_skin_dir, w_sn);
            if (save_png_w(w_png, mw, mh, mpx)) {
                extracted_cnt++;
                if (i == 0) { got_main_walk = 1; fr_d = (int)msp->tcnt; }
                else if (i == 1) { got_main_walk = 1; fr_u = (int)msp->tcnt; }
                else if (i == 2) { got_main_walk = 1; fr_r = (int)msp->tcnt; }
                else if (i == 3) { got_main_walk = 1; fr_l = (int)msp->tcnt; }
                else if (i == 24) { fr_h = (int)msp->tcnt; }
            }
        }
        free(mpx);
    }

    if (!got_main_walk) {
        const SprtItem* custom4[4] = {NULL, NULL, NULL, NULL};
        if (find_custom_walk_set(&van, &mod, custom4)) {
            const wchar_t* targets[4] = {L"spr_maincharad", L"spr_maincharau", L"spr_maincharar", L"spr_maincharal"};
            int* fr_out[4] = {&fr_d, &fr_u, &fr_r, &fr_l};
            for (int d = 0; d < 4; d++) {
                int mw = 0, mh = 0;
                uint8_t* mpx = render_strip(&mod, custom4[d], &mw, &mh);
                if (mpx) {
                    wchar_t w_png[MAX_PATH * 2];
                    swprintf(w_png, MAX_PATH * 2, L"%ls\\%ls.png", w_skin_dir, targets[d]);
                    if (save_png_w(w_png, mw, mh, mpx)) {
                        extracted_cnt++;
                        *(fr_out[d]) = (int)custom4[d]->tcnt;
                    }
                    free(mpx);
                }
            }
        }
    }

    windata_free(&van);
    windata_free(&mod);
    DeleteFileW(tmp_win);

    if (extracted_cnt == 0) {
        snprintf(g_result, sizeof(g_result), "ERR|Bu .xdelta icinde degismis karakter sprite'i bulunamadi.");
        return g_result;
    }

    wchar_t w_ini[MAX_PATH * 2];
    swprintf(w_ini, MAX_PATH * 2, L"%ls\\skin.ini", w_skin_dir);
    FILE* fi = _wfopen(w_ini, L"wb");
    if (fi) {
        fprintf(fi, "[skin]\r\nname=%s\r\nauthor=XDelta Mod\r\n", skin_name);
        if (fr_d > 0) fprintf(fi, "frames_d=%d\r\n", fr_d);
        if (fr_u > 0) fprintf(fi, "frames_u=%d\r\n", fr_u);
        if (fr_r > 0) fprintf(fi, "frames_r=%d\r\n", fr_r);
        if (fr_l > 0) fprintf(fi, "frames_l=%d\r\n", fr_l);
        if (fr_h > 0) fprintf(fi, "frames_heart=%d\r\n", fr_h);
        fclose(fi);
    }

    snprintf(g_result, sizeof(g_result), "OK|%s|%d", skin_name, extracted_cnt);
    return g_result;
}

__declspec(dllexport) const char* __cdecl xd_apply_patch(const char* base_win_u8, const char* patch_path_u8, const char* out_win_u8) {
    wchar_t w_base[MAX_PATH * 2], w_patch[MAX_PATH * 2], w_out[MAX_PATH * 2];
    to_wide(base_win_u8, w_base, MAX_PATH * 2);
    to_wide(patch_path_u8, w_patch, MAX_PATH * 2);
    to_wide(out_win_u8, w_out, MAX_PATH * 2);
    if (!w_base[0] || !file_exists_w(w_base)) {
        snprintf(g_result, sizeof(g_result), "ERR|Orijinal data.win.yedek bulunamadi!");
        return g_result;
    }
    if (!w_patch[0] || !file_exists_w(w_patch)) {
        snprintf(g_result, sizeof(g_result), "ERR|Yama dosyasi bulunamadi!");
        return g_result;
    }
    char err_buf[256] = "";
    if (decode_xdelta_inproc_w(w_base, w_patch, w_out, err_buf, sizeof(err_buf)) != 0) {
        DeleteFileW(w_out);
        snprintf(g_result, sizeof(g_result), "ERR|%s", err_buf[0] ? err_buf : "XDelta uygulama hatasi");
        return g_result;
    }
    snprintf(g_result, sizeof(g_result), "OK");
    return g_result;
}
