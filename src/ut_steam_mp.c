#define _CRT_SECURE_NO_WARNINGS
#define WIN32_LEAN_AND_MEAN
#include <windows.h>
#include <stdio.h>
#include <stdlib.h>
#include <stdint.h>
#include <string.h>
#include <ctype.h>
#include <wchar.h>

/* ============================================================================
 * UNDERTALE: TURKCE PLUS - Steamworks Friends Co-op Bridge (32-bit Windows DLL)
 * Hooks directly into Undertale's already-loaded steam_api.dll flat C exports.
 * ============================================================================ */

typedef uint64_t uint64;
typedef uint32_t uint32;
typedef uint16_t uint16;
typedef uint8_t  uint8;
typedef uint64   CSteamID;
typedef uint64   SteamAPICall_t;

#pragma pack(push, 8)
typedef struct {
    uint64 m_gameID;
    uint32 m_unGameIP;
    uint16 m_usGamePort;
    uint16 m_usQueryPort;
    uint64 m_steamIDLobby;
} FriendGameInfo_t;

typedef struct {
    int32_t m_eResult;
    uint64  m_ulSteamIDLobby;
} LobbyCreated_t;

typedef struct {
    uint64  m_ulSteamIDLobby;
    uint32  m_rgfChatPermissions;
    uint8   m_bLocked;
    uint32  m_EChatRoomEnterResponse;
} LobbyEnter_t;

typedef struct {
    uint64 m_steamIDLobby;
    uint64 m_steamIDFriend;
} GameLobbyJoinRequested_t;
#pragma pack(pop)

/* Flat C API function pointers resolved from steam_api.dll */
typedef int      (__cdecl *fn_SteamAPI_Init)(void);
typedef int      (__cdecl *fn_SteamAPI_InitSafe)(void);
typedef void     (__cdecl *fn_SteamAPI_RunCallbacks)(void);
typedef int32_t  (__cdecl *fn_GetHSteam)(void);
typedef void*    (__cdecl *fn_SteamIface)(void);
typedef void*    (__cdecl *fn_Client_GetIface)(void* client, int32_t hUser, int32_t hPipe, const char* ver);
typedef void*    (__cdecl *fn_Client_GetUtils)(void* client, int32_t hPipe, const char* ver);
typedef void     (__cdecl *fn_RegisterCallback)(void* pCallback, int iCallback);
typedef void     (__cdecl *fn_UnregisterCallback)(void* pCallback);

typedef uint64   (__cdecl *fn_User_GetSteamID)(void* self);
typedef const char* (__cdecl *fn_Friends_GetPersonaName)(void* self);
typedef void     (__cdecl *fn_Friends_ActivateInvite)(void* self, uint64 lobby);
typedef int      (__cdecl *fn_Friends_GetFriendCount)(void* self, int flags);
typedef uint64   (__cdecl *fn_Friends_GetFriendByIndex)(void* self, int idx, int flags);
typedef const char* (__cdecl *fn_Friends_GetFriendPersonaName)(void* self, uint64 fid);
typedef int      (__cdecl *fn_Friends_GetFriendPersonaState)(void* self, uint64 fid);
typedef uint8    (__cdecl *fn_Friends_GetFriendGamePlayed)(void* self, uint64 fid, FriendGameInfo_t* info);
typedef uint8    (__cdecl *fn_Friends_SetRichPresence)(void* self, const char* k, const char* v);
typedef void     (__cdecl *fn_Friends_ClearRichPresence)(void* self);

typedef uint64   (__cdecl *fn_MM_CreateLobby)(void* self, int lobbyType, int maxMembers);
typedef uint64   (__cdecl *fn_MM_JoinLobby)(void* self, uint64 lobby);
typedef void     (__cdecl *fn_MM_LeaveLobby)(void* self, uint64 lobby);
typedef uint8    (__cdecl *fn_MM_InviteUser)(void* self, uint64 lobby, uint64 user);
typedef int      (__cdecl *fn_MM_GetNumMembers)(void* self, uint64 lobby);
typedef uint64   (__cdecl *fn_MM_GetMemberByIndex)(void* self, uint64 lobby, int idx);
typedef uint64   (__cdecl *fn_MM_GetLobbyOwner)(void* self, uint64 lobby);
typedef uint8    (__cdecl *fn_MM_SetLobbyData)(void* self, uint64 lobby, const char* k, const char* v);
typedef const char* (__cdecl *fn_MM_GetLobbyData)(void* self, uint64 lobby, const char* k);
typedef uint64   (__cdecl *fn_MM_RequestLobbyList)(void* self);
typedef void     (__cdecl *fn_MM_AddListStrFilter)(void* self, const char* k, const char* v, int cmp);
typedef void     (__cdecl *fn_MM_AddListDistFilter)(void* self, int dist);
typedef void     (__cdecl *fn_MM_AddListCntFilter)(void* self, int maxRes);
typedef uint64   (__cdecl *fn_MM_GetLobbyByIndex)(void* self, int idx);
typedef int      (__cdecl *fn_MM_GetLobbyMemberLimit)(void* self, uint64 lobby);
typedef uint8    (__cdecl *fn_MM_SetLobbyJoinable)(void* self, uint64 lobby, uint8 joinable);
typedef uint8    (__cdecl *fn_MM_SetLobbyType)(void* self, uint64 lobby, int lobbyType);
typedef uint8    (__cdecl *fn_MM_SetLobbyOwner)(void* self, uint64 lobby, uint64 newOwner);

typedef uint8    (__cdecl *fn_Net_AllowRelay)(void* self, uint8 allow);
typedef uint8    (__cdecl *fn_Net_AcceptP2P)(void* self, uint64 user);
typedef uint8    (__cdecl *fn_Net_CloseP2P)(void* self, uint64 user);
typedef uint8    (__cdecl *fn_Net_SendP2P)(void* self, uint64 user, const void* data, uint32 len, int sendType, int ch);
typedef uint8    (__cdecl *fn_Net_IsAvail)(void* self, uint32* msgSize, int ch);
typedef uint8    (__cdecl *fn_Net_ReadP2P)(void* self, void* dst, uint32 maxLen, uint32* msgSize, uint64* sender, int ch);

typedef uint8    (__cdecl *fn_Utils_IsCallDone)(void* self, uint64 hCall, uint8* bFailed);
typedef uint8    (__cdecl *fn_Utils_GetCallRes)(void* self, uint64 hCall, void* pCb, int cubCb, int iCbExpected, uint8* bFailed);

static HMODULE g_self_mod = NULL;
static HMODULE g_steam_mod = NULL;
static int g_steam_ok = 0;

static void* g_su = NULL;
static void* g_sf = NULL;
static void* g_mm = NULL;
static void* g_sn = NULL;
static void* g_utils = NULL;

static fn_SteamAPI_Init p_Init;
static fn_SteamAPI_InitSafe p_InitSafe;
static fn_SteamAPI_RunCallbacks p_RunCallbacks;
static fn_GetHSteam p_GetHSteamPipe, p_GetHSteamUser;
static fn_SteamIface p_SteamClient, p_SteamUser, p_SteamFriends, p_SteamMatchmaking, p_SteamNetworking, p_SteamUtils;
static fn_Client_GetIface p_Cli_User, p_Cli_Friends, p_Cli_MM, p_Cli_Net;
static fn_Client_GetUtils p_Cli_Utils;
static fn_RegisterCallback p_RegisterCallback;
static fn_UnregisterCallback p_UnregisterCallback;

BOOL WINAPI DllMain(HINSTANCE hinst, DWORD reason, LPVOID reserved) {
    (void)reserved;
    if (reason == DLL_PROCESS_ATTACH) {
        g_self_mod = (HMODULE)hinst;
    }
    return TRUE;
}

static void* get_su(void)    { if (p_SteamUser) { void* r = p_SteamUser(); if (r) return r; } return g_su; }
static void* get_sf(void)    { if (p_SteamFriends) { void* r = p_SteamFriends(); if (r) return r; } return g_sf; }
static void* get_mm(void)    { if (p_SteamMatchmaking) { void* r = p_SteamMatchmaking(); if (r) return r; } return g_mm; }
static void* get_sn(void)    { if (p_SteamNetworking) { void* r = p_SteamNetworking(); if (r) return r; } return g_sn; }
static void* get_utils(void) { if (p_SteamUtils) { void* r = p_SteamUtils(); if (r) return r; } return g_utils; }

static fn_User_GetSteamID p_User_GetSteamID;
static fn_Friends_GetPersonaName p_Friends_GetPersonaName;
static fn_Friends_ActivateInvite p_Friends_ActivateInvite;
static fn_Friends_GetFriendCount p_Friends_GetFriendCount;
static fn_Friends_GetFriendByIndex p_Friends_GetFriendByIndex;
static fn_Friends_GetFriendPersonaName p_Friends_GetFriendPersonaName;
static fn_Friends_GetFriendPersonaState p_Friends_GetFriendPersonaState;
static fn_Friends_GetFriendGamePlayed p_Friends_GetFriendGamePlayed;
static fn_Friends_SetRichPresence p_Friends_SetRichPresence;
static fn_Friends_ClearRichPresence p_Friends_ClearRichPresence;

static fn_MM_CreateLobby p_MM_CreateLobby;
static fn_MM_JoinLobby p_MM_JoinLobby;
static fn_MM_LeaveLobby p_MM_LeaveLobby;
static fn_MM_InviteUser p_MM_InviteUser;
static fn_MM_GetNumMembers p_MM_GetNumMembers;
static fn_MM_GetMemberByIndex p_MM_GetMemberByIndex;
static fn_MM_GetLobbyOwner p_MM_GetLobbyOwner;
static fn_MM_SetLobbyData p_MM_SetLobbyData;
static fn_MM_GetLobbyData p_MM_GetLobbyData;
static fn_MM_RequestLobbyList p_MM_RequestLobbyList;
static fn_MM_AddListStrFilter p_MM_AddListStrFilter;
static fn_MM_AddListDistFilter p_MM_AddListDistFilter;
static fn_MM_AddListCntFilter p_MM_AddListCntFilter;
static fn_MM_GetLobbyByIndex p_MM_GetLobbyByIndex;
static fn_MM_GetLobbyMemberLimit p_MM_GetLobbyMemberLimit;
static fn_MM_SetLobbyJoinable p_MM_SetLobbyJoinable;
static fn_MM_SetLobbyType p_MM_SetLobbyType;
static fn_MM_SetLobbyOwner p_MM_SetLobbyOwner;

static fn_Net_AllowRelay p_Net_AllowRelay;
static fn_Net_AcceptP2P p_Net_AcceptP2P;
static fn_Net_CloseP2P p_Net_CloseP2P;
static fn_Net_SendP2P p_Net_SendP2P;
static fn_Net_IsAvail p_Net_IsAvail;
static fn_Net_ReadP2P p_Net_ReadP2P;

static fn_Utils_IsCallDone p_Utils_IsCallDone;
static fn_Utils_GetCallRes p_Utils_GetCallRes;

/* Pending invite callback (32-bit MSVC CCallbackBase layout) */
static uint64 g_pending_invite_lobby = 0;

typedef struct {
    void** vtable;
    uint8  m_nCallbackFlags;
    int    m_iCallback;
} SteamCallbackBase;

static void __thiscall cb_invite_run(void* thisptr, void* pvParam) {
    (void)thisptr;
    if (pvParam) {
        const GameLobbyJoinRequested_t* req = (const GameLobbyJoinRequested_t*)pvParam;
        if (req->m_steamIDLobby != 0) {
            g_pending_invite_lobby = req->m_steamIDLobby;
        }
    }
}
static void __thiscall cb_invite_run_ex(void* thisptr, void* pvParam, uint8 bIOFailure, uint64 hCall) {
    (void)bIOFailure; (void)hCall;
    cb_invite_run(thisptr, pvParam);
}
static int __thiscall cb_invite_size(void* thisptr) {
    (void)thisptr;
    return (int)sizeof(GameLobbyJoinRequested_t);
}
/* Note: MSVC puts overloaded virtual Run(pv,io,call) before Run(pv) in vtable!
 * Both point to compatible handlers safely. */
static void* g_invite_vtable[3] = {
    (void*)cb_invite_run_ex,
    (void*)cb_invite_run,
    (void*)cb_invite_size
};
static SteamCallbackBase g_invite_cb = { g_invite_vtable, 0, 333 };
static int g_invite_cb_registered = 0;

/* Lobby & Peer State */
#define MAX_PEERS 8
#define MP_STATE_IDLE     0
#define MP_STATE_CREATING 1
#define MP_STATE_JOINING  2
#define MP_STATE_IN_LOBBY 3

static int    g_state = MP_STATE_IDLE;
static uint64 g_my_id = 0;
static char   g_my_name[128] = "";
static uint64 g_lobby_id = 0;
static int    g_lobby_max = 6;
static int    g_lobby_type = 2;
static char   g_lobby_title[64] = "";
static uint64 g_pending_create_call = 0;
static uint64 g_pending_join_call = 0;
static uint64 g_pending_list_call = 0;
static int    g_list_ready = 0;
static char   g_lobbies_buf[8192] = "";
static char   g_status_msg[256] = "Hazir";
static char   g_cache_root[MAX_PATH * 2] = "";
static char   g_local_skin_dir[MAX_PATH * 2] = "";
static DWORD  g_last_state_send = 0;
static int    g_prev_member_cnt = 0;

typedef struct {
    int    active;
    uint64 steam_id;
    char   name[64];
    char   char_name[32];
    int    room_id;
    float  x, y;
    int    facing;
    float  frame;
    int    in_battle;
    int    hp, maxhp, lv;
    int    soul_id;
    int    skin_rev;       /* increments whenever peer's skin changes */
    int    has_custom_skin;
    char   skin_dir[MAX_PATH * 2];
    char   chat_msg[160];
    DWORD  chat_time;
    DWORD  last_seen;
    int    accepted_p2p;
    int    skin_sent_to;
} PeerInfo;

static PeerInfo g_peers[MAX_PEERS];

/* Static return buffers for GML ty_string */
static char g_ret_buf[16384];

/* Binary packet types */
#define PKT_STATE        1
#define PKT_CHAT         2
#define PKT_SKIN_DEFAULT 3
#define PKT_SKIN_DATA    4
#define PKT_EVENT        5

/* Reliable event FIFO queue (BATTLE_PREP, BATTLE_READY, BATTLE_START, ROOM_SYNC, etc.) */
#define MAX_EV_QUEUE 32
static char g_ev_queue[MAX_EV_QUEUE][256];
static int  g_ev_head = 0;
static int  g_ev_tail = 0;

static void push_event(const char* ev) {
    int next = (g_ev_tail + 1) % MAX_EV_QUEUE;
    if (next == g_ev_head) g_ev_head = (g_ev_head + 1) % MAX_EV_QUEUE;
    strncpy(g_ev_queue[g_ev_tail], ev, 255);
    g_ev_queue[g_ev_tail][255] = '\0';
    g_ev_tail = next;
}

#pragma pack(push, 1)
typedef struct {
    uint8  type;
    int32_t room_id;
    float  x;
    float  y;
    uint8  facing;
    float  frame;
    uint8  in_battle;
    int16_t hp;
    int16_t maxhp;
    int16_t lv;
    int8_t soul_id;
    char   char_name[24];
} PktState;
#pragma pack(pop)

static void sanitize_pipe(char* s) {
    for (; *s; s++) {
        if (*s == '|' || *s == '\n' || *s == '\r') *s = ' ';
    }
}

static void to_wide(const char* src, wchar_t* dst, int dst_cch) {
    if (!src || !src[0]) { dst[0] = 0; return; }
    int n = MultiByteToWideChar(CP_UTF8, MB_ERR_INVALID_CHARS, src, -1, dst, dst_cch);
    if (n <= 0) n = MultiByteToWideChar(CP_ACP, 0, src, -1, dst, dst_cch);
    if (n <= 0) dst[0] = 0;
}

