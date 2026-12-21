var _loc_frisk = !variable_global_exists("skin_active_dir") || global.skin_active_dir == "";
if (_loc_frisk)
{
    return 1;
}
if (variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0)
{
    if (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1)
    {
        if (variable_global_exists("mp_bot_skin") && global.mp_bot_skin == 0)
        {
            return 2;
        }
        return 0;
    }
    for (var _fi = 0; _fi < global.mp_peer_cnt; _fi += 1)
    {
        if (variable_global_exists("mp_p_sown") && array_length_1d(global.mp_p_sown) > (_fi * 4))
        {
            if (global.mp_p_sown[_fi * 4] == 0)
            {
                return 2;
            }
        }
    }
}
return 0;
