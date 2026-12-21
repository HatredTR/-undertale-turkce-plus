var trophy_id = argument0;
if (!variable_global_exists("ach_ready") || global.ach_ready != 2)
{
    trophy_init();
}
var _idx = -1;
for (var _i = 0; _i < global.ach_count; _i += 1)
{
    if (global.ach_id[_i] == trophy_id)
    {
        _idx = _i;
        break;
    }
}
if (_idx < 0)
{
    exit;
}
if (global.ach_got[_idx] == 1)
{
    exit;
}
global.ach_got[_idx] = 1;
ossafe_ini_open("config.ini");
ini_write_real("Achievements", trophy_id, 1);
if (global.ach_q_cnt < 30)
{
    global.ach_q[global.ach_q_cnt] = _idx;
    global.ach_q_cnt += 1;
}
if (_idx < 24 && global.ach_got[24] == 0)
{
    var _all = 1;
    for (var _p = 0; _p < 24; _p += 1)
    {
        if (global.ach_got[_p] == 0)
        {
            _all = 0;
            break;
        }
    }
    if (_all == 1)
    {
        global.ach_got[24] = 1;
        ini_write_real("Achievements", global.ach_id[24], 1);
        if (global.ach_q_cnt < 30)
        {
            global.ach_q[global.ach_q_cnt] = 24;
            global.ach_q_cnt += 1;
        }
    }
}
if (_idx >= 26 && _idx < 37 && global.ach_got[37] == 0)
{
    var _all_c = 1;
    for (var _pc = 26; _pc < 37; _pc += 1)
    {
        if (global.ach_got[_pc] == 0)
        {
            _all_c = 0;
            break;
        }
    }
    if (_all_c == 1)
    {
        global.ach_got[37] = 1;
        ini_write_real("Achievements", global.ach_id[37], 1);
        if (global.ach_q_cnt < 30)
        {
            global.ach_q[global.ach_q_cnt] = 37;
            global.ach_q_cnt += 1;
        }
    }
}
ossafe_ini_close();
global.ach_unlocked_cnt = 0;
for (var _k = 0; _k < global.ach_normal_count; _k += 1)
{
    if (global.ach_got[_k] == 1)
    {
        global.ach_unlocked_cnt += 1;
    }
}
global.ach_coop_unlocked_cnt = 0;
for (var _kc = 26; _kc < global.ach_count; _kc += 1)
{
    if (global.ach_got[_kc] == 1)
    {
        global.ach_coop_unlocked_cnt += 1;
    }
}
