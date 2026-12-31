if (!variable_global_exists("mp_bot_active") || global.mp_bot_active != 1)
{
    exit;
}
if (room == room_battle || room == room_floweybattle || room == room_floweyx)
{
    exit;
}
if (variable_global_exists("mp_bot_ow_frame") && global.mp_bot_ow_frame == global.mp_bot_t)
{
    exit;
}
global.mp_bot_ow_frame = global.mp_bot_t;
var _bpl = instance_exists(obj_mainchara) ? 1576 : (instance_exists(obj_mainchara_fake) ? 1583 : -4);
if (_bpl == -4 || !instance_exists(_bpl))
{
    exit;
}
var _bfps = max(1, global.fps_scale);
var _bn = clamp(floor(global.mp_bot_cnt), 1, 3);
var _rm_changed = global.mp_bot_last_rm != room || global.mp_bot_tr_len == 0 || array_length_1d(global.mp_bot_tx) < 220;
if (_rm_changed)
{
    global.mp_bot_last_rm = room;
    global.mp_bot_anc_x = _bpl.x;
    global.mp_bot_anc_y = _bpl.y;
    global.mp_bot_tr_len = 1;
    var _iofx = -1;
    var _iofy = 0;
    if (global.facing == 0)
    {
        _iofx = 0;
        _iofy = -1;
    }
    else if (global.facing == 2)
    {
        _iofx = 0;
        _iofy = 1;
    }
    else if (global.facing == 3)
    {
        _iofx = 1;
        _iofy = 0;
    }
    for (var _ti = 0; _ti < 220; _ti += 1)
    {
        var _istp = min(92, _ti * 0.45);
        global.mp_bot_tx[_ti] = _bpl.x + (_iofx * _istp);
        global.mp_bot_ty[_ti] = _bpl.y + (_iofy * _istp);
        global.mp_bot_tfc[_ti] = global.facing;
        global.mp_bot_tfr[_ti] = 0;
    }
}
else if (point_distance(_bpl.x, _bpl.y, global.mp_bot_tx[0], global.mp_bot_ty[0]) >= 0.2)
{
    for (var _ti = 219; _ti >= 1; _ti -= 1)
    {
        global.mp_bot_tx[_ti] = global.mp_bot_tx[_ti - 1];
        global.mp_bot_ty[_ti] = global.mp_bot_ty[_ti - 1];
        global.mp_bot_tfc[_ti] = global.mp_bot_tfc[_ti - 1];
        global.mp_bot_tfr[_ti] = global.mp_bot_tfr[_ti - 1];
    }
    global.mp_bot_tx[0] = _bpl.x;
    global.mp_bot_ty[0] = _bpl.y;
    global.mp_bot_tfc[0] = global.facing;
    global.mp_bot_tfr[0] = floor(_bpl.image_index);
}
var _bed_slp = instance_exists(obj_asrielbed) && obj_asrielbed.jump >= 1;
var _ds_on = instance_exists(obj_darksans1);
var _ld_bounce = instance_exists(obj_bounceright) && obj_bounceright.con >= 4 && obj_bounceright.con <= 6;
var _ld_board = instance_exists(obj_boardride_a) && obj_boardride_a.active >= 2 && obj_boardride_a.active <= 3;
var _ld_bird = instance_exists(obj_carrybird) && obj_carrybird.carry >= 5 && obj_carrybird.carry <= 16;
var _ld_igloo = instance_exists(obj_teleigloo) && obj_teleigloo.con >= 5;
var _ld_alph_c = instance_exists(obj_alphysconveyor) && obj_alphysconveyor.col > 0;
var _ld_inwater = (instance_exists(obj_mainchara) && obj_mainchara.inwater == 1) ? 1 : 0;
var _ld_kitchen = (room == room_tundra_sanshouse && background_alpha[2] < 0.5) ? 1 : 0;
for (var _bi = 0; _bi < _bn; _bi += 1)
{
    global.mp_p_btl[_bi] = 0;
    global.mp_p_room[_bi] = room;
    global.mp_p_typing[_bi] = 0;
    global.mp_p_kitchen[_bi] = _ld_kitchen;
    global.mp_p_hidden[_bi] = (_ld_igloo && _bpl.y < -20) ? 1 : 0;
    global.mp_p_half_alpha[_bi] = 0;
    global.mp_p_sliding[_bi] = 0;
    if (_bed_slp)
    {
        global.mp_p_x[_bi] = 76 + (_bi * 34);
        global.mp_p_y[_bi] = 158;
        global.mp_p_face[_bi] = 0;
        global.mp_p_frame[_bi] = 0;
        global.mp_p_inwater[_bi] = 0;
    }
    else if (_ds_on)
    {
        var _dsc = obj_darksans1.conversation;
        global.mp_p_inwater[_bi] = 0;
        if (_dsc <= 5)
        {
            var _brx = _bpl.x + 22 + (_bi * 20);
            var _bry = _bpl.y;
            global.mp_p_x[_bi] = lerp(global.mp_p_x[_bi], _brx, min(1, 0.25 / _bfps));
            global.mp_p_y[_bi] = lerp(global.mp_p_y[_bi], _bry, min(1, 0.25 / _bfps));
            global.mp_p_face[_bi] = (_dsc >= 2) ? 3 : 1;
            global.mp_p_frame[_bi] = 0;
        }
        else if (_dsc <= 7 && instance_exists(obj_mainchara_actor))
        {
            var _wx = obj_mainchara_actor.x - 22 - (_bi * 20);
            var _wy = obj_mainchara_actor.y;
            global.mp_p_x[_bi] = lerp(global.mp_p_x[_bi], _wx, min(1, 0.35 / _bfps));
            global.mp_p_y[_bi] = lerp(global.mp_p_y[_bi], _wy, min(1, 0.35 / _bfps));
            global.mp_p_face[_bi] = 1;
            global.mp_p_frame[_bi] = (obj_mainchara_actor.hspeed != 0) ? (floor(global.mp_bot_t / (5 * _bfps)) % 4) : 0;
        }
        else if (_dsc >= 8 && _dsc < 29 && instance_exists(obj_convenientlamp))
        {
            var _lx = obj_convenientlamp.x - ((_bi + 1) * 22);
            var _ly = obj_convenientlamp.y;
            var _ld = point_distance(global.mp_p_x[_bi], global.mp_p_y[_bi], _lx, _ly);
            var _lsp = 2.6 / _bfps;
            if (_ld > _lsp)
            {
                global.mp_p_x[_bi] += ((_lx - global.mp_p_x[_bi]) / _ld) * _lsp;
                global.mp_p_y[_bi] += ((_ly - global.mp_p_y[_bi]) / _ld) * _lsp;
                global.mp_p_face[_bi] = (abs(_lx - global.mp_p_x[_bi]) > abs(_ly - global.mp_p_y[_bi])) ? ((_lx > global.mp_p_x[_bi]) ? 1 : 3) : 2;
                global.mp_p_frame[_bi] = floor(global.mp_bot_t / (5 * _bfps)) % 4;
            }
            else
            {
                global.mp_p_x[_bi] = _lx;
                global.mp_p_y[_bi] = _ly;
                global.mp_p_face[_bi] = 0;
                global.mp_p_frame[_bi] = 0;
            }
        }
        else if (instance_exists(obj_mainchara_actor))
        {
            var _ex = obj_mainchara_actor.x - 22 - (_bi * 20);
            var _ey = obj_mainchara_actor.y;
            global.mp_p_x[_bi] = lerp(global.mp_p_x[_bi], _ex, min(1, 0.25 / _bfps));
            global.mp_p_y[_bi] = lerp(global.mp_p_y[_bi], _ey, min(1, 0.25 / _bfps));
            global.mp_p_face[_bi] = 3;
            global.mp_p_frame[_bi] = (obj_mainchara_actor.hspeed != 0) ? (floor(global.mp_bot_t / (5 * _bfps)) % 4) : 0;
        }
    }
    else if (global.mp_bot_move == 0)
    {
        if (!variable_global_exists("mp_bot_anim") || array_length_1d(global.mp_bot_anim) <= _bi)
        {
            global.mp_bot_anim[_bi] = 0;
        }
        if (!variable_global_exists("mp_bot_still") || array_length_1d(global.mp_bot_still) <= _bi)
        {
            global.mp_bot_still[_bi] = 99;
        }
        var _want_d = (_ld_board || _ld_bird) ? (14 + (_bi * 12)) : (26 + (_bi * 24));
        var _acc_d = 0;
        var _ftx = global.mp_bot_tx[219];
        var _fty = global.mp_bot_ty[219];
        var _ftfc = global.mp_bot_tfc[219];
        for (var _ti2 = 1; _ti2 < 220; _ti2 += 1)
        {
            var _seg_d = point_distance(global.mp_bot_tx[_ti2 - 1], global.mp_bot_ty[_ti2 - 1], global.mp_bot_tx[_ti2], global.mp_bot_ty[_ti2]);
            if ((_acc_d + _seg_d) >= _want_d && _seg_d > 0.001)
            {
                var _frac = (_want_d - _acc_d) / _seg_d;
                _ftx = lerp(global.mp_bot_tx[_ti2 - 1], global.mp_bot_tx[_ti2], _frac);
                _fty = lerp(global.mp_bot_ty[_ti2 - 1], global.mp_bot_ty[_ti2], _frac);
                _ftfc = global.mp_bot_tfc[_ti2];
                break;
            }
            _acc_d += _seg_d;
        }
        var _is_phs = variable_global_exists("phasing") && global.phasing == 1;
        var _is_fall = (_is_phs && _bpl.image_alpha < 0.9) || _ld_bounce;
        var _fdist = point_distance(global.mp_p_x[_bi], global.mp_p_y[_bi], _ftx, _fty);
        var _bix = global.mp_p_x[_bi];
        var _biy = global.mp_p_y[_bi];
        var _on_ice = collision_rectangle(_bix + 1, _biy + 19, _bix + 18, _biy + 29, obj_iceevent, 0, 1) != -4 || collision_rectangle(_bix + 1, _biy + 19, _bix + 18, _biy + 29, obj_iceeventright, 0, 1) != -4 || collision_rectangle(_bix + 1, _biy + 19, _bix + 18, _biy + 29, obj_iceeventup, 0, 1) != -4;
        var _on_conv = _ld_alph_c || collision_rectangle(_bix + 1, _biy + 19, _bix + 18, _biy + 29, obj_conveyor_parent, 0, 1) != -4 || collision_rectangle(_bix + 1, _biy + 19, _bix + 18, _biy + 29, obj_sideconveyorl, 0, 1) != -4;
        var _on_glide = _on_ice || _on_conv || _ld_board || _ld_bird || _ld_igloo;
        var _ld_slide = (variable_global_exists("mp_ice_t") && global.mp_ice_t > 0 && _bpl.speed > 0) || _ld_board || _ld_bird || _ld_alph_c;
        global.mp_p_sliding[_bi] = (_on_glide || _is_fall) ? 1 : 0;
        global.mp_p_half_alpha[_bi] = (_is_phs && _bpl.image_alpha < 0.9) ? 1 : 0;
        var _wspd = (_is_phs ? 10.5 : ((_on_glide || _ld_slide) ? 5.2 : 3.2)) / _bfps;
        if (!_is_phs && _fdist > 14)
        {
            _wspd = max(_wspd, min(9.5, _fdist * 0.16) / _bfps);
        }
        if (_rm_changed || _fdist > 120)
        {
            global.mp_p_x[_bi] = _ftx;
            global.mp_p_y[_bi] = _fty;
            global.mp_bot_anim[_bi] = 0;
            global.mp_bot_still[_bi] = 99;
            global.mp_p_frame[_bi] = _on_ice ? 1 : 0;
            global.mp_p_face[_bi] = _is_fall ? ((global.facing + _bi + 1) % 4) : _ftfc;
        }
        else if (_fdist > 0.25)
        {
            var _dxw = _ftx - global.mp_p_x[_bi];
            var _dyw = _fty - global.mp_p_y[_bi];
            var _step = min(_fdist, _wspd);
            global.mp_p_x[_bi] += (_dxw / _fdist) * _step;
            global.mp_p_y[_bi] += (_dyw / _fdist) * _step;
            if (_is_fall)
            {
                global.mp_p_face[_bi] = (global.facing + _bi + 1) % 4;
                global.mp_p_frame[_bi] = 0;
                global.mp_bot_still[_bi] = 0;
            }
            else
            {
                if (_fdist >= 0.35 && !_on_conv && !_ld_board)
                {
                    if (abs(_dxw) > (abs(_dyw) + 0.1))
                    {
                        global.mp_p_face[_bi] = (_dxw > 0) ? 1 : 3;
                    }
                    else if (abs(_dyw) > (abs(_dxw) + 0.1))
                    {
                        global.mp_p_face[_bi] = (_dyw > 0) ? 0 : 2;
                    }
                }
                else if (_on_conv || _ld_board)
                {
                    global.mp_p_face[_bi] = _ftfc;
                }
                if (_on_ice)
                {
                    global.mp_p_frame[_bi] = 1;
                }
                else if (_on_conv || _ld_board || _ld_bird || _ld_igloo)
                {
                    global.mp_p_frame[_bi] = 0;
                }
                else
                {
                    global.mp_bot_anim[_bi] += 0.2 / _bfps;
                    if (global.mp_bot_anim[_bi] >= 4)
                    {
                        global.mp_bot_anim[_bi] -= 4;
                    }
                    global.mp_p_frame[_bi] = floor(global.mp_bot_anim[_bi]) % 4;
                }
                global.mp_bot_still[_bi] = 0;
            }
        }
        else
        {
            global.mp_p_x[_bi] = _ftx;
            global.mp_p_y[_bi] = _fty;
            if (_is_fall)
            {
                global.mp_p_face[_bi] = (global.facing + _bi + 1) % 4;
                global.mp_p_frame[_bi] = 0;
            }
            else
            {
                global.mp_bot_still[_bi] += 1;
                if (global.mp_bot_still[_bi] >= floor(3 * _bfps))
                {
                    global.mp_bot_anim[_bi] = 0;
                    global.mp_p_frame[_bi] = 0;
                    global.mp_p_face[_bi] = _ftfc;
                }
            }
        }
        var _bwtr = _ld_inwater;
        if (_bwtr == 0 && instance_exists(obj_waterripple))
        {
            var _nx = global.mp_p_x[_bi];
            var _ny = global.mp_p_y[_bi];
            with (obj_waterripple)
            {
                if ((_nx + 10) >= x1 && (_nx + 10) <= x2 && (_ny + 24) >= y1 && (_ny + 24) <= y2)
                {
                    _bwtr = 1;
                }
            }
        }
        global.mp_p_inwater[_bi] = _bwtr;
    }
    else if (global.mp_bot_move == 1)
    {
        global.mp_p_x[_bi] = global.mp_bot_anc_x + ((_bi + 1) * 24);
        global.mp_p_y[_bi] = global.mp_bot_anc_y;
        global.mp_p_face[_bi] = 0;
        global.mp_p_frame[_bi] = 0;
        global.mp_p_inwater[_bi] = _ld_inwater;
    }
    else
    {
        var _cyc = (floor(global.mp_bot_t / _bfps) + (_bi * 40)) % 160;
        var _bx0 = global.mp_bot_anc_x + 22 + (_bi * 18);
        var _by0 = global.mp_bot_anc_y - 12;
        if (_cyc < 40)
        {
            global.mp_p_x[_bi] = _bx0 + (_cyc * 0.9);
            global.mp_p_y[_bi] = _by0;
            global.mp_p_face[_bi] = 1;
        }
        else if (_cyc < 80)
        {
            global.mp_p_x[_bi] = _bx0 + 36;
            global.mp_p_y[_bi] = _by0 + ((_cyc - 40) * 0.9);
            global.mp_p_face[_bi] = 0;
        }
        else if (_cyc < 120)
        {
            global.mp_p_x[_bi] = (_bx0 + 36) - ((_cyc - 80) * 0.9);
            global.mp_p_y[_bi] = _by0 + 36;
            global.mp_p_face[_bi] = 3;
        }
        else
        {
            global.mp_p_x[_bi] = _bx0;
            global.mp_p_y[_bi] = (_by0 + 36) - ((_cyc - 120) * 0.9);
            global.mp_p_face[_bi] = 2;
        }
        global.mp_p_frame[_bi] = floor(global.mp_bot_t / (5 * _bfps)) % 4;
        global.mp_p_inwater[_bi] = _ld_inwater;
    }
}
