scr_skin_init();
for (var _k = 0; _k < global.skin_cnt; _k += 1)
{
    var _sid = global.skin_spr_id[_k];
    var _typ = global.skin_spr_type[_k];
    sprite_assign(_sid, global.skin_orig[_k]);
    if (_typ == 0)
    {
        sprite_set_offset(_sid, 0, 0);
        sprite_collision_mask(_sid, false, 2, 0, 19, 19, 29, 1, 0);
    }
    else if (_typ == 1)
    {
        sprite_set_offset(_sid, 3, 11);
        sprite_collision_mask(_sid, false, 2, 3, 30, 22, 40, 1, 0);
    }
    else if (_typ == 2)
    {
        sprite_set_offset(_sid, 0, 0);
        sprite_collision_mask(_sid, false, 2, 0, 15, 18, 29, 1, 0);
    }
    else if (_typ == 3)
    {
        sprite_set_offset(_sid, 0, 0);
        sprite_collision_mask(_sid, false, 0, 0, 0, 0, 0, 0, 0);
    }
}
var _dir = argument0;
var _sname = argument1;
var _dir_chk = _dir;
while (string_length(_dir_chk) > 1)
{
    var _lc = string_char_at(_dir_chk, string_length(_dir_chk));
    if (_lc == "\" || _lc == "/")
    {
        _dir_chk = string_copy(_dir_chk, 1, string_length(_dir_chk) - 1);
    }
    else
    {
        break;
    }
}
if (_dir == "" || !directory_exists(_dir_chk))
{
    global.skin_active_name = "";
    global.skin_active_dir = "";
    if (variable_global_exists("soul_active_id") && (global.soul_active_id != 0 || global.soul_active_png != ""))
    {
        scr_soul_apply(global.soul_active_id, global.soul_active_png);
    }
    if (variable_global_exists("mp_dll_ready") && global.mp_dll_ready == 1 && variable_global_exists("mp_steam_ok") && global.mp_steam_ok == 1)
    {
        external_call(global.mp_fn_set_skin, "");
    }
    return 0;
}
var _sep = "\";
if (string_pos("/", _dir) > 0 && string_pos("\", _dir) == 0)
{
    _sep = "/";
}
var _last = string_char_at(_dir, string_length(_dir));
if (_last != "\" && _last != "/")
{
    _dir += _sep;
}
var _fd = 0;
var _fu = 0;
var _fr_r = 0;
var _fl = 0;
var _fh = 0;
var _ini_xo = 0;
var _ini_yo = 0;
var _inip = _dir + "skin.ini";
if (file_exists(_inip))
{
    ini_open(_inip);
    _fd = floor(ini_read_real("skin", "frames_d", 0));
    _fu = floor(ini_read_real("skin", "frames_u", 0));
    _fr_r = floor(ini_read_real("skin", "frames_r", 0));
    _fl = floor(ini_read_real("skin", "frames_l", 0));
    _fh = floor(ini_read_real("skin", "frames_heart", 0));
    _ini_xo = floor(ini_read_real("skin", "xorig_off", 0));
    _ini_yo = floor(ini_read_real("skin", "yorig_off", 0));
    ini_close();
}
var _loaded = 0;
var _skin_had_heart = 0;
for (var _k = 0; _k < global.skin_cnt; _k += 1)
{
    var _sid = global.skin_spr_id[_k];
    var _typ = global.skin_spr_type[_k];
    var _fpath = _dir + global.skin_spr_name[_k] + ".png";
    if (!file_exists(_fpath))
    {
        if (global.skin_spr_alias[_k] != "")
        {
            _fpath = _dir + global.skin_spr_alias[_k] + ".png";
        }
        else
        {
            _fpath = "";
        }
    }
    if (_fpath != "" && file_exists(_fpath))
    {
        var _fr = global.skin_spr_frames[_k];
        if (_k == 0 && _fd > 0)
        {
            _fr = _fd;
        }
        else if (_k == 1 && _fu > 0)
        {
            _fr = _fu;
        }
        else if (_k == 2 && _fr_r > 0)
        {
            _fr = _fr_r;
        }
        else if (_k == 3 && _fl > 0)
        {
            _fr = _fl;
        }
        else if (_k == 24 && _fh > 0)
        {
            _fr = _fh;
        }
        sprite_replace(_sid, _fpath, _fr, false, false, 0, 0);
        var _sw = sprite_get_width(_sid);
        var _sh = sprite_get_height(_sid);
        if (_typ == 0)
        {
            var _xo = floor((_sw - 20) / 2) + _ini_xo;
            var _yo = (_sh - 30) + _ini_yo;
            sprite_set_offset(_sid, _xo, _yo);
            sprite_collision_mask(_sid, false, 2, _xo, _yo + 19, _xo + 19, _yo + 29, 1, 0);
        }
        else if (_typ == 1)
        {
            var _xo = 3 + floor((_sw - 37) / 2) + _ini_xo;
            var _yo = 11 + (_sh - 41) + _ini_yo;
            sprite_set_offset(_sid, _xo, _yo);
            sprite_collision_mask(_sid, false, 2, _xo, _yo + 19, _xo + 19, _yo + 29, 1, 0);
        }
        else if (_typ == 2)
        {
            var _xo = floor((_sw - 20) / 2) + _ini_xo;
            var _yo = (_sh - 30) + _ini_yo;
            sprite_set_offset(_sid, _xo, _yo);
            sprite_collision_mask(_sid, false, 2, _xo, _yo + 15, _xo + 18, _yo + 29, 1, 0);
        }
        else if (_typ == 3)
        {
            var _xo = floor((_sw - 16) / 2);
            var _yo = floor((_sh - 16) / 2);
            sprite_set_offset(_sid, _xo, _yo);
            sprite_collision_mask(_sid, false, 0, 0, 0, 0, 0, 0, 0);
        }
        if (_k == 24)
        {
            _skin_had_heart = 1;
        }
        _loaded += 1;
    }
}
global.skin_active_name = _sname;
global.skin_active_dir = _dir;
if (_skin_had_heart == 0 && variable_global_exists("soul_active_id") && (global.soul_active_id != 0 || global.soul_active_png != ""))
{
    scr_soul_apply(global.soul_active_id, global.soul_active_png);
}
if (variable_global_exists("mp_dll_ready") && global.mp_dll_ready == 1 && variable_global_exists("mp_steam_ok") && global.mp_steam_ok == 1)
{
    external_call(global.mp_fn_set_skin, global.skin_active_dir);
}
return _loaded;
