if (!visible || peer_idx < 0 || !variable_global_exists("mp_state") || global.mp_state != 3 || peer_idx >= global.mp_peer_cnt)
{
    exit;
}
var _mi = peer_idx;
if (peer_room != room || !instance_exists(obj_mainchara))
{
    exit;
}
if (room == room_tundra_sanshouse)
{
    var _my_kit = (background_alpha[2] < 0.5) ? 1 : 0;
    if (peer_kitchen != _my_kit)
    {
        exit;
    }
}
if (room == room_water_bird && instance_exists(obj_carrybird) && obj_carrybird.carry >= 2 && obj_carrybird.carry <= 20)
{
    if (peer_hidden == 1)
    {
        exit;
    }
}
if (instance_exists(obj_elevatorpanel) && obj_elevatorpanel.con != 0)
{
    exit;
}
var _bot_on = variable_global_exists("mp_bot_active") && global.mp_bot_active == 1;
var _bed_slp_d = instance_exists(obj_asrielbed) && obj_asrielbed.jump >= 1;
var _lamp_hide = instance_exists(obj_darksans1) && obj_darksans1.conversation >= 10 && obj_darksans1.conversation < 29 && instance_exists(obj_convenientlamp);
if (peer_hidden == 1 && !_bed_slp_d && !_lamp_hide)
{
    exit;
}
var _px = x;
var _py = y;
var _pspr = sprite_index;
var _pfr = image_index;
var _palp = (peer_btl == 1) ? 0.55 : ((peer_half_alpha == 1) ? 0.5 : 1);
var _pang = 0;
if (_bot_on)
{
    _palp *= obj_mainchara.image_alpha;
    _pang = obj_mainchara.image_angle;
}
if (_palp >= 0.9 && !_bed_slp_d && !_lamp_hide)
{
    if ((place_meeting(_px, _py, obj_solidparent) && !place_meeting(_px, _py, obj_magicglass) && !place_meeting(_px, _py, obj_magicglass_personal)) || place_meeting(_px, _py, obj_iceevent) || place_meeting(_px, _py, obj_iceeventright) || place_meeting(_px, _py, obj_iceeventup) || place_meeting(_px, _py, obj_xoxo) || place_meeting(_px, _py, obj_xoxocontroller1) || place_meeting(_px, _py, obj_snowfloor) || place_meeting(_px, _py, obj_floorswitch1) || place_meeting(_px, _py, obj_rollsnow))
    {
        _palp = 0.55;
    }
}
draw_set_alpha(1);
draw_set_halign(fa_center);
draw_set_valign(fa_top);
if (_bed_slp_d)
{
    var _mx = 76 + ((_mi % 4) * 34);
    var _my = 158 + (floor(_mi / 4) * 20);
    draw_set_color(make_color_rgb(64, 34, 48));
    draw_rectangle(_mx - 3, _my - 2, _mx + 27, _my + 16, false);
    draw_set_color(make_color_rgb(35, 18, 26));
    draw_rectangle(_mx - 3, _my - 2, _mx + 27, _my + 16, true);
    draw_set_color(make_color_rgb(218, 200, 182));
    draw_rectangle(_mx - 1, _my + 1, _mx + 6, _my + 13, false);
    var _slp_spr = global.mp_p_spr[(_mi * 4) + 0];
    if (sprite_exists(_slp_spr))
    {
        draw_sprite_ext(_slp_spr, 0, _mx - 1, _my + 16, 0.85, 0.85, 90, c_white, 1);
    }
    draw_set_color(make_color_rgb(122, 46, 52));
    draw_rectangle(_mx + 9, _my, _mx + 25, _my + 14, false);
    draw_set_color(make_color_rgb(82, 28, 34));
    draw_line(_mx + 9, _my + 5, _mx + 25, _my + 5);
    draw_line(_mx + 9, _my + 10, _mx + 25, _my + 10);
    scr_setfont(fnt_small);
    var _zx = 88 + ((_mi % 4) * 34);
    var _zy = (148 + (floor(_mi / 4) * 20)) - floor(abs(sin((current_time * 0.003) + _mi)) * 3);
    draw_set_color(c_black);
    draw_text_transformed(_zx + 1, _zy + 1, "zZz", 0.72, 0.72, 0);
    draw_set_color(make_color_rgb(215, 225, 255));
    draw_text_transformed(_zx, _zy, "zZz", 0.72, 0.72, 0);
    peer_drawn = 1;
}
else
{
    if (_lamp_hide && !_bot_on && point_distance(_px, _py, obj_convenientlamp.x, obj_convenientlamp.y) < 140)
    {
        _px = floor(obj_convenientlamp.x - ((_mi + 1) * 22));
        _py = floor(obj_convenientlamp.y);
        _pspr = global.mp_p_spr[(_mi * 4) + 0];
    }
    else if (!_bot_on && instance_exists(obj_darksans1) && obj_darksans1.conversation <= 6 && point_distance(_px, _py, obj_mainchara.x, obj_mainchara.y) < 16)
    {
        _px += (20 + (_mi * 18));
    }
    if (instance_exists(obj_starker))
    {
        draw_sprite(spr_starkshadow, 0, _px, _py);
    }
    if (sprite_exists(_pspr))
    {
        var _pw = sprite_get_width(_pspr);
        var _ph = sprite_get_height(_pspr);
        var _ox = sprite_get_xoffset(_pspr);
        var _oy = sprite_get_yoffset(_pspr);
        var _pblend = (room == room_water_waterfall3) ? 0 : 16777215;
        if (peer_inwater == 1)
        {
            draw_sprite_part_ext(_pspr, _pfr, 0, 0, _pw, max(1, _ph - 5), _px - _ox, (_py - _oy) + 5, 1, 1, _pblend, _palp);
            draw_sprite_ext(spr_waterripple, floor(current_time / 120) % max(1, sprite_get_number(spr_waterripple)), _px, _py, 1, 1, 0, c_white, _palp);
        }
        else
        {
            draw_sprite_ext(_pspr, _pfr, _px, _py, 1, 1, _pang, _pblend, _palp);
        }
        if (instance_exists(obj_snowhat))
        {
            draw_sprite_ext(spr_snowhat, (obj_snowhat.image_index + _mi) % 5, _px - 1, _py - 15, 1, 1, 0, c_white, _palp);
        }
    }
    peer_drawn = 1;
    if (!_lamp_hide)
    {
        scr_setfont(fnt_small);
        var _cx = _px + 10;
        var _ny = _py - 9;
        for (var _pj = 0; _pj < _mi; _pj += 1)
        {
            if (global.mp_p_room[_pj] == room && abs(global.mp_p_x[_pj] - _px) < 34 && abs(global.mp_p_y[_pj] - _py) < 10)
            {
                _ny -= 9;
            }
        }
        var _pn = global.mp_p_name[_mi];
        if (string_length(_pn) > 10)
        {
            _pn = string_copy(_pn, 1, 10);
        }
        var _nsc = 0.78;
        var _nw = string_width(_pn) * _nsc;
        var _sspr = scr_mp_soul_sprite(global.mp_p_soul[_mi]);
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
        if (peer_btl == 1)
        {
            draw_sprite(spr_exc, 0, _px, _ny - 12);
            _top_y = _ny - 14;
        }
        else if (peer_typing == 1)
        {
            draw_set_alpha(0.88);
            draw_set_color(c_black);
            draw_rectangle(_cx - 11, _ny - 12, _cx + 11, _ny - 2, false);
            draw_set_alpha(1);
            draw_set_color(c_white);
            draw_rectangle(_cx - 11, _ny - 12, _cx + 11, _ny - 2, true);
            draw_text_transformed(_cx, _ny - 11, "...", 0.85, 0.85, 0);
            _top_y = _ny - 14;
        }
        if (global.mp_p_chat[_mi] != "")
        {
            scr_setfont(fnt_maintext);
            var _cm = global.mp_p_chat[_mi];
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
        }
    }
}
draw_set_alpha(1);
draw_set_halign(fa_left);
draw_set_valign(fa_top);
draw_set_color(c_white);
scr_setfont(fnt_maintext);