static void ensure_dir_w(const wchar_t* path) {
    wchar_t tmp[MAX_PATH * 2];
    wcsncpy(tmp, path, MAX_PATH * 2 - 1);
    tmp[MAX_PATH * 2 - 1] = 0;
    size_t n = wcslen(tmp);
    while (n > 0 && (tmp[n - 1] == L'\\' || tmp[n - 1] == L'/')) tmp[--n] = 0;
    for (wchar_t* p = tmp + 1; *p; p++) {
        if (*p == L'\\' || *p == L'/') {
            if (p > tmp && *(p - 1) == L':') continue;
            wchar_t c = *p; *p = 0;
            CreateDirectoryW(tmp, NULL);
            *p = c;
        }
    }
    CreateDirectoryW(tmp, NULL);
}

static PeerInfo* find_or_add_peer(uint64 sid) {
    if (sid == 0 || sid == g_my_id) return NULL;
    for (int i = 0; i < MAX_PEERS; i++) {
        if (g_peers[i].active && g_peers[i].steam_id == sid) return &g_peers[i];
    }
    for (int i = 0; i < MAX_PEERS; i++) {
        if (!g_peers[i].active) {
            memset(&g_peers[i], 0, sizeof(PeerInfo));
            g_peers[i].active = 1;
            g_peers[i].steam_id = sid;
            g_peers[i].room_id = -1;
            g_peers[i].hp = 20;
            g_peers[i].maxhp = 20;
            g_peers[i].lv = 1;
            g_peers[i].last_seen = GetTickCount();
            if (g_steam_ok && p_SteamFriends && p_Friends_GetFriendPersonaName) {
                void* sf = get_sf();
                if (sf) {
                    const char* nm = p_Friends_GetFriendPersonaName(sf, sid);
                    if (nm && nm[0]) {
                        strncpy(g_peers[i].name, nm, sizeof(g_peers[i].name) - 1);
                        sanitize_pipe(g_peers[i].name);
                    }
                }
            }
            if (!g_peers[i].name[0]) snprintf(g_peers[i].name, sizeof(g_peers[i].name), "Oyuncu");
            return &g_peers[i];
        }
    }
    return NULL;
}

static void clear_all_peers(void) {
    if (g_steam_ok && p_SteamNetworking && p_Net_CloseP2P) {
        void* sn = get_sn();
        if (sn) {
            for (int i = 0; i < MAX_PEERS; i++) {
                if (g_peers[i].active) p_Net_CloseP2P(sn, g_peers[i].steam_id);
            }
        }
    }
    memset(g_peers, 0, sizeof(g_peers));
    g_prev_member_cnt = 0;
    g_ev_head = 0;
    g_ev_tail = 0;
}

static void check_cmdline_invite(void) {
    const char* cmd = GetCommandLineA();
    if (!cmd) return;
    const char* p = strstr(cmd, "+connect_lobby");
    if (p) {
        p += 14;
        while (*p == ' ' || *p == '\"') p++;
        uint64 id = _strtoui64(p, NULL, 10);
        if (id != 0) g_pending_invite_lobby = id;
    }
}

static void set_rich_presence_lobby(uint64 lobby_id) {
    if (!g_steam_ok || !p_SteamFriends || !p_Friends_SetRichPresence) return;
    void* sf = get_sf();
    if (!sf) return;
    if (lobby_id != 0) {
        char buf[64];
        snprintf(buf, sizeof(buf), "+connect_lobby %llu", (unsigned long long)lobby_id);
        p_Friends_SetRichPresence(sf, "connect", buf);
        p_Friends_SetRichPresence(sf, "status", "UNDERTALE: TURKCE PLUS Co-op");
    } else if (p_Friends_ClearRichPresence) {
        p_Friends_ClearRichPresence(sf);
    }
}

/* Read entire file into malloc buffer (max 256 KB for skin PNGs) */
static uint8* read_file_small_w(const wchar_t* path, uint32* out_len) {
    FILE* f = _wfopen(path, L"rb");
    if (!f) return NULL;
    fseek(f, 0, SEEK_END);
    long sz = ftell(f);
    if (sz <= 0 || sz > 262144) { fclose(f); return NULL; }
    fseek(f, 0, SEEK_SET);
    uint8* buf = (uint8*)malloc((size_t)sz);
    if (!buf) { fclose(f); return NULL; }
    size_t got = fread(buf, 1, (size_t)sz, f);
    fclose(f);
    if (got != (size_t)sz) { free(buf); return NULL; }
    *out_len = (uint32)sz;
    return buf;
}

static void send_skin_to_peer(uint64 peer_id) {
    if (!g_steam_ok || !p_SteamNetworking || !p_Net_SendP2P) return;
    void* sn = get_sn();
    if (!sn) return;

    if (!g_local_skin_dir[0]) {
        uint8 pkt[1] = { PKT_SKIN_DEFAULT };
        p_Net_SendP2P(sn, peer_id, pkt, 1, 2 /* k_EP2PSendReliable */, 1);
        return;
    }

    wchar_t w_dir[MAX_PATH * 2];
    to_wide(g_local_skin_dir, w_dir, MAX_PATH * 2);
    size_t dn = wcslen(w_dir);
    while (dn > 0 && (w_dir[dn - 1] == L'\\' || w_dir[dn - 1] == L'/')) w_dir[--dn] = 0;

    /* Read optional skin.ini frame counts */
    uint8 fr[4] = { 4, 4, 2, 2 };
    wchar_t w_ini[MAX_PATH * 2];
    swprintf(w_ini, MAX_PATH * 2, L"%ls\\skin.ini", w_dir);
    FILE* fi = _wfopen(w_ini, L"rb");
    if (fi) {
        char line[256];
        while (fgets(line, sizeof(line), fi)) {
            int v = 0;
            if (sscanf(line, "frames_d=%d", &v) == 1 && v >= 1 && v <= 32) fr[0] = (uint8)v;
            else if (sscanf(line, "frames_u=%d", &v) == 1 && v >= 1 && v <= 32) fr[1] = (uint8)v;
            else if (sscanf(line, "frames_r=%d", &v) == 1 && v >= 1 && v <= 32) fr[2] = (uint8)v;
            else if (sscanf(line, "frames_l=%d", &v) == 1 && v >= 1 && v <= 32) fr[3] = (uint8)v;
        }
        fclose(fi);
    }

    const wchar_t* names[4]   = { L"spr_maincharad.png", L"spr_maincharau.png", L"spr_maincharar.png", L"spr_maincharal.png" };
    const wchar_t* aliases[4] = { L"down.png",           L"up.png",             L"right.png",          L"left.png" };
    uint8* pngs[4] = { NULL, NULL, NULL, NULL };
    uint32 lens[4] = { 0, 0, 0, 0 };
    uint32 total = 1 + 4 + 16; /* type(1) + fr[4] + 4*uint32 lens */
    int any_png = 0;

    for (int i = 0; i < 4; i++) {
        wchar_t wp[MAX_PATH * 2];
        swprintf(wp, MAX_PATH * 2, L"%ls\\%ls", w_dir, names[i]);
        pngs[i] = read_file_small_w(wp, &lens[i]);
        if (!pngs[i]) {
            swprintf(wp, MAX_PATH * 2, L"%ls\\%ls", w_dir, aliases[i]);
            pngs[i] = read_file_small_w(wp, &lens[i]);
        }
        if (pngs[i]) { any_png = 1; total += lens[i]; }
    }

    if (!any_png || total > 524288) {
        for (int i = 0; i < 4; i++) free(pngs[i]);
        uint8 pkt[1] = { PKT_SKIN_DEFAULT };
        p_Net_SendP2P(sn, peer_id, pkt, 1, 2, 1);
        return;
    }

    uint8* pkt = (uint8*)malloc(total);
    if (pkt) {
        uint8* p = pkt;
        *p++ = PKT_SKIN_DATA;
        memcpy(p, fr, 4); p += 4;
        memcpy(p, lens, 16); p += 16;
        for (int i = 0; i < 4; i++) {
            if (pngs[i] && lens[i] > 0) {
                memcpy(p, pngs[i], lens[i]);
                p += lens[i];
            }
        }
        p_Net_SendP2P(sn, peer_id, pkt, total, 2 /* k_EP2PSendReliable */, 1);
        free(pkt);
    }
    for (int i = 0; i < 4; i++) free(pngs[i]);
}

static void handle_received_skin(PeerInfo* peer, const uint8* data, uint32 len) {
    if (!peer || !g_cache_root[0]) return;
    if (len < 21) return;
    uint8 fr[4];
    uint32 lens[4];
    memcpy(fr, data + 1, 4);
    memcpy(lens, data + 5, 16);
    uint32 need = 21 + lens[0] + lens[1] + lens[2] + lens[3];
    if (len < need) return;

    char pdir_u8[MAX_PATH * 2];
    snprintf(pdir_u8, sizeof(pdir_u8), "%s\\%llu", g_cache_root, (unsigned long long)peer->steam_id);
    wchar_t w_pdir[MAX_PATH * 2];
    to_wide(pdir_u8, w_pdir, MAX_PATH * 2);
    ensure_dir_w(w_pdir);

    const wchar_t* names[4] = { L"spr_maincharad.png", L"spr_maincharau.png", L"spr_maincharar.png", L"spr_maincharal.png" };
    const uint8* ptr = data + 21;
    int wrote_any = 0;
    for (int i = 0; i < 4; i++) {
        wchar_t wp[MAX_PATH * 2];
        swprintf(wp, MAX_PATH * 2, L"%ls\\%ls", w_pdir, names[i]);
        if (lens[i] > 0) {
            FILE* f = _wfopen(wp, L"wb");
            if (f) {
                fwrite(ptr, 1, lens[i], f);
                fclose(f);
                wrote_any = 1;
            }
            ptr += lens[i];
        } else {
            DeleteFileW(wp);
        }
    }

    wchar_t w_ini[MAX_PATH * 2];
    swprintf(w_ini, MAX_PATH * 2, L"%ls\\skin.ini", w_pdir);
    FILE* fi = _wfopen(w_ini, L"wb");
    if (fi) {
        fprintf(fi, "[skin]\r\nframes_d=%u\r\nframes_u=%u\r\nframes_r=%u\r\nframes_l=%u\r\n",
                fr[0], fr[1], fr[2], fr[3]);
        fclose(fi);
    }

    strncpy(peer->skin_dir, pdir_u8, sizeof(peer->skin_dir) - 1);
    peer->has_custom_skin = wrote_any;
    peer->skin_rev++;
}

/* ============================================================================
 * Exported GML API Functions (__cdecl)
 * ============================================================================ */

