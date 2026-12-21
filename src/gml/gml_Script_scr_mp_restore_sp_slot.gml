var _cur_act = "";
if (file_exists("undertale.ini"))
{
    ossafe_ini_open("undertale.ini");
    _cur_act = ini_read_string("MultiSave", "CurrentFolder", "");
    ossafe_ini_close();
}
var _cfg_act = "";
var _last_sp = "";
if (file_exists("config.ini"))
{
    ossafe_ini_open("config.ini");
    _cfg_act = ini_read_string("MultiSave", "ActiveSlot", "");
    _last_sp = ini_read_string("MultiSave", "LastSPSlot", "");
    ossafe_ini_close();
}
if (_cur_act == "")
{
    _cur_act = _cfg_act;
}
var _cur_is_mp = _cur_act != "" && string_copy(string_lower(_cur_act), 1, 7) == "mp_slot";
var _last_sp_ok = _last_sp != "" && string_copy(string_lower(_last_sp), 1, 7) != "mp_slot";
var _need_swap = 0;
var _target_sp = "";
if (_cur_is_mp)
{
    _need_swap = 1;
    if (_last_sp_ok && file_exists(_last_sp + "/file0"))
    {
        _target_sp = _last_sp;
    }
    else
    {
        var _cands;
        _cands[0] = "Default";
        _cands[1] = "Slot1";
        _cands[2] = "Slot2";
        _cands[3] = "Slot3";
        for (var _ci = 0; _ci < 4; _ci += 1)
        {
            if (file_exists(_cands[_ci] + "/file0"))
            {
                _target_sp = _cands[_ci];
                break;
            }
        }
        if (_target_sp == "")
        {
            var _ff = file_find_first(game_save_id + "*", 16);
            while (_ff != "")
            {
                var _ffl = string_lower(_ff);
                var _skip = _ffl == "." || _ffl == ".." || _ffl == "screenshots" || _ffl == "skins" || _ffl == "souls" || _ffl == "base" || _ffl == "_mp_cache" || string_copy(_ffl, 1, 7) == "mp_slot";
                if (!_skip && directory_exists(_ff) && file_exists(_ff + "/file0"))
                {
                    _target_sp = _ff;
                    break;
                }
                _ff = file_find_next();
            }
            file_find_close();
        }
        if (_target_sp == "" && _last_sp_ok && file_exists(_last_sp + "/undertale.ini"))
        {
            _target_sp = _last_sp;
        }
        if (_target_sp == "")
        {
            _target_sp = _last_sp_ok ? _last_sp : "Default";
        }
    }
}
else if (!file_exists("file0") && !file_exists("file8"))
{
    if (_last_sp_ok && _last_sp != _cur_act && file_exists(_last_sp + "/file0"))
    {
        _target_sp = _last_sp;
        _need_swap = 1;
    }
    else
    {
        var _cands2;
        _cands2[0] = "Default";
        _cands2[1] = "Slot1";
        _cands2[2] = "Slot2";
        _cands2[3] = "Slot3";
        for (var _ci2 = 0; _ci2 < 4; _ci2 += 1)
        {
            if (_cands2[_ci2] != _cur_act && file_exists(_cands2[_ci2] + "/file0"))
            {
                _target_sp = _cands2[_ci2];
                _need_swap = 1;
                break;
            }
        }
    }
}
else
{
    if (_cur_act == "")
    {
        _cur_act = "Default";
    }
    if (_last_sp != _cur_act)
    {
        ossafe_ini_open("config.ini");
        ini_write_string("MultiSave", "LastSPSlot", _cur_act);
        ini_write_string("MultiSave", "ActiveSlot", _cur_act);
        ossafe_ini_close();
    }
}
if (_need_swap == 1 && _target_sp != "")
{
    if (_cur_act != "" && _cur_act != _target_sp)
    {
        if (!directory_exists(_cur_act))
        {
            directory_create(_cur_act);
        }
        if (file_exists("undertale.ini"))
        {
            if (file_exists(_cur_act + "/undertale.ini"))
            {
                file_delete(_cur_act + "/undertale.ini");
            }
            file_rename("undertale.ini", _cur_act + "/undertale.ini");
        }
        for (var _fi = 0; _fi < 10; _fi += 1)
        {
            var _fn = "file" + string(_fi);
            if (file_exists(_fn))
            {
                if (file_exists(_cur_act + "/" + _fn))
                {
                    file_delete(_cur_act + "/" + _fn);
                }
                file_rename(_fn, _cur_act + "/" + _fn);
            }
        }
        if (file_exists("system_information_962"))
        {
            if (file_exists(_cur_act + "/system_information_962"))
            {
                file_delete(_cur_act + "/system_information_962");
            }
            file_rename("system_information_962", _cur_act + "/system_information_962");
        }
        if (file_exists("system_information_963"))
        {
            if (file_exists(_cur_act + "/system_information_963"))
            {
                file_delete(_cur_act + "/system_information_963");
            }
            file_rename("system_information_963", _cur_act + "/system_information_963");
        }
    }
    else
    {
        if (file_exists("undertale.ini"))
        {
            file_delete("undertale.ini");
        }
        for (var _fi_c = 0; _fi_c < 10; _fi_c += 1)
        {
            if (file_exists("file" + string(_fi_c)))
            {
                file_delete("file" + string(_fi_c));
            }
        }
        if (file_exists("system_information_962"))
        {
            file_delete("system_information_962");
        }
        if (file_exists("system_information_963"))
        {
            file_delete("system_information_963");
        }
    }
    if (!directory_exists(_target_sp))
    {
        directory_create(_target_sp);
    }
    if (file_exists(_target_sp + "/undertale.ini"))
    {
        file_rename(_target_sp + "/undertale.ini", "undertale.ini");
    }
    for (var _fi2 = 0; _fi2 < 10; _fi2 += 1)
    {
        var _fn2 = "file" + string(_fi2);
        if (file_exists(_target_sp + "/" + _fn2))
        {
            file_rename(_target_sp + "/" + _fn2, _fn2);
        }
    }
    if (file_exists(_target_sp + "/system_information_962"))
    {
        file_rename(_target_sp + "/system_information_962", "system_information_962");
    }
    if (file_exists(_target_sp + "/system_information_963"))
    {
        file_rename(_target_sp + "/system_information_963", "system_information_963");
    }
    global.savename = _target_sp;
    ossafe_ini_open("config.ini");
    ini_write_string("MultiSave", "ActiveSlot", _target_sp);
    ini_write_string("MultiSave", "LastSPSlot", _target_sp);
    ossafe_ini_close();
}
