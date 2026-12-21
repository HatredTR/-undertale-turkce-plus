if (!variable_global_exists("xd_dll_ready"))
{
    global.xd_dll_ready = 0;
    global.xd_fn_ext = -1;
}
if (global.xd_dll_ready == 0)
{
    var _dll_p = working_directory + "ut_xdelta_skin.dll";
    if (!file_exists(_dll_p))
    {
        _dll_p = game_save_id + "ut_xdelta_skin.dll";
    }
    if (!file_exists(_dll_p))
    {
        return "ERR|ut_xdelta_skin.dll bulunamadi!";
    }
    var _fp = external_define(_dll_p, "ut_xdelta_ping", dll_cdecl, ty_real, 0);
    if (_fp < 0)
    {
        return "ERR|ut_xdelta_skin.dll yuklenemedi!";
    }
    if (external_call(_fp) != 1)
    {
        return "ERR|ut_xdelta_skin.dll yanit vermedi!";
    }
    global.xd_fn_ext = external_define(_dll_p, "ut_extract_xdelta_skin", dll_cdecl, ty_string, 3, ty_string, ty_string, ty_string);
    if (global.xd_fn_ext < 0)
    {
        return "ERR|DLL fonksiyonu bulunamadi!";
    }
    global.xd_dll_ready = 1;
}
var _out_dir = game_save_id + "skins";
if (directory_exists(working_directory + "skins"))
{
    _out_dir = working_directory + "skins";
}
else if (!directory_exists(_out_dir))
{
    directory_create(_out_dir);
}
return external_call(global.xd_fn_ext, argument0, working_directory, _out_dir);