__declspec(dllexport) double __cdecl mp_init(const char* cache_dir_in) {
    if (cache_dir_in && cache_dir_in[0]) {
        strncpy(g_cache_root, cache_dir_in, sizeof(g_cache_root) - 1);
        g_cache_root[sizeof(g_cache_root) - 1] = '\0';
        size_t n = strlen(g_cache_root);
        while (n > 0 && (g_cache_root[n - 1] == '\\' || g_cache_root[n - 1] == '/')) g_cache_root[--n] = '\0';
        wchar_t wc[MAX_PATH * 2];
        to_wide(g_cache_root, wc, MAX_PATH * 2);
        ensure_dir_w(wc);
    }

    if (g_steam_ok) return 1.0;

    g_steam_mod = GetModuleHandleA("steam_api.dll");
    if (!g_steam_mod && g_self_mod) {
        wchar_t self_path[MAX_PATH * 2];
        if (GetModuleFileNameW(g_self_mod, self_path, MAX_PATH * 2) > 0) {
            wchar_t* sl = wcsrchr(self_path, L'\\');
            if (!sl) sl = wcsrchr(self_path, L'/');
            if (sl) {
                *(sl + 1) = 0;
                wcscat(self_path, L"steam_api.dll");
                g_steam_mod = LoadLibraryW(self_path);
            }
        }
    }
    if (!g_steam_mod) g_steam_mod = LoadLibraryA("steam_api.dll");
    if (!g_steam_mod) {
        snprintf(g_status_msg, sizeof(g_status_msg), "steam_api.dll bulunamadi (err %lu)!", GetLastError());
        return 0.0;
    }

    #define LOAD_SYM(var, name) var = (typeof(var))GetProcAddress(g_steam_mod, name)
    LOAD_SYM(p_Init, "SteamAPI_Init");
    LOAD_SYM(p_InitSafe, "SteamAPI_InitSafe");
    LOAD_SYM(p_RunCallbacks, "SteamAPI_RunCallbacks");
    LOAD_SYM(p_GetHSteamPipe, "SteamAPI_GetHSteamPipe");
    LOAD_SYM(p_GetHSteamUser, "SteamAPI_GetHSteamUser");
    LOAD_SYM(p_SteamClient, "SteamClient");
    LOAD_SYM(p_SteamUser, "SteamUser");
    LOAD_SYM(p_SteamFriends, "SteamFriends");
    LOAD_SYM(p_SteamMatchmaking, "SteamMatchmaking");
    LOAD_SYM(p_SteamNetworking, "SteamNetworking");
    LOAD_SYM(p_SteamUtils, "SteamUtils");
    LOAD_SYM(p_Cli_User, "SteamAPI_ISteamClient_GetISteamUser");
    LOAD_SYM(p_Cli_Friends, "SteamAPI_ISteamClient_GetISteamFriends");
    LOAD_SYM(p_Cli_MM, "SteamAPI_ISteamClient_GetISteamMatchmaking");
    LOAD_SYM(p_Cli_Net, "SteamAPI_ISteamClient_GetISteamNetworking");
    LOAD_SYM(p_Cli_Utils, "SteamAPI_ISteamClient_GetISteamUtils");
    LOAD_SYM(p_RegisterCallback, "SteamAPI_RegisterCallback");
    LOAD_SYM(p_UnregisterCallback, "SteamAPI_UnregisterCallback");

    LOAD_SYM(p_User_GetSteamID, "SteamAPI_ISteamUser_GetSteamID");
    LOAD_SYM(p_Friends_GetPersonaName, "SteamAPI_ISteamFriends_GetPersonaName");
    LOAD_SYM(p_Friends_ActivateInvite, "SteamAPI_ISteamFriends_ActivateGameOverlayInviteDialog");
    LOAD_SYM(p_Friends_GetFriendCount, "SteamAPI_ISteamFriends_GetFriendCount");
    LOAD_SYM(p_Friends_GetFriendByIndex, "SteamAPI_ISteamFriends_GetFriendByIndex");
    LOAD_SYM(p_Friends_GetFriendPersonaName, "SteamAPI_ISteamFriends_GetFriendPersonaName");
    LOAD_SYM(p_Friends_GetFriendPersonaState, "SteamAPI_ISteamFriends_GetFriendPersonaState");
    LOAD_SYM(p_Friends_GetFriendGamePlayed, "SteamAPI_ISteamFriends_GetFriendGamePlayed");
    LOAD_SYM(p_Friends_SetRichPresence, "SteamAPI_ISteamFriends_SetRichPresence");
    LOAD_SYM(p_Friends_ClearRichPresence, "SteamAPI_ISteamFriends_ClearRichPresence");

    LOAD_SYM(p_MM_CreateLobby, "SteamAPI_ISteamMatchmaking_CreateLobby");
    LOAD_SYM(p_MM_JoinLobby, "SteamAPI_ISteamMatchmaking_JoinLobby");
    LOAD_SYM(p_MM_LeaveLobby, "SteamAPI_ISteamMatchmaking_LeaveLobby");
    LOAD_SYM(p_MM_InviteUser, "SteamAPI_ISteamMatchmaking_InviteUserToLobby");
    LOAD_SYM(p_MM_GetNumMembers, "SteamAPI_ISteamMatchmaking_GetNumLobbyMembers");
    LOAD_SYM(p_MM_GetMemberByIndex, "SteamAPI_ISteamMatchmaking_GetLobbyMemberByIndex");
    LOAD_SYM(p_MM_GetLobbyOwner, "SteamAPI_ISteamMatchmaking_GetLobbyOwner");
    LOAD_SYM(p_MM_SetLobbyData, "SteamAPI_ISteamMatchmaking_SetLobbyData");
    LOAD_SYM(p_MM_GetLobbyData, "SteamAPI_ISteamMatchmaking_GetLobbyData");
    LOAD_SYM(p_MM_RequestLobbyList, "SteamAPI_ISteamMatchmaking_RequestLobbyList");
    LOAD_SYM(p_MM_AddListStrFilter, "SteamAPI_ISteamMatchmaking_AddRequestLobbyListStringFilter");
    LOAD_SYM(p_MM_AddListDistFilter, "SteamAPI_ISteamMatchmaking_AddRequestLobbyListDistanceFilter");
    LOAD_SYM(p_MM_AddListCntFilter, "SteamAPI_ISteamMatchmaking_AddRequestLobbyListResultCountFilter");
    LOAD_SYM(p_MM_GetLobbyByIndex, "SteamAPI_ISteamMatchmaking_GetLobbyByIndex");
    LOAD_SYM(p_MM_GetLobbyMemberLimit, "SteamAPI_ISteamMatchmaking_GetLobbyMemberLimit");
    LOAD_SYM(p_MM_SetLobbyJoinable, "SteamAPI_ISteamMatchmaking_SetLobbyJoinable");
    LOAD_SYM(p_MM_SetLobbyType, "SteamAPI_ISteamMatchmaking_SetLobbyType");
    LOAD_SYM(p_MM_SetLobbyOwner, "SteamAPI_ISteamMatchmaking_SetLobbyOwner");

    LOAD_SYM(p_Net_AllowRelay, "SteamAPI_ISteamNetworking_AllowP2PPacketRelay");
    LOAD_SYM(p_Net_AcceptP2P, "SteamAPI_ISteamNetworking_AcceptP2PSessionWithUser");
    LOAD_SYM(p_Net_CloseP2P, "SteamAPI_ISteamNetworking_CloseP2PSessionWithUser");
    LOAD_SYM(p_Net_SendP2P, "SteamAPI_ISteamNetworking_SendP2PPacket");
    LOAD_SYM(p_Net_IsAvail, "SteamAPI_ISteamNetworking_IsP2PPacketAvailable");
    LOAD_SYM(p_Net_ReadP2P, "SteamAPI_ISteamNetworking_ReadP2PPacket");

    LOAD_SYM(p_Utils_IsCallDone, "SteamAPI_ISteamUtils_IsAPICallCompleted");
    LOAD_SYM(p_Utils_GetCallRes, "SteamAPI_ISteamUtils_GetAPICallResult");
    #undef LOAD_SYM

    /* Undertale v1.08 GEN8 has UseSteam=0, so initialize Steam explicitly with Undertale AppID 391540! */
    int init_rc = -1;
    void* su = get_su();
    if (!su) {
        SetEnvironmentVariableA("SteamAppId", "391540");
        SetEnvironmentVariableA("SteamGameId", "391540");
        if (p_InitSafe) init_rc = p_InitSafe();
        if (init_rc != 1 && p_Init) init_rc = p_Init();
    }

    /* Resolve interfaces via flat getters AND fallback to ISteamClient017 + HSteamPipe/HSteamUser */
    g_su = p_SteamUser ? p_SteamUser() : NULL;
    g_sf = p_SteamFriends ? p_SteamFriends() : NULL;
    g_mm = p_SteamMatchmaking ? p_SteamMatchmaking() : NULL;
    g_sn = p_SteamNetworking ? p_SteamNetworking() : NULL;
    g_utils = p_SteamUtils ? p_SteamUtils() : NULL;

    void* cli = p_SteamClient ? p_SteamClient() : NULL;
    int32_t hpipe = p_GetHSteamPipe ? p_GetHSteamPipe() : 0;
    int32_t huser = p_GetHSteamUser ? p_GetHSteamUser() : 0;
    if (cli && hpipe != 0) {
        if (!g_su && p_Cli_User && huser != 0) g_su = p_Cli_User(cli, huser, hpipe, "SteamUser018");
        if (!g_sf && p_Cli_Friends && huser != 0) g_sf = p_Cli_Friends(cli, huser, hpipe, "SteamFriends015");
        if (!g_mm && p_Cli_MM && huser != 0) g_mm = p_Cli_MM(cli, huser, hpipe, "SteamMatchMaking009");
        if (!g_sn && p_Cli_Net && huser != 0) g_sn = p_Cli_Net(cli, huser, hpipe, "SteamNetworking005");
        if (!g_utils && p_Cli_Utils) g_utils = p_Cli_Utils(cli, hpipe, "SteamUtils007");
    }

    if (g_cache_root[0]) {
        wchar_t wd[MAX_PATH * 2];
        char dbg_u8[MAX_PATH * 2];
        snprintf(dbg_u8, sizeof(dbg_u8), "%s\\mp_debug.txt", g_cache_root);
        to_wide(dbg_u8, wd, MAX_PATH * 2);
        FILE* fd = _wfopen(wd, L"wb");
        if (fd) {
            fprintf(fd, "init_rc=%d cli=%p pipe=%d user=%d su=%p sf=%p mm=%p sn=%p utils=%p\r\n",
                    init_rc, cli, hpipe, huser, g_su, g_sf, g_mm, g_sn, g_utils);
            fclose(fd);
        }
    }

    su = get_su();
    void* sf = get_sf();
    void* mm = get_mm();
    void* sn = get_sn();
    void* ut = get_utils();
    if (!su || !sf || !mm || !sn || !ut) {
        snprintf(g_status_msg, sizeof(g_status_msg), "Steam acik degil (init=%d, pipe=%d)!", init_rc, hpipe);
        return 0.0;
    }

    g_my_id = p_User_GetSteamID ? p_User_GetSteamID(su) : 0;
    const char* nm = p_Friends_GetPersonaName ? p_Friends_GetPersonaName(sf) : "Oyuncu";
    strncpy(g_my_name, nm ? nm : "Oyuncu", sizeof(g_my_name) - 1);
    sanitize_pipe(g_my_name);

    if (p_Net_AllowRelay) p_Net_AllowRelay(sn, 1);

    if (p_RegisterCallback && !g_invite_cb_registered) {
        p_RegisterCallback(&g_invite_cb, 333);
        g_invite_cb_registered = 1;
    }

    check_cmdline_invite();
    g_steam_ok = 1;
    snprintf(g_status_msg, sizeof(g_status_msg), "Steam bagli: %s", g_my_name);
    return 1.0;
}

__declspec(dllexport) const char* __cdecl mp_my_name(void) {
    return g_my_name[0] ? g_my_name : "Oyuncu";
}

__declspec(dllexport) double __cdecl mp_create_lobby_ex(double max_players, double lobby_type, const char* lobby_title) {
    if (!g_steam_ok) { snprintf(g_status_msg, sizeof(g_status_msg), "Steam bagli degil!"); return 0.0; }
    void* mm = get_mm();
    if (!mm || !p_MM_CreateLobby) return 0.0;
    if (g_lobby_id != 0 && p_MM_LeaveLobby) {
        p_MM_LeaveLobby(mm, g_lobby_id);
        g_lobby_id = 0;
    }
    clear_all_peers();
    int mp = (int)max_players;
    if (mp < 2) mp = 2;
    if (mp > 6) mp = 6;
    int lt = (int)lobby_type;
    if (lt < 0) lt = 0;
    if (lt > 2) lt = 2;
    g_lobby_max = mp;
    g_lobby_type = lt;
    g_lobby_title[0] = '\0';
    if (lobby_title && lobby_title[0]) {
        strncpy(g_lobby_title, lobby_title, sizeof(g_lobby_title) - 1);
        g_lobby_title[sizeof(g_lobby_title) - 1] = '\0';
        sanitize_pipe(g_lobby_title);
    }
    g_pending_create_call = p_MM_CreateLobby(mm, lt, mp);
    g_pending_join_call = 0;
    g_state = MP_STATE_CREATING;
    snprintf(g_status_msg, sizeof(g_status_msg), "Steam lobisi olusturuluyor (%d kisi)...", mp);
    return 1.0;
}

__declspec(dllexport) double __cdecl mp_create_lobby(double max_players) {
    return mp_create_lobby_ex(max_players, 2.0, "");
}

__declspec(dllexport) double __cdecl mp_get_lobby_max(void) {
    if (g_steam_ok && g_state == MP_STATE_IN_LOBBY && g_lobby_id != 0) {
        void* mm = get_mm();
        if (mm && p_MM_GetLobbyMemberLimit) {
            int lim = p_MM_GetLobbyMemberLimit(mm, g_lobby_id);
            if (lim >= 2 && lim <= 6) {
                g_lobby_max = lim;
                return (double)lim;
            }
        }
    }
    return (double)((g_lobby_max >= 2 && g_lobby_max <= 6) ? g_lobby_max : 6);
}

__declspec(dllexport) double __cdecl mp_request_lobbies(void) {
    if (!g_steam_ok) return 0.0;
    void* mm = get_mm();
    if (!mm || !p_MM_RequestLobbyList) return 0.0;
    if (p_MM_AddListStrFilter) p_MM_AddListStrFilter(mm, "mod", "UT_TR_PLUS_V3", 0);
    if (p_MM_AddListDistFilter) p_MM_AddListDistFilter(mm, 3);
    if (p_MM_AddListCntFilter) p_MM_AddListCntFilter(mm, 24);
    g_lobbies_buf[0] = '\0';
    g_list_ready = 1;
    g_pending_list_call = p_MM_RequestLobbyList(mm);
    return 1.0;
}

__declspec(dllexport) const char* __cdecl mp_get_lobbies_list(void) {
    if (g_list_ready == 1) return "WAIT";
    return g_lobbies_buf;
}

__declspec(dllexport) double __cdecl mp_set_lobby_joinable(double joinable) {
    if (!g_steam_ok || g_lobby_id == 0) return 0.0;
    void* mm = get_mm();
    if (!mm || !p_MM_SetLobbyJoinable) return 0.0;
    uint8 j = (joinable > 0.5) ? 1 : 0;
    uint8 ok = p_MM_SetLobbyJoinable(mm, g_lobby_id, j);
    if (ok && p_MM_SetLobbyData) {
        p_MM_SetLobbyData(mm, g_lobby_id, "locked", j ? "0" : "1");
    }
    return ok ? 1.0 : 0.0;
}

__declspec(dllexport) double __cdecl mp_set_lobby_type(double lobby_type) {
    if (!g_steam_ok || g_lobby_id == 0) return 0.0;
    void* mm = get_mm();
    if (!mm || !p_MM_SetLobbyType) return 0.0;
    int lt = (int)lobby_type;
    if (lt < 0) lt = 0;
    if (lt > 2) lt = 2;
    uint8 ok = p_MM_SetLobbyType(mm, g_lobby_id, lt);
    if (ok) {
        g_lobby_type = lt;
        if (p_MM_SetLobbyData) {
            char vis_s[16];
            snprintf(vis_s, sizeof(vis_s), "%d", lt);
            p_MM_SetLobbyData(mm, g_lobby_id, "vis", vis_s);
        }
    }
    return ok ? 1.0 : 0.0;
}

__declspec(dllexport) double __cdecl mp_set_lobby_owner(const char* steam_id_str) {
    if (!g_steam_ok || g_lobby_id == 0 || !steam_id_str || !steam_id_str[0]) return 0.0;
    uint64 tid = _strtoui64(steam_id_str, NULL, 10);
    if (tid == 0) return 0.0;
    void* mm = get_mm();
    if (!mm || !p_MM_SetLobbyOwner) return 0.0;
    return p_MM_SetLobbyOwner(mm, g_lobby_id, tid) ? 1.0 : 0.0;
}

__declspec(dllexport) double __cdecl mp_join_lobby(const char* lobby_id_str) {
    if (!g_steam_ok || !lobby_id_str || !lobby_id_str[0]) {
        snprintf(g_status_msg, sizeof(g_status_msg), "Gecersiz lobi kodu!");
        return 0.0;
    }
    uint64 lid = _strtoui64(lobby_id_str, NULL, 10);
    if (lid == 0) {
        snprintf(g_status_msg, sizeof(g_status_msg), "Gecersiz lobi kodu!");
        return 0.0;
    }
    void* mm = get_mm();
    if (!mm || !p_MM_JoinLobby) return 0.0;
    if (g_lobby_id != 0 && g_lobby_id != lid && p_MM_LeaveLobby) {
        p_MM_LeaveLobby(mm, g_lobby_id);
        g_lobby_id = 0;
    }
    clear_all_peers();
    g_pending_join_call = p_MM_JoinLobby(mm, lid);
    g_pending_create_call = 0;
    g_state = MP_STATE_JOINING;
    snprintf(g_status_msg, sizeof(g_status_msg), "Lobiye katiliniyor...");
    return 1.0;
}

__declspec(dllexport) double __cdecl mp_leave_lobby(void) {
    if (g_steam_ok && g_lobby_id != 0 && p_SteamMatchmaking && p_MM_LeaveLobby) {
        void* mm = get_mm();
        if (mm) p_MM_LeaveLobby(mm, g_lobby_id);
    }
    g_lobby_id = 0;
    g_pending_create_call = 0;
    g_pending_join_call = 0;
    g_state = MP_STATE_IDLE;
    clear_all_peers();
    set_rich_presence_lobby(0);
    snprintf(g_status_msg, sizeof(g_status_msg), "Lobiden ayrildin.");
    return 1.0;
}

__declspec(dllexport) double __cdecl mp_open_invite_overlay(void) {
    if (!g_steam_ok || g_lobby_id == 0 || !p_SteamFriends || !p_Friends_ActivateInvite) {
        snprintf(g_status_msg, sizeof(g_status_msg), "Once bir lobi olustur!");
        return 0.0;
    }
    void* sf = get_sf();
    if (!sf) return 0.0;
    p_Friends_ActivateInvite(sf, g_lobby_id);
    snprintf(g_status_msg, sizeof(g_status_msg), "Steam davet ekrani acildi!");
    return 1.0;
}

__declspec(dllexport) double __cdecl mp_invite_friend(const char* friend_id_str) {
    if (!g_steam_ok || g_lobby_id == 0 || !friend_id_str || !friend_id_str[0]) return 0.0;
    uint64 fid = _strtoui64(friend_id_str, NULL, 10);
    if (fid == 0) return 0.0;
    void* mm = get_mm();
    if (!mm || !p_MM_InviteUser) return 0.0;
    uint8 ok = p_MM_InviteUser(mm, g_lobby_id, fid);
    if (ok) snprintf(g_status_msg, sizeof(g_status_msg), "Steam daveti gonderildi!");
    else snprintf(g_status_msg, sizeof(g_status_msg), "Davet gonderilemedi.");
    return ok ? 1.0 : 0.0;
}

__declspec(dllexport) const char* __cdecl mp_get_pending_invite(void) {
    if (g_pending_invite_lobby != 0) {
        snprintf(g_ret_buf, sizeof(g_ret_buf), "%llu", (unsigned long long)g_pending_invite_lobby);
        g_pending_invite_lobby = 0;
        return g_ret_buf;
    }
    return "";
}

