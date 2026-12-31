peer_drawn = 0;
if (peer_idx < 0 || !variable_global_exists("mp_state") || global.mp_state != 3 || !variable_global_exists("mp_peer_cnt") || peer_idx >= global.mp_peer_cnt)
{
    visible = false;
    x = -1000;
    y = -1000;
    exit;
}
if (room == room_battle || room == room_floweybattle || room == room_floweyx || room == room_intromenu || room == room_settings || room == room_savesettings || instance_exists(obj_mainchara_fake))
{
    visible = false;
    x = -1000;
    y = -1000;
    exit;
}
if (peer_idx == 0 && variable_global_exists("mp_bot_active") && global.mp_bot_active == 1)
{
    scr_mp_bot_ow_update();
}
var _mi = peer_idx;
peer_room = global.mp_p_room[_mi];
if (peer_room != room || !instance_exists(obj_mainchara))
{
    visible = false;
    x = -1000;
    y = -1000;
    exit;
}
var _bot_on = variable_global_exists("mp_bot_active") && global.mp_bot_active == 1;
var _actor_ok = instance_exists(obj_mainchara_actor) || instance_exists(obj_darksans1);
var _bed_slp_d = instance_exists(obj_asrielbed) && obj_asrielbed.jump >= 1;
if (_bot_on && !obj_mainchara.visible && !_actor_ok && !_bed_slp_d)
{
    visible = false;
    x = -1000;
    y = -1000;
    exit;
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
var _pspr = global.mp_p_spr[(_mi * 4) + _didx];
if (sprite_exists(_pspr))
{
    sprite_index = _pspr;
    var _pnum = max(1, sprite_get_number(_pspr));
    image_index = floor(global.mp_p_frame[_mi]) % _pnum;
}
mask_index = spr_maincharad;
x = floor(global.mp_p_x[_mi]);
y = floor(global.mp_p_y[_mi]);
peer_btl = global.mp_p_btl[_mi];
peer_inwater = (variable_global_exists("mp_p_inwater") && array_length_1d(global.mp_p_inwater) > _mi) ? global.mp_p_inwater[_mi] : 0;
peer_typing = (variable_global_exists("mp_p_typing") && array_length_1d(global.mp_p_typing) > _mi) ? global.mp_p_typing[_mi] : 0;
peer_sliding = (variable_global_exists("mp_p_sliding") && array_length_1d(global.mp_p_sliding) > _mi) ? global.mp_p_sliding[_mi] : 0;
peer_hidden = (variable_global_exists("mp_p_hidden") && array_length_1d(global.mp_p_hidden) > _mi) ? global.mp_p_hidden[_mi] : 0;
peer_kitchen = (variable_global_exists("mp_p_kitchen") && array_length_1d(global.mp_p_kitchen) > _mi) ? global.mp_p_kitchen[_mi] : 0;
peer_half_alpha = (variable_global_exists("mp_p_half_alpha") && array_length_1d(global.mp_p_half_alpha) > _mi) ? global.mp_p_half_alpha[_mi] : 0;
if (_bed_slp_d)
{
    depth = 48000;
}
else
{
    depth = 50000 - ((y * 10) + 300);
}
visible = true;
