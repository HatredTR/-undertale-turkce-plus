if (!variable_global_exists("mp_state") || global.mp_state != 3 || !instance_exists(obj_mainchara))
{
    exit;
}
var _pass = (argument_count > 0) ? argument[0] : -1;
if (_pass <= 0)
{
    scr_mp_bot_ow_update();
}
if (_pass != 0)
{
    var _lcx = floor(obj_mainchara.x + 10.5);
    var _lby2 = floor(obj_mainchara.y) - 6;
    if (variable_global_exists("mp_chat_open") && global.mp_chat_open == 1)
    {
        draw_set_alpha(0.88);
        draw_set_color(c_black);
        draw_rectangle(_lcx - 11, _lby2 - 11, _lcx + 11, _lby2 - 1, false);
        draw_set_alpha(1);
        draw_set_color(make_color_rgb(255, 175, 65));
        draw_rectangle(_lcx - 11, _lby2 - 11, _lcx + 11, _lby2 - 1, true);
        scr_setfont(fnt_small);
        draw_set_halign(fa_center);
        draw_set_valign(fa_top);
        draw_set_color(c_white);
        draw_text_transformed(_lcx, _lby2 - 10, "...", 0.85, 0.85, 0);
        _lby2 -= 13;
    }
    if (global.mp_local_chat != "" && global.mp_local_chat_t > 0)
    {
        scr_setfont(fnt_maintext);
        draw_set_halign(fa_center);
        draw_set_valign(fa_top);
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
    draw_set_alpha(1);
    draw_set_halign(fa_left);
    draw_set_valign(fa_top);
    draw_set_color(c_white);
    scr_setfont(fnt_maintext);
}