__declspec(dllexport) const char* __cdecl mp_get_state(void) {
    int mcnt = 0;
    int is_host = 0;
    if (g_steam_ok && g_state == MP_STATE_IN_LOBBY && g_lobby_id != 0) {
        void* mm = get_mm();
        if (mm && p_MM_GetNumMembers) mcnt = p_MM_GetNumMembers(mm, g_lobby_id);
        if (mm && p_MM_GetLobbyOwner) is_host = (p_MM_GetLobbyOwner(mm, g_lobby_id) == g_my_id) ? 1 : 0;
    }
    snprintf(g_ret_buf, sizeof(g_ret_buf), "%d|%llu|%d|%d|%s",
             g_state, (unsigned long long)g_lobby_id, is_host, mcnt, g_status_msg);
    return g_ret_buf;
}

typedef struct {
    uint64 sid;
    char   name[64];
    int    state;      /* 0=offline, 1+=online */
    int    in_ut;      /* 1 if playing Undertale (391540) */
    uint64 lobby_id;   /* nonzero if friend is in an Undertale lobby */
    int    sort_prio;
} FriendRow;

static int cmp_friend(const void* a, const void* b) {
    const FriendRow* fa = (const FriendRow*)a;
    const FriendRow* fb = (const FriendRow*)b;
    if (fa->sort_prio != fb->sort_prio) return fb->sort_prio - fa->sort_prio;
    return _stricmp(fa->name, fb->name);
}

__declspec(dllexport) const char* __cdecl mp_get_friends_list(void) {
    g_ret_buf[0] = '\0';
    if (!g_steam_ok || !p_SteamFriends || !p_Friends_GetFriendCount || !p_Friends_GetFriendByIndex) {
        return g_ret_buf;
    }
    void* sf = get_sf();
    if (!sf) return g_ret_buf;

    int total = p_Friends_GetFriendCount(sf, 0x04 /* k_EFriendFlagImmediate */);
    if (total <= 0) return g_ret_buf;
    if (total > 200) total = 200;

    FriendRow rows[200];
    int cnt = 0;
    for (int i = 0; i < total; i++) {
        uint64 fid = p_Friends_GetFriendByIndex(sf, i, 0x04);
        if (fid == 0) continue;
        int st = p_Friends_GetFriendPersonaState ? p_Friends_GetFriendPersonaState(sf, fid) : 0;
        FriendGameInfo_t gi;
        memset(&gi, 0, sizeof(gi));
        int playing = (p_Friends_GetFriendGamePlayed && p_Friends_GetFriendGamePlayed(sf, fid, &gi)) ? 1 : 0;
        uint32 appid = (uint32)(gi.m_gameID & 0xFFFFFFu);
        int in_ut = (playing && appid == 391540u) ? 1 : 0;
        uint64 flob = in_ut ? gi.m_steamIDLobby : 0;

        /* Skip completely offline friends if we already have plenty, or sort them last */
        FriendRow* r = &rows[cnt++];
        r->sid = fid;
        const char* nm = p_Friends_GetFriendPersonaName ? p_Friends_GetFriendPersonaName(sf, fid) : "Arkadas";
        strncpy(r->name, nm ? nm : "Arkadas", sizeof(r->name) - 1);
        r->name[sizeof(r->name) - 1] = '\0';
        sanitize_pipe(r->name);
        r->state = st;
        r->in_ut = in_ut;
        r->lobby_id = flob;
        if (flob != 0) r->sort_prio = 4;
        else if (in_ut) r->sort_prio = 3;
        else if (playing) r->sort_prio = 2;
        else if (st > 0) r->sort_prio = 1;
        else r->sort_prio = 0;
    }

    qsort(rows, (size_t)cnt, sizeof(FriendRow), cmp_friend);
    size_t pos = 0;
    int max_out = cnt > 40 ? 40 : cnt;
    for (int i = 0; i < max_out; i++) {
        if (rows[i].sort_prio == 0 && i >= 12) break; /* show at most 12 offline friends if online list is small */
        int n = snprintf(g_ret_buf + pos, sizeof(g_ret_buf) - pos, "%llu|%s|%d|%d|%llu\n",
                         (unsigned long long)rows[i].sid, rows[i].name, rows[i].state,
                         rows[i].in_ut, (unsigned long long)rows[i].lobby_id);
        if (n <= 0 || pos + (size_t)n >= sizeof(g_ret_buf) - 1) break;
        pos += (size_t)n;
    }
    return g_ret_buf;
}

__declspec(dllexport) double __cdecl mp_set_local_skin(const char* skin_dir_in) {
    if (skin_dir_in && skin_dir_in[0]) {
        strncpy(g_local_skin_dir, skin_dir_in, sizeof(g_local_skin_dir) - 1);
        g_local_skin_dir[sizeof(g_local_skin_dir) - 1] = '\0';
    } else {
        g_local_skin_dir[0] = '\0';
    }
    /* Broadcast updated skin to all active lobby peers immediately */
    if (g_steam_ok && g_state == MP_STATE_IN_LOBBY) {
        for (int i = 0; i < MAX_PEERS; i++) {
            if (g_peers[i].active) {
                send_skin_to_peer(g_peers[i].steam_id);
                g_peers[i].skin_sent_to = 1;
            }
        }
    }
    return 1.0;
}

/* Format: "room|x|y|facing|frame|in_battle|hp|maxhp|lv|soul_id|char_name" (1 arg for GMS 1.4 external_define safety!) */
__declspec(dllexport) double __cdecl mp_send_state(const char* state_line) {
    if (!g_steam_ok || g_state != MP_STATE_IN_LOBBY || g_lobby_id == 0 || !state_line || !state_line[0]) return 0.0;
    DWORD now = GetTickCount();
    if (now - g_last_state_send < 28) return 0.0; /* ~35 Hz smooth sync! */
    g_last_state_send = now;

    void* sn = get_sn();
    if (!sn || !p_Net_SendP2P) return 0.0;

    int room_id = 0, facing = 0, in_battle = 0, hp = 20, maxhp = 20, lv = 1, soul_id = 0;
    float x = 0.0f, y = 0.0f, frame = 0.0f;
    char cname[32] = "";
    int matched = sscanf(state_line, "%d|%f|%f|%d|%f|%d|%d|%d|%d|%d|%23[^\r\n]",
                         &room_id, &x, &y, &facing, &frame, &in_battle, &hp, &maxhp, &lv, &soul_id, cname);
    if (matched < 10) return 0.0;

    PktState pkt;
    memset(&pkt, 0, sizeof(pkt));
    pkt.type = PKT_STATE;
    pkt.room_id = (int32_t)room_id;
    pkt.x = x;
    pkt.y = y;
    pkt.facing = (uint8)facing;
    pkt.frame = frame;
    pkt.in_battle = (uint8)(in_battle ? 1 : 0);
    pkt.hp = (int16_t)hp;
    pkt.maxhp = (int16_t)maxhp;
    pkt.lv = (int16_t)lv;
    pkt.soul_id = (int8_t)soul_id;
    if (cname[0]) {
        strncpy(pkt.char_name, cname, sizeof(pkt.char_name) - 1);
        sanitize_pipe(pkt.char_name);
    }

    int sent = 0;
    for (int i = 0; i < MAX_PEERS; i++) {
        if (g_peers[i].active) {
            p_Net_SendP2P(sn, g_peers[i].steam_id, &pkt, (uint32)sizeof(pkt), 0 /* Unreliable */, 0);
            sent++;
        }
    }
    return (double)sent;
}

__declspec(dllexport) double __cdecl mp_send_chat(const char* msg) {
    if (!g_steam_ok || g_state != MP_STATE_IN_LOBBY || !msg || !msg[0]) return 0.0;
    void* sn = get_sn();
    if (!sn || !p_Net_SendP2P) return 0.0;
    char pkt[164];
    pkt[0] = (char)PKT_CHAT;
    strncpy(pkt + 1, msg, 158);
    pkt[159] = '\0';
    sanitize_pipe(pkt + 1);
    uint32 len = (uint32)(1 + strlen(pkt + 1) + 1);
    for (int i = 0; i < MAX_PEERS; i++) {
        if (g_peers[i].active) {
            p_Net_SendP2P(sn, g_peers[i].steam_id, pkt, len, 2 /* Reliable */, 1);
        }
    }
    return 1.0;
}

__declspec(dllexport) double __cdecl mp_send_event(const char* ev_str) {
    if (!g_steam_ok || g_state != MP_STATE_IN_LOBBY || !ev_str || !ev_str[0]) return 0.0;
    void* sn = get_sn();
    if (!sn || !p_Net_SendP2P) return 0.0;
    char pkt[220];
    pkt[0] = (char)PKT_EVENT;
    strncpy(pkt + 1, ev_str, 214);
    pkt[215] = '\0';
    uint32 len = (uint32)(1 + strlen(pkt + 1) + 1);
    for (int i = 0; i < MAX_PEERS; i++) {
        if (g_peers[i].active) {
            p_Net_SendP2P(sn, g_peers[i].steam_id, pkt, len, 2 /* Reliable */, 1);
        }
    }
    return 1.0;
}

__declspec(dllexport) const char* __cdecl mp_pop_event(void) {
    if (g_ev_head == g_ev_tail) return "";
    strncpy(g_ret_buf, g_ev_queue[g_ev_head], sizeof(g_ret_buf) - 1);
    g_ret_buf[sizeof(g_ret_buf) - 1] = '\0';
    g_ev_head = (g_ev_head + 1) % MAX_EV_QUEUE;
    return g_ret_buf;
}

__declspec(dllexport) double __cdecl mp_poll(void) {
    if (!g_steam_ok) return 0.0;
    if (p_RunCallbacks) p_RunCallbacks();

    void* utils = get_utils();
    void* mm = get_mm();
    void* sn = get_sn();

    /* 1. Check pending CreateLobby call */
    if (g_pending_create_call != 0 && utils && p_Utils_IsCallDone && p_Utils_GetCallRes) {
        uint8 failed = 0;
        if (p_Utils_IsCallDone(utils, g_pending_create_call, &failed)) {
            LobbyCreated_t res;
            memset(&res, 0, sizeof(res));
            uint8 failed2 = 0;
            uint8 got = p_Utils_GetCallRes(utils, g_pending_create_call, &res, (int)sizeof(res), 513, &failed2);
            g_pending_create_call = 0;
            if (got && !failed && !failed2 && res.m_eResult == 1 && res.m_ulSteamIDLobby != 0) {
                g_lobby_id = res.m_ulSteamIDLobby;
                g_state = MP_STATE_IN_LOBBY;
                if (mm && p_MM_SetLobbyData) {
                    char max_s[16], vis_s[16];
                    snprintf(max_s, sizeof(max_s), "%d", g_lobby_max);
                    snprintf(vis_s, sizeof(vis_s), "%d", g_lobby_type);
                    p_MM_SetLobbyData(mm, g_lobby_id, "mod", "UT_TR_PLUS_V3");
                    p_MM_SetLobbyData(mm, g_lobby_id, "host", g_my_name);
                    p_MM_SetLobbyData(mm, g_lobby_id, "title", g_lobby_title[0] ? g_lobby_title : g_my_name);
                    p_MM_SetLobbyData(mm, g_lobby_id, "max", max_s);
                    p_MM_SetLobbyData(mm, g_lobby_id, "vis", vis_s);
                }
                set_rich_presence_lobby(g_lobby_id);
                snprintf(g_status_msg, sizeof(g_status_msg), "Lobi hazir (%d kisi)! Arkadaslarini davet et.", g_lobby_max);
            } else {
                g_state = MP_STATE_IDLE;
                snprintf(g_status_msg, sizeof(g_status_msg), "Lobi olusturulamadi (kod %d).", res.m_eResult);
            }
        }
    }

    /* 2. Check pending JoinLobby call */
    if (g_pending_join_call != 0 && utils && p_Utils_IsCallDone && p_Utils_GetCallRes) {
        uint8 failed = 0;
        if (p_Utils_IsCallDone(utils, g_pending_join_call, &failed)) {
            LobbyEnter_t res;
            memset(&res, 0, sizeof(res));
            uint8 failed2 = 0;
            uint8 got = p_Utils_GetCallRes(utils, g_pending_join_call, &res, (int)sizeof(res), 504, &failed2);
            g_pending_join_call = 0;
            if (got && !failed && !failed2 && res.m_EChatRoomEnterResponse == 1 && res.m_ulSteamIDLobby != 0) {
                g_lobby_id = res.m_ulSteamIDLobby;
                g_state = MP_STATE_IN_LOBBY;
                set_rich_presence_lobby(g_lobby_id);
                snprintf(g_status_msg, sizeof(g_status_msg), "Lobiye katildin!");
            } else {
                g_state = MP_STATE_IDLE;
                snprintf(g_status_msg, sizeof(g_status_msg), "Lobiye katilinamadi (kod %u).", res.m_EChatRoomEnterResponse);
            }
        }
    }

    /* 2b. Check pending RequestLobbyList call (LobbyMatchList_t = 510) */
    if (g_pending_list_call != 0 && utils && p_Utils_IsCallDone && p_Utils_GetCallRes) {
        uint8 failed = 0;
        if (p_Utils_IsCallDone(utils, g_pending_list_call, &failed)) {
            uint32 n_lobbies = 0;
            uint8 failed2 = 0;
            uint8 got = p_Utils_GetCallRes(utils, g_pending_list_call, &n_lobbies, (int)sizeof(n_lobbies), 510, &failed2);
            g_pending_list_call = 0;
            g_lobbies_buf[0] = '\0';
            if (got && !failed && !failed2 && mm && p_MM_GetLobbyByIndex) {
                size_t pos = 0;
                uint32 lim_n = (n_lobbies > 24) ? 24 : n_lobbies;
                for (uint32 li = 0; li < lim_n; li++) {
                    uint64 lid = p_MM_GetLobbyByIndex(mm, (int)li);
                    if (lid == 0 || lid == g_lobby_id) continue;
                    const char* title = p_MM_GetLobbyData ? p_MM_GetLobbyData(mm, lid, "title") : "";
                    const char* host = p_MM_GetLobbyData ? p_MM_GetLobbyData(mm, lid, "host") : "";
                    int cur_m = p_MM_GetNumMembers ? p_MM_GetNumMembers(mm, lid) : 1;
                    int max_m = p_MM_GetLobbyMemberLimit ? p_MM_GetLobbyMemberLimit(mm, lid) : 6;
                    if (cur_m <= 0) continue;
                    if (max_m < 2 || max_m > 6) max_m = 6;
                    char tbuf[64], hbuf[64];
                    strncpy(tbuf, (title && title[0]) ? title : ((host && host[0]) ? host : "Co-op Lobi"), sizeof(tbuf) - 1);
                    tbuf[sizeof(tbuf) - 1] = '\0';
                    sanitize_pipe(tbuf);
                    strncpy(hbuf, (host && host[0]) ? host : "Oyuncu", sizeof(hbuf) - 1);
                    hbuf[sizeof(hbuf) - 1] = '\0';
                    sanitize_pipe(hbuf);
                    int w = snprintf(g_lobbies_buf + pos, sizeof(g_lobbies_buf) - pos,
                                     "%s%llu|%s|%s|%d|%d",
                                     (pos > 0) ? "\n" : "",
                                     (unsigned long long)lid, tbuf, hbuf, cur_m, max_m);
                    if (w > 0 && pos + (size_t)w < sizeof(g_lobbies_buf) - 1) pos += (size_t)w;
                    else break;
                }
            }
            g_list_ready = 2;
        }
    }

    /* 3. Sync lobby members, accept P2P, and share skin with newcomers */
    if (g_state == MP_STATE_IN_LOBBY && g_lobby_id != 0 && mm && p_MM_GetNumMembers && p_MM_GetMemberByIndex) {
        int mcnt = p_MM_GetNumMembers(mm, g_lobby_id);
        uint64 cur_members[MAX_PEERS + 1];
        int cur_n = 0;
        for (int i = 0; i < mcnt && cur_n < MAX_PEERS + 1; i++) {
            uint64 mid = p_MM_GetMemberByIndex(mm, g_lobby_id, i);
            if (mid == 0 || mid == g_my_id) continue;
            cur_members[cur_n++] = mid;
            PeerInfo* p = find_or_add_peer(mid);
            if (p) {
                if (!p->accepted_p2p && sn && p_Net_AcceptP2P) {
                    p_Net_AcceptP2P(sn, mid);
                    p->accepted_p2p = 1;
                }
                if (!p->skin_sent_to) {
                    send_skin_to_peer(mid);
                    p->skin_sent_to = 1;
                }
            }
        }
        /* Remove peers who left the lobby */
        for (int i = 0; i < MAX_PEERS; i++) {
            if (!g_peers[i].active) continue;
            int found = 0;
            for (int k = 0; k < cur_n; k++) {
                if (cur_members[k] == g_peers[i].steam_id) { found = 1; break; }
            }
            if (!found) {
                if (sn && p_Net_CloseP2P) p_Net_CloseP2P(sn, g_peers[i].steam_id);
                g_peers[i].active = 0;
            }
        }
        g_prev_member_cnt = mcnt;

        /* 4. Drain incoming P2P packets on Channel 0 (State) & Channel 1 (Chat / Skin) */
        if (sn && p_Net_IsAvail && p_Net_ReadP2P) {
            uint32 sz = 0;
            int guard = 0;
            while (guard++ < 64 && p_Net_IsAvail(sn, &sz, 0) && sz > 0) {
                uint8 buf[256];
                uint64 sender = 0;
                uint32 got = 0;
                if (sz <= sizeof(buf) && p_Net_ReadP2P(sn, buf, (uint32)sizeof(buf), &got, &sender, 0)) {
                    if (got >= sizeof(PktState) && buf[0] == PKT_STATE) {
                        PeerInfo* p = find_or_add_peer(sender);
                        if (p) {
                            PktState st;
                            memcpy(&st, buf, sizeof(st));
                            p->room_id = st.room_id;
                            p->x = st.x;
                            p->y = st.y;
                            p->facing = st.facing;
                            p->frame = st.frame;
                            p->in_battle = st.in_battle;
                            p->hp = st.hp;
                            p->maxhp = st.maxhp;
                            p->lv = st.lv;
                            p->soul_id = st.soul_id;
                            strncpy(p->char_name, st.char_name, sizeof(p->char_name) - 1);
                            p->char_name[sizeof(p->char_name) - 1] = '\0';
                            sanitize_pipe(p->char_name);
                            p->last_seen = GetTickCount();
                        }
                    }
                } else {
                    /* Drain oversized junk packet */
                    uint8* tmp = (uint8*)malloc(sz);
                    if (tmp) { p_Net_ReadP2P(sn, tmp, sz, &got, &sender, 0); free(tmp); }
                    else break;
                }
            }

            guard = 0;
            while (guard++ < 16 && p_Net_IsAvail(sn, &sz, 1) && sz > 0) {
                if (sz > 600000) break;
                uint8* buf = (uint8*)malloc(sz + 1);
                if (!buf) break;
                uint64 sender = 0;
                uint32 got = 0;
                if (p_Net_ReadP2P(sn, buf, sz, &got, &sender, 1) && got >= 1) {
                    buf[got] = 0;
                    PeerInfo* p = find_or_add_peer(sender);
                    if (p) {
                        if (buf[0] == PKT_CHAT && got >= 2) {
                            strncpy(p->chat_msg, (const char*)(buf + 1), sizeof(p->chat_msg) - 1);
                            p->chat_msg[sizeof(p->chat_msg) - 1] = '\0';
                            sanitize_pipe(p->chat_msg);
                            p->chat_time = GetTickCount();
                        } else if (buf[0] == PKT_SKIN_DEFAULT) {
                            p->has_custom_skin = 0;
                            p->skin_dir[0] = '\0';
                            p->skin_rev++;
                        } else if (buf[0] == PKT_SKIN_DATA) {
                            handle_received_skin(p, buf, got);
                        } else if (buf[0] == PKT_EVENT && got >= 2) {
                            char ev_full[256];
                            snprintf(ev_full, sizeof(ev_full), "%llu|%s",
                                     (unsigned long long)sender, (const char*)(buf + 1));
                            push_event(ev_full);
                        }
                    }
                }
                free(buf);
            }
        }
    }

    int active_peers = 0;
    for (int i = 0; i < MAX_PEERS; i++) {
        if (g_peers[i].active) active_peers++;
    }
    return (double)active_peers;
}

