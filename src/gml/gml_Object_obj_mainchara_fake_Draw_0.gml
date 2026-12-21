draw_self();
if (variable_global_exists("mp_state") && global.mp_state == 3)
{
    scr_mp_bot_ow_update();
    draw_set_alpha(1);
    draw_set_halign(fa_center);
    draw_set_valign(fa_top);
    scr_setfont(fnt_small);
    var _hug_hide_done = 0;
    var _in_frisk_hug = scr_has_frisk_skin() == 2 && ((instance_exists(obj_asriel_overworldanim) && obj_asriel_overworldanim.sprite_index == spr_asriel_hug) || (instance_exists(obj_toroverworld3) && (obj_toroverworld3.sprite_index == spr_toriel_hug || obj_toroverworld3.sprite_index == spr_toriel_hug2 || obj_toroverworld3.sprite_index == spr_toriel_hug3)));
    var _in_grillby_seat = room == room_tundra_grillby && instance_exists(obj_grillbynpc_sansdate) && obj_grillbynpc_sansdate.con >= 17 && obj_grillbynpc_sansdate.con < 71;
    var _in_mtt_seat = room == room_fire_restaurant && instance_exists(obj_sansdate3) && obj_sansdate3.con >= 20 && obj_sansdate3.con < 58 && instance_exists(obj_mainchara);
    var _p_alp = 1;
    if (_in_grillby_seat && obj_grillbynpc_sansdate.con >= 51 && obj_grillbynpc_sansdate.con <= 55)
    {
        _p_alp = 0.45;
    }
    for (var _mi = 0; _mi < global.mp_peer_cnt; _mi += 1)
    {
        if (global.mp_p_room[_mi] == room)
        {
            if (_in_frisk_hug && !_hug_hide_done)
            {
                var _is_pf = (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1) ? (variable_global_exists("mp_bot_skin") && global.mp_bot_skin == 0) : (variable_global_exists("mp_p_sown") && array_length_1d(global.mp_p_sown) > (_mi * 4) && global.mp_p_sown[_mi * 4] == 0);
                if (_is_pf)
                {
                    _hug_hide_done = 1;
                    continue;
                }
            }
            var _fc = global.mp_p_face[_mi];
            var _didx = 0;
            if (_fc == 1)
            {
                _didx = 2;
            }
            else if (_fc == 2)
            {
                _didx = 1;
            }
            else if (_fc == 3)
            {
                _didx = 3;
            }
            var _px = floor(global.mp_p_x[_mi]);
            var _py = floor(global.mp_p_y[_mi]);
            var _pfr = floor(global.mp_p_frame[_mi]);
            if (_in_grillby_seat)
            {
                _px = 156 - (_mi * 20);
                _py = 73;
                _didx = 1;
                _pfr = 0;
            }
            else if (_in_mtt_seat)
            {
                _px = floor(obj_mainchara.x) + 14 + (floor(_mi / 2) * 18);
                _py = floor(obj_mainchara.y) + (((_mi % 2) == 0) ? -14 : 14);
                _didx = 3;
                _pfr = 0;
            }
            var _pspr = global.mp_p_spr[(_mi * 4) + _didx];
            if (sprite_exists(_pspr))
            {
                var _pnum = max(1, sprite_get_number(_pspr));
                draw_sprite_ext(_pspr, _pfr % _pnum, _px, _py, 1, 1, 0, c_white, _p_alp);
            }
            var _cx = _px + 10;
            var _ny = _py - 11;
            var _pn = global.mp_p_name[_mi];
            if (string_length(_pn) > 12)
            {
                _pn = string_copy(_pn, 1, 12);
            }
            var _nw = string_width(_pn);
            var _sspr = scr_mp_soul_sprite(global.mp_p_soul[_mi]);
            if (sprite_exists(_sspr))
            {
                draw_sprite_ext(_sspr, 0, _cx - (_nw * 0.5) - 11, _ny - 1, 0.55, 0.55, 0, c_white, 1);
            }
            draw_set_color(c_black);
            draw_text(_cx - 1, _ny, _pn);
            draw_text(_cx + 1, _ny, _pn);
            draw_text(_cx, _ny - 1, _pn);
            draw_text(_cx, _ny + 1, _pn);
            draw_set_color(make_color_rgb(255, 195, 110));
            draw_text(_cx, _ny, _pn);
            if (global.mp_p_chat[_mi] != "")
            {
                scr_setfont(fnt_maintext);
                var _cm = global.mp_p_chat[_mi];
                var _cmw = max(1, string_width(_cm));
                var _cw = min(145, (_cmw * 0.5) + 8);
                var _bx1 = _cx - (_cw * 0.5);
                var _bx2 = _cx + (_cw * 0.5);
                var _by2 = _ny - 4;
                var _by1 = _by2 - 13;
                draw_set_alpha(0.88);
                draw_set_color(c_black);
                draw_rectangle(_bx1, _by1, _bx2, _by2, false);
                draw_set_alpha(1);
                draw_set_color(c_white);
                draw_rectangle(_bx1, _by1, _bx2, _by2, true);
                var _cmsc = min(0.5, (_cw - 6) / _cmw);
                draw_text_transformed(_cx, _by1 + 2, _cm, _cmsc, 0.5, 0);
                scr_setfont(fnt_small);
            }
        }
    }
    if (global.mp_local_chat != "" && global.mp_local_chat_t > 0)
    {
        scr_setfont(fnt_maintext);
        var _lcx = floor(x + 10.5);
        var _lby2 = floor(y) - 6;
        var _lcm = global.mp_local_chat;
        var _lcmw = max(1, string_width(_lcm));
        var _lcw = min(145, (_lcmw * 0.5) + 8);
        var _lbx1 = _lcx - (_lcw * 0.5);
        var _lbx2 = _lcx + (_lcw * 0.5);
        var _lby1 = _lby2 - 13;
        draw_set_alpha(0.88);
        draw_set_color(c_black);
        draw_rectangle(_lbx1, _lby1, _lbx2, _lby2, false);
        draw_set_alpha(1);
        draw_set_color(make_color_rgb(255, 175, 65));
        draw_rectangle(_lbx1, _lby1, _lbx2, _lby2, true);
        draw_set_color(c_white);
        var _lcmsc = min(0.5, (_lcw - 6) / _lcmw);
        draw_text_transformed(_lcx, _lby1 + 2, _lcm, _lcmsc, 0.5, 0);
    }
    draw_set_halign(fa_left);
    draw_set_color(c_white);
    scr_setfont(fnt_maintext);
}
