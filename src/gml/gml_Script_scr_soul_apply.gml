scr_skin_init();
if (!variable_global_exists("skin_orig_hpl"))
{
    global.skin_orig_hpl = sprite_duplicate(spr_heart_battle_pl);
}
if (!variable_global_exists("skin_orig_hsm"))
{
    global.skin_orig_hsm = sprite_duplicate(spr_heartsmall);
}
var _sid = argument0;
var _png = argument1;
if (_sid == 0)
{
    sprite_assign(spr_heart, global.skin_orig[24]);
    sprite_set_offset(spr_heart, 0, 0);
    sprite_collision_mask(spr_heart, false, 0, 0, 0, 0, 0, 0, 0);
    sprite_assign(spr_heart_battle_pl, global.skin_orig_hpl);
    sprite_set_offset(spr_heart_battle_pl, 0, 0);
    sprite_collision_mask(spr_heart_battle_pl, false, 0, 0, 0, 0, 0, 0, 0);
    global.soul_active_id = 0;
    global.soul_active_png = "";
    global.soul_small_dirty = 1;
    return 1;
}
if (_sid >= 1 && _sid <= 10)
{
    var _src = 2592;
    if (_sid == 1)
    {
        _src = 2592;
    }
    else if (_sid == 2)
    {
        _src = 2593;
    }
    else if (_sid == 3)
    {
        _src = 2594;
    }
    else if (_sid == 4)
    {
        _src = 2595;
    }
    else if (_sid == 5)
    {
        _src = 2596;
    }
    else if (_sid == 6)
    {
        _src = 2597;
    }
    else if (_sid == 7)
    {
        _src = 2598;
    }
    else if (_sid == 8)
    {
        _src = 2599;
    }
    else if (_sid == 9)
    {
        _src = 2600;
    }
    else if (_sid == 10)
    {
        _src = 2601;
    }
    sprite_assign(spr_heart, _src);
    sprite_set_offset(spr_heart, 0, 0);
    sprite_collision_mask(spr_heart, false, 0, 0, 0, 0, 0, 0, 0);
    sprite_assign(spr_heart_battle_pl, _src);
    sprite_set_offset(spr_heart_battle_pl, 0, 0);
    sprite_collision_mask(spr_heart_battle_pl, false, 0, 0, 0, 0, 0, 0, 0);
    global.soul_active_id = _sid;
    global.soul_active_png = "";
    global.soul_small_dirty = 1;
    return 1;
}
if (_sid == -1 && _png != "" && file_exists(_png))
{
    var _tmp = sprite_add(_png, 1, false, false, 0, 0);
    var _fr = 2;
    if (sprite_exists(_tmp))
    {
        var _tw = sprite_get_width(_tmp);
        var _th = max(1, sprite_get_height(_tmp));
        _fr = (_tw >= (_th * 1.8)) ? 2 : 1;
        sprite_delete(_tmp);
    }
    sprite_replace(spr_heart, _png, _fr, false, false, 0, 0);
    var _sw = sprite_get_width(spr_heart);
    var _sh = sprite_get_height(spr_heart);
    sprite_set_offset(spr_heart, floor((_sw - 16) / 2), floor((_sh - 16) / 2));
    sprite_collision_mask(spr_heart, false, 0, 0, 0, 0, 0, 0, 0);
    sprite_assign(spr_heart_battle_pl, spr_heart);
    sprite_set_offset(spr_heart_battle_pl, floor((_sw - 16) / 2), floor((_sh - 16) / 2));
    sprite_collision_mask(spr_heart_battle_pl, false, 0, 0, 0, 0, 0, 0, 0);
    global.soul_active_id = -1;
    global.soul_active_png = _png;
    global.soul_small_dirty = 1;
    return 1;
}
sprite_assign(spr_heart, global.skin_orig[24]);
sprite_set_offset(spr_heart, 0, 0);
sprite_collision_mask(spr_heart, false, 0, 0, 0, 0, 0, 0, 0);
sprite_assign(spr_heart_battle_pl, global.skin_orig_hpl);
sprite_set_offset(spr_heart_battle_pl, 0, 0);
sprite_collision_mask(spr_heart_battle_pl, false, 0, 0, 0, 0, 0, 0, 0);
global.soul_active_id = 0;
global.soul_active_png = "";
global.soul_small_dirty = 1;
return 0;