__declspec(dllexport) const char* __cdecl mp_get_peer(double idx_d) {
    int want = (int)idx_d;
    int cur = 0;
    DWORD now = GetTickCount();
    for (int i = 0; i < MAX_PEERS; i++) {
        if (!g_peers[i].active) continue;
        if (cur == want) {
            PeerInfo* p = &g_peers[i];
            int chat_age_ms = (p->chat_msg[0] && now >= p->chat_time) ? (int)(now - p->chat_time) : 999999;
            if (chat_age_ms > 6000) p->chat_msg[0] = '\0';
            snprintf(g_ret_buf, sizeof(g_ret_buf),
                     "%llu|%s|%d|%.1f|%.1f|%d|%.2f|%d|%d|%d|%d|%d|%d|%s|%s|%d",
                     (unsigned long long)p->steam_id,
                     p->name,
                     p->room_id,
                     p->x, p->y,
                     p->facing,
                     p->frame,
                     p->in_battle,
                     p->hp, p->maxhp, p->lv,
                     p->soul_id,
                     p->skin_rev,
                     p->has_custom_skin ? p->skin_dir : "",
                     p->chat_msg,
                     chat_age_ms);
            return g_ret_buf;
        }
        cur++;
    }
    return "";
}

/* ============================================================================
 * In-Game Bug Reporter (File Picker + Async HTTPS Multipart Mailer)
 * Sends bug report + up to 3 file attachments directly to 4hesap677@gmail.com
 * via FormSubmit.co using WinHTTP (dynamically loaded, works on Windows & Proton)
 * ============================================================================ */

#ifndef OFN_FILEMUSTEXIST
#define OFN_FILEMUSTEXIST  0x00001000
#define OFN_PATHMUSTEXIST  0x00000800
#define OFN_NOCHANGEDIR    0x00000008
#define OFN_EXPLORER       0x00080000
#endif

typedef struct {
    DWORD         lStructSize;
    HWND          hwndOwner;
    HINSTANCE     hInstance;
    LPCWSTR       lpstrFilter;
    LPWSTR        lpstrCustomFilter;
    DWORD         nMaxCustFilter;
    DWORD         nFilterIndex;
    LPWSTR        lpstrFile;
    DWORD         nMaxFile;
    LPWSTR        lpstrFileTitle;
    DWORD         nMaxFileTitle;
    LPCWSTR       lpstrInitialDir;
    LPCWSTR       lpstrTitle;
    DWORD         Flags;
    WORD          nFileOffset;
    WORD          nFileExtension;
    LPCWSTR       lpstrDefExt;
    LPARAM        lCustData;
    void*         lpfnHook;
    LPCWSTR       lpTemplateName;
    void*         pvReserved;
    DWORD         dwReserved;
    DWORD         FlagsEx;
} UT_OPENFILENAMEW;

typedef BOOL (WINAPI *fn_GetOpenFileNameW)(UT_OPENFILENAMEW*);

typedef LPVOID HINTERNET_UT;
typedef WORD   INTERNET_PORT_UT;

#define UT_WINHTTP_ACCESS_TYPE_DEFAULT_PROXY 0
#define UT_WINHTTP_FLAG_SECURE               0x00800000
#define UT_WINHTTP_ADDREQ_FLAG_ADD           0x20000000
#define UT_WINHTTP_ADDREQ_FLAG_REPLACE       0x80000000
#define UT_WINHTTP_QUERY_STATUS_CODE         19
#define UT_WINHTTP_QUERY_LOCATION            33
#define UT_WINHTTP_QUERY_FLAG_NUMBER         0x20000000
#define UT_WINHTTP_OPTION_REDIRECT_POLICY    88
#define UT_WINHTTP_REDIRECT_NEVER            0

typedef HINTERNET_UT (WINAPI *fn_WinHttpOpen)(LPCWSTR, DWORD, LPCWSTR, LPCWSTR, DWORD);
typedef HINTERNET_UT (WINAPI *fn_WinHttpConnect)(HINTERNET_UT, LPCWSTR, INTERNET_PORT_UT, DWORD);
typedef HINTERNET_UT (WINAPI *fn_WinHttpOpenRequest)(HINTERNET_UT, LPCWSTR, LPCWSTR, LPCWSTR, LPCWSTR, LPCWSTR*, DWORD);
typedef BOOL (WINAPI *fn_WinHttpSetTimeouts)(HINTERNET_UT, int, int, int, int);
typedef BOOL (WINAPI *fn_WinHttpSetOption)(HINTERNET_UT, DWORD, LPVOID, DWORD);
typedef BOOL (WINAPI *fn_WinHttpAddRequestHeaders)(HINTERNET_UT, LPCWSTR, DWORD, DWORD);
typedef BOOL (WINAPI *fn_WinHttpSendRequest)(HINTERNET_UT, LPCWSTR, DWORD, LPVOID, DWORD, DWORD, DWORD_PTR);
typedef BOOL (WINAPI *fn_WinHttpWriteData)(HINTERNET_UT, LPCVOID, DWORD, LPDWORD);
typedef BOOL (WINAPI *fn_WinHttpReceiveResponse)(HINTERNET_UT, LPVOID);
typedef BOOL (WINAPI *fn_WinHttpQueryHeaders)(HINTERNET_UT, DWORD, LPCWSTR, LPVOID, LPDWORD, LPDWORD);
typedef BOOL (WINAPI *fn_WinHttpQueryDataAvailable)(HINTERNET_UT, LPDWORD);
typedef BOOL (WINAPI *fn_WinHttpReadData)(HINTERNET_UT, LPVOID, DWORD, LPDWORD);
typedef BOOL (WINAPI *fn_WinHttpCloseHandle)(HINTERNET_UT);

typedef struct {
    char sender[128];
    char where_txt[384];
    char desc_txt[1024];
    char files_pipe[2048];
} BugReportJob;

static volatile LONG g_bug_state = 0; /* 0=IDLE, 1=SENDING, 2=DONE */
static char g_bug_result[512] = "";
static char g_bug_pick_buf[1024] = "";

typedef struct {
    uint8* data;
    size_t len;
    size_t cap;
} ByteBuf;

static int bbuf_append(ByteBuf* b, const void* src, size_t n) {
    if (n == 0) return 1;
    if (b->len + n > b->cap) {
        size_t ncap = b->cap ? b->cap * 2 : 8192;
        while (ncap < b->len + n) ncap *= 2;
        uint8* nd = (uint8*)realloc(b->data, ncap);
        if (!nd) return 0;
        b->data = nd;
        b->cap = ncap;
    }
    memcpy(b->data + b->len, src, n);
    b->len += n;
    return 1;
}

static int bbuf_str(ByteBuf* b, const char* s) {
    return bbuf_append(b, s, strlen(s));
}

static const char* guess_mime(const char* fname) {
    const char* dot = strrchr(fname, '.');
    if (!dot) return "application/octet-stream";
    char ext[16];
    size_t i = 0;
    for (; dot[i] && i < sizeof(ext) - 1; i++) ext[i] = (char)tolower((unsigned char)dot[i]);
    ext[i] = '\0';
    if (strcmp(ext, ".png") == 0) return "image/png";
    if (strcmp(ext, ".jpg") == 0 || strcmp(ext, ".jpeg") == 0) return "image/jpeg";
    if (strcmp(ext, ".gif") == 0) return "image/gif";
    if (strcmp(ext, ".webp") == 0) return "image/webp";
    if (strcmp(ext, ".txt") == 0 || strcmp(ext, ".log") == 0 || strcmp(ext, ".ini") == 0) return "text/plain; charset=utf-8";
    if (strcmp(ext, ".zip") == 0) return "application/zip";
    return "application/octet-stream";
}

static int str_icontains(const char* hay, const char* needle) {
    if (!hay || !needle || !needle[0]) return 0;
    size_t nlen = strlen(needle);
    for (const char* p = hay; *p; p++) {
        size_t i = 0;
        while (i < nlen && p[i] && tolower((unsigned char)p[i]) == tolower((unsigned char)needle[i])) i++;
        if (i == nlen) return 1;
    }
    return 0;
}

static int bbuf_add_field(ByteBuf* b, const char* boundary, const char* name, const char* val) {
    char hdr[256];
    snprintf(hdr, sizeof(hdr),
             "--%s\r\nContent-Disposition: form-data; name=\"%s\"\r\n\r\n",
             boundary, name);
    if (!bbuf_str(b, hdr)) return 0;
    if (!bbuf_str(b, val ? val : "")) return 0;
    return bbuf_str(b, "\r\n");
}

