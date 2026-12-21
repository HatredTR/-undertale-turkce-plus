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
for (var _bi = 0; _bi < _bn; _bi += 1)
{
    global.mp_p_btl[_bi] = 0;
    global.mp_p_room[_bi] = room;
    if (_bed_slp)
    {
        global.mp_p_x[_bi] = 76 + (_bi * 34);
        global.mp_p_y[_bi] = 158;
        global.mp_p_face[_bi] = 0;
        global.mp_p_frame[_bi] = 0;
    }
    else if (_ds_on)
    {
        var _dsc = obj_darksans1.conversation;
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
        var _want_d = 26 + (_bi * 24);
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
        var _is_fall = _is_phs && _bpl.image_alpha < 0.9;
        var _fdist = point_distance(global.mp_p_x[_bi], global.mp_p_y[_bi], _ftx, _fty);
        var _is_ice = instance_exists(obj_iceevent) || instance_exists(obj_iceeventright) || instance_exists(obj_iceeventup);
        var _wspd = (_is_phs ? 10.5 : (_is_ice ? 5.5 : 3.2)) / _bfps;
        if (_rm_changed || _fdist > 110)
        {
            global.mp_p_x[_bi] = _ftx;
            global.mp_p_y[_bi] = _fty;
            global.mp_bot_anim[_bi] = 0;
            global.mp_bot_still[_bi] = 99;
            global.mp_p_frame[_bi] = 0;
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
                if (_fdist >= 0.35)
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
                global.mp_bot_anim[_bi] += 0.2 / _bfps;
                if (global.mp_bot_anim[_bi] >= 4)
                {
                    global.mp_bot_anim[_bi] -= 4;
                }
                global.mp_p_frame[_bi] = _is_ice ? 0 : (floor(global.mp_bot_anim[_bi]) % 4);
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
    }
    else if (global.mp_bot_move == 1)
    {
        global.mp_p_x[_bi] = global.mp_bot_anc_x + ((_bi + 1) * 24);
        global.mp_p_y[_bi] = global.mp_bot_anc_y;
        global.mp_p_face[_bi] = 0;
        global.mp_p_frame[_bi] = 0;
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
    }
}
