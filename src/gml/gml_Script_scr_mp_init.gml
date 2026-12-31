scr_skin_init();
if (!variable_global_exists("mp_dll_ready"))
{
    global.mp_dll_ready = 0;
    global.mp_steam_ok = 0;
    global.mp_my_name = "";
    global.mp_state = 0;
    global.mp_lobby_id = "0";
    global.mp_lobby_max = 6;
    global.mp_lobby_type = 2;
    global.mp_lobby_locked = 0;
    global.mp_host_menu = 0;
    global.mp_host_sel = 0;
    global.mp_decider_mode = 0;
    global.mp_decider_sid = "";
    global.mp_decider_name = "";
    global.mp_decider_idx = 0;
    global.mp_act_btl_room = -1;
    global.mp_act_btl_bg = 0;
    global.mp_act_btl_target = 306;
    global.mp_act_btl_t = 0;
    global.mp_btl_is_boss = 0;
    global.mp_btl_need_cnt = 1;
    global.mp_btl_ready_cnt = 0;
    global.mp_btl_ready_sids = "|";
    global.mp_boss_wait_room = -1;
    global.mp_boss_wait_bg = 0;
    global.mp_boss_wait_target = 306;
    global.mp_boss_wait_t = 0;
    global.mp_host_in_game_sent = 0;
    global.mp_auto_join_host = 0;
    global.mp_auto_join_room = -1;
    global.mp_auto_join_x = 140;
    global.mp_auto_join_y = 140;
    global.mp_auto_join_lv = 1;
    global.mp_auto_join_mhp = 20;
    global.mp_sync_plot = -1;
    global.mp_sync_t = 0;
    global.mp_sync_fready = 0;
    global.mp_sync_prev_peers = 0;
    global.mp_dlg_lock_t = 0;
    global.mp_dlg_lock_room = -1;
    global.mp_dlg_locked_me = 0;
    global.mp_dlg_hb_t = 0;
    global.mp_dlg_was_open = 0;
    global.mp_is_host = 0;
    global.mp_member_cnt = 0;
    global.mp_status_msg = "";
    global.mp_peer_cnt = 0;
    global.mp_toast = "";
    global.mp_toast_t = 0;
    global.mp_chat_open = 0;
    global.mp_chat_str = "";
    global.mp_local_chat = "";
    global.mp_local_chat_t = 0;
    global.mp_btl_sync_state = 0;
    global.mp_btl_sync_bg = 0;
    global.mp_btl_sync_t = 0;
    global.mp_warp_pending = 0;
    global.mp_warp_room = -1;
    global.mp_warp_x = 0;
    global.mp_warp_y = 0;
}
if (!variable_global_exists("mp_v31_init"))
{
    global.mp_v31_init = 1;
    global.mp_lobby_max = 6;
    global.mp_lobby_type = 2;
    global.mp_lobby_locked = 0;
    global.mp_host_menu = 0;
    global.mp_host_sel = 0;
    global.mp_decider_mode = 0;
    global.mp_decider_sid = "";
    global.mp_decider_name = "";
    global.mp_decider_idx = 0;
    global.mp_act_btl_room = -1;
    global.mp_act_btl_bg = 0;
    global.mp_act_btl_target = 306;
    global.mp_act_btl_t = 0;
    global.mp_btl_is_boss = 0;
    global.mp_btl_need_cnt = 1;
    global.mp_btl_ready_cnt = 0;
    global.mp_btl_ready_sids = "|";
    global.mp_boss_wait_room = -1;
    global.mp_boss_wait_bg = 0;
    global.mp_boss_wait_target = 306;
    global.mp_boss_wait_t = 0;
    global.mp_host_in_game_sent = 0;
    global.mp_auto_join_host = 0;
    global.mp_auto_join_room = -1;
    global.mp_auto_join_x = 140;
    global.mp_auto_join_y = 140;
    global.mp_auto_join_lv = 1;
    global.mp_auto_join_mhp = 20;
    global.mp_sync_plot = -1;
    global.mp_sync_t = 0;
    global.mp_sync_fready = 0;
    global.mp_sync_prev_peers = 0;
    global.mp_sync_dump_idx = 512;
    global.mp_dlg_lock_t = 0;
    global.mp_dlg_lock_room = -1;
    global.mp_dlg_locked_me = 0;
    global.mp_dlg_hb_t = 0;
    global.mp_dlg_was_open = 0;
    global.mp_dlg_last_rm = -1;
    global.mp_auto_join_plot = -1;
    global.mp_prev_plot = 0;
    global.mp_recent_z_t = 0;
    global.mp_cs_grace_t = 0;
    global.mp_warp_face = 0;
    global.mp_warp_talk = 0;
}
if (!variable_global_exists("mp_bot_cnt"))
{
    global.mp_bot_cnt = 0;
    global.mp_bot_active = 0;
    global.mp_bot_move = 0;
    global.mp_bot_soul = 1;
    global.mp_bot_skin = 1;
    global.mp_bot_sync = 0;
    global.mp_bot_role = 0;
    global.mp_bot_chat = 1;
    global.mp_bot_t = 0;
    global.mp_bot_reply_t = 0;
    global.mp_bot_chat_msg = "";
    global.mp_bot_chat_timer = 0;
    global.mp_bot_last_rm = -1;
    global.mp_bot_anc_x = 160;
    global.mp_bot_anc_y = 140;
    global.mp_bot_tr_len = 0;
    for (var _bti = 0; _bti < 48; _bti += 1)
    {
        global.mp_bot_tx[_bti] = 0;
        global.mp_bot_ty[_bti] = 0;
        global.mp_bot_tfc[_bti] = 0;
        global.mp_bot_tfr[_bti] = 0;
    }
    for (var _bgi = 0; _bgi < 8; _bgi += 1)
    {
        global.mp_bot_wstr[_bgi] = 0;
        global.mp_bot_adef[_bgi] = 0;
        global.mp_bot_wid[_bgi] = 0;
    }
}
var _sep = "\";
if (string_pos("/", game_save_id) > 0 && string_pos("\", game_save_id) == 0)
{
    _sep = "/";
}
var _cdir = game_save_id + "skins" + _sep + "_mp_cache";
if (!directory_exists(_cdir))
{
    directory_create(_cdir);
}
if (global.mp_dll_ready == 1)
{
    if (global.mp_steam_ok == 0)
    {
        global.mp_steam_ok = external_call(global.mp_fn_init, _cdir);
        if (global.mp_steam_ok == 1)
        {
            global.mp_my_name = external_call(global.mp_fn_my_name);
            external_call(global.mp_fn_set_skin, global.skin_active_dir);
        }
    }
    return global.mp_steam_ok;
}
var _dp = working_directory + "ut_steam_mp.dll";
if (!file_exists(_dp))
{
    _dp = game_save_id + "ut_steam_mp.dll";
}
if (!file_exists(_dp))
{
    global.mp_dll_ready = -1;
    global.mp_steam_ok = 0;
    global.mp_status_msg = "ut_steam_mp.dll bulunamadi!";
    return 0;
}
global.mp_fn_init = external_define(_dp, "mp_init", dll_cdecl, ty_real, 1, ty_string);
if (global.mp_fn_init < 0)
{
    global.mp_dll_ready = -1;
    global.mp_steam_ok = 0;
    global.mp_status_msg = "ut_steam_mp.dll yuklenemedi!";
    return 0;
}
global.mp_fn_my_name = external_define(_dp, "mp_my_name", dll_cdecl, ty_string, 0);
global.mp_fn_create_lobby = external_define(_dp, "mp_create_lobby", dll_cdecl, ty_real, 1, ty_real);
global.mp_fn_create_lobby_ex = external_define(_dp, "mp_create_lobby_ex", dll_cdecl, ty_real, 3, ty_real, ty_real, ty_string);
global.mp_fn_get_lobby_max = external_define(_dp, "mp_get_lobby_max", dll_cdecl, ty_real, 0);
global.mp_fn_request_lobbies = external_define(_dp, "mp_request_lobbies", dll_cdecl, ty_real, 0);
global.mp_fn_get_lobbies_list = external_define(_dp, "mp_get_lobbies_list", dll_cdecl, ty_string, 0);
global.mp_fn_set_lobby_joinable = external_define(_dp, "mp_set_lobby_joinable", dll_cdecl, ty_real, 1, ty_real);
global.mp_fn_set_lobby_type = external_define(_dp, "mp_set_lobby_type", dll_cdecl, ty_real, 1, ty_real);
global.mp_fn_set_lobby_owner = external_define(_dp, "mp_set_lobby_owner", dll_cdecl, ty_real, 1, ty_string);
global.mp_fn_join_lobby = external_define(_dp, "mp_join_lobby", dll_cdecl, ty_real, 1, ty_string);
global.mp_fn_leave_lobby = external_define(_dp, "mp_leave_lobby", dll_cdecl, ty_real, 0);
global.mp_fn_open_invite = external_define(_dp, "mp_open_invite_overlay", dll_cdecl, ty_real, 0);
global.mp_fn_invite_friend = external_define(_dp, "mp_invite_friend", dll_cdecl, ty_real, 1, ty_string);
global.mp_fn_pending_invite = external_define(_dp, "mp_get_pending_invite", dll_cdecl, ty_string, 0);
global.mp_fn_get_state = external_define(_dp, "mp_get_state", dll_cdecl, ty_string, 0);
global.mp_fn_get_friends = external_define(_dp, "mp_get_friends_list", dll_cdecl, ty_string, 0);
global.mp_fn_set_skin = external_define(_dp, "mp_set_local_skin", dll_cdecl, ty_real, 1, ty_string);
global.mp_fn_send_state = external_define(_dp, "mp_send_state", dll_cdecl, ty_real, 1, ty_string);
global.mp_fn_send_chat = external_define(_dp, "mp_send_chat", dll_cdecl, ty_real, 1, ty_string);
global.mp_fn_poll = external_define(_dp, "mp_poll", dll_cdecl, ty_real, 0);
global.mp_fn_get_peer = external_define(_dp, "mp_get_peer", dll_cdecl, ty_string, 1, ty_real);
global.mp_fn_send_event = external_define(_dp, "mp_send_event", dll_cdecl, ty_real, 1, ty_string);
global.mp_fn_pop_event = external_define(_dp, "mp_pop_event", dll_cdecl, ty_string, 0);
global.mp_fn_bug_pick = external_define(_dp, "mp_bug_pick_file", dll_cdecl, ty_string, 0);
global.mp_fn_bug_send = external_define(_dp, "mp_bug_send", dll_cdecl, ty_real, 4, ty_string, ty_string, ty_string, ty_string);
global.mp_fn_bug_poll = external_define(_dp, "mp_bug_poll", dll_cdecl, ty_string, 0);
global.mp_fn_bug_reset = external_define(_dp, "mp_bug_reset", dll_cdecl, ty_real, 0);
global.mp_fn_upd_check = external_define(_dp, "mp_upd_check", dll_cdecl, ty_real, 1, ty_string);
global.mp_fn_upd_poll = external_define(_dp, "mp_upd_poll", dll_cdecl, ty_string, 0);
global.mp_fn_upd_start = external_define(_dp, "mp_upd_start", dll_cdecl, ty_real, 1, ty_string);
global.mp_fn_upd_url = external_define(_dp, "mp_upd_get_url", dll_cdecl, ty_string, 0);
if (!variable_global_exists("upd_avail"))
{
    global.upd_avail = 0;
    global.upd_ver = "";
    global.upd_notes = "";
    global.upd_has_xd = 0;
    global.upd_url = "https://github.com/HatredTR/-undertale-turkce-plus/releases";
    global.upd_boot_checked = 0;
    global.upd_poll_t = 0;
}
if (global.upd_boot_checked == 0)
{
    var _uv_cur = variable_global_exists("mod_version") ? global.mod_version : "v3.0";
    external_call(global.mp_fn_upd_check, _uv_cur);
}
for (var _i = 0; _i < 8; _i += 1)
{
    global.mp_p_sid[_i] = "";
    global.mp_p_name[_i] = "";
    global.mp_p_room[_i] = -1;
    global.mp_p_tx[_i] = 0;
    global.mp_p_ty[_i] = 0;
    global.mp_p_x[_i] = 0;
    global.mp_p_y[_i] = 0;
    global.mp_p_face[_i] = 0;
    global.mp_p_frame[_i] = 0;
    global.mp_p_btl[_i] = 0;
    global.mp_p_hp[_i] = 20;
    global.mp_p_mhp[_i] = 20;
    global.mp_p_lv[_i] = 1;
    global.mp_p_soul[_i] = 0;
    global.mp_p_srev[_i] = 0;
    global.mp_p_loaded_rev[_i] = -1;
    global.mp_p_chat[_i] = "";
    global.mp_p_cage[_i] = 99999;
    global.mp_p_inwater[_i] = 0;
    global.mp_p_typing[_i] = 0;
    global.mp_p_sliding[_i] = 0;
    global.mp_p_hidden[_i] = 0;
    global.mp_p_kitchen[_i] = 0;
    global.mp_p_half_alpha[_i] = 0;
    for (var _d = 0; _d < 4; _d += 1)
    {
        global.mp_p_spr[(_i * 4) + _d] = global.skin_orig[_d];
        global.mp_p_sown[(_i * 4) + _d] = 0;
    }
}
global.mp_peer_cnt = 0;
global.mp_dll_ready = 1;
global.mp_steam_ok = external_call(global.mp_fn_init, _cdir);
if (global.mp_steam_ok == 1)
{
    global.mp_my_name = external_call(global.mp_fn_my_name);
    external_call(global.mp_fn_set_skin, global.skin_active_dir);
}
else
{
    global.mp_my_name = "";
    global.mp_status_msg = "Steam bagli degil! Oyunu Steam'den ac.";
}
return global.mp_steam_ok;