static DWORD WINAPI bug_send_thread(LPVOID param) {
    BugReportJob* job = (BugReportJob*)param;
    const char* boundary = "----UTPlusBugBoundary93847";
    ByteBuf body = {0, 0, 0};
    HMODULE hWinHttp = NULL;
    HINTERNET_UT hSess = NULL, hConn = NULL, hReq = NULL;
    char res_msg[512];
    snprintf(res_msg, sizeof(res_msg), "ERR|Gonderim baslatilamadi.");

    if (!bbuf_add_field(&body, boundary, "_captcha", "false") ||
        !bbuf_add_field(&body, boundary, "_template", "table") ||
        !bbuf_add_field(&body, boundary, "_subject", "[UNDERTALE TR PLUS v3.0] Hata / Oneri Bildirimi") ||
        !bbuf_add_field(&body, boundary, "Gonderen", job->sender[0] ? job->sender : "Anonim Oyuncu") ||
        !bbuf_add_field(&body, boundary, "Konu_ve_Nerede", job->where_txt[0] ? job->where_txt : "-") ||
        !bbuf_add_field(&body, boundary, "Aciklama_ve_Oneri", job->desc_txt[0] ? job->desc_txt : "-")) {
        snprintf(res_msg, sizeof(res_msg), "ERR|Bellek yetersiz.");
        goto cleanup;
    }

    /* Attach up to 3 files (total <= 9 MB for FormSubmit 10 MB limit) */
    if (job->files_pipe[0]) {
        char copy[2048];
        strncpy(copy, job->files_pipe, sizeof(copy) - 1);
        copy[sizeof(copy) - 1] = '\0';
        size_t total_file_bytes = 0;
        int fidx = 0;
        char* p = copy;
        while (*p && fidx < 3) {
            char* bar = strchr(p, '|');
            if (bar) *bar = '\0';
            if (*p) {
                wchar_t wpath[MAX_PATH * 2];
                to_wide(p, wpath, MAX_PATH * 2);
                FILE* f = _wfopen(wpath, L"rb");
                if (f) {
                    fseek(f, 0, SEEK_END);
                    long fsz = ftell(f);
                    fseek(f, 0, SEEK_SET);
                    if (fsz > 0 && (total_file_bytes + (size_t)fsz) <= (9u * 1024u * 1024u)) {
                        uint8* fdata = (uint8*)malloc((size_t)fsz);
                        if (fdata) {
                            size_t got = fread(fdata, 1, (size_t)fsz, f);
                            if (got > 0) {
                                const char* base = strrchr(p, '\\');
                                const char* base2 = strrchr(p, '/');
                                if (base2 && (!base || base2 > base)) base = base2;
                                const char* fname = base ? (base + 1) : p;
                                char clean_name[128];
                                size_t ci = 0;
                                for (size_t k = 0; fname[k] && ci < sizeof(clean_name) - 1; k++) {
                                    unsigned char ch = (unsigned char)fname[k];
                                    if (ch == '"' || ch == '\r' || ch == '\n') continue;
                                    clean_name[ci++] = (char)ch;
                                }
                                clean_name[ci] = '\0';
                                if (!clean_name[0]) strcpy(clean_name, "dosya.bin");

                                char field_name[32];
                                if (fidx == 0) strcpy(field_name, "attachment");
                                else snprintf(field_name, sizeof(field_name), "attachment%d", fidx + 1);

                                char fhdr[512];
                                snprintf(fhdr, sizeof(fhdr),
                                         "--%s\r\nContent-Disposition: form-data; name=\"%s\"; filename=\"%s\"\r\nContent-Type: %s\r\n\r\n",
                                         boundary, field_name, clean_name, guess_mime(clean_name));
                                bbuf_str(&body, fhdr);
                                bbuf_append(&body, fdata, got);
                                bbuf_str(&body, "\r\n");
                                total_file_bytes += got;
                                fidx++;
                            }
                            free(fdata);
                        }
                    } else if (fsz > 0) {
                        fclose(f);
                        snprintf(res_msg, sizeof(res_msg), "ERR|Eklenen dosyalar 9 MB sinirini asiyor!");
                        goto cleanup;
                    }
                    fclose(f);
                }
            }
            if (!bar) break;
            p = bar + 1;
        }
    }

    {
        char end_b[96];
        snprintf(end_b, sizeof(end_b), "--%s--\r\n", boundary);
        bbuf_str(&body, end_b);
    }

    hWinHttp = LoadLibraryA("winhttp.dll");
    if (!hWinHttp) {
        snprintf(res_msg, sizeof(res_msg), "ERR|winhttp.dll yuklenemedi!");
        goto cleanup;
    }

    fn_WinHttpOpen pOpen = (fn_WinHttpOpen)GetProcAddress(hWinHttp, "WinHttpOpen");
    fn_WinHttpConnect pConn = (fn_WinHttpConnect)GetProcAddress(hWinHttp, "WinHttpConnect");
    fn_WinHttpOpenRequest pOpenReq = (fn_WinHttpOpenRequest)GetProcAddress(hWinHttp, "WinHttpOpenRequest");
    fn_WinHttpSetTimeouts pTimeouts = (fn_WinHttpSetTimeouts)GetProcAddress(hWinHttp, "WinHttpSetTimeouts");
    fn_WinHttpSetOption pSetOpt = (fn_WinHttpSetOption)GetProcAddress(hWinHttp, "WinHttpSetOption");
    fn_WinHttpAddRequestHeaders pAddHdr = (fn_WinHttpAddRequestHeaders)GetProcAddress(hWinHttp, "WinHttpAddRequestHeaders");
    fn_WinHttpSendRequest pSend = (fn_WinHttpSendRequest)GetProcAddress(hWinHttp, "WinHttpSendRequest");
    fn_WinHttpWriteData pWrite = (fn_WinHttpWriteData)GetProcAddress(hWinHttp, "WinHttpWriteData");
    fn_WinHttpReceiveResponse pRecv = (fn_WinHttpReceiveResponse)GetProcAddress(hWinHttp, "WinHttpReceiveResponse");
    fn_WinHttpQueryHeaders pQHdr = (fn_WinHttpQueryHeaders)GetProcAddress(hWinHttp, "WinHttpQueryHeaders");
    fn_WinHttpQueryDataAvailable pQAvail = (fn_WinHttpQueryDataAvailable)GetProcAddress(hWinHttp, "WinHttpQueryDataAvailable");
    fn_WinHttpReadData pRead = (fn_WinHttpReadData)GetProcAddress(hWinHttp, "WinHttpReadData");
    fn_WinHttpCloseHandle pClose = (fn_WinHttpCloseHandle)GetProcAddress(hWinHttp, "WinHttpCloseHandle");

    if (!pOpen || !pConn || !pOpenReq || !pAddHdr || !pSend || !pWrite || !pRecv || !pQHdr || !pClose) {
        snprintf(res_msg, sizeof(res_msg), "ERR|WinHTTP API eksik!");
        goto cleanup;
    }

    hSess = pOpen(L"Mozilla/5.0 (Windows NT 10.0; Win64; x64) UndertaleTurkcePlus/3.0", UT_WINHTTP_ACCESS_TYPE_DEFAULT_PROXY, NULL, NULL, 0);
    if (!hSess) {
        snprintf(res_msg, sizeof(res_msg), "ERR|Internet oturumu acilamadi (err %lu).", GetLastError());
        goto cleanup;
    }
    if (pTimeouts) pTimeouts(hSess, 10000, 15000, 45000, 90000);

    hConn = pConn(hSess, L"formsubmit.co", 443, 0);
    if (!hConn) {
        snprintf(res_msg, sizeof(res_msg), "ERR|Sunucuya baglanilamadi (err %lu).", GetLastError());
        goto cleanup;
    }

    hReq = pOpenReq(hConn, L"POST", L"/4hesap677@gmail.com", NULL, L"https://undertale-turkce-plus.local/", NULL, UT_WINHTTP_FLAG_SECURE);
    if (!hReq) {
        snprintf(res_msg, sizeof(res_msg), "ERR|HTTPS istegi olusturulamadi.");
        goto cleanup;
    }

    if (pSetOpt) {
        DWORD redir_pol = UT_WINHTTP_REDIRECT_NEVER;
        pSetOpt(hReq, UT_WINHTTP_OPTION_REDIRECT_POLICY, &redir_pol, sizeof(redir_pol));
    }

    pAddHdr(hReq, L"Content-Type: multipart/form-data; boundary=----UTPlusBugBoundary93847\r\n", (DWORD)-1, UT_WINHTTP_ADDREQ_FLAG_ADD | UT_WINHTTP_ADDREQ_FLAG_REPLACE);
    pAddHdr(hReq, L"Accept: application/json\r\n", (DWORD)-1, UT_WINHTTP_ADDREQ_FLAG_ADD | UT_WINHTTP_ADDREQ_FLAG_REPLACE);
    pAddHdr(hReq, L"Origin: https://undertale-turkce-plus.local\r\n", (DWORD)-1, UT_WINHTTP_ADDREQ_FLAG_ADD | UT_WINHTTP_ADDREQ_FLAG_REPLACE);
    pAddHdr(hReq, L"Referer: https://undertale-turkce-plus.local/\r\n", (DWORD)-1, UT_WINHTTP_ADDREQ_FLAG_ADD | UT_WINHTTP_ADDREQ_FLAG_REPLACE);

    if (!pSend(hReq, NULL, 0, NULL, 0, (DWORD)body.len, 0)) {
        snprintf(res_msg, sizeof(res_msg), "ERR|Baglanti hatasi (err %lu). Internetini kontrol et.", GetLastError());
        goto cleanup;
    }

    {
        size_t sent = 0;
        while (sent < body.len) {
            DWORD chunk = (body.len - sent > 65536) ? 65536 : (DWORD)(body.len - sent);
            DWORD written = 0;
            if (!pWrite(hReq, body.data + sent, chunk, &written) || written == 0) {
                snprintf(res_msg, sizeof(res_msg), "ERR|Veri gonderimi kesildi.");
                goto cleanup;
            }
            sent += written;
        }
    }

    if (!pRecv(hReq, NULL)) {
        DWORD rerr = GetLastError();
        if (rerr == 10060 || rerr == 12002) {
            snprintf(res_msg, sizeof(res_msg), "OK|Mail gonderildi!");
        } else {
            snprintf(res_msg, sizeof(res_msg), "ERR|Sunucu yanit vermedi (err %lu).", (unsigned long)rerr);
        }
        goto cleanup;
    }

    {
        DWORD status = 0;
        DWORD slen = sizeof(status);
        pQHdr(hReq, UT_WINHTTP_QUERY_STATUS_CODE | UT_WINHTTP_QUERY_FLAG_NUMBER, NULL, &status, &slen, NULL);

        wchar_t wloc[512];
        DWORD llen = sizeof(wloc);
        wloc[0] = 0;
        char loc_u8[512];
        loc_u8[0] = '\0';
        if (pQHdr(hReq, UT_WINHTTP_QUERY_LOCATION, NULL, wloc, &llen, NULL) && wloc[0]) {
            WideCharToMultiByte(CP_UTF8, 0, wloc, -1, loc_u8, sizeof(loc_u8), NULL, NULL);
        }

        char resp[4096];
        size_t rlen = 0;
        resp[0] = '\0';
        if (pQAvail && pRead) {
            DWORD avail = 0;
            while (pQAvail(hReq, &avail) && avail > 0 && rlen < sizeof(resp) - 1) {
                DWORD to_read = (avail > sizeof(resp) - 1 - rlen) ? (DWORD)(sizeof(resp) - 1 - rlen) : avail;
                DWORD got = 0;
                if (!pRead(hReq, resp + rlen, to_read, &got) || got == 0) break;
                rlen += got;
                resp[rlen] = '\0';
            }
        }

        if (g_cache_root[0]) {
            char logp[MAX_PATH * 2];
            snprintf(logp, sizeof(logp), "%s\\bug_last_http.txt", g_cache_root);
            wchar_t wlogp[MAX_PATH * 2];
            to_wide(logp, wlogp, MAX_PATH * 2);
            FILE* lf = _wfopen(wlogp, L"wb");
            if (lf) {
                fprintf(lf, "STATUS=%lu\nLOC=%s\nBODY=%.600s\n", (unsigned long)status, loc_u8, resp);
                fclose(lf);
            }
        }

        if (status >= 200 && status < 300) {
            if (str_icontains(resp, "\"success\":\"false\"") || str_icontains(resp, "\"success\":false") ||
                str_icontains(resp, "Make sure you open") || str_icontains(resp, "unable to submit")) {
                snprintf(res_msg, sizeof(res_msg), "ERR|Gonderim reddedildi! Tekrar dene veya e-postayi kopyala.");
            } else if (str_icontains(resp, "activate") || str_icontains(resp, "confirm")) {
                snprintf(res_msg, sizeof(res_msg), "OK_ACTIVATE|Onay gerekli! Maildeki linke 1 kez tikla.");
            } else {
                snprintf(res_msg, sizeof(res_msg), "OK|Mail gonderildi!");
            }
        } else if (status >= 300 && status < 400) {
            if (str_icontains(loc_u8, "thank") || str_icontains(loc_u8, "undertale-turkce-plus.local")) {
                snprintf(res_msg, sizeof(res_msg), "OK|Mail gonderildi!");
            } else {
                snprintf(res_msg, sizeof(res_msg), "ERR|Sunucu yonlendirdi (HTTP %lu). Tekrar dene.", (unsigned long)status);
            }
        } else {
            snprintf(res_msg, sizeof(res_msg), "ERR|Sunucu hatasi (HTTP %lu). Tekrar dene.", (unsigned long)status);
        }
    }

cleanup:
    if (hReq && hWinHttp) {
        fn_WinHttpCloseHandle pClose = (fn_WinHttpCloseHandle)GetProcAddress(hWinHttp, "WinHttpCloseHandle");
        if (pClose) pClose(hReq);
    }
    if (hConn && hWinHttp) {
        fn_WinHttpCloseHandle pClose = (fn_WinHttpCloseHandle)GetProcAddress(hWinHttp, "WinHttpCloseHandle");
        if (pClose) pClose(hConn);
    }
    if (hSess && hWinHttp) {
        fn_WinHttpCloseHandle pClose = (fn_WinHttpCloseHandle)GetProcAddress(hWinHttp, "WinHttpCloseHandle");
        if (pClose) pClose(hSess);
    }
    if (hWinHttp) FreeLibrary(hWinHttp);
    free(body.data);
    free(job);

    strncpy(g_bug_result, res_msg, sizeof(g_bug_result) - 1);
    g_bug_result[sizeof(g_bug_result) - 1] = '\0';
    InterlockedExchange(&g_bug_state, 2);
    return 0;
}

__declspec(dllexport) const char* __cdecl mp_bug_pick_file(void) {
    g_bug_pick_buf[0] = '\0';
    HMODULE hCom = LoadLibraryA("comdlg32.dll");
    if (!hCom) return "";
    fn_GetOpenFileNameW pOFN = (fn_GetOpenFileNameW)GetProcAddress(hCom, "GetOpenFileNameW");
    if (!pOFN) { FreeLibrary(hCom); return ""; }

    wchar_t saved_cwd[MAX_PATH * 2];
    DWORD cwd_len = GetCurrentDirectoryW(MAX_PATH * 2, saved_cwd);

    wchar_t file_buf[MAX_PATH * 2];
    file_buf[0] = L'\0';
    UT_OPENFILENAMEW ofn;
    memset(&ofn, 0, sizeof(ofn));
    ofn.lStructSize = sizeof(ofn);
    ofn.hwndOwner = GetActiveWindow();
    ofn.lpstrFilter =
        L"Resim / Kayit / Metin (*.png;*.jpg;*.txt;*.log;*.ini;*.zip)\0*.png;*.jpg;*.jpeg;*.gif;*.txt;*.log;*.ini;*.zip\0"
        L"Tum Dosyalar (*.*)\0*.*\0\0";
    ofn.nFilterIndex = 1;
    ofn.lpstrFile = file_buf;
    ofn.nMaxFile = MAX_PATH * 2;
    ofn.lpstrTitle = L"Hata Bildirimi Icin Dosya Sec";
    ofn.Flags = OFN_FILEMUSTEXIST | OFN_PATHMUSTEXIST | OFN_NOCHANGEDIR | OFN_EXPLORER;

    if (pOFN(&ofn) && file_buf[0]) {
        WideCharToMultiByte(CP_UTF8, 0, file_buf, -1, g_bug_pick_buf, sizeof(g_bug_pick_buf), NULL, NULL);
    }

    if (cwd_len > 0 && cwd_len < MAX_PATH * 2) {
        SetCurrentDirectoryW(saved_cwd);
    }
    FreeLibrary(hCom);
    return g_bug_pick_buf;
}

__declspec(dllexport) double __cdecl mp_bug_send(const char* sender, const char* where_txt, const char* desc_txt, const char* files_pipe) {
    if (InterlockedCompareExchange(&g_bug_state, 1, 0) != 0) {
        if (InterlockedCompareExchange(&g_bug_state, 1, 2) != 2) {
            return 0.0; /* Already sending */
        }
    }
    BugReportJob* job = (BugReportJob*)calloc(1, sizeof(BugReportJob));
    if (!job) {
        InterlockedExchange(&g_bug_state, 0);
        return 0.0;
    }
    if (sender) strncpy(job->sender, sender, sizeof(job->sender) - 1);
    if (where_txt) strncpy(job->where_txt, where_txt, sizeof(job->where_txt) - 1);
    if (desc_txt) strncpy(job->desc_txt, desc_txt, sizeof(job->desc_txt) - 1);
    if (files_pipe) strncpy(job->files_pipe, files_pipe, sizeof(job->files_pipe) - 1);

    g_bug_result[0] = '\0';
    HANDLE th = CreateThread(NULL, 0, bug_send_thread, job, 0, NULL);
    if (!th) {
        free(job);
        InterlockedExchange(&g_bug_state, 0);
        return 0.0;
    }
    CloseHandle(th);
    return 1.0;
}

__declspec(dllexport) const char* __cdecl mp_bug_poll(void) {
    LONG st = InterlockedCompareExchange(&g_bug_state, 0, 0);
    if (st == 0) return "IDLE";
    if (st == 1) return "SENDING";
    return g_bug_result;
}

