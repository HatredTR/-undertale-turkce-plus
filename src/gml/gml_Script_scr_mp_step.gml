if (!variable_global_exists("mp_ice_t"))
{
    global.mp_ice_t = 0;
}
if (!variable_global_exists("mp_was_in_dlg_t"))
{
    global.mp_was_in_dlg_t = 0;
    global.mp_was_in_dlg_rm = -1;
}
if (!variable_global_exists("mp_p_inwater"))
{
    for (var _vi0 = 0; _vi0 < 8; _vi0 += 1)
    {
        global.mp_p_inwater[_vi0] = 0;
        global.mp_p_typing[_vi0] = 0;
        global.mp_p_sliding[_vi0] = 0;
        global.mp_p_hidden[_vi0] = 0;
        global.mp_p_kitchen[_vi0] = 0;
        global.mp_p_half_alpha[_vi0] = 0;
    }
}
if (instance_exists(obj_mainchara) && (collision_rectangle(obj_mainchara.bbox_left - 1, obj_mainchara.bbox_top - 1, obj_mainchara.bbox_right + 1, obj_mainchara.bbox_bottom + 1, obj_iceevent, 0, 1) != -4 || collision_rectangle(obj_mainchara.bbox_left - 1, obj_mainchara.bbox_top - 1, obj_mainchara.bbox_right + 1, obj_mainchara.bbox_bottom + 1, obj_iceeventright, 0, 1) != -4 || collision_rectangle(obj_mainchara.bbox_left - 1, obj_mainchara.bbox_top - 1, obj_mainchara.bbox_right + 1, obj_mainchara.bbox_bottom + 1, obj_iceeventup, 0, 1) != -4))
{
    global.mp_ice_t = floor(6 * max(1, global.fps_scale));
}
else if (global.mp_ice_t > 0)
{
    global.mp_ice_t -= 1;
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
}
if (!variable_global_exists("mp_btl_sync_state"))
{
    global.mp_btl_sync_state = 0;
    global.mp_btl_sync_bg = 0;
    global.mp_btl_sync_target_rm = 306;
    global.mp_btl_sync_t = 0;
    global.mp_warp_pending = 0;
    global.mp_warp_room = -1;
    global.mp_warp_x = 0;
    global.mp_warp_y = 0;
}
if (!variable_global_exists("mp_btl_sync_target_rm"))
{
    global.mp_btl_sync_target_rm = 306;
}
if (!variable_global_exists("mp_toast_t"))
{
    global.mp_toast = "";
    global.mp_toast_t = 0;
    global.mp_chat_open = 0;
    global.mp_chat_str = "";
    global.mp_local_chat = "";
    global.mp_local_chat_t = 0;
}
if (global.mp_toast_t > 0)
{
    global.mp_toast_t -= 1;
}
if (variable_global_exists("upd_boot_checked") && global.upd_boot_checked == 0 && variable_global_exists("mp_dll_ready") && global.mp_dll_ready == 1 && variable_global_exists("mp_fn_upd_poll"))
{
    global.upd_poll_t += 1;
    if (global.upd_poll_t >= 30)
    {
        global.upd_poll_t = 0;
        var _upst = external_call(global.mp_fn_upd_poll);
        if (_upst != "" && _upst != "IDLE" && _upst != "CHECKING")
        {
            global.upd_boot_checked = 1;
            if (string_copy(_upst, 1, 7) == "UPDATE|")
            {
                var _ur = string_delete(_upst, 1, 7);
                var _up1 = string_pos("|", _ur);
                if (_up1 > 0)
                {
                    global.upd_ver = string_copy(_ur, 1, _up1 - 1);
                    _ur = string_delete(_ur, 1, _up1);
                    var _up2 = string_pos("|", _ur);
                    if (_up2 > 0)
                    {
                        global.upd_notes = string_copy(_ur, 1, _up2 - 1);
                        global.upd_has_xd = real(string_delete(_ur, 1, _up2));
                    }
                    else
                    {
                        global.upd_notes = _ur;
                        global.upd_has_xd = 1;
                    }
                    global.upd_avail = 1;
                    global.upd_url = external_call(global.mp_fn_upd_url);
                }
            }
        }
    }
}
if (!variable_global_exists("mp_host_menu"))
{
    global.mp_host_menu = 0;
    global.mp_host_sel = 0;
    global.mp_lobby_locked = 0;
}
var _hm_in_btl = room == room_battle || room == room_floweybattle || room == room_floweyx;
if (global.mp_host_menu == 1)
{
    if (global.mp_state != 3 || global.mp_is_host != 1 || _hm_in_btl || room == room_intromenu || room == room_settings || room == room_savesettings)
    {
        global.mp_host_menu = 0;
        if (global.interact == 1)
        {
            global.interact = 0;
        }
    }
    else
    {
        var _hrows_m = 5 + global.mp_peer_cnt;
        if (global.mp_host_sel >= _hrows_m)
        {
            global.mp_host_sel = max(0, _hrows_m - 1);
        }
        if (keyboard_check_pressed(vk_up))
        {
            global.mp_host_sel = ((global.mp_host_sel - 1) + _hrows_m) % _hrows_m;
            snd_play(snd_squeak);
        }
        if (keyboard_check_pressed(vk_down))
        {
            global.mp_host_sel = (global.mp_host_sel + 1) % _hrows_m;
            snd_play(snd_squeak);
        }
        if (keyboard_check_pressed(vk_escape) || keyboard_check_pressed(vk_f10) || control_check_pressed(1))
        {
            global.mp_host_menu = 0;
            global.interact = 0;
            control_clear(1);
            snd_play(snd_squeak);
        }
        else if (keyboard_check_pressed(ord("H")) && global.mp_host_sel >= 5 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0))
        {
            var _hpi = global.mp_host_sel - 5;
            if (_hpi >= 0 && _hpi < global.mp_peer_cnt && variable_global_exists("mp_fn_set_lobby_owner") && global.mp_fn_set_lobby_owner >= 0)
            {
                external_call(global.mp_fn_set_lobby_owner, global.mp_p_sid[_hpi]);
                global.mp_toast = "HOST YETKISI DEVREDILDI: " + global.mp_p_name[_hpi];
                global.mp_toast_t = 150;
                global.mp_host_menu = 0;
                global.interact = 0;
                snd_play(snd_select);
            }
        }
        else if (control_check_pressed(0) || keyboard_check_pressed(vk_enter))
        {
            control_clear(0);
            if (global.mp_host_sel == 0)
            {
                if (instance_exists(obj_mainchara))
                {
                    if (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1)
                    {
                        for (var _sbi = 0; _sbi < global.mp_peer_cnt; _sbi += 1)
                        {
                            global.mp_p_room[_sbi] = room;
                            global.mp_p_x[_sbi] = obj_mainchara.x;
                            global.mp_p_y[_sbi] = obj_mainchara.y;
                        }
                    }
                    else if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
                    {
                        external_call(global.mp_fn_send_event, "HOST_SUMMON|" + string(room) + "|" + string(floor(obj_mainchara.x)) + "," + string(floor(obj_mainchara.y)));
                    }
                    global.mp_toast = "HERKES YANINA CEKILDI!";
                    global.mp_toast_t = 120;
                    snd_play(snd_select);
                }
            }
            else if (global.mp_host_sel == 1)
            {
                global.hp = global.maxhp;
                for (var _hbi = 0; _hbi < global.mp_peer_cnt; _hbi += 1)
                {
                    global.mp_p_hp[_hbi] = global.mp_p_mhp[_hbi];
                    if (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1)
                    {
                        global.mp_bot_hp_val[_hbi] = global.mp_p_mhp[_hbi];
                    }
                }
                if ((!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
                {
                    external_call(global.mp_fn_send_event, "HOST_HEAL_ALL");
                }
                global.mp_toast = "TUM TAKIM IYILESTIRILDI! (TAM CAN)";
                global.mp_toast_t = 120;
                snd_play(snd_heal_c);
            }
            else if (global.mp_host_sel == 2)
            {
                global.mp_lobby_locked = 1 - global.mp_lobby_locked;
                if ((!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_set_lobby_joinable") && global.mp_fn_set_lobby_joinable >= 0)
                {
                    external_call(global.mp_fn_set_lobby_joinable, 1 - global.mp_lobby_locked);
                }
                global.mp_toast = (global.mp_lobby_locked == 1) ? "LOBI KILITLENDI!" : "LOBI KILIDI ACILDI!";
                global.mp_toast_t = 120;
                snd_play(snd_select);
            }
            else if (global.mp_host_sel == 3)
            {
                global.mp_lobby_type = (global.mp_lobby_type + 1) % 3;
                if ((!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_set_lobby_type") && global.mp_fn_set_lobby_type >= 0)
                {
                    external_call(global.mp_fn_set_lobby_type, global.mp_lobby_type);
                }
                var _ltn = (global.mp_lobby_type == 2) ? "HERKESE ACIK" : ((global.mp_lobby_type == 1) ? "ARKADASLAR" : "OZEL (KOD)");
                global.mp_toast = "LOBI TURU: " + _ltn;
                global.mp_toast_t = 120;
                snd_play(snd_select);
            }
            else if (global.mp_host_sel == 4)
            {
                var _dc2 = 2 + global.mp_peer_cnt;
                if (!variable_global_exists("mp_decider_idx"))
                {
                    global.mp_decider_idx = 0;
                }
                global.mp_decider_idx = (global.mp_decider_idx + 1) % _dc2;
                if (global.mp_decider_idx == 0)
                {
                    global.mp_decider_mode = 0;
                    global.mp_decider_sid = "";
                    global.mp_decider_name = "";
                    global.mp_toast = "KARAR YETKISI: RASTGELE";
                }
                else if (global.mp_decider_idx == 1)
                {
                    global.mp_decider_mode = 1;
                    global.mp_decider_sid = "HOST";
                    global.mp_decider_name = "HOST";
                    global.mp_toast = "KARAR YETKISI: SADECE HOST";
                }
                else
                {
                    var _dpi2 = global.mp_decider_idx - 2;
                    global.mp_decider_mode = 2;
                    global.mp_decider_sid = string(global.mp_p_sid[_dpi2]);
                    global.mp_decider_name = global.mp_p_name[_dpi2];
                    global.mp_toast = "KARAR YETKISI: " + global.mp_decider_name;
                }
                if ((!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
                {
                    external_call(global.mp_fn_send_event, "HOST_DECIDER|" + string(global.mp_decider_mode) + "|" + global.mp_decider_sid + "|" + global.mp_decider_name);
                }
                global.mp_toast_t = 120;
                snd_play(snd_select);
            }
            else
            {
                var _kpi = global.mp_host_sel - 5;
                if (_kpi >= 0 && _kpi < global.mp_peer_cnt)
                {
                    var _kname = global.mp_p_name[_kpi];
                    if (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1)
                    {
                        global.mp_bot_cnt = max(0, global.mp_bot_cnt - 1);
                        global.mp_toast = _kname + " CIKARILDI!";
                        global.mp_toast_t = 120;
                        snd_play(snd_hurt1);
                        if (global.mp_bot_cnt <= 0)
                        {
                            global.mp_host_menu = 0;
                            global.interact = 0;
                        }
                    }
                    else if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
                    {
                        external_call(global.mp_fn_send_event, "HOST_KICK|" + global.mp_p_sid[_kpi]);
                        global.mp_toast = _kname + " LOBIDEN ATILDI!";
                        global.mp_toast_t = 150;
                        snd_play(snd_hurt1);
                    }
                }
            }
        }
    }
}
else if (global.mp_state == 3 && global.mp_is_host == 1 && global.gamein == 1 && global.interact == 0 && global.mp_chat_open == 0 && global.mp_btl_sync_state == 0 && !_hm_in_btl && room != room_intromenu && room != room_settings && room != room_savesettings && keyboard_check_pressed(vk_f10))
{
    global.mp_host_menu = 1;
    global.mp_host_sel = 0;
    global.interact = 1;
    snd_play(snd_select);
}
if (global.mp_local_chat_t > 0)
{
    global.mp_local_chat_t -= 1;
    if (global.mp_local_chat_t == 0)
    {
        global.mp_local_chat = "";
    }
}
if (global.mp_warp_pending == 1)
{
    if (room == global.mp_warp_room && instance_exists(obj_mainchara))
    {
        obj_mainchara.x = global.mp_warp_x;
        obj_mainchara.y = global.mp_warp_y;
        if (view_enabled)
        {
            view_xview[0] = clamp(floor(obj_mainchara.x - (view_wview[0] * 0.5)), 0, max(0, room_width - view_wview[0]));
            view_yview[0] = clamp(floor(obj_mainchara.y - (view_hview[0] * 0.5)), 0, max(0, room_height - view_hview[0]));
        }
        if (variable_global_exists("mp_warp_face") && global.mp_warp_face >= 0)
        {
            global.facing = global.mp_warp_face;
            global.mp_warp_face = -1;
        }
        global.interact = 0;
        global.mp_dlg_locked_me = 0;
        global.mp_dlg_lock_t = 0;
        global.mp_cs_grace_t = floor(24 * max(1, global.fps_scale));
        global.mp_warp_pending = 0;
        if (variable_global_exists("mp_warp_talk") && global.mp_warp_talk == 1)
        {
            global.mp_warp_talk = 0;
            with (obj_mainchara)
            {
                event_user(0);
            }
        }
        global.mp_toast = "Arkadasinin yanina isinlandin!";
        global.mp_toast_t = 100;
    }
    else if (room == room_intromenu || room == room_settings || room == room_savesettings)
    {
        global.mp_warp_pending = 0;
        global.mp_warp_talk = 0;
    }
}
var _in_any_btl = room == room_battle || room == room_floweybattle || room == room_floweyx;
var _real_in_lobby = 0;
var _pcnt = 0;
if (variable_global_exists("mp_dll_ready") && global.mp_dll_ready == 1 && global.mp_steam_ok == 1)
{
    if (!variable_global_exists("mp_opt_tick"))
    {
        global.mp_opt_tick = 0;
    }
    global.mp_opt_tick = (global.mp_opt_tick + 1) % 60;
    var _mp_busy = global.mp_state != 0 || room == room_savesettings;
    var _do_poll = _mp_busy || (global.mp_opt_tick % 12) == 0;
    var _do_meta = (global.mp_state != 3) ? _do_poll : ((global.mp_opt_tick % 6) == 0);
    if (_do_poll)
    {
        _pcnt = external_call(global.mp_fn_poll);
    }
    if (_do_meta)
    {
        var _st_str = external_call(global.mp_fn_get_state);
        var _st0 = 0;
        var _st1 = "0";
        var _st2 = 0;
        var _st3 = 0;
        var _st4 = "";
        if (_st_str != "")
        {
            var _sc = 0;
            var _rem = _st_str;
            var _sp;
            while (_sc < 5)
            {
                var _p = string_pos("|", _rem);
                if (_p > 0 && _sc < 4)
                {
                    _sp[_sc] = string_copy(_rem, 1, _p - 1);
                    _rem = string_delete(_rem, 1, _p);
                }
                else
                {
                    _sp[_sc] = _rem;
                    _rem = "";
                }
                _sc += 1;
            }
            _st0 = (_sp[0] != "") ? real(_sp[0]) : 0;
            _st1 = _sp[1];
            _st2 = (_sp[2] != "") ? real(_sp[2]) : 0;
            _st3 = (_sp[3] != "") ? real(_sp[3]) : 0;
            _st4 = _sp[4];
        }
        var _inv = external_call(global.mp_fn_pending_invite);
        if (_inv != "" && _inv != "0")
        {
            global.mp_bot_cnt = 0;
            global.mp_bot_active = 0;
            external_call(global.mp_fn_join_lobby, _inv);
            global.mp_mode = 1;
            global.mp_toast = "Steam daveti kabul edildi!";
            global.mp_toast_t = 180;
        }
        if (_st0 == 3)
        {
            _real_in_lobby = 1;
            global.mp_bot_cnt = 0;
            global.mp_bot_active = 0;
            global.mp_state = _st0;
            global.mp_lobby_id = _st1;
            global.mp_is_host = _st2;
            global.mp_member_cnt = _st3;
            global.mp_status_msg = _st4;
        }
        else if (global.mp_bot_cnt == 0)
        {
            global.mp_state = _st0;
            global.mp_lobby_id = _st1;
            global.mp_is_host = _st2;
            global.mp_member_cnt = _st3;
            global.mp_status_msg = _st4;
        }
    }
    else if (global.mp_state == 3 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0))
    {
        _real_in_lobby = 1;
    }
}
if (_in_any_btl)
{
    global.mp_btl_sync_state = 0;
    global.mp_btl_sync_t = 0;
    if (room == room_battle && variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0 && instance_exists(obj_battlecontroller) && obj_battlecontroller.won == 0 && variable_global_exists("mnfight") && global.mnfight == 1 && variable_global_exists("mp_btl_turn_phase") && global.mp_btl_turn_phase == 0)
    {
        var _bs_malive = global.monster[0] == 1 || global.monster[1] == 1 || global.monster[2] == 1;
        var _bs_aalive = 0;
        for (var _bsi = 0; _bsi < global.mp_peer_cnt; _bsi += 1)
        {
            if (global.mp_p_hp[_bsi] > 0)
            {
                _bs_aalive = 1;
                break;
            }
        }
        var _bs_isbot = variable_global_exists("mp_bot_active") && global.mp_bot_active == 1;
        if (_bs_malive)
        {
            if (_bs_aalive == 0)
            {
                global.mp_btl_turn_phase = 2;
            }
            else if (!_bs_isbot && global.mp_is_host == 0)
            {
                global.mp_btl_turn_phase = 2;
                if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
                {
                    external_call(global.mp_fn_send_event, "BATTLE_TURN|ENEMY");
                }
            }
            else
            {
                global.mnfight = 0;
                global.myfight = 5;
                global.mp_btl_turn_phase = 1;
                global.mp_btl_wait_t = 0;
                global.mp_dr_bot_sel = 0;
                for (var _bsm = 0; _bsm < 3; _bsm += 1)
                {
                    if (global.monster[_bsm] == 1 && instance_exists(global.monsterinstance[_bsm]))
                    {
                        with (global.monsterinstance[_bsm])
                        {
                            alarm[5] = -1;
                            alarm[6] = -1;
                            talked = 0;
                        }
                    }
                }
                with (OBJ_WRITER)
                {
                    halt = 3;
                }
                with (OBJ_INSTAWRITER)
                {
                    halt = 3;
                }
                if (!_bs_isbot && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
                {
                    external_call(global.mp_fn_send_event, "BATTLE_TURN|GUEST");
                }
            }
        }
    }
}
else if (variable_global_exists("mp_btl_dead") && global.mp_btl_dead == 1)
{
    global.mp_btl_dead = 0;
}
if (_real_in_lobby == 1)
{
    var _s_rm = -1;
    var _s_x = 0;
    var _s_y = 0;
    var _s_fc = 0;
    var _s_fr = 0;
    var _s_bt = 0;
    var _s_hp = (variable_global_exists("mp_btl_dead") && global.mp_btl_dead == 1) ? 0 : (variable_global_exists("hp") ? global.hp : 20);
    var _s_mhp = variable_global_exists("maxhp") ? global.maxhp : 20;
    var _s_lv = variable_global_exists("lv") ? global.lv : 1;
    var _s_sl = variable_global_exists("soul_active_id") ? global.soul_active_id : 0;
    var _s_nm = variable_global_exists("charname") ? string_replace_all(string(global.charname), "|", "") : "Frisk";
    if (_in_any_btl)
    {
        _s_rm = variable_global_exists("currentroom") ? global.currentroom : room;
        var _can_send_h = (room != room_battle || instance_exists(obj_anybt) || (variable_global_exists("mnfight") && global.mnfight == 2)) && (!variable_global_exists("mp_btl_dead") || global.mp_btl_dead == 0);
        if (_can_send_h && instance_exists(obj_fakeheart) && obj_fakeheart.x > 0 && obj_fakeheart.y > 0)
        {
            _s_x = floor(obj_fakeheart.x);
            _s_y = floor(obj_fakeheart.y);
        }
        else if (_can_send_h && instance_exists(obj_heart) && obj_heart.x > 0 && obj_heart.y > 0)
        {
            _s_x = floor(obj_heart.x);
            _s_y = floor(obj_heart.y);
        }
        else if (_can_send_h && instance_exists(obj_heart_sansbattle) && obj_heart_sansbattle.x > 0 && obj_heart_sansbattle.y > 0)
        {
            _s_x = floor(obj_heart_sansbattle.x);
            _s_y = floor(obj_heart_sansbattle.y);
        }
        else if (_can_send_h && instance_exists(obj_vsflowey_heart) && obj_vsflowey_heart.x > 0 && obj_vsflowey_heart.y > 0)
        {
            _s_x = floor(obj_vsflowey_heart.x);
            _s_y = floor(obj_vsflowey_heart.y);
        }
        else
        {
            _s_x = -400;
            _s_y = -400;
        }
        _s_fc = 0;
        _s_fr = 0;
        _s_bt = 1;
    }
    else if (instance_exists(obj_mainchara))
    {
        _s_rm = room;
        _s_x = floor(obj_mainchara.x);
        _s_y = floor(obj_mainchara.y);
        var _pflags = clamp(floor(global.facing), 0, 3);
        if (obj_mainchara.inwater == 1)
        {
            _pflags += 4;
        }
        if (variable_global_exists("mp_chat_open") && global.mp_chat_open == 1)
        {
            _pflags += 8;
        }
        if ((variable_global_exists("mp_ice_t") && global.mp_ice_t > 0) || (variable_global_exists("phasing") && global.phasing == 1))
        {
            _pflags += 16;
        }
        if (!obj_mainchara.visible || obj_mainchara.image_alpha < 0.1 || (room == room_water_bird && instance_exists(obj_carrybird) && obj_carrybird.carry >= 2 && obj_carrybird.carry <= 20))
        {
            _pflags += 32;
        }
        if (room == room_tundra_sanshouse && background_alpha[2] < 0.5)
        {
            _pflags += 64;
        }
        if (obj_mainchara.image_alpha >= 0.1 && obj_mainchara.image_alpha < 0.9)
        {
            _pflags += 128;
        }
        _s_fc = _pflags;
        _s_fr = floor(obj_mainchara.image_index);
        _s_bt = 0;
    }
    else if (instance_exists(obj_mainchara_fake))
    {
        _s_rm = room;
        _s_x = floor(obj_mainchara_fake.x);
        _s_y = floor(obj_mainchara_fake.y);
        _s_fc = global.facing;
        _s_fr = floor(obj_mainchara_fake.image_index);
        _s_bt = 0;
    }
    var _csv = string(_s_rm) + "|" + string(_s_x) + "|" + string(_s_y) + "|" + string(_s_fc) + "|" + string(_s_fr) + "|" + string(_s_bt) + "|" + string(floor(_s_hp)) + "|" + string(floor(_s_mhp)) + "|" + string(floor(_s_lv)) + "|" + string(floor(_s_sl)) + "|" + _s_nm;
    external_call(global.mp_fn_send_state, _csv);
    var _n = min(8, max(0, floor(_pcnt)));
    global.mp_peer_cnt = _n;
    var _sep = "\";
    if (string_pos("/", game_save_id) > 0 && string_pos("\", game_save_id) == 0)
    {
        _sep = "/";
    }
    var _lerp_f = clamp(0.42 / max(1, global.fps_scale), 0.18, 0.55);
    for (var _i = 0; _i < _n; _i += 1)
    {
        var _pstr = external_call(global.mp_fn_get_peer, _i);
        if (_pstr == "")
        {
            continue;
        }
        var _pc = 0;
        var _pr = _pstr;
        var _pt;
        while (_pc < 16)
        {
            var _pp = string_pos("|", _pr);
            if (_pp > 0 && _pc < 15)
            {
                _pt[_pc] = string_copy(_pr, 1, _pp - 1);
                _pr = string_delete(_pr, 1, _pp);
            }
            else
            {
                _pt[_pc] = _pr;
                _pr = "";
            }
            _pc += 1;
        }
        var _new_sid = _pt[0];
        var _new_rm = (_pt[2] != "") ? floor(real(_pt[2])) : -1;
        var _new_x = (_pt[3] != "") ? real(_pt[3]) : 0;
        var _new_y = (_pt[4] != "") ? real(_pt[4]) : 0;
        var _new_btl = (_pt[7] != "") ? floor(real(_pt[7])) : 0;
        var _snap = _new_sid != global.mp_p_sid[_i] || _new_rm != global.mp_p_room[_i] || _new_btl != global.mp_p_btl[_i] || _new_x <= 0 || global.mp_p_x[_i] <= 0 || point_distance(global.mp_p_x[_i], global.mp_p_y[_i], _new_x, _new_y) > 48;
        if (_new_sid != global.mp_p_sid[_i])
        {
            global.mp_p_loaded_rev[_i] = -1;
        }
        global.mp_p_sid[_i] = _new_sid;
        global.mp_p_name[_i] = _pt[1];
        global.mp_p_room[_i] = _new_rm;
        global.mp_p_tx[_i] = _new_x;
        global.mp_p_ty[_i] = _new_y;
        if (_snap || point_distance(global.mp_p_x[_i], global.mp_p_y[_i], _new_x, _new_y) <= 0.6)
        {
            global.mp_p_x[_i] = _new_x;
            global.mp_p_y[_i] = _new_y;
        }
        else
        {
            global.mp_p_x[_i] = lerp(global.mp_p_x[_i], _new_x, _lerp_f);
            global.mp_p_y[_i] = lerp(global.mp_p_y[_i], _new_y, _lerp_f);
        }
        var _raw_fc = (_pt[5] != "") ? floor(real(_pt[5])) : 0;
        global.mp_p_face[_i] = _raw_fc & 3;
        global.mp_p_inwater[_i] = ((_raw_fc & 4) != 0) ? 1 : 0;
        global.mp_p_typing[_i] = ((_raw_fc & 8) != 0) ? 1 : 0;
        global.mp_p_sliding[_i] = ((_raw_fc & 16) != 0) ? 1 : 0;
        global.mp_p_hidden[_i] = ((_raw_fc & 32) != 0) ? 1 : 0;
        global.mp_p_kitchen[_i] = ((_raw_fc & 64) != 0) ? 1 : 0;
        global.mp_p_half_alpha[_i] = ((_raw_fc & 128) != 0) ? 1 : 0;
        global.mp_p_frame[_i] = (_pt[6] != "") ? floor(real(_pt[6])) : 0;
        global.mp_p_btl[_i] = (_pt[7] != "") ? floor(real(_pt[7])) : 0;
        global.mp_p_hp[_i] = (_pt[8] != "") ? floor(real(_pt[8])) : 20;
        global.mp_p_mhp[_i] = (_pt[9] != "") ? floor(real(_pt[9])) : 20;
        global.mp_p_lv[_i] = (_pt[10] != "") ? floor(real(_pt[10])) : 1;
        global.mp_p_soul[_i] = (_pt[11] != "") ? floor(real(_pt[11])) : 0;
        global.mp_p_srev[_i] = (_pt[12] != "") ? floor(real(_pt[12])) : 0;
        var _sdir = _pt[13];
        global.mp_p_chat[_i] = _pt[14];
        global.mp_p_cage[_i] = (_pt[15] != "") ? floor(real(_pt[15])) : 99999;
        if (global.mp_p_cage[_i] > 6000)
        {
            global.mp_p_chat[_i] = "";
        }
        if (global.mp_p_srev[_i] != global.mp_p_loaded_rev[_i])
        {
            for (var _d = 0; _d < 4; _d += 1)
            {
                var _si = (_i * 4) + _d;
                if (global.mp_p_sown[_si] == 1 && sprite_exists(global.mp_p_spr[_si]))
                {
                    sprite_delete(global.mp_p_spr[_si]);
                }
                global.mp_p_spr[_si] = global.skin_orig[_d];
                global.mp_p_sown[_si] = 0;
            }
            var _sd_chk = _sdir;
            while (string_length(_sd_chk) > 1)
            {
                var _lc = string_char_at(_sd_chk, string_length(_sd_chk));
                if (_lc == "\" || _lc == "/")
                {
                    _sd_chk = string_copy(_sd_chk, 1, string_length(_sd_chk) - 1);
                }
                else
                {
                    break;
                }
            }
            if (_sdir != "" && directory_exists(_sd_chk))
            {
                var _sd = _sd_chk + _sep;
                var _pfr;
                _pfr[0] = 4;
                _pfr[1] = 4;
                _pfr[2] = 2;
                _pfr[3] = 2;
                if (file_exists(_sd + "skin.ini"))
                {
                    ini_open(_sd + "skin.ini");
                    var _fd = floor(ini_read_real("skin", "frames_d", 0));
                    var _fu = floor(ini_read_real("skin", "frames_u", 0));
                    var _fr = floor(ini_read_real("skin", "frames_r", 0));
                    var _fl = floor(ini_read_real("skin", "frames_l", 0));
                    ini_close();
                    if (_fd > 0)
                    {
                        _pfr[0] = _fd;
                    }
                    if (_fu > 0)
                    {
                        _pfr[1] = _fu;
                    }
                    if (_fr > 0)
                    {
                        _pfr[2] = _fr;
                    }
                    if (_fl > 0)
                    {
                        _pfr[3] = _fl;
                    }
                }
                var _pnm;
                _pnm[0] = "spr_maincharad.png";
                _pnm[1] = "spr_maincharau.png";
                _pnm[2] = "spr_maincharar.png";
                _pnm[3] = "spr_maincharal.png";
                for (var _d = 0; _d < 4; _d += 1)
                {
                    var _si = (_i * 4) + _d;
                    if (file_exists(_sd + _pnm[_d]))
                    {
                        var _nsp = sprite_add(_sd + _pnm[_d], _pfr[_d], false, false, 0, 0);
                        if (sprite_exists(_nsp))
                        {
                            var _nw = sprite_get_width(_nsp);
                            var _nh = sprite_get_height(_nsp);
                            sprite_set_offset(_nsp, floor((_nw - 20) / 2), _nh - 30);
                            global.mp_p_spr[_si] = _nsp;
                            global.mp_p_sown[_si] = 1;
                        }
                    }
                }
            }
            global.mp_p_loaded_rev[_i] = global.mp_p_srev[_i];
        }
    }
    if (variable_global_exists("mp_fn_pop_event") && global.mp_fn_pop_event >= 0)
    {
        for (var _eg = 0; _eg < 16; _eg += 1)
        {
            var _ev = external_call(global.mp_fn_pop_event);
            if (_ev == "")
            {
                break;
            }
            var _ec = 0;
            var _er = _ev;
            var _ep;
            _ep[0] = "";
            _ep[1] = "";
            _ep[2] = "";
            _ep[3] = "";
            _ep[4] = "";
            _ep[5] = "";
            _ep[6] = "";
            _ep[7] = "";
            while (_ec < 8)
            {
                var _epos = string_pos("|", _er);
                if (_epos > 0 && _ec < 7)
                {
                    _ep[_ec] = string_copy(_er, 1, _epos - 1);
                    _er = string_delete(_er, 1, _epos);
                }
                else
                {
                    _ep[_ec] = _er;
                    _er = "";
                }
                _ec += 1;
            }
            var _cmd = _ep[1];
            if ((_cmd == "BATTLE_PREP" || _cmd == "BATTLE_PREP_ROOM") && _ep[2] != "")
            {
                var _val_in = floor(real(_ep[2]));
                var _src_rm = (_ep[3] != "") ? floor(real(_ep[3])) : -1;
                var _tgt_rm_in = (_cmd == "BATTLE_PREP_ROOM") ? _val_in : 306;
                var _bg_in = (_cmd == "BATTLE_PREP_ROOM") ? -1 : _val_in;
                var _boss_in = (_ep[4] != "" && floor(real(_ep[4])) == 1) ? 1 : ((_bg_in >= 0 && scr_mp_is_major_boss(_bg_in) == 1) ? 1 : 0);
                if (_src_rm > 0)
                {
                    global.mp_act_btl_room = _src_rm;
                    global.mp_act_btl_bg = _bg_in;
                    global.mp_act_btl_target = _tgt_rm_in;
                    global.mp_act_btl_t = floor(1800 * max(1, global.fps_scale));
                }
                if (global.gamein == 1 && !_in_any_btl && room != room_intromenu && room != room_settings && room != room_savesettings && global.mp_btl_sync_state == 0)
                {
                    if (_src_rm > 0 && room != _src_rm)
                    {
                        if (_boss_in == 1)
                        {
                            global.mp_boss_wait_room = _src_rm;
                            global.mp_boss_wait_bg = _bg_in;
                            global.mp_boss_wait_target = _tgt_rm_in;
                            global.mp_boss_wait_t = floor(3600 * max(1, global.fps_scale));
                            global.mp_toast = "BUYUK BOSS! Herkes bekleniyor - [F7] ile boss odasina git!";
                            global.mp_toast_t = 200;
                        }
                        else
                        {
                            global.mp_toast = "Arkadasin baska odada savasa girdi! O odaya gidince katilirsin.";
                            global.mp_toast_t = 160;
                        }
                    }
                    else
                    {
                        global.mp_boss_wait_room = -1;
                        global.mp_boss_wait_t = 0;
                        global.mp_btl_sync_target_rm = _tgt_rm_in;
                        global.mp_btl_sync_bg = _bg_in;
                        if (_bg_in >= 0)
                        {
                            global.battlegroup = _bg_in;
                        }
                        if (global.mp_chat_open == 1)
                        {
                            global.mp_chat_open = 0;
                            global.ut_typing = 0;
                        }
                        if (instance_exists(OBJ_WRITER))
                        {
                            with (OBJ_WRITER)
                            {
                                var _last = array_length_1d(mystring) - 1;
                                while (_last > 0 && (mystring[_last] == "%%%" || mystring[_last] == ""))
                                {
                                    _last -= 1;
                                }
                                if (stringno < _last)
                                {
                                    stringno = _last;
                                    originalstring = scr_replace_buttons_pc(mystring[stringno]);
                                    stringpos = 0;
                                    halt = 0;
                                    alarm[0] = max(1, textspeed * global.fps_scale);
                                }
                            }
                            global.mp_btl_sync_state = 5;
                            global.mp_btl_sync_t = 0;
                        }
                        else
                        {
                            global.mp_btl_sync_state = 4;
                            global.mp_btl_sync_t = 0;
                            global.interact = 1;
                            if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
                            {
                                external_call(global.mp_fn_send_event, "BATTLE_READY|" + string(_val_in));
                            }
                        }
                    }
                }
                else if (global.mp_btl_sync_state == 1 && !_in_any_btl && room != room_intromenu && room != room_settings && room != room_savesettings)
                {
                    if (!variable_global_exists("mp_btl_ready_sids"))
                    {
                        global.mp_btl_ready_sids = "|";
                        global.mp_btl_ready_cnt = 0;
                    }
                    var _bsid = string(_ep[0]);
                    if (_bsid != "" && string_pos("|" + _bsid + "|", global.mp_btl_ready_sids) == 0)
                    {
                        global.mp_btl_ready_sids += (_bsid + "|");
                        global.mp_btl_ready_cnt += 1;
                    }
                    if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
                    {
                        external_call(global.mp_fn_send_event, "BATTLE_READY|" + string(_val_in));
                    }
                    var _need_bp = variable_global_exists("mp_btl_need_cnt") ? max(1, global.mp_btl_need_cnt) : 1;
                    if (global.mp_btl_ready_cnt >= _need_bp)
                    {
                        if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
                        {
                            if (global.mp_btl_sync_target_rm != 306 && room_exists(global.mp_btl_sync_target_rm))
                            {
                                external_call(global.mp_fn_send_event, "BATTLE_START_ROOM|" + string(global.mp_btl_sync_target_rm));
                            }
                            else
                            {
                                external_call(global.mp_fn_send_event, "BATTLE_START|" + string(global.mp_btl_sync_bg));
                            }
                        }
                        global.mp_btl_sync_state = 2;
                    }
                }
            }
            else if (_cmd == "BATTLE_READY")
            {
                if (global.mp_btl_sync_state == 1)
                {
                    if (!variable_global_exists("mp_btl_ready_sids"))
                    {
                        global.mp_btl_ready_sids = "|";
                        global.mp_btl_ready_cnt = 0;
                    }
                    var _rsid = string(_ep[0]);
                    if (string_pos("|" + _rsid + "|", global.mp_btl_ready_sids) == 0)
                    {
                        global.mp_btl_ready_sids += (_rsid + "|");
                        global.mp_btl_ready_cnt += 1;
                    }
                    var _need_now = variable_global_exists("mp_btl_need_cnt") ? max(1, global.mp_btl_need_cnt) : 1;
                    if (global.mp_btl_ready_cnt >= _need_now)
                    {
                        if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
                        {
                            if (global.mp_btl_sync_target_rm != 306 && room_exists(global.mp_btl_sync_target_rm))
                            {
                                external_call(global.mp_fn_send_event, "BATTLE_START_ROOM|" + string(global.mp_btl_sync_target_rm));
                            }
                            else
                            {
                                external_call(global.mp_fn_send_event, "BATTLE_START|" + string(global.mp_btl_sync_bg));
                            }
                        }
                        global.mp_btl_sync_state = 2;
                    }
                }
            }
            else if ((_cmd == "BATTLE_START" || _cmd == "BATTLE_START_ROOM") && _ep[2] != "")
            {
                if (global.mp_btl_sync_state == 1 && !_in_any_btl && room != room_intromenu && room != room_settings && room != room_savesettings)
                {
                    global.mp_btl_sync_state = 2;
                }
                else if ((global.mp_btl_sync_state == 4 || global.mp_btl_sync_state == 5) && !_in_any_btl && room != room_intromenu && room != room_settings && room != room_savesettings)
                {
                    var _sval = floor(real(_ep[2]));
                    var _dest_rm = 306;
                    if (_cmd == "BATTLE_START_ROOM" && room_exists(_sval))
                    {
                        _dest_rm = _sval;
                    }
                    else
                    {
                        global.battlegroup = _sval;
                    }
                    global.mp_btl_sync_state = 0;
                    global.mp_btl_sync_t = 0;
                    global.currentroom = room;
                    if (room != room_water_undynehouse)
                    {
                        room_persistent = true;
                    }
                    if (!instance_exists(obj_fader))
                    {
                        instance_create(0, 0, obj_fader);
                    }
                    room_goto(_dest_rm);
                }
            }
            else if (_cmd == "BATTLE_INV" && _ep[2] != "" && room == room_battle)
            {
                var _ir = _ep[2];
                for (var _ii = 0; _ii < 8; _ii += 1)
                {
                    var _cp = string_pos(",", _ir);
                    var _tok = "";
                    if (_cp > 0 && _ii < 7)
                    {
                        _tok = string_copy(_ir, 1, _cp - 1);
                        _ir = string_delete(_ir, 1, _cp);
                    }
                    else
                    {
                        _tok = _ir;
                        _ir = "";
                    }
                    if (_tok != "")
                    {
                        var _iv = floor(real(_tok));
                        if (_iv > 0)
                        {
                            global.item[_ii] = _iv;
                        }
                    }
                }
                global.mp_toast = "Ortak savas cantasi esitlendi!";
                global.mp_toast_t = 90;
            }
            else if (_cmd == "BATTLE_ITEM_USED" && _ep[2] != "" && room == room_battle)
            {
                var _usl = floor(real(_ep[2]));
                if (_usl >= 0 && _usl < 8 && global.item[_usl] > 0)
                {
                    script_execute(scr_itemshift, _usl, 0);
                }
            }
            else if (_cmd == "BATTLE_ACT_HEAL" && _ep[3] != "" && room == room_battle)
            {
                var _hr = _ep[3];
                var _hp1 = string_pos("|", _hr);
                var _hamt_in = (_hp1 > 0) ? floor(real(string_copy(_hr, 1, _hp1 - 1))) : floor(real(_hr));
                _hr = (_hp1 > 0) ? string_delete(_hr, 1, _hp1) : "";
                var _hp2 = string_pos("|", _hr);
                var _hpos_in = (_hp2 > 0) ? floor(real(string_copy(_hr, 1, _hp2 - 1))) : -1;
                var _hnm_in = (_hp2 > 0) ? string_delete(_hr, 1, _hp2) : "Esya";
                if (_hpos_in >= 0 && _hpos_in < 8 && global.item[_hpos_in] > 0)
                {
                    script_execute(scr_itemshift, _hpos_in, 0);
                }
                if (_hamt_in > 0)
                {
                    global.hp = min(global.maxhp, global.hp + _hamt_in);
                    snd_play(snd_heal_c);
                    global.mp_toast = "Arkadasin sana " + _hnm_in + " verdi! (+" + string(_hamt_in) + " HP)";
                    global.mp_toast_t = 150;
                }
            }
            else if (_cmd == "BATTLE_ACT_ATK" && _ep[2] != "" && _ep[3] != "" && room == room_battle)
            {
                var _atrg = clamp(floor(real(_ep[2])), 0, 2);
                var _admg = floor(real(_ep[3]));
                var _asl = (_ep[4] != "") ? floor(real(_ep[4])) : 0;
                var _awep = (_ep[5] != "") ? floor(real(_ep[5])) : 3;
                if (global.monster[_atrg] == 1 && instance_exists(global.monsterinstance[_atrg]))
                {
                    var _amons = global.monsterinstance[_atrg];
                    if (!variable_global_exists("stretch"))
                    {
                        global.stretch = 1;
                    }
                    global.mp_slice_soul = _asl;
                    global._mp_tmp_wd = 100;
                    global._mp_tmp_ht = 100;
                    with (_amons)
                    {
                        global._mp_tmp_wd = wd;
                        global._mp_tmp_ht = ht;
                    }
                    var _amx = _amons.x + (global._mp_tmp_wd * 0.5);
                    var _amy = _amons.y + (global._mp_tmp_ht * 0.5);
                    if (_awep == 14)
                    {
                        var _afx1 = instance_create(_amx - 10, _amy - 6, obj_lightpunch);
                        _afx1.sprite_index = spr_regfist;
                        global.mp_slice_soul = _asl;
                        var _afx2 = instance_create(_amx, _amy, obj_strongpunch);
                        _afx2.sprite_index = spr_hyperfist;
                    }
                    else if (_awep == 25)
                    {
                        var _afx3 = instance_create(_amx, _amy, obj_strongpunch);
                        _afx3.sprite_index = spr_hyperfoot;
                    }
                    else if (_awep == 45)
                    {
                        instance_create(_amx, _amy, obj_notebook_attackanim);
                    }
                    else if (_awep == 47)
                    {
                        instance_create(_amx, _amy, obj_frypan_impact);
                    }
                    else if (_awep == 49)
                    {
                        instance_create(_amx, _amy, obj_gunshot_stab);
                    }
                    else
                    {
                        instance_create(_amx - 5, _amons.y - 5, obj_slice);
                    }
                    if ((global.monsterhp[_atrg] - max(1, _admg)) <= 0 && global.hurtanim[_atrg] == 0)
                    {
                        with (_amons)
                        {
                            takedamage = max(1, _admg);
                        }
                        global.hurtanim[_atrg] = 1;
                    }
                    else
                    {
                        global.monsterhp[_atrg] = max(0, global.monsterhp[_atrg] - max(1, _admg));
                    }
                    snd_play(snd_damage);
                    if (!variable_global_exists("mp_dr_combo_dmg"))
                    {
                        global.mp_dr_combo_dmg = 0;
                    }
                    global.mp_dr_combo_dmg += max(1, _admg);
                    global.mp_toast = (global.mp_dr_combo_dmg > _admg) ? ("CO-OP KOMBO! Takim: -" + string(global.mp_dr_combo_dmg) + " HP") : ("Arkadasin saldirdi! -" + string(_admg) + " HP");
                    global.mp_toast_t = 95;
                }
            }
            else if (_cmd == "BATTLE_TURN" && _ep[2] != "")
            {
                if ((_ep[2] == "GUEST" || _ep[2] == "GUEST_F") && global.mp_is_host == 0)
                {
                    global.mp_dr_host_f = (_ep[2] == "GUEST_F") ? 1 : 0;
                    global.mp_btl_pending_turn = "GUEST";
                }
                else if (_ep[2] == "GO_ATK" && global.mp_is_host == 1)
                {
                    global.mp_btl_pending_turn = "GO_ATK";
                }
                else if (_ep[2] == "ENEMY")
                {
                    global.mp_btl_pending_turn = "ENEMY";
                }
            }
            else if (_cmd == "BATTLE_DOWN" && room == room_battle)
            {
                global.mp_toast = "Arkadasin dustu! ESYA ile 1 kez canlandirabilirsin!";
                global.mp_toast_t = 180;
            }
            else if (_cmd == "BATTLE_REVIVE" && _ep[3] != "" && room == room_battle)
            {
                var _rr = _ep[3];
                var _rp = string_pos("|", _rr);
                var _rhp = (_rp > 0) ? floor(real(string_copy(_rr, 1, _rp - 1))) : floor(real(_rr));
                var _rsl = (_rp > 0) ? floor(real(string_delete(_rr, 1, _rp))) : -1;
                if (_rsl >= 0 && _rsl < 8 && global.item[_rsl] > 0)
                {
                    script_execute(scr_itemshift, _rsl, 0);
                }
                global.mp_btl_revive_left = 0;
                if (variable_global_exists("mp_btl_dead") && global.mp_btl_dead == 1)
                {
                    global.mp_btl_dead = 0;
                    global.hp = clamp(_rhp, 1, global.maxhp);
                    snd_play(snd_levelup);
                    snd_play(snd_heal_c);
                    global.mp_toast = "ARKADASIN SENI CANLANDIRDI! (1/1 hak kullanildi)";
                    global.mp_toast_t = 180;
                }
            }
            else if (_cmd == "CHOICE_PICK" && _ep[2] != "")
            {
                var _cpick = floor(real(_ep[2]));
                if (instance_exists(obj_choicer))
                {
                    with (obj_choicer)
                    {
                        if (choiced == 0)
                        {
                            mychoice = clamp(_cpick, 0, 1);
                            x = (mychoice == 1) ? x1 : x0;
                            canchoose = 1;
                            snd_play(snd_select);
                            event_perform(ev_other, ev_user0);
                        }
                    }
                }
            }
            else if (_cmd == "FINAL_DECIDER" && _ep[2] != "")
            {
                global.mp_final_decider = clamp(floor(real(_ep[2])), 0, 1);
            }
            else if (_cmd == "FINAL_PICK" && _ep[2] != "")
            {
                var _fpick = floor(real(_ep[2]));
                if (instance_exists(obj_anybt))
                {
                    global.mp_final_remote = 1;
                    with (obj_anybt)
                    {
                        if (type == _fpick)
                        {
                            event_user(0);
                            break;
                        }
                    }
                }
            }
            else if (_cmd == "FLOWEY_HIJACK")
            {
                caster_free(all);
                audio_stop_all();
                room_persistent = false;
                room_goto(room_f_start);
            }
            else if (_cmd == "CS_TORHAND" && _ep[2] != "")
            {
                var _ct_rm = floor(real(_ep[2]));
                if (room == _ct_rm && !instance_exists(obj_torhandhold1) && instance_exists(obj_mainchara))
                {
                    with (obj_dialoguer)
                    {
                        instance_destroy();
                    }
                    with (OBJ_WRITER)
                    {
                        instance_destroy();
                    }
                    var _thx = obj_mainchara.x + 16;
                    var _thy = obj_mainchara.y - 24;
                    if (instance_exists(obj_torinteractable5))
                    {
                        _thx = obj_torinteractable5.x;
                        _thy = obj_torinteractable5.y;
                        with (obj_torinteractable5)
                        {
                            instance_destroy();
                        }
                    }
                    global.mp_cs_cd = floor(90 * max(1, global.fps_scale));
                    instance_create(_thx - 12, _thy, obj_torhandhold1);
                    global.mp_toast = "Ara sahne senkronize edildi!";
                    global.mp_toast_t = 90;
                }
                else if (room != _ct_rm && global.gamein == 1 && global.interact == 0 && !_in_any_btl && room_exists(_ct_rm) && _ct_rm != 306 && _ct_rm != 307 && _ct_rm != 295 && _ct_rm != 3 && _ct_rm != 288 && _ct_rm != 336)
                {
                    global.mp_cs_cd = floor(105 * max(1, global.fps_scale));
                    global.mp_toast = "Arkadasin ara sahneye girdi — katiliyorsun!";
                    global.mp_toast_t = 120;
                    room_goto(_ct_rm);
                }
            }
            else if (_cmd == "PLOT_SYNC" && _ep[2] != "")
            {
                if (global.mp_is_host == 0 && global.gamein == 1 && !_in_any_btl && global.interact == 0 && !instance_exists(OBJ_WRITER) && !instance_exists(obj_dialoguer) && (!variable_global_exists("mp_cs_grace_t") || global.mp_cs_grace_t <= 0))
                {
                    var _hp_in = real(_ep[2]);
                    if (_hp_in > global.plot)
                    {
                        global.plot = _hp_in;
                        global.mp_sync_plot = _hp_in;
                        global.mp_prev_plot = _hp_in;
                    }
                }
            }
            else if ((_cmd == "CS_GO" || _cmd == "CS_SYNC") && _ep[2] != "")
            {
                var _cs_rm = floor(real(_ep[2]));
                var _cs_pp = -1;
                var _cs_x = -1;
                var _cs_y = -1;
                var _cs_face = -1;
                var _cs_talk = 0;
                if (_cmd == "CS_GO" && _ep[4] != "" && _ep[5] != "")
                {
                    _cs_pp = (_ep[3] != "") ? real(_ep[3]) : -1;
                    _cs_x = real(_ep[4]);
                    _cs_y = real(_ep[5]);
                    _cs_face = (_ep[6] != "") ? floor(real(_ep[6])) : -1;
                    _cs_talk = (_ep[7] != "") ? floor(real(_ep[7])) : 0;
                }
                else
                {
                    var _csep = string_pos(",", _ep[3]);
                    if (_csep > 1)
                    {
                        _cs_x = real(string_copy(_ep[3], 1, _csep - 1));
                        _cs_y = real(string_delete(_ep[3], 1, _csep));
                    }
                }
                if (variable_global_exists("mp_dlg_locked_me") && global.mp_dlg_locked_me == 1)
                {
                    global.mp_dlg_locked_me = 0;
                    global.mp_dlg_lock_t = 0;
                    global.mp_dlg_lock_room = -1;
                    if (global.interact == 1 && !instance_exists(OBJ_WRITER) && !instance_exists(obj_dialoguer))
                    {
                        global.interact = 0;
                    }
                }
                if (global.gamein == 1 && global.interact == 0 && !_in_any_btl && global.mp_btl_sync_state == 0 && global.mp_chat_open == 0 && room != room_intromenu && room != room_settings && room != room_savesettings && room_exists(_cs_rm) && _cs_rm != 306 && _cs_rm != 307 && _cs_rm != 295 && _cs_rm != 3 && _cs_rm != 288 && _cs_rm != 336)
                {
                    global.mp_cs_grace_t = floor(24 * max(1, global.fps_scale));
                    if (room == _cs_rm && instance_exists(obj_mainchara) && _cs_x >= 0 && _cs_y >= 0)
                    {
                        if (_cs_pp >= 0 && global.plot > _cs_pp && (global.plot - _cs_pp) <= 3)
                        {
                            global.plot = _cs_pp;
                        }
                        obj_mainchara.x = _cs_x;
                        obj_mainchara.y = _cs_y;
                        if (view_enabled)
                        {
                            view_xview[0] = clamp(floor(obj_mainchara.x - (view_wview[0] * 0.5)), 0, max(0, room_width - view_wview[0]));
                            view_yview[0] = clamp(floor(obj_mainchara.y - (view_hview[0] * 0.5)), 0, max(0, room_height - view_hview[0]));
                        }
                        if (_cs_face >= 0 && _cs_face <= 3)
                        {
                            global.facing = _cs_face;
                        }
                        global.mp_cs_cd = floor(45 * max(1, global.fps_scale));
                        global.mp_cs_peer_lock = 1;
                        global.mp_cs_lock_t = 0;
                        global.mp_cs_lock_rm = _cs_rm;
                        global.mp_cs_held = 0;
                        if (_cs_talk == 1)
                        {
                            with (obj_mainchara)
                            {
                                event_user(0);
                            }
                        }
                        global.mp_toast = "Ara sahne basladi! (Senkronize)";
                        global.mp_toast_t = 75;
                    }
                    else if (room != _cs_rm && _cs_x >= 0 && _cs_y >= 0)
                    {
                        global.mp_toast = "Arkadasin ara sahnede! ([F7] yanina isinlan)";
                        global.mp_toast_t = 120;
                    }
                }
            }
            else if (_cmd == "CS_END")
            {
                global.mp_cs_peer_lock = 0;
                global.mp_cs_lock_t = 0;
                if (variable_global_exists("mp_cs_held") && global.mp_cs_held == 1)
                {
                    global.mp_cs_held = 0;
                    if (global.interact == 1 && !instance_exists(obj_dialoguer) && !instance_exists(OBJ_WRITER))
                    {
                        global.interact = 0;
                    }
                }
            }
            else if (_cmd == "COOP_GIVE_ITEM" && _ep[3] != "")
            {
                var _g_for_me = 1;
                if (_ep[2] != "")
                {
                    for (var _gk = 0; _gk < global.mp_peer_cnt; _gk += 1)
                    {
                        if (global.mp_p_sid[_gk] == _ep[2])
                        {
                            _g_for_me = 0;
                            break;
                        }
                    }
                }
                if (_g_for_me == 1)
                {
                    var _gr = _ep[3];
                    var _gp = string_pos("|", _gr);
                    var _giid = (_gp > 0) ? floor(real(string_copy(_gr, 1, _gp - 1))) : floor(real(_gr));
                    var _gnm = (_gp > 0) ? string_delete(_gr, 1, _gp) : "Esya";
                    if (_giid > 0)
                    {
                        var _gh = scr_mp_item_heal(_giid);
                        var _gg = scr_mp_item_gear(_giid);
                        if (_gh > 0 && (global.hp < global.maxhp || _in_any_btl))
                        {
                            global.hp = min(global.maxhp, global.hp + _gh);
                            snd_play(snd_heal_c);
                            global.mp_toast = "Arkadasin sana " + _gnm + " verdi! (+" + string(_gh) + " HP)";
                            global.mp_toast_t = 150;
                        }
                        else if (_gg != 0 && _in_any_btl)
                        {
                            if (_gg > 0)
                            {
                                global.weapon = _giid;
                                global.wstrength = _gg;
                                snd_play(snd_item);
                                global.mp_toast = "Arkadasin sana " + _gnm + " verdi! (+" + string(_gg) + " SLD)";
                                global.mp_toast_t = 150;
                            }
                            else
                            {
                                global.armor = _giid;
                                global.adef = abs(_gg);
                                snd_play(snd_item);
                                global.mp_toast = "Arkadasin sana " + _gnm + " verdi! (+" + string(abs(_gg)) + " SVN)";
                                global.mp_toast_t = 150;
                            }
                        }
                        else
                        {
                            var _esl = -1;
                            for (var _ei = 0; _ei < 8; _ei += 1)
                            {
                                if (global.item[_ei] == 0)
                                {
                                    _esl = _ei;
                                    break;
                                }
                            }
                            if (_esl >= 0)
                            {
                                global.item[_esl] = _giid;
                                snd_play(snd_item);
                                global.mp_toast = "Arkadasin sana " + _gnm + " verdi! (Cantaya eklendi)";
                                global.mp_toast_t = 150;
                            }
                            else if (_gg > 0)
                            {
                                global.weapon = _giid;
                                global.wstrength = _gg;
                                snd_play(snd_item);
                                global.mp_toast = "Arkadasin sana " + _gnm + " verdi! (Kusandin +" + string(_gg) + " SLD)";
                                global.mp_toast_t = 150;
                            }
                            else if (_gg < 0)
                            {
                                global.armor = _giid;
                                global.adef = abs(_gg);
                                snd_play(snd_item);
                                global.mp_toast = "Arkadasin sana " + _gnm + " verdi! (Kusandin +" + string(abs(_gg)) + " SVN)";
                                global.mp_toast_t = 150;
                            }
                            else if (_gh > 0)
                            {
                                global.hp = min(global.maxhp, global.hp + _gh);
                                snd_play(snd_heal_c);
                                global.mp_toast = "Arkadasin sana " + _gnm + " verdi! (+" + string(_gh) + " HP)";
                                global.mp_toast_t = 150;
                            }
                            else
                            {
                                snd_play(snd_squeak);
                                global.mp_toast = "Arkadasin " + _gnm + " verdi ama cantan dolu!";
                                global.mp_toast_t = 150;
                            }
                        }
                    }
                }
            }
            else if (_cmd == "HOST_KICK" && _ep[2] != "")
            {
                var _k_for_me = 1;
                for (var _kk = 0; _kk < global.mp_peer_cnt; _kk += 1)
                {
                    if (global.mp_p_sid[_kk] == _ep[2])
                    {
                        _k_for_me = 0;
                        break;
                    }
                }
                if (_k_for_me == 1)
                {
                    if (variable_global_exists("mp_fn_leave_lobby") && global.mp_fn_leave_lobby >= 0)
                    {
                        external_call(global.mp_fn_leave_lobby);
                    }
                    global.mp_state = 0;
                    global.mp_peer_cnt = 0;
                    global.mp_member_cnt = 0;
                    global.mp_host_menu = 0;
                    global.mp_toast = "HOST SENI LOBIDEN CIKARDI!";
                    global.mp_toast_t = 240;
                    snd_play(snd_hurt1);
                    if (global.gamein == 1 && room != room_intromenu && room != room_savesettings && room != room_settings)
                    {
                        room_persistent = false;
                        room_goto(room_intromenu);
                    }
                }
            }
            else if (_cmd == "HOST_SUMMON" && _ep[2] != "")
            {
                var _srm = floor(real(_ep[2]));
                var _sx_s = -1;
                var _sy_s = -1;
                var _ssep = string_pos(",", _ep[3]);
                if (_ssep > 1)
                {
                    _sx_s = real(string_copy(_ep[3], 1, _ssep - 1));
                    _sy_s = real(string_delete(_ep[3], 1, _ssep));
                }
                if (global.gamein == 1 && !_in_any_btl && room_exists(_srm) && _srm != 306 && _srm != 3 && _srm != 288 && _srm != 336)
                {
                    global.mp_warp_room = _srm;
                    global.mp_warp_x = max(20, _sx_s);
                    global.mp_warp_y = max(20, _sy_s);
                    global.mp_warp_pending = 1;
                    if (room == _srm && instance_exists(obj_mainchara))
                    {
                        obj_mainchara.x = global.mp_warp_x;
                        obj_mainchara.y = global.mp_warp_y;
                        global.mp_warp_pending = 0;
                    }
                    else
                    {
                        room_persistent = false;
                        room_goto(_srm);
                    }
                    snd_play(snd_select);
                    global.mp_toast = "HOST SENI YANINA CEKTI!";
                    global.mp_toast_t = 150;
                }
            }
            else if (_cmd == "HOST_HEAL_ALL")
            {
                if (variable_global_exists("maxhp"))
                {
                    global.hp = global.maxhp;
                }
                if (variable_global_exists("mp_btl_dead"))
                {
                    global.mp_btl_dead = 0;
                }
                snd_play(snd_heal_c);
                global.mp_toast = "HOST TAKIMI IYILESTIRDI! (TAM CAN)";
                global.mp_toast_t = 150;
            }
            else if (_cmd == "HOST_DECIDER" && _ep[2] != "")
            {
                global.mp_decider_mode = clamp(floor(real(_ep[2])), 0, 2);
                global.mp_decider_sid = _ep[3];
                global.mp_decider_name = _ep[4];
                var _dn_t = (global.mp_decider_mode == 1) ? "SADECE HOST" : ((global.mp_decider_mode == 2 && global.mp_decider_name != "") ? global.mp_decider_name : "RASTGELE");
                global.mp_toast = "KARAR YETKISI: " + _dn_t;
                global.mp_toast_t = 140;
            }
            else if (_cmd == "SANS_DINNER" && _ep[2] != "")
            {
                if (global.gamein == 1 && !_in_any_btl && room != room_intromenu && room != room_settings && room != room_savesettings)
                {
                    if (_ep[2] == "grillby" && room != room_tundra_grillby)
                    {
                        global.flag[89] = 1;
                        global.entrance = 23;
                        global.mp_toast = "Sans ile Grillby's yemegine gidiliyor!";
                        global.mp_toast_t = 140;
                        instance_create(0, 0, obj_persistentfader);
                        room_goto(room_tundra_grillby);
                    }
                    else if (_ep[2] == "mtt" && room != room_fire_restaurant)
                    {
                        global.flag[413] = 1;
                        global.entrance = 23;
                        global.mp_toast = "Sans ile MTT Resort yemegine gidiliyor!";
                        global.mp_toast_t = 140;
                        instance_create(0, 0, obj_persistentfader);
                        room_goto(room_fire_restaurant);
                    }
                }
            }
            else if (_cmd == "DLG_TXT" && _ep[2] != "" && _ep[3] != "")
            {
                var _dt_rm = floor(real(_ep[2]));
                var _dt_no = floor(real(_ep[3]));
                var _dt_hlt = (_ep[4] != "") ? floor(real(_ep[4])) : 1;
                var _is_bm_in = room == room_battle && variable_global_exists("mnfight") && global.mnfight == 0 && variable_global_exists("myfight") && global.myfight == 0;
                if (room == _dt_rm && !_is_bm_in && instance_exists(OBJ_WRITER) && !instance_exists(obj_choicer))
                {
                    with (OBJ_WRITER)
                    {
                        if (stringno <= _dt_no)
                        {
                            if (_dt_hlt == 2 || _dt_hlt == 4)
                            {
                                halt = _dt_hlt;
                            }
                            else if (halt == 0)
                            {
                                halt = 1;
                            }
                            stringpos = string_length(originalstring);
                            event_user(0);
                        }
                    }
                }
            }
            else if (_cmd == "FLOWEY_CON" && _ep[2] != "")
            {
                if (room == room_floweybattle && instance_exists(obj_floweybattle1))
                {
                    var _fc_in = real(_ep[2]);
                    if (obj_floweybattle1.conversation < _fc_in)
                    {
                        if (instance_exists(OBJ_WRITER))
                        {
                            with (OBJ_WRITER)
                            {
                                instance_destroy();
                            }
                        }
                    }
                }
            }
            else if (_cmd == "HOST_GAME_START" && _ep[2] != "")
            {
                if (global.mp_is_host == 0 && (room == room_savesettings || room == room_intromenu || room == room_introstory || room == room_introimage))
                {
                    var _hgs_rm = floor(real(_ep[2]));
                    if (room_exists(_hgs_rm) && _hgs_rm > 3 && _hgs_rm != 288 && _hgs_rm != 336 && _hgs_rm != 306 && _hgs_rm != 307 && _hgs_rm != 308)
                    {
                        global.mp_auto_join_room = _hgs_rm;
                        global.mp_auto_join_x = (_ep[3] != "") ? floor(real(_ep[3])) : 140;
                        global.mp_auto_join_y = (_ep[4] != "") ? floor(real(_ep[4])) : 140;
                        global.mp_auto_join_lv = (_ep[5] != "") ? max(1, floor(real(_ep[5]))) : 1;
                        global.mp_auto_join_mhp = (_ep[6] != "") ? max(20, floor(real(_ep[6]))) : 20;
                        global.mp_auto_join_plot = (_ep[7] != "") ? real(_ep[7]) : -1;
                        global.mp_auto_join_host = 1;
                        global.mp_toast = "HOST OYUNU BASLATTI! KATILINIYOR...";
                        global.mp_toast_t = 150;
                        if (room != room_savesettings)
                        {
                            global.mp_mode = 1;
                            room_goto(room_savesettings);
                        }
                    }
                }
            }
            else if (_cmd == "HOST_FLEE")
            {
                if (room == room_battle && instance_exists(obj_battlecontroller) && obj_battlecontroller.runaway == 0)
                {
                    with (obj_battlecontroller)
                    {
                        runaway = 1;
                        snd_play(snd_escaped);
                        if (!instance_exists(obj_heart))
                        {
                            instance_create(200, 300, obj_heart);
                        }
                        global.bmenuno = 4;
                        obj_heart.x = instance_exists(obj_lborder) ? (obj_lborder.x + 28) : 65;
                        obj_heart.y = instance_exists(obj_uborder) ? (obj_uborder.y + 40) : 300;
                        obj_heart.movement = 0;
                        obj_heart.gravity = 0;
                        obj_heart.vspeed = 0;
                        obj_heart.hspeed = -3 / global.fps_scale;
                        obj_heart.sprite_index = spr_heartgtfo;
                        obj_heart.image_speed = 0.5 / global.fps_scale;
                        if (instance_exists(OBJ_WRITER))
                        {
                            with (OBJ_WRITER)
                            {
                                halt = 3;
                            }
                        }
                        global.xp += global.xpreward[3];
                        global.gold += global.goldreward[3];
                        tlvl = global.lv;
                        script_execute(scr_levelup);
                        if (levelup == 1)
                        {
                            snd_play(snd_levelup);
                        }
                        global.msc = 14;
                        instance_create(global.idealborder[0], global.idealborder[2], OBJ_INSTAWRITER);
                        global.talked = 90;
                        global.flag[11] = 1;
                        global.flag[24] += 1;
                        global.mnfight = 0;
                        global.myfight = 4;
                    }
                    global.mp_act_btl_room = -1;
                    global.mp_act_btl_t = 0;
                    global.mp_boss_wait_room = -1;
                    global.mp_boss_wait_t = 0;
                    global.mp_btl_sync_state = 0;
                    global.mp_btl_my_ready = 0;
                    global.mp_btl_dead = 0;
                    global.mp_toast = "HOST SAVASTAN KACTI! HERKES KACIYOR...";
                    global.mp_toast_t = 150;
                }
            }
            else if (_cmd == "W_PLOT" && _ep[2] != "")
            {
                var _wp = real(_ep[2]);
                var _wp_safe = global.interact == 0 && !instance_exists(OBJ_WRITER) && !instance_exists(obj_dialoguer) && (!variable_global_exists("mp_cs_grace_t") || global.mp_cs_grace_t <= 0) && (!variable_global_exists("mp_cs_peer_lock") || global.mp_cs_peer_lock == 0);
                if (_wp > global.plot && _wp_safe)
                {
                    global.plot = _wp;
                    global.mp_sync_plot = _wp;
                    global.mp_prev_plot = _wp;
                    global.mp_last_plot_val = _wp;
                    if (instance_exists(obj_plotswitch1) && _wp >= 4.5)
                    {
                        with (obj_plotswitch1)
                        {
                            on = 1;
                            image_index = 1;
                        }
                    }
                    if (instance_exists(obj_plotswitch2) && _wp >= 5)
                    {
                        with (obj_plotswitch2)
                        {
                            on = 1;
                            image_index = 1;
                        }
                    }
                    if (instance_exists(obj_plotswitch3) && _wp >= 13)
                    {
                        with (obj_plotswitch3)
                        {
                            on = 1;
                            image_index = 1;
                        }
                    }
                    if (room == room_tundra_iceentrance && _wp >= 63 && instance_exists(obj_specialdrophole) && !instance_exists(obj_fakebridge))
                    {
                        var _wfb = instance_create(obj_specialdrophole.x + 3, obj_specialdrophole.y, obj_fakebridge);
                        _wfb.justdoit = 1;
                        _wfb.alarm[3] = -1;
                    }
                    if (instance_exists(obj_xoxo) && ((room == room_tundra_xoxosmall && _wp >= 53) || (room == room_tundra_xoxopuzz && _wp >= 56) || (room == room_tundra_iceentrance && _wp >= 63)))
                    {
                        with (obj_xoxo)
                        {
                            image_index = 3;
                        }
                    }
                    if (instance_exists(obj_core_laserswitch) && _wp >= 180)
                    {
                        with (obj_core_laserswitch)
                        {
                            sprite_index = spr_onoffswitch_on;
                            if (con < 1)
                            {
                                con = 1;
                            }
                        }
                    }
                }
            }
            else if (_cmd == "W_FLAG" && _ep[2] != "" && _ep[3] != "")
            {
                var _wfi = floor(real(_ep[2]));
                var _wfv = real(_ep[3]);
                if (_wfi >= 20 && _wfi < 512 && _wfi != 24 && _wfi != 25 && _wfi != 28 && _wfi != 376 && _wfi != 388)
                {
                    global.flag[_wfi] = _wfv;
                    if (variable_global_exists("mp_sync_fready") && global.mp_sync_fready == 1)
                    {
                        global.mp_sync_flags[_wfi] = _wfv;
                    }
                    if (_wfi == 372 && _wfv == 1 && instance_exists(obj_laserswitch1))
                    {
                        with (obj_laserswitch1)
                        {
                            if (con < 2)
                            {
                                con = 2;
                                event_user(0);
                            }
                        }
                    }
                }
            }
            else if (_cmd == "FALL_HOLE" && _ep[2] != "" && _ep[3] != "" && _ep[4] != "")
            {
                var _fhrm = floor(real(_ep[2]));
                var _fhx = real(_ep[3]);
                var _fhy = real(_ep[4]);
                if (room == _fhrm && instance_number(obj_cosmetichole) < 200)
                {
                    var _fhdup = 0;
                    with (obj_cosmetichole)
                    {
                        if (point_distance(x, y, _fhx, _fhy) < 4)
                        {
                            _fhdup = 1;
                        }
                    }
                    if (_fhdup == 0)
                    {
                        instance_create(_fhx, _fhy, obj_cosmetichole);
                        snd_play(snd_noise);
                    }
                }
            }
            else if (_cmd == "FALL_SOLVE" && _ep[2] != "")
            {
                var _fsrm = floor(real(_ep[2]));
                if (room == _fsrm && room == room_ruins10)
                {
                    if (instance_exists(obj_holedown))
                    {
                        snd_play(snd_hero);
                        with (obj_cosmetichole)
                        {
                            destroyme = 1;
                        }
                        with (obj_holedown)
                        {
                            instance_destroy();
                        }
                    }
                }
            }
            else if (_cmd == "ROOM_SW" && _ep[2] != "" && _ep[3] != "" && _ep[4] != "" && _ep[5] != "")
            {
                var _swrm = floor(real(_ep[2]));
                var _swx = real(_ep[3]);
                var _swy = real(_ep[4]);
                var _swon = floor(real(_ep[5]));
                if (room == _swrm && instance_exists(obj_switch_room))
                {
                    with (obj_switch_room)
                    {
                        if (point_distance(x, y, _swx, _swy) < 16 && on != _swon)
                        {
                            if (on == 0)
                            {
                                event_user(0);
                            }
                            else
                            {
                                event_user(1);
                            }
                            snd_play(snd_switchpull_n);
                        }
                    }
                }
            }
            else if (_cmd == "ROOM_SW2" && _ep[2] != "" && _ep[3] == "wallswitch")
            {
                var _s2rm = floor(real(_ep[2]));
                if (room == _s2rm && instance_exists(obj_wallswitchcut1))
                {
                    with (obj_wallswitchcut1)
                    {
                        if (on < 2)
                        {
                            on = 2;
                            image_index = 1;
                            snd_play(snd_noise);
                        }
                    }
                }
            }
            else if (_cmd == "DLG_LOCK" && _ep[2] != "" && _ep[3] != "")
            {
                var _dlrm = floor(real(_ep[2]));
                var _dlst = floor(real(_ep[3]));
                if (_dlst == 1)
                {
                    if (room == _dlrm && !_in_any_btl && global.gamein == 1)
                    {
                        global.mp_dlg_lock_room = _dlrm;
                        global.mp_dlg_lock_t = floor(75 * max(1, global.fps_scale));
                    }
                }
                else if (_dlrm == -1 || room == _dlrm || (variable_global_exists("mp_dlg_lock_room") && global.mp_dlg_lock_room == _dlrm))
                {
                    global.mp_dlg_lock_t = 0;
                    global.mp_dlg_lock_room = -1;
                }
            }
        }
    }
    if (global.mp_is_host == 1 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0))
    {
        if (room == room_intromenu || room == room_savesettings)
        {
            global.mp_host_in_game_sent = 0;
        }
        else if (global.gamein == 1 && !_in_any_btl && room != room_settings && instance_exists(obj_mainchara) && (!variable_global_exists("mp_host_in_game_sent") || global.mp_host_in_game_sent == 0))
        {
            global.mp_host_in_game_sent = 1;
            if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
            {
                var _hlv_s = variable_global_exists("lv") ? max(1, floor(global.lv)) : 1;
                var _hmhp_s = variable_global_exists("maxhp") ? max(20, floor(global.maxhp)) : 20;
                external_call(global.mp_fn_send_event, "HOST_GAME_START|" + string(room) + "|" + string(floor(obj_mainchara.x)) + "|" + string(floor(obj_mainchara.y)) + "|" + string(_hlv_s) + "|" + string(_hmhp_s) + "|" + string(global.plot));
                global.mp_sync_dump_idx = 20;
            }
        }
    }
    if (!variable_global_exists("mp_sync_t"))
    {
        global.mp_sync_t = 0;
        global.mp_sync_plot = -1;
        global.mp_sync_fready = 0;
        global.mp_sync_prev_peers = 0;
        global.mp_sync_dump_idx = 512;
    }
    if (!variable_global_exists("mp_sync_dump_idx"))
    {
        global.mp_sync_dump_idx = 512;
    }
    if (!variable_global_exists("mp_cs_grace_t"))
    {
        global.mp_cs_grace_t = 0;
    }
    if (global.mp_cs_grace_t > 0)
    {
        global.mp_cs_grace_t -= 1;
    }
    if (global.mp_state == 3 && global.mp_peer_cnt > 0 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && global.gamein == 1 && room != room_intromenu && room != room_settings && room != room_savesettings && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
    {
        if (global.mp_sync_fready == 0)
        {
            for (var _sfi = 0; _sfi < 512; _sfi += 1)
            {
                global.mp_sync_flags[_sfi] = global.flag[_sfi];
            }
            global.mp_sync_plot = global.plot;
            global.mp_sync_fready = 1;
        }
        if (global.mp_is_host == 1 && global.mp_peer_cnt > global.mp_sync_prev_peers)
        {
            if (!_in_any_btl && instance_exists(obj_mainchara))
            {
                var _hlv_n = variable_global_exists("lv") ? max(1, floor(global.lv)) : 1;
                var _hmhp_n = variable_global_exists("maxhp") ? max(20, floor(global.maxhp)) : 20;
                external_call(global.mp_fn_send_event, "HOST_GAME_START|" + string(room) + "|" + string(floor(obj_mainchara.x)) + "|" + string(floor(obj_mainchara.y)) + "|" + string(_hlv_n) + "|" + string(_hmhp_n) + "|" + string(global.plot));
            }
            if (global.interact == 0 && !instance_exists(OBJ_WRITER) && !instance_exists(obj_dialoguer))
            {
                external_call(global.mp_fn_send_event, "W_PLOT|" + string(global.plot));
            }
            global.mp_sync_dump_idx = 20;
        }
        global.mp_sync_prev_peers = global.mp_peer_cnt;
        if (global.mp_is_host == 1 && global.mp_sync_dump_idx < 512)
        {
            var _dsent = 0;
            while (global.mp_sync_dump_idx < 512 && _dsent < 6)
            {
                var _di = global.mp_sync_dump_idx;
                global.mp_sync_dump_idx += 1;
                if (_di != 24 && _di != 25 && _di != 28 && _di != 376 && _di != 388 && global.flag[_di] != 0)
                {
                    external_call(global.mp_fn_send_event, "W_FLAG|" + string(_di) + "|" + string(global.flag[_di]));
                    _dsent += 1;
                }
            }
        }
        global.mp_sync_t += 1;
        if (global.mp_sync_t >= floor(6 * max(1, global.fps_scale)))
        {
            global.mp_sync_t = 0;
            if (global.interact == 0 && !instance_exists(OBJ_WRITER) && !instance_exists(obj_dialoguer))
            {
                if (global.plot > global.mp_sync_plot)
                {
                    global.mp_sync_plot = global.plot;
                    external_call(global.mp_fn_send_event, "W_PLOT|" + string(global.plot));
                }
                else if (global.plot < global.mp_sync_plot)
                {
                    global.mp_sync_plot = global.plot;
                }
            }
            var _fsent = 0;
            for (var _fi = 20; _fi < 512; _fi += 1)
            {
                if (_fi != 24 && _fi != 25 && _fi != 28 && _fi != 376 && _fi != 388 && global.flag[_fi] != global.mp_sync_flags[_fi])
                {
                    global.mp_sync_flags[_fi] = global.flag[_fi];
                    external_call(global.mp_fn_send_event, "W_FLAG|" + string(_fi) + "|" + string(global.flag[_fi]));
                    _fsent += 1;
                    if (_fsent >= 8)
                    {
                        break;
                    }
                }
            }
        }
    }
    else if (global.mp_state != 3 || global.mp_peer_cnt <= 0)
    {
        global.mp_sync_prev_peers = 0;
        global.mp_sync_dump_idx = 512;
    }
    if (!variable_global_exists("mp_dlg_lock_t"))
    {
        global.mp_dlg_lock_t = 0;
        global.mp_dlg_lock_room = -1;
        global.mp_dlg_locked_me = 0;
        global.mp_dlg_hb_t = 0;
        global.mp_dlg_was_open = 0;
        global.mp_dlg_last_rm = -1;
    }
    if (!variable_global_exists("mp_dlg_last_rm"))
    {
        global.mp_dlg_last_rm = -1;
    }
    var _my_dlg_act = (instance_exists(OBJ_WRITER) && global.interact != 0) || instance_exists(obj_dialoguer);
    if (_my_dlg_act && !_in_any_btl)
    {
        global.mp_was_in_dlg_t = floor(180 * max(1, global.fps_scale));
        global.mp_was_in_dlg_rm = room;
    }
    else if (global.mp_was_in_dlg_t > 0)
    {
        if (room != global.mp_was_in_dlg_rm || _in_any_btl)
        {
            global.mp_was_in_dlg_t = 0;
        }
        else
        {
            global.mp_was_in_dlg_t -= 1;
        }
    }
    var _dlg_ow_ok = global.mp_state == 3 && global.mp_peer_cnt > 0 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && global.gamein == 1 && !_in_any_btl && room != room_intromenu && room != room_settings && room != room_savesettings && global.mp_btl_sync_state == 0 && global.mp_chat_open == 0;
    if (_dlg_ow_ok && _my_dlg_act && global.mp_dlg_locked_me == 0)
    {
        if (global.mp_dlg_was_open == 0 || global.mp_dlg_last_rm != room || global.mp_dlg_hb_t >= floor(25 * max(1, global.fps_scale)))
        {
            if (global.mp_dlg_was_open == 1 && global.mp_dlg_last_rm != room && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
            {
                external_call(global.mp_fn_send_event, "DLG_LOCK|" + string(global.mp_dlg_last_rm) + "|0");
            }
            if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
            {
                external_call(global.mp_fn_send_event, "DLG_LOCK|" + string(room) + "|1");
            }
            global.mp_dlg_hb_t = 0;
            global.mp_dlg_last_rm = room;
        }
        else
        {
            global.mp_dlg_hb_t += 1;
        }
        global.mp_dlg_was_open = 1;
    }
    else if (global.mp_dlg_was_open == 1)
    {
        if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
        {
            external_call(global.mp_fn_send_event, "DLG_LOCK|" + string(global.mp_dlg_last_rm) + "|0");
        }
        global.mp_dlg_was_open = 0;
        global.mp_dlg_hb_t = 0;
    }
    if (global.mp_dlg_lock_t > 0)
    {
        global.mp_dlg_lock_t -= 1;
        var _shared_dlg = (global.mp_was_in_dlg_t > 0 && global.mp_was_in_dlg_rm == room) || (variable_global_exists("mp_cs_local_active") && global.mp_cs_local_active == 1);
        if (!_dlg_ow_ok || room != global.mp_dlg_lock_room || keyboard_check_pressed(vk_escape) || (!_shared_dlg && global.mp_dlg_locked_me == 0))
        {
            global.mp_dlg_lock_t = 0;
            global.mp_dlg_lock_room = -1;
        }
        else if (global.mp_cs_grace_t <= 0 && (!variable_global_exists("mp_cs_peer_lock") || global.mp_cs_peer_lock == 0) && !_my_dlg_act && global.interact == 0 && (!variable_global_exists("mp_host_menu") || global.mp_host_menu == 0) && (!variable_global_exists("mp_skin_menu") || global.mp_skin_menu == 0))
        {
            global.interact = 1;
            global.mp_dlg_locked_me = 1;
        }
    }
    if (global.mp_dlg_lock_t <= 0 && global.mp_dlg_locked_me == 1)
    {
        global.mp_dlg_locked_me = 0;
        if (global.interact == 1 && !_my_dlg_act && global.mp_btl_sync_state == 0 && global.mp_chat_open == 0 && global.mp_cs_held == 0 && (!variable_global_exists("mp_host_menu") || global.mp_host_menu == 0) && (!variable_global_exists("mp_skin_menu") || global.mp_skin_menu == 0))
        {
            global.interact = 0;
        }
    }
    if (variable_global_exists("mp_boss_wait_t") && global.mp_boss_wait_t > 0)
    {
        global.mp_boss_wait_t -= 1;
        if (global.mp_boss_wait_t <= 0)
        {
            global.mp_boss_wait_room = -1;
        }
        else if (global.mp_boss_wait_room > 0 && room == global.mp_boss_wait_room && global.gamein == 1 && !_in_any_btl && global.mp_btl_sync_state == 0 && room != room_intromenu && room != room_settings && room != room_savesettings)
        {
            global.mp_btl_sync_target_rm = global.mp_boss_wait_target;
            global.mp_btl_sync_bg = global.mp_boss_wait_bg;
            if (global.mp_boss_wait_bg >= 0)
            {
                global.battlegroup = global.mp_boss_wait_bg;
            }
            global.mp_boss_wait_room = -1;
            global.mp_boss_wait_t = 0;
            global.mp_btl_sync_state = 4;
            global.mp_btl_sync_t = 0;
            global.interact = 1;
            if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
            {
                external_call(global.mp_fn_send_event, "BATTLE_READY|" + string((global.mp_btl_sync_bg >= 0) ? global.mp_btl_sync_bg : global.mp_btl_sync_target_rm));
            }
            global.mp_toast = "Boss odasina gelindi! Savas basliyor...";
            global.mp_toast_t = 120;
        }
    }
    if (_in_any_btl && variable_global_exists("mp_act_btl_t") && global.mp_act_btl_t > 0)
    {
        global.mp_act_btl_room = -1;
        global.mp_act_btl_t = 0;
    }
    if (variable_global_exists("mp_act_btl_t") && global.mp_act_btl_t > 0)
    {
        var _lj_peer_btl = 0;
        for (var _lji = 0; _lji < global.mp_peer_cnt; _lji += 1)
        {
            if (global.mp_p_btl[_lji] == 1)
            {
                _lj_peer_btl = 1;
                break;
            }
        }
        if (_lj_peer_btl == 1)
        {
            global.mp_act_btl_t = max(global.mp_act_btl_t, floor(180 * max(1, global.fps_scale)));
        }
        else
        {
            global.mp_act_btl_t -= 1;
            if (global.mp_act_btl_t <= 0)
            {
                global.mp_act_btl_room = -1;
            }
        }
        if (global.mp_act_btl_room > 0 && room == global.mp_act_btl_room && _lj_peer_btl == 1 && global.gamein == 1 && !_in_any_btl && global.mp_btl_sync_state == 0 && global.interact == 0 && room != room_intromenu && room != room_settings && room != room_savesettings)
        {
            var _lj_rm = room_exists(global.mp_act_btl_target) ? global.mp_act_btl_target : 306;
            if (global.mp_act_btl_bg >= 0)
            {
                global.battlegroup = global.mp_act_btl_bg;
            }
            global.mp_act_btl_room = -1;
            global.mp_act_btl_t = 0;
            global.mp_boss_wait_room = -1;
            global.mp_boss_wait_t = 0;
            global.currentroom = room;
            if (room != room_water_undynehouse)
            {
                room_persistent = true;
            }
            global.mp_toast = "Odadaki savasa katiliniyor!";
            global.mp_toast_t = 120;
            if (!instance_exists(obj_fader))
            {
                instance_create(0, 0, obj_fader);
            }
            room_goto(_lj_rm);
        }
    }
    if (!variable_global_exists("mp_prev_inter"))
    {
        global.mp_prev_inter = global.interact;
    }
    if (!variable_global_exists("mp_cs_cd"))
    {
        global.mp_cs_cd = 0;
    }
    if (!variable_global_exists("mp_cs_local_active"))
    {
        global.mp_cs_local_active = 0;
    }
    if (!variable_global_exists("mp_cs_peer_lock"))
    {
        global.mp_cs_peer_lock = 0;
    }
    if (!variable_global_exists("mp_cs_lock_t"))
    {
        global.mp_cs_lock_t = 0;
    }
    if (!variable_global_exists("mp_cs_lock_rm"))
    {
        global.mp_cs_lock_rm = -1;
    }
    if (!variable_global_exists("mp_cs_held"))
    {
        global.mp_cs_held = 0;
    }
    if (!variable_global_exists("mp_last_plot_rm"))
    {
        global.mp_last_plot_rm = -1;
        global.mp_last_plot_val = -999;
    }
    if (global.mp_cs_cd > 0)
    {
        global.mp_cs_cd -= 1;
    }
    if (!variable_global_exists("mp_prev_rm"))
    {
        global.mp_prev_rm = room;
    }
    if (room != global.mp_prev_rm)
    {
        global.mp_prev_rm = room;
        if (global.mp_prev_inter == 3)
        {
            global.mp_prev_inter = 0;
        }
    }
    if (!variable_global_exists("mp_prev_plot"))
    {
        global.mp_prev_plot = global.plot;
    }
    if (!variable_global_exists("mp_recent_z_t"))
    {
        global.mp_recent_z_t = 0;
    }
    if (global.interact == 0 && !_in_any_btl && !instance_exists(OBJ_WRITER) && !instance_exists(obj_dialoguer))
    {
        global.mp_prev_plot = global.plot;
        if (control_check_pressed(0))
        {
            global.mp_recent_z_t = floor(8 * max(1, global.fps_scale));
        }
        else if (global.mp_recent_z_t > 0)
        {
            global.mp_recent_z_t -= 1;
        }
    }
    else if (global.mp_recent_z_t > 0)
    {
        global.mp_recent_z_t -= 1;
    }
    if (global.mp_cs_peer_lock == 1)
    {
        global.mp_cs_lock_t += 1;
        var _cs_free = room != global.mp_cs_lock_rm || _in_any_btl || global.mp_peer_cnt <= 0 || keyboard_check_pressed(vk_escape) || global.mp_cs_lock_t >= floor(450 * max(1, global.fps_scale));
        if (_cs_free)
        {
            global.mp_cs_peer_lock = 0;
            global.mp_cs_lock_t = 0;
            if (global.mp_cs_held == 1)
            {
                global.mp_cs_held = 0;
                if (global.interact == 1 && !instance_exists(obj_dialoguer) && !instance_exists(OBJ_WRITER))
                {
                    global.interact = 0;
                }
            }
        }
        else if (instance_exists(obj_dialoguer) || instance_exists(OBJ_WRITER) || instance_exists(obj_torhandhold1) || global.interact >= 2)
        {
            global.mp_cs_peer_lock = 0;
            global.mp_cs_held = 0;
        }
        else if (global.mp_cs_lock_t >= floor(24 * max(1, global.fps_scale)))
        {
            if (global.interact == 0)
            {
                global.interact = 1;
                global.mp_cs_held = 1;
                global.mp_toast = "Arkadasin ara sahnede... ([ESC] serbest kal)";
                global.mp_toast_t = 120;
            }
        }
    }
    var _cs_env_busy = (variable_global_exists("phasing") && global.phasing != 0) || (variable_global_exists("mp_ice_t") && global.mp_ice_t > 0) || (variable_global_exists("menuno") && global.menuno >= 0) || instance_exists(obj_falltransition) || instance_exists(obj_conveyorsnapper) || instance_exists(obj_snowhat) || (instance_exists(obj_bounceright) && obj_bounceright.con > 0) || (instance_exists(obj_alphysconveyor) && obj_alphysconveyor.col > 0) || (instance_exists(obj_boardride_a) && obj_boardride_a.active >= 2 && obj_boardride_a.active <= 4) || (instance_exists(obj_carrybird) && obj_carrybird.carry > 0) || (instance_exists(obj_teleigloo) && obj_teleigloo.con > 0) || (instance_exists(obj_waterpushrockgen) && obj_waterpushrockgen.falling == 1);
    if (global.mp_peer_cnt > 0 && global.mp_cs_cd <= 0 && global.mp_cs_peer_lock == 0 && global.mp_cs_held == 0 && (!variable_global_exists("mp_dlg_locked_me") || global.mp_dlg_locked_me == 0) && (!variable_global_exists("mp_host_menu") || global.mp_host_menu == 0) && (!variable_global_exists("mp_skin_menu") || global.mp_skin_menu == 0) && !_cs_env_busy && global.gamein == 1 && !_in_any_btl && global.mp_btl_sync_state == 0 && global.mp_chat_open == 0 && instance_exists(obj_mainchara) && obj_mainchara.y >= 0 && global.msc != 15 && room != room_intromenu && room != room_settings && room != room_savesettings)
    {
        if ((global.mp_prev_inter == 0 || global.mp_prev_inter == 3) && (global.interact == 1 || global.interact == 2 || global.interact == 6 || global.interact == 99))
        {
            var _cs_is_talk = (global.mp_recent_z_t > 0) ? 1 : 0;
            if (_cs_is_talk == 0 && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
            {
                var _cs_fc = variable_global_exists("facing") ? clamp(floor(global.facing), 0, 3) : 0;
                external_call(global.mp_fn_send_event, "CS_GO|" + string(room) + "|" + string(global.mp_prev_plot) + "|" + string(floor(obj_mainchara.x)) + "|" + string(floor(obj_mainchara.y)) + "|" + string(_cs_fc) + "|0");
                global.mp_cs_cd = floor(45 * max(1, global.fps_scale));
                global.mp_cs_local_active = 1;
            }
        }
    }
    if (global.mp_cs_local_active == 1 && global.interact == 0 && !_in_any_btl)
    {
        global.mp_cs_local_active = 0;
        if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
        {
            external_call(global.mp_fn_send_event, "CS_END|" + string(room));
        }
    }
    global.mp_prev_inter = global.interact;
    if (global.mp_btl_sync_state == 1)
    {
        global.mp_btl_sync_t += 1;
        var _is_mb = variable_global_exists("mp_btl_is_boss") && global.mp_btl_is_boss == 1;
        if (_is_mb)
        {
            global.mp_btl_need_cnt = min(max(1, global.mp_btl_need_cnt), max(0, global.mp_peer_cnt));
            if (global.mp_is_host == 1 && (control_check_pressed(0) || keyboard_check_pressed(vk_enter)) && instance_exists(obj_mainchara))
            {
                control_clear(0);
                if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
                {
                    external_call(global.mp_fn_send_event, "HOST_WARP|" + string(room) + "|" + string(floor(obj_mainchara.x)) + "|" + string(floor(obj_mainchara.y)));
                }
                global.mp_toast = "TUM OYUNCULAR BOSS ODASINA CAGRILDI!";
                global.mp_toast_t = 120;
                snd_play(snd_select);
            }
        }
        var _can_go_mb = _is_mb && (global.mp_peer_cnt == 0 || (global.mp_is_host == 1 && keyboard_check_pressed(vk_escape)));
        var _can_go_nm = !_is_mb && (global.mp_btl_sync_t >= (300 * global.fps_scale) || control_check_pressed(1) || keyboard_check_pressed(vk_escape));
        if (_can_go_mb || _can_go_nm)
        {
            if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
            {
                if (global.mp_btl_sync_target_rm != 306 && room_exists(global.mp_btl_sync_target_rm))
                {
                    external_call(global.mp_fn_send_event, "BATTLE_START_ROOM|" + string(global.mp_btl_sync_target_rm));
                }
                else
                {
                    external_call(global.mp_fn_send_event, "BATTLE_START|" + string(global.mp_btl_sync_bg));
                }
            }
            global.mp_btl_sync_state = 2;
            control_clear(1);
        }
    }
    else if (global.mp_btl_sync_state == 5)
    {
        global.mp_btl_sync_t += 1;
        if (!instance_exists(OBJ_WRITER) || global.mp_btl_sync_t >= (240 * global.fps_scale))
        {
            if (instance_exists(OBJ_WRITER))
            {
                with (OBJ_WRITER)
                {
                    instance_destroy();
                }
            }
            global.mp_btl_sync_state = 4;
            global.mp_btl_sync_t = 0;
            global.interact = 1;
            if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
            {
                external_call(global.mp_fn_send_event, "BATTLE_READY|" + string(global.mp_btl_sync_bg));
            }
        }
    }
    else if (global.mp_btl_sync_state == 4)
    {
        global.mp_btl_sync_t += 1;
        if (global.mp_btl_sync_t >= (45 * global.fps_scale) && !_in_any_btl)
        {
            var _g_rm = room_exists(global.mp_btl_sync_target_rm) ? global.mp_btl_sync_target_rm : 306;
            global.mp_btl_sync_state = 0;
            global.mp_btl_sync_t = 0;
            global.currentroom = room;
            if (room != room_water_undynehouse)
            {
                room_persistent = true;
            }
            if (!instance_exists(obj_fader))
            {
                instance_create(0, 0, obj_fader);
            }
            room_goto(_g_rm);
        }
    }
    if (global.mp_chat_open == 0 && global.mp_btl_sync_state == 0 && global.mp_peer_cnt > 0 && global.gamein == 1 && instance_exists(obj_mainchara) && global.interact == 0 && global.ut_typing == 0 && global.ut_rebinding == 0 && !_in_any_btl && room != room_settings && room != room_savesettings && room != room_intromenu && keyboard_check_pressed(vk_f7))
    {
        var _wp_i = -1;
        if (variable_global_exists("mp_boss_wait_t") && global.mp_boss_wait_t > 0 && variable_global_exists("mp_boss_wait_room") && global.mp_boss_wait_room > 0)
        {
            for (var _wbi = 0; _wbi < global.mp_peer_cnt; _wbi += 1)
            {
                if (global.mp_p_room[_wbi] == global.mp_boss_wait_room)
                {
                    _wp_i = _wbi;
                    break;
                }
            }
        }
        if (_wp_i < 0)
        {
            for (var _wi = 0; _wi < global.mp_peer_cnt; _wi += 1)
            {
                var _wrm = global.mp_p_room[_wi];
                if (_wrm >= 0 && _wrm != 306 && _wrm != 3 && _wrm != 288 && _wrm != 336 && global.mp_p_btl[_wi] == 0)
                {
                    _wp_i = _wi;
                    break;
                }
            }
        }
        if (_wp_i >= 0)
        {
            global.mp_warp_room = global.mp_p_room[_wp_i];
            global.mp_warp_x = global.mp_p_x[_wp_i];
            global.mp_warp_y = global.mp_p_y[_wp_i];
            global.mp_warp_pending = 1;
            if (room == global.mp_warp_room)
            {
                obj_mainchara.x = global.mp_warp_x;
                obj_mainchara.y = global.mp_warp_y;
                global.mp_warp_pending = 0;
                global.mp_toast = "Arkadasinin yanina isinlandin!";
                global.mp_toast_t = 120;
            }
            else
            {
                room_persistent = false;
                room_goto(global.mp_warp_room);
            }
            snd_play(snd_select);
        }
        else
        {
            global.mp_toast = "Arkadasin su an haritada degil!";
            global.mp_toast_t = 120;
            snd_play(snd_squeak);
        }
    }
    if (global.mp_chat_open == 0)
    {
        var _t_ok = !variable_global_exists("key_up") || (global.key_up != 84 && global.key_down != 84 && global.key_left != 84 && global.key_right != 84 && global.key_confirm != 84 && global.key_cancel != 84 && global.key_menu != 84);
        if (_t_ok && global.mp_btl_sync_state == 0 && global.gamein == 1 && global.ut_typing == 0 && global.ut_rebinding == 0 && room != room_settings && room != room_savesettings && room != room_intromenu && keyboard_check_pressed(ord("T")))
        {
            global.mp_chat_prev_int = global.interact;
            global.mp_chat_open = 1;
            global.ut_typing = 1;
            global.mp_chat_str = "";
            keyboard_string = "";
            if (global.interact == 0 && !_in_any_btl)
            {
                global.interact = 1;
            }
            control_clear(0);
            control_clear(1);
            control_clear(2);
        }
    }
    else if (room == room_settings || room == room_savesettings || room == room_intromenu)
    {
        global.mp_chat_open = 0;
        global.ut_typing = 0;
        if (variable_global_exists("mp_chat_prev_int"))
        {
            global.interact = global.mp_chat_prev_int;
        }
    }
    else if (keyboard_check_pressed(vk_escape))
    {
        global.mp_chat_open = 0;
        global.ut_typing = 0;
        global.mp_cs_cd = floor(30 * max(1, global.fps_scale));
        if (!_in_any_btl)
        {
            global.interact = (instance_exists(OBJ_WRITER) || instance_exists(obj_dialoguer)) ? (variable_global_exists("mp_chat_prev_int") ? global.mp_chat_prev_int : 1) : 0;
        }
        global.mp_prev_inter = global.interact;
        keyboard_clear(vk_escape);
        control_clear(0);
        control_clear(1);
        control_clear(2);
    }
    else if (keyboard_check_pressed(vk_enter))
    {
        var _cmsg = string_replace_all(global.mp_chat_str, "|", " ");
        if (_cmsg != "")
        {
            external_call(global.mp_fn_send_chat, _cmsg);
            global.mp_local_chat = _cmsg;
            global.mp_local_chat_t = 300;
            trophy_unlock("coop_chat");
        }
        global.mp_chat_open = 0;
        global.ut_typing = 0;
        global.mp_cs_cd = floor(30 * max(1, global.fps_scale));
        if (!_in_any_btl)
        {
            global.interact = (instance_exists(OBJ_WRITER) || instance_exists(obj_dialoguer)) ? (variable_global_exists("mp_chat_prev_int") ? global.mp_chat_prev_int : 1) : 0;
        }
        global.mp_prev_inter = global.interact;
        keyboard_clear(vk_enter);
        control_clear(0);
        control_clear(1);
        control_clear(2);
    }
    else
    {
        if (string_length(keyboard_string) > 60)
        {
            keyboard_string = string_copy(keyboard_string, 1, 60);
        }
        global.mp_chat_str = string_replace_all(keyboard_string, "|", "");
    }
}
else if (global.mp_bot_cnt > 0)
{
    if (!variable_global_exists("skin_orig"))
    {
        scr_skin_init();
    }
    if (!variable_global_exists("mp_p_sid"))
    {
        for (var _bi0 = 0; _bi0 < 8; _bi0 += 1)
        {
            global.mp_p_sid[_bi0] = "";
            global.mp_p_name[_bi0] = "";
            global.mp_p_room[_bi0] = -1;
            global.mp_p_tx[_bi0] = 0;
            global.mp_p_ty[_bi0] = 0;
            global.mp_p_x[_bi0] = 0;
            global.mp_p_y[_bi0] = 0;
            global.mp_p_face[_bi0] = 0;
            global.mp_p_frame[_bi0] = 0;
            global.mp_p_btl[_bi0] = 0;
            global.mp_p_hp[_bi0] = 20;
            global.mp_p_mhp[_bi0] = 20;
            global.mp_p_lv[_bi0] = 1;
            global.mp_p_soul[_bi0] = 0;
            global.mp_p_srev[_bi0] = 0;
            global.mp_p_loaded_rev[_bi0] = -1;
            global.mp_p_chat[_bi0] = "";
            global.mp_p_cage[_bi0] = 99999;
            for (var _bd0 = 0; _bd0 < 4; _bd0 += 1)
            {
                global.mp_p_spr[(_bi0 * 4) + _bd0] = global.skin_orig[_bd0];
                global.mp_p_sown[(_bi0 * 4) + _bd0] = 0;
            }
        }
    }
    var _bn = clamp(floor(global.mp_bot_cnt), 1, 3);
    global.mp_bot_active = 1;
    global.mp_state = 3;
    global.mp_lobby_id = "TEST_BOT";
    global.mp_is_host = (global.mp_bot_role == 0) ? 1 : 0;
    global.mp_member_cnt = 1 + _bn;
    global.mp_peer_cnt = _bn;
    global.mp_status_msg = "TEST BOTU AKTIF (" + string(global.mp_member_cnt) + "/4)";
    global.mp_bot_t += 1;
    var _bfps = max(1, global.fps_scale);
    var _bpl = instance_exists(obj_mainchara) ? 1576 : (instance_exists(obj_mainchara_fake) ? 1583 : -4);
    if (global.mp_bot_chat_timer > 0)
    {
        global.mp_bot_chat_timer -= 1;
        if (global.mp_bot_chat_timer == 0)
        {
            global.mp_bot_chat_msg = "";
        }
    }
    if (global.mp_bot_reply_t > 0)
    {
        global.mp_bot_reply_t -= 1;
        if (global.mp_bot_reply_t == 0 && global.mp_bot_chat == 1)
        {
            var _rep_i = floor(global.mp_bot_t / 7) % 4;
            if (_rep_i == 0)
            {
                global.mp_bot_chat_msg = "Tamamdır!";
            }
            else if (_rep_i == 1)
            {
                global.mp_bot_chat_msg = "Harika görünüyor!";
            }
            else if (_rep_i == 2)
            {
                global.mp_bot_chat_msg = "Hazırım, gidelim!";
            }
            else
            {
                global.mp_bot_chat_msg = "Anlaşıldı Co-op!";
            }
            global.mp_bot_chat_timer = floor(200 * _bfps);
        }
    }
    else if (global.mp_bot_chat == 1 && instance_exists(obj_mainchara) && global.mp_bot_chat_timer == 0 && (global.mp_bot_t % floor(420 * _bfps)) == floor(90 * _bfps))
    {
        var _ch_i = floor(global.mp_bot_t / max(1, floor(420 * _bfps))) % 4;
        if (_ch_i == 0)
        {
            global.mp_bot_chat_msg = "Selam Co-op!";
        }
        else if (_ch_i == 1)
        {
            global.mp_bot_chat_msg = "F8: Savaş  F9: Ruh";
        }
        else if (_ch_i == 2)
        {
            global.mp_bot_chat_msg = "Skinin çok iyi!";
        }
        else
        {
            global.mp_bot_chat_msg = "T ile bana yaz!";
        }
        global.mp_bot_chat_timer = floor(180 * _bfps);
    }
    var _bl_f = clamp(0.35 / _bfps, 0.14, 0.45);
    for (var _bi = 0; _bi < _bn; _bi += 1)
    {
        global.mp_p_sid[_bi] = "BOT_" + string(_bi);
        if (_bi == 0)
        {
            global.mp_p_name[_bi] = "TestBot";
        }
        else if (_bi == 1)
        {
            global.mp_p_name[_bi] = "Bot_2";
        }
        else
        {
            global.mp_p_name[_bi] = "Bot_3";
        }
        global.mp_p_lv[_bi] = variable_global_exists("lv") ? max(1, floor(global.lv)) : 1;
        global.mp_p_mhp[_bi] = variable_global_exists("maxhp") ? max(20, floor(global.maxhp)) : 20;
        if (_in_any_btl)
        {
            if (!variable_global_exists("mp_bot_hp_val") || array_length_1d(global.mp_bot_hp_val) <= _bi)
            {
                global.mp_bot_hp_val[_bi] = global.mp_p_mhp[_bi];
            }
            global.mp_p_hp[_bi] = clamp(floor(global.mp_bot_hp_val[_bi]), 0, global.mp_p_mhp[_bi]);
        }
        else
        {
            global.mp_bot_hp_val[_bi] = global.mp_p_mhp[_bi];
            global.mp_p_hp[_bi] = global.mp_p_mhp[_bi];
        }
        global.mp_p_soul[_bi] = (global.mp_bot_soul + _bi) % 11;
        for (var _bd = 0; _bd < 4; _bd += 1)
        {
            var _bsi = (_bi * 4) + _bd;
            if (global.mp_p_sown[_bsi] == 1 && sprite_exists(global.mp_p_spr[_bsi]))
            {
                sprite_delete(global.mp_p_spr[_bsi]);
            }
            global.mp_p_sown[_bsi] = 0;
        }
        if (global.mp_bot_skin == 1)
        {
            global.mp_p_spr[(_bi * 4) + 0] = 1131;
            global.mp_p_spr[(_bi * 4) + 1] = 1132;
            global.mp_p_spr[(_bi * 4) + 2] = 1133;
            global.mp_p_spr[(_bi * 4) + 3] = 1134;
        }
        else
        {
            global.mp_p_spr[(_bi * 4) + 0] = global.skin_orig[0];
            global.mp_p_spr[(_bi * 4) + 1] = global.skin_orig[1];
            global.mp_p_spr[(_bi * 4) + 2] = global.skin_orig[2];
            global.mp_p_spr[(_bi * 4) + 3] = global.skin_orig[3];
        }
        if (_in_any_btl)
        {
            if (!variable_global_exists("mp_bot_inv") || array_length_1d(global.mp_bot_inv) <= _bi)
            {
                global.mp_bot_inv[_bi] = 0;
            }
            if (global.mp_bot_inv[_bi] > 0)
            {
                global.mp_bot_inv[_bi] -= 1;
            }
            var _minx = 240;
            var _maxx = 390;
            var _miny = 258;
            var _maxy = 372;
            if (instance_exists(obj_lborder) && instance_exists(obj_rborder) && instance_exists(obj_uborder) && instance_exists(obj_dborder))
            {
                _minx = obj_lborder.x + 8;
                _maxx = max(_minx + 8, obj_rborder.x - 20);
                _miny = obj_uborder.y + 8;
                _maxy = max(_miny + 8, obj_dborder.y - 20);
            }
            var _bcx = ((_minx + _maxx) * 0.5) + ((((_bi % 2) == 0) ? 1 : -1) * (14 + (_bi * 6)));
            var _bcy = (_miny + _maxy) * 0.5;
            var _dodging = room != room_battle || (variable_global_exists("mnfight") && global.mnfight == 2);
            if (global.mp_p_hp[_bi] <= 0)
            {
                global.mp_p_btl[_bi] = 0;
            }
            else if (!_dodging)
            {
                global.mp_p_x[_bi] = clamp(_bcx, _minx, _maxx);
                global.mp_p_y[_bi] = clamp(_bcy, _miny, _maxy);
                global.mp_p_btl[_bi] = 1;
            }
            else
            {
                if (global.mp_p_btl[_bi] == 0 || global.mp_p_x[_bi] < (_minx - 30) || global.mp_p_x[_bi] > (_maxx + 30) || global.mp_p_y[_bi] < (_miny - 30) || global.mp_p_y[_bi] > (_maxy + 30))
                {
                    global.mp_p_x[_bi] = clamp(_bcx, _minx, _maxx);
                    global.mp_p_y[_bi] = clamp(_bcy, _miny, _maxy);
                }
                global._mp_ai_x = global.mp_p_x[_bi];
                global._mp_ai_y = global.mp_p_y[_bi];
                global._mp_ai_bl = _minx;
                global._mp_ai_br = _maxx + 12;
                global._mp_ai_bt = _miny;
                global._mp_ai_bb = _maxy + 12;
                global._mp_ai_m0 = (variable_global_exists("monsterinstance") && global.monster[0] == 1) ? global.monsterinstance[0] : -4;
                global._mp_ai_m1 = (variable_global_exists("monsterinstance") && global.monster[1] == 1) ? global.monsterinstance[1] : -4;
                global._mp_ai_m2 = (variable_global_exists("monsterinstance") && global.monster[2] == 1) ? global.monsterinstance[2] : -4;
                global._mp_ai_rx = 0;
                global._mp_ai_ry = 0;
                global._mp_ai_hit = 0;
                with (all)
                {
                    if (visible && sprite_index >= spr_undertaletitle && depth < 50 && id != global._mp_ai_m0 && id != global._mp_ai_m1 && id != global._mp_ai_m2 && object_index != obj_heart && object_index != obj_heart_sansbattle && object_index != obj_fakeheart && object_index != obj_vsflowey_heart && object_index != obj_uborder && object_index != obj_dborder && object_index != obj_lborder && object_index != obj_rborder && object_index != obj_battlebg && object_index != obj_battlecontroller && object_index != obj_fightbt && object_index != obj_talkbt && object_index != obj_itembt && object_index != obj_sparebt && object_index != obj_hpname && object_index != obj_dmgwriter && object_index != obj_slice && object_index != obj_fader && object_index != obj_time && object_index != OBJ_WRITER && object_index != OBJ_INSTAWRITER && object_index != obj_target && object_index != obj_targetchoice)
                    {
                        var _bw = bbox_right - bbox_left;
                        var _bh = bbox_bottom - bbox_top;
                        if (_bw > 1 && _bh > 1 && !(_bw > 220 && _bh > 140))
                        {
                            if (bbox_right >= (global._mp_ai_bl - 28) && bbox_left <= (global._mp_ai_br + 28) && bbox_bottom >= (global._mp_ai_bt - 28) && bbox_top <= (global._mp_ai_bb + 28))
                            {
                                var _scx = global._mp_ai_x + 8;
                                var _scy = global._mp_ai_y + 8;
                                var _clx = clamp(_scx, bbox_left, bbox_right);
                                var _cly = clamp(_scy, bbox_top, bbox_bottom);
                                var _add = point_distance(_scx, _scy, _clx, _cly);
                                if (_add < 58)
                                {
                                    var _ux = _scx - _clx;
                                    var _uy = _scy - _cly;
                                    if (_add < 0.5)
                                    {
                                        _ux = _scx - ((bbox_left + bbox_right) * 0.5);
                                        _uy = _scy - ((bbox_top + bbox_bottom) * 0.5);
                                        var _ud = max(0.5, point_distance(0, 0, _ux, _uy));
                                        _ux /= _ud;
                                        _uy /= _ud;
                                    }
                                    else
                                    {
                                        _ux /= _add;
                                        _uy /= _add;
                                    }
                                    var _af = (58 - _add) / max(5, _add);
                                    global._mp_ai_rx += (_ux * _af);
                                    global._mp_ai_ry += (_uy * _af);
                                }
                                if (_add <= 5.5)
                                {
                                    global._mp_ai_hit = 1;
                                }
                            }
                        }
                    }
                }
                var _vx = (global._mp_ai_rx * 2.6) + ((_bcx - global.mp_p_x[_bi]) * 0.022) + (cos((global.mp_bot_t * (0.04 / _bfps)) + (_bi * 2.3)) * 0.2);
                var _vy = (global._mp_ai_ry * 2.6) + ((_bcy - global.mp_p_y[_bi]) * 0.022) + (sin((global.mp_bot_t * (0.033 / _bfps)) + (_bi * 1.7)) * 0.2);
                var _vlen = point_distance(0, 0, _vx, _vy);
                var _bspd = 3.2 / _bfps;
                if (_vlen > _bspd)
                {
                    _vx = (_vx / _vlen) * _bspd;
                    _vy = (_vy / _vlen) * _bspd;
                }
                global.mp_p_x[_bi] = clamp(global.mp_p_x[_bi] + _vx, _minx, _maxx);
                global.mp_p_y[_bi] = clamp(global.mp_p_y[_bi] + _vy, _miny, _maxy);
                if (global._mp_ai_hit == 1 && global.mp_bot_inv[_bi] <= 0 && room == room_battle)
                {
                    var _b_own_def = (variable_global_exists("mp_bot_adef") && array_length_1d(global.mp_bot_adef) > _bi) ? global.mp_bot_adef[_bi] : 0;
                    var _bdef = (variable_global_exists("df") ? global.df : 10) + (variable_global_exists("adef") ? global.adef : 0) + _b_own_def;
                    var _bhit = max(1, round(max(4, global.mp_p_mhp[_bi] * 0.16) - floor(_bdef * 0.18)));
                    global.mp_bot_hp_val[_bi] = max(0, global.mp_bot_hp_val[_bi] - _bhit);
                    global.mp_p_hp[_bi] = global.mp_bot_hp_val[_bi];
                    global.mp_bot_inv[_bi] = floor(45 * _bfps);
                    snd_play(snd_hurt1);
                    if (global.mp_bot_hp_val[_bi] <= 0)
                    {
                        global.mp_toast = global.mp_p_name[_bi] + " dustu! ESYA ile 1 kez canlandirabilirsin!";
                        global.mp_toast_t = 160;
                    }
                }
                global.mp_p_btl[_bi] = (global.mp_p_hp[_bi] > 0) ? 1 : 0;
            }
            global.mp_p_room[_bi] = variable_global_exists("currentroom") ? global.currentroom : 6;
            global.mp_p_face[_bi] = 0;
            global.mp_p_frame[_bi] = 0;
        }
        else if (_bpl != -4 && instance_exists(_bpl))
        {
            global.mp_p_btl[_bi] = 0;
            global.mp_p_room[_bi] = room;
        }
        else
        {
            global.mp_p_btl[_bi] = 0;
            global.mp_p_room[_bi] = 68;
            global.mp_p_x[_bi] = 180 + (_bi * 22);
            global.mp_p_y[_bi] = 160;
            global.mp_p_face[_bi] = 0;
            global.mp_p_frame[_bi] = 0;
        }
        if (_bi == 0 && global.mp_bot_chat_timer > 0)
        {
            global.mp_p_chat[_bi] = global.mp_bot_chat_msg;
            global.mp_p_cage[_bi] = 0;
        }
        else
        {
            global.mp_p_chat[_bi] = "";
            global.mp_p_cage[_bi] = 99999;
        }
    }
    if (global.mp_btl_sync_state == 1)
    {
        global.mp_btl_sync_t += 1;
        var _bwait = 45 * _bfps;
        if (global.mp_bot_sync == 1)
        {
            _bwait = 8 * _bfps;
        }
        else if (global.mp_bot_sync == 2)
        {
            _bwait = 120 * _bfps;
        }
        if (global.mp_btl_sync_t >= _bwait || control_check_pressed(1) || keyboard_check_pressed(vk_escape))
        {
            global.mp_btl_sync_state = 2;
            control_clear(1);
        }
    }
    else if (global.mp_btl_sync_state == 5)
    {
        global.mp_btl_sync_t += 1;
        if (!instance_exists(OBJ_WRITER) || global.mp_btl_sync_t >= (240 * _bfps))
        {
            if (instance_exists(OBJ_WRITER))
            {
                with (OBJ_WRITER)
                {
                    instance_destroy();
                }
            }
            global.mp_btl_sync_state = 4;
            global.mp_btl_sync_t = 0;
            global.interact = 1;
        }
    }
    else if (global.mp_btl_sync_state == 4)
    {
        global.mp_btl_sync_t += 1;
        if (global.mp_btl_sync_t >= (35 * _bfps) && !_in_any_btl)
        {
            var _bg_rm = room_exists(global.mp_btl_sync_target_rm) ? global.mp_btl_sync_target_rm : 306;
            global.mp_btl_sync_state = 0;
            global.mp_btl_sync_t = 0;
            global.currentroom = room;
            if (room != room_water_undynehouse)
            {
                room_persistent = true;
            }
            if (!instance_exists(obj_fader))
            {
                instance_create(0, 0, obj_fader);
            }
            room_goto(_bg_rm);
        }
    }
    var _ow_ok = global.mp_chat_open == 0 && global.mp_btl_sync_state == 0 && global.gamein == 1 && instance_exists(obj_mainchara) && global.ut_typing == 0 && global.ut_rebinding == 0 && !_in_any_btl && room != room_settings && room != room_savesettings && room != room_intromenu;
    if (_ow_ok && global.interact == 0 && keyboard_check_pressed(vk_f7))
    {
        obj_mainchara.x = global.mp_p_x[0];
        obj_mainchara.y = global.mp_p_y[0];
        global.mp_toast = "TestBot yanina isinlandin!";
        global.mp_toast_t = 120;
        snd_play(snd_select);
    }
    if (_ow_ok && keyboard_check_pressed(vk_f8))
    {
        if (variable_global_exists("fps_scale") && global.fps_scale > 0)
        {
            room_speed = 30 * global.fps_scale;
        }
        if (room == room_area1_2)
        {
            global.mp_btl_sync_target_rm = 307;
            global.mp_btl_sync_bg = -1;
        }
        else
        {
            global.battlegroup = 5;
            global.mp_btl_sync_bg = 5;
            global.mp_btl_sync_target_rm = 306;
        }
        if (instance_exists(OBJ_WRITER))
        {
            with (OBJ_WRITER)
            {
                var _last = array_length_1d(mystring) - 1;
                while (_last > 0 && (mystring[_last] == "%%%" || mystring[_last] == ""))
                {
                    _last -= 1;
                }
                if (stringno < _last)
                {
                    stringno = _last;
                    originalstring = scr_replace_buttons_pc(mystring[stringno]);
                    stringpos = 0;
                    halt = 0;
                    alarm[0] = max(1, textspeed * global.fps_scale);
                }
            }
            global.mp_btl_sync_state = 5;
            global.mp_btl_sync_t = 0;
        }
        else
        {
            global.mp_btl_sync_state = 4;
            global.mp_btl_sync_t = 0;
            global.interact = 1;
        }
        snd_play(snd_select);
    }
    if (_ow_ok && global.interact == 0 && keyboard_check_pressed(vk_f9))
    {
        global.mp_bot_soul = (global.mp_bot_soul + 1) % 11;
        global.mp_bot_chat_msg = "Yeni ruhum nasıl?";
        global.mp_bot_chat_timer = floor(150 * _bfps);
        global.mp_toast = "TestBot ruhu degisti (#" + string(global.mp_bot_soul) + ")";
        global.mp_toast_t = 120;
        snd_play(snd_squeak);
    }
    if (global.mp_chat_open == 0)
    {
        var _bt_ok = !variable_global_exists("key_up") || (global.key_up != 84 && global.key_down != 84 && global.key_left != 84 && global.key_right != 84 && global.key_confirm != 84 && global.key_cancel != 84 && global.key_menu != 84);
        if (_bt_ok && global.mp_btl_sync_state == 0 && global.gamein == 1 && global.ut_typing == 0 && global.ut_rebinding == 0 && room != room_settings && room != room_savesettings && room != room_intromenu && keyboard_check_pressed(ord("T")))
        {
            global.mp_chat_prev_int = global.interact;
            global.mp_chat_open = 1;
            global.ut_typing = 1;
            global.mp_chat_str = "";
            keyboard_string = "";
            if (global.interact == 0 && !_in_any_btl)
            {
                global.interact = 1;
            }
            control_clear(0);
            control_clear(1);
            control_clear(2);
        }
    }
    else if (room == room_settings || room == room_savesettings || room == room_intromenu)
    {
        global.mp_chat_open = 0;
        global.ut_typing = 0;
        if (variable_global_exists("mp_chat_prev_int"))
        {
            global.interact = global.mp_chat_prev_int;
        }
    }
    else if (keyboard_check_pressed(vk_escape))
    {
        global.mp_chat_open = 0;
        global.ut_typing = 0;
        if (!_in_any_btl)
        {
            global.interact = (instance_exists(OBJ_WRITER) || instance_exists(obj_dialoguer)) ? (variable_global_exists("mp_chat_prev_int") ? global.mp_chat_prev_int : 1) : 0;
        }
        keyboard_clear(vk_escape);
        control_clear(0);
        control_clear(1);
        control_clear(2);
    }
    else if (keyboard_check_pressed(vk_enter))
    {
        var _bcmsg = string_replace_all(global.mp_chat_str, "|", " ");
        if (_bcmsg != "")
        {
            global.mp_local_chat = _bcmsg;
            global.mp_local_chat_t = 300;
            trophy_unlock("coop_chat");
            if (global.mp_bot_chat == 1)
            {
                global.mp_bot_reply_t = floor(24 * _bfps);
            }
        }
        global.mp_chat_open = 0;
        global.ut_typing = 0;
        if (!_in_any_btl)
        {
            global.interact = (instance_exists(OBJ_WRITER) || instance_exists(obj_dialoguer)) ? (variable_global_exists("mp_chat_prev_int") ? global.mp_chat_prev_int : 1) : 0;
        }
        keyboard_clear(vk_enter);
        control_clear(0);
        control_clear(1);
        control_clear(2);
    }
    else
    {
        if (string_length(keyboard_string) > 60)
        {
            keyboard_string = string_copy(keyboard_string, 1, 60);
        }
        global.mp_chat_str = string_replace_all(keyboard_string, "|", "");
    }
}
else
{
    if (global.mp_bot_active == 1)
    {
        global.mp_bot_active = 0;
        global.mp_state = 0;
        global.mp_lobby_id = "0";
        global.mp_is_host = 0;
        global.mp_member_cnt = 0;
        global.mp_status_msg = "";
    }
    global.mp_btl_sync_state = 0;
    global.mp_btl_sync_t = 0;
    if (variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0)
    {
        for (var _i = 0; _i < 8; _i += 1)
        {
            global.mp_p_sid[_i] = "";
            global.mp_p_loaded_rev[_i] = -1;
            for (var _d = 0; _d < 4; _d += 1)
            {
                var _si = (_i * 4) + _d;
                if (global.mp_p_sown[_si] == 1 && sprite_exists(global.mp_p_spr[_si]))
                {
                    sprite_delete(global.mp_p_spr[_si]);
                }
                global.mp_p_spr[_si] = global.skin_orig[_d];
                global.mp_p_sown[_si] = 0;
            }
        }
    }
    global.mp_peer_cnt = 0;
    if (global.mp_chat_open == 1)
    {
        global.mp_chat_open = 0;
        global.ut_typing = 0;
        if (global.interact == 1)
        {
            global.interact = 0;
        }
    }
}
var _want_peers = (variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt")) ? clamp(floor(global.mp_peer_cnt), 0, 8) : 0;
if (_want_peers <= 0)
{
    if (instance_exists(obj_mp_peer))
    {
        with (obj_mp_peer)
        {
            instance_destroy();
        }
    }
}
else
{
    var _has_pi;
    for (var _pi_i = 0; _pi_i < _want_peers; _pi_i += 1)
    {
        _has_pi[_pi_i] = 0;
    }
    with (obj_mp_peer)
    {
        if (peer_idx < 0 || peer_idx >= _want_peers || _has_pi[peer_idx] == 1)
        {
            instance_destroy();
        }
        else
        {
            _has_pi[peer_idx] = 1;
        }
    }
    for (var _pi_j = 0; _pi_j < _want_peers; _pi_j += 1)
    {
        if (_has_pi[_pi_j] == 0)
        {
            var _np = instance_create(-1000, -1000, obj_mp_peer);
            _np.peer_idx = _pi_j;
        }
    }
}
