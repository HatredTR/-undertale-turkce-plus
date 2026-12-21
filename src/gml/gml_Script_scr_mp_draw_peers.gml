if (!variable_global_exists("mp_state") || global.mp_state != 3 || !instance_exists(obj_mainchara))
{
    exit;
}
var _pass = (argument_count > 0) ? argument[0] : -1;
if (_pass <= 0)
{
    scr_mp_bot_ow_update();
}
var _pc = global.mp_peer_cnt;
if (_pc <= 0)
{
    if (_pass != 0 && global.mp_local_chat != "" && global.mp_local_chat_t > 0)
    {
        draw_set_alpha(1);
        draw_set_halign(fa_center);
        draw_set_valign(fa_top);
        scr_setfont(fnt_maintext);
        var _lcx0 = floor(obj_mainchara.x + 10.5);
        var _lby20 = floor(obj_mainchara.y) - 6;
        var _lcm0 = global.mp_local_chat;
        var _lcmw0 = max(1, string_width(_lcm0));
        var _lcw0 = min(145, (_lcmw0 * 0.5) + 8);
        draw_set_alpha(0.88);
        draw_set_color(c_black);
        draw_rectangle(_lcx0 - (_lcw0 * 0.5), _lby20 - 13, _lcx0 + (_lcw0 * 0.5), _lby20, false);
        draw_set_alpha(1);
        draw_set_color(make_color_rgb(255, 175, 65));
        draw_rectangle(_lcx0 - (_lcw0 * 0.5), _lby20 - 13, _lcx0 + (_lcw0 * 0.5), _lby20, true);
        draw_set_color(c_white);
        draw_text_transformed(_lcx0, _lby20 - 11, _lcm0, min(0.5, (_lcw0 - 6) / _lcmw0), 0.5, 0);
        draw_set_halign(fa_left);
    }
    exit;
}
var _ocnt = 0;
var _myy = floor(obj_mainchara.y);
var _ord;
for (var _oi = 0; _oi < _pc; _oi += 1)
{
    if (global.mp_p_room[_oi] == room)
    {
        var _oy = floor(global.mp_p_y[_oi]);
        if (_pass == -1 || (_pass == 0 && _oy < _myy) || (_pass == 1 && _oy >= _myy))
        {
            _ord[_ocnt] = _oi;
            _ocnt += 1;
        }
    }
}
for (var _s1 = 0; _s1 < (_ocnt - 1); _s1 += 1)
{
    var _s2 = _s1 + 1;
    while (_s2 < _ocnt)
    {
        if (global.mp_p_y[_ord[_s2]] < global.mp_p_y[_ord[_s1]])
        {
            var _swp = _ord[_s1];
            _ord[_s1] = _ord[_s2];
            _ord[_s2] = _swp;
        }
        _s2 += 1;
    }
}
draw_set_alpha(1);
draw_set_halign(fa_center);
draw_set_valign(fa_top);
for (var _k = 0; _k < _ocnt; _k += 1)
{
    var _mi = _ord[_k];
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
    var _bot_on = variable_global_exists("mp_bot_active") && global.mp_bot_active == 1;
    if (_bot_on && !obj_mainchara.visible)
    {
        continue;
    }
    var _pspr = global.mp_p_spr[(_mi * 4) + _didx];
    var _px = floor(global.mp_p_x[_mi]);
    var _py = floor(global.mp_p_y[_mi]);
    var _palp = (global.mp_p_btl[_mi] == 1) ? 0.55 : 1;
    var _pang = 0;
    if (_bot_on)
    {
        _palp *= obj_mainchara.image_alpha;
        _pang = obj_mainchara.image_angle;
    }
    if (sprite_exists(_pspr))
    {
        var _pnum = max(1, sprite_get_number(_pspr));
        draw_sprite_ext(_pspr, floor(global.mp_p_frame[_mi]) % _pnum, _px, _py, 1, 1, _pang, c_white, _palp);
    }
}
if (_pass != 0)
{
    scr_setfont(fnt_small);
    var _bot_on_n = variable_global_exists("mp_bot_active") && global.mp_bot_active == 1;
    for (var _ni = 0; _ni < _pc; _ni += 1)
    {
        if (global.mp_p_room[_ni] != room || (_bot_on_n && !obj_mainchara.visible))
        {
            continue;
        }
        var _px2 = floor(global.mp_p_x[_ni]);
        var _py2 = floor(global.mp_p_y[_ni]);
        var _cx = _px2 + 10;
        var _ny = _py2 - 9;
        for (var _pj = 0; _pj < _ni; _pj += 1)
        {
            if (global.mp_p_room[_pj] == room && abs(global.mp_p_x[_pj] - _px2) < 34 && abs(global.mp_p_y[_pj] - _py2) < 10)
            {
                _ny -= 9;
            }
        }
        var _pn = global.mp_p_name[_ni];
        if (string_length(_pn) > 10)
        {
            _pn = string_copy(_pn, 1, 10);
        }
        var _nsc = 0.78;
        var _nw = string_width(_pn) * _nsc;
        var _sspr = scr_mp_soul_sprite(global.mp_p_soul[_ni]);
        if (sprite_exists(_sspr))
        {
            draw_sprite_ext(_sspr, 0, _cx - (_nw * 0.5) - 8, _ny - 1, 0.44, 0.44, 0, c_white, 1);
        }
        draw_set_color(c_black);
        draw_text_transformed(_cx - 1, _ny, _pn, _nsc, _nsc, 0);
        draw_text_transformed(_cx + 1, _ny, _pn, _nsc, _nsc, 0);
        draw_text_transformed(_cx, _ny - 1, _pn, _nsc, _nsc, 0);
        draw_text_transformed(_cx, _ny + 1, _pn, _nsc, _nsc, 0);
        draw_set_color(make_color_rgb(255, 195, 110));
        draw_text_transformed(_cx, _ny, _pn, _nsc, _nsc, 0);
        var _top_y = _ny - 2;
        if (global.mp_p_btl[_ni] == 1)
        {
            draw_set_color(c_black);
            draw_text_transformed(_cx + 1, _ny - 8, "[SAVASTA]", 0.75, 0.75, 0);
            draw_set_color(c_yellow);
            draw_text_transformed(_cx, _ny - 9, "[SAVASTA]", 0.75, 0.75, 0);
            _top_y = _ny - 11;
        }
        if (global.mp_p_chat[_ni] != "")
        {
            scr_setfont(fnt_maintext);
            var _cm = global.mp_p_chat[_ni];
            var _cmw = max(1, string_width(_cm));
            var _cw = min(145, (_cmw * 0.5) + 8);
            var _bx1 = _cx - (_cw * 0.5);
            var _bx2 = _cx + (_cw * 0.5);
            var _by2 = _top_y - 2;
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
    if (global.mp_local_chat != "" && global.mp_local_chat_t > 0)
    {
        scr_setfont(fnt_maintext);
        var _lcx = floor(obj_mainchara.x + 10.5);
        var _lby2 = floor(obj_mainchara.y) - 6;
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
}
draw_set_halign(fa_left);
draw_set_color(c_white);
scr_setfont(fnt_maintext);