__declspec(dllexport) double __cdecl mp_bug_reset(void) {
    LONG st = InterlockedCompareExchange(&g_bug_state, 0, 0);
    if (st == 2) {
        g_bug_result[0] = '\0';
        InterlockedExchange(&g_bug_state, 0);
    }
    return 1.0;
}

/* ============================================================================
 * GitHub Releases Full Auto-Updater (Async Check + Stream Download + In-Proc Patch)
 * Repository: HatredTR/-undertale-turkce-plus (follows GitHub redirects if renamed)
 * ============================================================================ */

#define UT_UPD_REPO_DEFAULT "HatredTR/-undertale-turkce-plus"
#define UT_WINHTTP_QUERY_CONTENT_LENGTH 5
#define UT_WINHTTP_REDIRECT_ALWAYS      2

static volatile LONG g_upd_busy = 0; /* 0=idle, 1=checking, 2=updating */
static volatile LONG g_upd_pct = 0;
static char g_upd_status[1536] = "IDLE";
static char g_upd_tag[64] = "";
static char g_upd_html_url[512] = "https://github.com/HatredTR/-undertale-turkce-plus/releases";
static char g_upd_notes[384] = "";
static char g_upd_xdelta_url[512] = "";
static char g_upd_mpdll_url[512] = "";
static char g_upd_skindll_url[512] = "";
static char g_upd_cur_ver[32] = "v3.0";
static char g_upd_game_dir[MAX_PATH * 2] = "";

static void parse_semver(const char* s, int* maj, int* minv, int* pat) {
    *maj = 0; *minv = 0; *pat = 0;
    if (!s) return;
    while (*s && !isdigit((unsigned char)*s)) s++;
    *maj = atoi(s);
    const char* d1 = strchr(s, '.');
    if (d1) {
        *minv = atoi(d1 + 1);
        const char* d2 = strchr(d1 + 1, '.');
        if (d2) *pat = atoi(d2 + 1);
    }
}

static int is_version_newer(const char* remote_v, const char* local_v) {
    int rmaj, rmin, rpat, lmaj, lmin, lpat;
    parse_semver(remote_v, &rmaj, &rmin, &rpat);
    parse_semver(local_v, &lmaj, &lmin, &lpat);
    if (rmaj != lmaj) return rmaj > lmaj;
    if (rmin != lmin) return rmin > lmin;
    return rpat > lpat;
}

static int json_extract_str(const char* json, const char* key, char* out, size_t out_sz) {
    out[0] = '\0';
    if (!json || !key) return 0;
    char pat[128];
    snprintf(pat, sizeof(pat), "\"%s\"", key);
    const char* p = strstr(json, pat);
    if (!p) return 0;
    p += strlen(pat);
    while (*p == ' ' || *p == '\t' || *p == '\r' || *p == '\n') p++;
    if (*p != ':') return 0;
    p++;
    while (*p == ' ' || *p == '\t' || *p == '\r' || *p == '\n') p++;
    if (*p != '"') return 0;
    p++;
    size_t oi = 0;
    while (*p && *p != '"' && oi < out_sz - 1) {
        if (*p == '\\' && p[1]) {
            p++;
            if (*p == 'n' || *p == 'r') {
                if (oi > 0 && out[oi - 1] != ' ') out[oi++] = ' ';
            } else if (*p == 't') {
                out[oi++] = ' ';
            } else if (*p == '"' || *p == '\\' || *p == '/') {
                out[oi++] = *p;
            }
            p++;
        } else {
            if (*p == '|') out[oi++] = '/';
            else out[oi++] = *p;
            p++;
        }
    }
    out[oi] = '\0';
    return oi > 0;
}

static int parse_https_url(const char* url, wchar_t* host_out, size_t host_cch, wchar_t* path_out, size_t path_cch) {
    host_out[0] = 0; path_out[0] = 0;
    if (!url) return 0;
    const char* p = url;
    if (strncmp(p, "https://", 8) == 0) p += 8;
    else if (strncmp(p, "http://", 7) == 0) p += 7;
    else return 0;
    const char* sl = strchr(p, '/');
    char host_u8[256];
    char path_u8[1024];
    if (sl) {
        size_t hl = (size_t)(sl - p);
        if (hl == 0 || hl >= sizeof(host_u8)) return 0;
        memcpy(host_u8, p, hl);
        host_u8[hl] = '\0';
        strncpy(path_u8, sl, sizeof(path_u8) - 1);
        path_u8[sizeof(path_u8) - 1] = '\0';
    } else {
        strncpy(host_u8, p, sizeof(host_u8) - 1);
        host_u8[sizeof(host_u8) - 1] = '\0';
        strcpy(path_u8, "/");
    }
    to_wide(host_u8, host_out, (int)host_cch);
    to_wide(path_u8, path_out, (int)path_cch);
    return host_out[0] != 0;
}

static int winhttp_get_to_buf(const char* url, char** out_buf, size_t* out_len, DWORD* out_status) {
    *out_buf = NULL; *out_len = 0; *out_status = 0;
    wchar_t whost[256], wpath[1024];
    if (!parse_https_url(url, whost, 256, wpath, 1024)) return 0;

    HMODULE hW = LoadLibraryA("winhttp.dll");
    if (!hW) return 0;
    fn_WinHttpOpen pOpen = (fn_WinHttpOpen)GetProcAddress(hW, "WinHttpOpen");
    fn_WinHttpConnect pConn = (fn_WinHttpConnect)GetProcAddress(hW, "WinHttpConnect");
    fn_WinHttpOpenRequest pOpenReq = (fn_WinHttpOpenRequest)GetProcAddress(hW, "WinHttpOpenRequest");
    fn_WinHttpSetTimeouts pTimeouts = (fn_WinHttpSetTimeouts)GetProcAddress(hW, "WinHttpSetTimeouts");
    fn_WinHttpSetOption pSetOpt = (fn_WinHttpSetOption)GetProcAddress(hW, "WinHttpSetOption");
    fn_WinHttpAddRequestHeaders pAddHdr = (fn_WinHttpAddRequestHeaders)GetProcAddress(hW, "WinHttpAddRequestHeaders");
    fn_WinHttpSendRequest pSend = (fn_WinHttpSendRequest)GetProcAddress(hW, "WinHttpSendRequest");
    fn_WinHttpReceiveResponse pRecv = (fn_WinHttpReceiveResponse)GetProcAddress(hW, "WinHttpReceiveResponse");
    fn_WinHttpQueryHeaders pQHdr = (fn_WinHttpQueryHeaders)GetProcAddress(hW, "WinHttpQueryHeaders");
    fn_WinHttpQueryDataAvailable pQAvail = (fn_WinHttpQueryDataAvailable)GetProcAddress(hW, "WinHttpQueryDataAvailable");
    fn_WinHttpReadData pRead = (fn_WinHttpReadData)GetProcAddress(hW, "WinHttpReadData");
    fn_WinHttpCloseHandle pClose = (fn_WinHttpCloseHandle)GetProcAddress(hW, "WinHttpCloseHandle");
    if (!pOpen || !pConn || !pOpenReq || !pSend || !pRecv || !pQHdr || !pQAvail || !pRead || !pClose) {
        FreeLibrary(hW); return 0;
    }

    int ok = 0;
    HINTERNET_UT hSess = pOpen(L"UndertaleTurkcePlus-Updater/3.0", UT_WINHTTP_ACCESS_TYPE_DEFAULT_PROXY, NULL, NULL, 0);
    HINTERNET_UT hConn = NULL, hReq = NULL;
    ByteBuf b = {0, 0, 0};

    if (!hSess) goto done;
    if (pTimeouts) pTimeouts(hSess, 8000, 10000, 15000, 20000);
    hConn = pConn(hSess, whost, 443, 0);
    if (!hConn) goto done;
    hReq = pOpenReq(hConn, L"GET", wpath, NULL, NULL, NULL, UT_WINHTTP_FLAG_SECURE);
    if (!hReq) goto done;
    if (pSetOpt) {
        DWORD rp = UT_WINHTTP_REDIRECT_ALWAYS;
        pSetOpt(hReq, UT_WINHTTP_OPTION_REDIRECT_POLICY, &rp, sizeof(rp));
    }
    if (pAddHdr) {
        pAddHdr(hReq, L"Accept: application/vnd.github+json\r\n", (DWORD)-1, UT_WINHTTP_ADDREQ_FLAG_ADD);
    }
    if (!pSend(hReq, NULL, 0, NULL, 0, 0, 0)) goto done;
    if (!pRecv(hReq, NULL)) goto done;

    {
        DWORD st = 0, sl = sizeof(st);
        pQHdr(hReq, UT_WINHTTP_QUERY_STATUS_CODE | UT_WINHTTP_QUERY_FLAG_NUMBER, NULL, &st, &sl, NULL);
        *out_status = st;
        DWORD avail = 0;
        while (pQAvail(hReq, &avail) && avail > 0 && b.len < 262144) {
            uint8 tmp[8192];
            DWORD to_r = (avail > sizeof(tmp)) ? sizeof(tmp) : avail;
            DWORD got = 0;
            if (!pRead(hReq, tmp, to_r, &got) || got == 0) break;
            if (!bbuf_append(&b, tmp, got)) break;
        }
        uint8 z = 0;
        bbuf_append(&b, &z, 1);
        *out_buf = (char*)b.data;
        *out_len = b.len ? (b.len - 1) : 0;
        ok = 1;
    }

done:
    if (!ok) free(b.data);
    if (hReq) pClose(hReq);
    if (hConn) pClose(hConn);
    if (hSess) pClose(hSess);
    FreeLibrary(hW);
    return ok;
}

static int winhttp_download_file(const char* url, const wchar_t* dest_w, int pct_start, int pct_end, const char* stage_lbl) {
    wchar_t whost[256], wpath[1024];
    if (!parse_https_url(url, whost, 256, wpath, 1024)) return 0;

    HMODULE hW = LoadLibraryA("winhttp.dll");
    if (!hW) return 0;
    fn_WinHttpOpen pOpen = (fn_WinHttpOpen)GetProcAddress(hW, "WinHttpOpen");
    fn_WinHttpConnect pConn = (fn_WinHttpConnect)GetProcAddress(hW, "WinHttpConnect");
    fn_WinHttpOpenRequest pOpenReq = (fn_WinHttpOpenRequest)GetProcAddress(hW, "WinHttpOpenRequest");
    fn_WinHttpSetTimeouts pTimeouts = (fn_WinHttpSetTimeouts)GetProcAddress(hW, "WinHttpSetTimeouts");
    fn_WinHttpSetOption pSetOpt = (fn_WinHttpSetOption)GetProcAddress(hW, "WinHttpSetOption");
    fn_WinHttpSendRequest pSend = (fn_WinHttpSendRequest)GetProcAddress(hW, "WinHttpSendRequest");
    fn_WinHttpReceiveResponse pRecv = (fn_WinHttpReceiveResponse)GetProcAddress(hW, "WinHttpReceiveResponse");
    fn_WinHttpQueryHeaders pQHdr = (fn_WinHttpQueryHeaders)GetProcAddress(hW, "WinHttpQueryHeaders");
    fn_WinHttpQueryDataAvailable pQAvail = (fn_WinHttpQueryDataAvailable)GetProcAddress(hW, "WinHttpQueryDataAvailable");
    fn_WinHttpReadData pRead = (fn_WinHttpReadData)GetProcAddress(hW, "WinHttpReadData");
    fn_WinHttpCloseHandle pClose = (fn_WinHttpCloseHandle)GetProcAddress(hW, "WinHttpCloseHandle");
    if (!pOpen || !pConn || !pOpenReq || !pSend || !pRecv || !pQHdr || !pQAvail || !pRead || !pClose) {
        FreeLibrary(hW); return 0;
    }

    int ok = 0;
    HINTERNET_UT hSess = pOpen(L"UndertaleTurkcePlus-Updater/3.0", UT_WINHTTP_ACCESS_TYPE_DEFAULT_PROXY, NULL, NULL, 0);
    HINTERNET_UT hConn = NULL, hReq = NULL;
    FILE* f = NULL;

    if (!hSess) goto done;
    if (pTimeouts) pTimeouts(hSess, 10000, 15000, 30000, 60000);
    hConn = pConn(hSess, whost, 443, 0);
    if (!hConn) goto done;
    hReq = pOpenReq(hConn, L"GET", wpath, NULL, NULL, NULL, UT_WINHTTP_FLAG_SECURE);
    if (!hReq) goto done;
    if (pSetOpt) {
        DWORD rp = UT_WINHTTP_REDIRECT_ALWAYS;
        pSetOpt(hReq, UT_WINHTTP_OPTION_REDIRECT_POLICY, &rp, sizeof(rp));
    }
    if (!pSend(hReq, NULL, 0, NULL, 0, 0, 0)) goto done;
    if (!pRecv(hReq, NULL)) goto done;

    {
        DWORD st = 0, sl = sizeof(st);
        pQHdr(hReq, UT_WINHTTP_QUERY_STATUS_CODE | UT_WINHTTP_QUERY_FLAG_NUMBER, NULL, &st, &sl, NULL);
        if (st < 200 || st >= 300) goto done;

        DWORD total_len = 0, cl = sizeof(total_len);
        pQHdr(hReq, UT_WINHTTP_QUERY_CONTENT_LENGTH | UT_WINHTTP_QUERY_FLAG_NUMBER, NULL, &total_len, &cl, NULL);

        f = _wfopen(dest_w, L"wb");
        if (!f) goto done;

        uint8 buf[65536];
        size_t got_total = 0;
        DWORD avail = 0;
        while (pQAvail(hReq, &avail) && avail > 0) {
            DWORD to_r = (avail > sizeof(buf)) ? sizeof(buf) : avail;
            DWORD got = 0;
            if (!pRead(hReq, buf, to_r, &got) || got == 0) break;
            if (fwrite(buf, 1, got, f) != got) goto done;
            got_total += got;
            if (total_len > 0) {
                int p = pct_start + (int)(((double)got_total / (double)total_len) * (double)(pct_end - pct_start));
                if (p > pct_end) p = pct_end;
                InterlockedExchange(&g_upd_pct, p);
                snprintf(g_upd_status, sizeof(g_upd_status), "DL|%d|%s", p, stage_lbl);
            }
        }
        if (got_total > 0) ok = 1;
    }

done:
    if (f) fclose(f);
    if (!ok) DeleteFileW(dest_w);
    if (hReq) pClose(hReq);
    if (hConn) pClose(hConn);
    if (hSess) pClose(hSess);
    FreeLibrary(hW);
    return ok;
}

static DWORD WINAPI upd_check_thread(LPVOID param) {
    (void)param;
    char repo[128];
    strncpy(repo, UT_UPD_REPO_DEFAULT, sizeof(repo) - 1);
    repo[sizeof(repo) - 1] = '\0';

    /* Optional override via update_repo.txt beside DLL */
    if (g_self_mod) {
        wchar_t rp[MAX_PATH * 2];
        if (GetModuleFileNameW(g_self_mod, rp, MAX_PATH * 2) > 0) {
            wchar_t* sl = wcsrchr(rp, L'\\');
            if (!sl) sl = wcsrchr(rp, L'/');
            if (sl) {
                wcscpy(sl + 1, L"update_repo.txt");
                FILE* rf = _wfopen(rp, L"rb");
                if (rf) {
                    char line[128] = "";
                    if (fgets(line, sizeof(line), rf)) {
                        size_t n = strlen(line);
                        while (n > 0 && (line[n - 1] == '\r' || line[n - 1] == '\n' || line[n - 1] == ' ')) line[--n] = '\0';
                        if (strchr(line, '/')) {
                            strncpy(repo, line, sizeof(repo) - 1);
                            repo[sizeof(repo) - 1] = '\0';
                        }
                    }
                    fclose(rf);
                }
            }
        }
    }

    char api_url[256];
    snprintf(api_url, sizeof(api_url), "https://api.github.com/repos/%s/releases/latest", repo);
    snprintf(g_upd_html_url, sizeof(g_upd_html_url), "https://github.com/%s/releases", repo);

    char* json = NULL;
    size_t jlen = 0;
    DWORD status = 0;
    if (!winhttp_get_to_buf(api_url, &json, &jlen, &status)) {
        snprintf(g_upd_status, sizeof(g_upd_status), "ERR|GitHub sunucusuna baglanilamadi.");
        InterlockedExchange(&g_upd_busy, 0);
        return 0;
    }

    if (status == 404) {
        snprintf(g_upd_status, sizeof(g_upd_status), "NO_RELEASE");
        free(json);
        InterlockedExchange(&g_upd_busy, 0);
        return 0;
    }
    if (status < 200 || status >= 300 || !json) {
        snprintf(g_upd_status, sizeof(g_upd_status), "ERR|GitHub yanit hatasi (HTTP %lu).", (unsigned long)status);
        free(json);
        InterlockedExchange(&g_upd_busy, 0);
        return 0;
    }

    g_upd_tag[0] = '\0';
    g_upd_notes[0] = '\0';
    g_upd_xdelta_url[0] = '\0';
    g_upd_mpdll_url[0] = '\0';
    g_upd_skindll_url[0] = '\0';

    json_extract_str(json, "tag_name", g_upd_tag, sizeof(g_upd_tag));
    char hurl[512] = "";
    if (json_extract_str(json, "html_url", hurl, sizeof(hurl))) {
        strncpy(g_upd_html_url, hurl, sizeof(g_upd_html_url) - 1);
        g_upd_html_url[sizeof(g_upd_html_url) - 1] = '\0';
    }
    json_extract_str(json, "body", g_upd_notes, sizeof(g_upd_notes));
    if (strlen(g_upd_notes) > 160) {
        g_upd_notes[157] = '.'; g_upd_notes[158] = '.'; g_upd_notes[159] = '.'; g_upd_notes[160] = '\0';
    }

    /* Scan all browser_download_url entries in assets */
    const char* scan = json;
    while ((scan = strstr(scan, "\"browser_download_url\"")) != NULL) {
        char aurl[512] = "";
        if (json_extract_str(scan, "browser_download_url", aurl, sizeof(aurl))) {
            if (str_icontains(aurl, ".xdelta") && !g_upd_xdelta_url[0]) {
                strncpy(g_upd_xdelta_url, aurl, sizeof(g_upd_xdelta_url) - 1);
            } else if (str_icontains(aurl, "ut_steam_mp.dll") && !g_upd_mpdll_url[0]) {
                strncpy(g_upd_mpdll_url, aurl, sizeof(g_upd_mpdll_url) - 1);
            } else if (str_icontains(aurl, "ut_xdelta_skin.dll") && !g_upd_skindll_url[0]) {
                strncpy(g_upd_skindll_url, aurl, sizeof(g_upd_skindll_url) - 1);
            }
        }
        scan += 22;
    }

    free(json);

    if (!g_upd_tag[0]) {
        snprintf(g_upd_status, sizeof(g_upd_status), "NO_RELEASE");
    } else if (is_version_newer(g_upd_tag, g_upd_cur_ver)) {
        snprintf(g_upd_status, sizeof(g_upd_status), "UPDATE|%s|%s|%d",
                 g_upd_tag, g_upd_notes, g_upd_xdelta_url[0] ? 1 : 0);
    } else {
        snprintf(g_upd_status, sizeof(g_upd_status), "UP_TO_DATE|%s", g_upd_tag);
    }

    InterlockedExchange(&g_upd_busy, 0);
    return 0;
}

typedef const char* (__cdecl *fn_xd_apply_patch)(const char*, const char*, const char*);

static DWORD WINAPI upd_apply_thread(LPVOID param) {
    (void)param;
    char gdir[MAX_PATH * 2];
    strncpy(gdir, g_upd_game_dir, sizeof(gdir) - 1);
    gdir[sizeof(gdir) - 1] = '\0';
    size_t n = strlen(gdir);
    while (n > 0 && (gdir[n - 1] == '\\' || gdir[n - 1] == '/')) gdir[--n] = '\0';

    if (!gdir[0] && g_self_mod) {
        wchar_t selfw[MAX_PATH * 2];
        if (GetModuleFileNameW(g_self_mod, selfw, MAX_PATH * 2) > 0) {
            wchar_t* sl = wcsrchr(selfw, L'\\');
            if (!sl) sl = wcsrchr(selfw, L'/');
            if (sl) *sl = 0;
            WideCharToMultiByte(CP_UTF8, 0, selfw, -1, gdir, sizeof(gdir), NULL, NULL);
        }
    }

    if (!g_upd_xdelta_url[0]) {
        snprintf(g_upd_status, sizeof(g_upd_status), "ERR|Bu surumde .xdelta dosyasi yok! GitHub sayfasindan indir.");
        InterlockedExchange(&g_upd_busy, 0);
        return 0;
    }

    char backup_u8[MAX_PATH * 2];
    snprintf(backup_u8, sizeof(backup_u8), "%s\\data.win.yedek", gdir);
    wchar_t w_backup[MAX_PATH * 2];
    to_wide(backup_u8, w_backup, MAX_PATH * 2);
    DWORD ba = GetFileAttributesW(w_backup);
    if (ba == INVALID_FILE_ATTRIBUTES || (ba & FILE_ATTRIBUTE_DIRECTORY)) {
        snprintf(g_upd_status, sizeof(g_upd_status), "ERR|data.win.yedek bulunamadi! Ilk kurulumu ZIP ile yap.");
        InterlockedExchange(&g_upd_busy, 0);
        return 0;
    }

    char updir_u8[MAX_PATH * 2];
    snprintf(updir_u8, sizeof(updir_u8), "%s\\_ut_upd", gdir);
    wchar_t w_updir[MAX_PATH * 2];
    to_wide(updir_u8, w_updir, MAX_PATH * 2);
    ensure_dir_w(w_updir);

    char patch_u8[MAX_PATH * 2], newwin_u8[MAX_PATH * 2];
    snprintf(patch_u8, sizeof(patch_u8), "%s\\patch.xdelta", updir_u8);
    snprintf(newwin_u8, sizeof(newwin_u8), "%s\\data.win.new", updir_u8);
    wchar_t w_patch[MAX_PATH * 2], w_newwin[MAX_PATH * 2];
    to_wide(patch_u8, w_patch, MAX_PATH * 2);
    to_wide(newwin_u8, w_newwin, MAX_PATH * 2);

    InterlockedExchange(&g_upd_pct, 2);
    snprintf(g_upd_status, sizeof(g_upd_status), "DL|2|Yama indiriliyor...");
    if (!winhttp_download_file(g_upd_xdelta_url, w_patch, 2, 72, "Yama indiriliyor...")) {
        snprintf(g_upd_status, sizeof(g_upd_status), "ERR|Yama dosyasi indirilemedi! Internetini kontrol et.");
        InterlockedExchange(&g_upd_busy, 0);
        return 0;
    }

    if (g_upd_mpdll_url[0]) {
        wchar_t w_mp[MAX_PATH * 2];
        char mp_u8[MAX_PATH * 2];
        snprintf(mp_u8, sizeof(mp_u8), "%s\\ut_steam_mp.dll", updir_u8);
        to_wide(mp_u8, w_mp, MAX_PATH * 2);
        winhttp_download_file(g_upd_mpdll_url, w_mp, 73, 79, "Co-op DLL indiriliyor...");
    }
    if (g_upd_skindll_url[0]) {
        wchar_t w_sk[MAX_PATH * 2];
        char sk_u8[MAX_PATH * 2];
        snprintf(sk_u8, sizeof(sk_u8), "%s\\ut_xdelta_skin.dll", updir_u8);
        to_wide(sk_u8, w_sk, MAX_PATH * 2);
        winhttp_download_file(g_upd_skindll_url, w_sk, 80, 84, "Skin DLL indiriliyor...");
    }

    InterlockedExchange(&g_upd_pct, 86);
    snprintf(g_upd_status, sizeof(g_upd_status), "DL|86|Oyun dosyalari yamalanıyor...");

    char xdll_u8[MAX_PATH * 2];
    snprintf(xdll_u8, sizeof(xdll_u8), "%s\\ut_xdelta_skin.dll", gdir);
    wchar_t w_xdll[MAX_PATH * 2];
    to_wide(xdll_u8, w_xdll, MAX_PATH * 2);
    HMODULE hXd = LoadLibraryW(w_xdll);
    if (!hXd) hXd = LoadLibraryA("ut_xdelta_skin.dll");
    if (!hXd) {
        snprintf(g_upd_status, sizeof(g_upd_status), "ERR|ut_xdelta_skin.dll yuklenemedi!");
        InterlockedExchange(&g_upd_busy, 0);
        return 0;
    }
    fn_xd_apply_patch pApply = (fn_xd_apply_patch)GetProcAddress(hXd, "xd_apply_patch");
    if (!pApply) {
        FreeLibrary(hXd);
        snprintf(g_upd_status, sizeof(g_upd_status), "ERR|Eski ut_xdelta_skin.dll! Yeni surumu GitHub'dan indir.");
        InterlockedExchange(&g_upd_busy, 0);
        return 0;
    }
    const char* pres = pApply(backup_u8, patch_u8, newwin_u8);
    if (!pres || strncmp(pres, "OK", 2) != 0) {
        char emsg[256];
        strncpy(emsg, (pres && strncmp(pres, "ERR|", 4) == 0) ? (pres + 4) : "Yama uygulanamadi!", sizeof(emsg) - 1);
        emsg[sizeof(emsg) - 1] = '\0';
        FreeLibrary(hXd);
        snprintf(g_upd_status, sizeof(g_upd_status), "ERR|%s", emsg);
        InterlockedExchange(&g_upd_busy, 0);
        return 0;
    }
    FreeLibrary(hXd);

    /* Sanity check new data.win size (> 10 MB) */
    WIN32_FILE_ATTRIBUTE_DATA fad;
    if (!GetFileAttributesExW(w_newwin, GetFileExInfoStandard, &fad) || fad.nFileSizeLow < (10u * 1024u * 1024u)) {
        DeleteFileW(w_newwin);
        snprintf(g_upd_status, sizeof(g_upd_status), "ERR|Olusan data.win gecersiz! Islem iptal edildi.");
        InterlockedExchange(&g_upd_busy, 0);
        return 0;
    }

    InterlockedExchange(&g_upd_pct, 96);
    snprintf(g_upd_status, sizeof(g_upd_status), "DL|96|Guncelleme tamamlanıyor...");

    /* Write atomic swap & relaunch helper script */
    wchar_t w_bat[MAX_PATH * 2];
    swprintf(w_bat, MAX_PATH * 2, L"%ls\\apply_update.bat", w_updir);
    FILE* fb = _wfopen(w_bat, L"wb");
    if (!fb) {
        snprintf(g_upd_status, sizeof(g_upd_status), "ERR|Guncelleme betigi yazilamadi!");
        InterlockedExchange(&g_upd_busy, 0);
        return 0;
    }
    fprintf(fb,
            "@echo off\r\n"
            "ping -n 3 127.0.0.1 >nul\r\n"
            "if exist \"%%~dp0data.win.new\" move /y \"%%~dp0data.win.new\" \"%%~dp0..\\data.win\" >nul\r\n"
            "if exist \"%%~dp0ut_steam_mp.dll\" move /y \"%%~dp0ut_steam_mp.dll\" \"%%~dp0..\\ut_steam_mp.dll\" >nul\r\n"
            "if exist \"%%~dp0ut_xdelta_skin.dll\" move /y \"%%~dp0ut_xdelta_skin.dll\" \"%%~dp0..\\ut_xdelta_skin.dll\" >nul\r\n"
            "if exist \"%%~dp0patch.xdelta\" del /f /q \"%%~dp0patch.xdelta\" >nul\r\n"
            "cd /d \"%%~dp0..\"\r\n"
            "if exist \"%%~dp0..\\UNDERTALE.exe\" start \"\" /D \"%%~dp0..\" \"%%~dp0..\\UNDERTALE.exe\"\r\n"
            "exit\r\n");
    fclose(fb);

    wchar_t w_gdir[MAX_PATH * 2];
    to_wide(gdir, w_gdir, MAX_PATH * 2);
    wchar_t cmdline[MAX_PATH * 3];
    swprintf(cmdline, MAX_PATH * 3, L"cmd.exe /c \"%ls\"", w_bat);
    STARTUPINFOW si;
    PROCESS_INFORMATION pi;
    memset(&si, 0, sizeof(si));
    memset(&pi, 0, sizeof(pi));
    si.cb = sizeof(si);
    si.dwFlags = STARTF_USESHOWWINDOW;
    si.wShowWindow = SW_HIDE;
    if (CreateProcessW(NULL, cmdline, NULL, NULL, FALSE, CREATE_NO_WINDOW, NULL, w_gdir, &si, &pi)) {
        CloseHandle(pi.hThread);
        CloseHandle(pi.hProcess);
        InterlockedExchange(&g_upd_pct, 100);
        snprintf(g_upd_status, sizeof(g_upd_status), "READY_RESTART|%s", g_upd_tag);
    } else {
        snprintf(g_upd_status, sizeof(g_upd_status), "ERR|Yeniden baslatma betigi calistirilamadi!");
    }

    InterlockedExchange(&g_upd_busy, 0);
    return 0;
}

__declspec(dllexport) double __cdecl mp_upd_check(const char* cur_ver) {
    if (InterlockedCompareExchange(&g_upd_busy, 1, 0) != 0) return 0.0;
    if (cur_ver && cur_ver[0]) {
        strncpy(g_upd_cur_ver, cur_ver, sizeof(g_upd_cur_ver) - 1);
        g_upd_cur_ver[sizeof(g_upd_cur_ver) - 1] = '\0';
    }
    snprintf(g_upd_status, sizeof(g_upd_status), "CHECKING");
    HANDLE th = CreateThread(NULL, 0, upd_check_thread, NULL, 0, NULL);
    if (!th) {
        snprintf(g_upd_status, sizeof(g_upd_status), "ERR|Kontrol baslatilamadi.");
        InterlockedExchange(&g_upd_busy, 0);
        return 0.0;
    }
    CloseHandle(th);
    return 1.0;
}

__declspec(dllexport) const char* __cdecl mp_upd_poll(void) {
    return g_upd_status;
}

__declspec(dllexport) double __cdecl mp_upd_start(const char* game_dir) {
    if (InterlockedCompareExchange(&g_upd_busy, 2, 0) != 0) return 0.0;
    if (game_dir && game_dir[0]) {
        strncpy(g_upd_game_dir, game_dir, sizeof(g_upd_game_dir) - 1);
        g_upd_game_dir[sizeof(g_upd_game_dir) - 1] = '\0';
    } else {
        g_upd_game_dir[0] = '\0';
    }
    InterlockedExchange(&g_upd_pct, 0);
    snprintf(g_upd_status, sizeof(g_upd_status), "DL|0|Hazirlaniyor...");
    HANDLE th = CreateThread(NULL, 0, upd_apply_thread, NULL, 0, NULL);
    if (!th) {
        snprintf(g_upd_status, sizeof(g_upd_status), "ERR|Guncelleme baslatilamadi.");
        InterlockedExchange(&g_upd_busy, 0);
        return 0.0;
    }
    CloseHandle(th);
    return 1.0;
}

__declspec(dllexport) const char* __cdecl mp_upd_get_url(void) {
    return g_upd_html_url;
}
