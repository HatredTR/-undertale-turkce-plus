# data.win: vanilla ↔ modded

Regenerated after every save. Change history: the numbered folders next to this file.


Generated 2026-12-21 23:40:58. Assets are paired by name first, then by content.

| type | added | removed | changed |
|---|---:|---:|---:|
| code | 28 | 1 | 121 |
| object | 0 | 0 | 10 |
| script | 18 | 0 | 0 |
| sprite | 10 | 0 | 0 |
| string | 0 | 0 | 1 |
| texture_page | 20 | 0 | 0 |

## code

### ~ `gml_Object_OBJ_NOMSCWRITER_Create_0` (changed)
```diff
--- vanilla/gml_Object_OBJ_NOMSCWRITER_Create_0
+++ modded/gml_Object_OBJ_NOMSCWRITER_Create_0
@@ -10,7 +10,7 @@
 sound_enable = 1;
 for (var n = 0; global.msg[n] != "%%%"; n++)
 {
-    mystring[n] = global.msg[n];
+    mystring[n] = scr_mp_plural_tr(global.msg[n]);
 }
 originalstring = scr_replace_buttons_pc(mystring[0]);
 alarm[0] = textspeed * global.fps_scale;
```

### ~ `gml_Object_obj_anybt_Create_0` (changed)
```diff
--- vanilla/gml_Object_obj_anybt_Create_0
+++ modded/gml_Object_obj_anybt_Create_0
@@ -2,3 +2,51 @@
 on = 0;
 type = 0;
 image_speed = 0;
+if (instance_number(obj_anybt) == 1 && variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0)
+{
+    global.mp_final_t = 0;
+    global.mp_final_remote = 0;
+    var _fb = variable_global_exists("mp_bot_active") && global.mp_bot_active == 1;
+    var _fdm = variable_global_exists("mp_decider_mode") ? global.mp_decider_mode : 0;
+    var _fds = variable_global_exists("mp_decider_sid") ? string(global.mp_decider_sid) : "";
+    if (_fdm == 1)
+    {
+        global.mp_final_decider = 0;
+    }
+    else if (_fdm == 2 && _fds != "")
+    {
+        if (_fb)
+        {
+            global.mp_final_decider = (_fds == "HOST") ? 0 : 1;
+        }
+        else
+        {
+            var _is_p_fd = 0;
+            for (var _fdi = 0; _fdi < global.mp_peer_cnt; _fdi += 1)
+            {
+                if (string(global.mp_p_sid[_fdi]) == _fds)
+                {
+                    _is_p_fd = 1;
+                    break;
+                }
+            }
+            global.mp_final_decider = (global.mp_is_host == 1) ? (_is_p_fd ? 1 : 0) : (_is_p_fd ? 0 : 1);
+        }
+    }
+    else if (_fb)
+    {
+        global.mp_final_decider = choose(0, 1);
+    }
+    else if (global.mp_is_host == 1)
+    {
+        global.mp_final_decider = choose(0, 1);
+        if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+        {
+            external_call(global.mp_fn_send_event, "FINAL_DECIDER|" + string(global.mp_final_decider));
+        }
+    }
+    else
+    {
+        global.mp_final_decider = 0;
+    }
+}
```

### ~ `gml_Object_obj_anybt_Other_10` (changed)
```diff
--- vanilla/gml_Object_obj_anybt_Other_10
+++ modded/gml_Object_obj_anybt_Other_10
@@ -1,3 +1,8 @@
+if ((!variable_global_exists("mp_final_remote") || global.mp_final_remote == 0) && variable_global_exists("mp_state") && global.mp_state == 3 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+{
+    external_call(global.mp_fn_send_event, "FINAL_PICK|" + string(type));
+}
+global.mp_final_remote = 0;
 if (type == 0)
 {
     if (instance_exists(obj_asgore_lastcutscene))
```

### ~ `gml_Object_obj_anybt_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_anybt_Step_0
+++ modded/gml_Object_obj_anybt_Step_0
@@ -7,10 +7,100 @@
     image_index = 1;
 }
 on -= 1;
-if (on > 0)
+var _mp_f_act = variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0;
+var _my_f = 1;
+if (_mp_f_act)
 {
-    if (control_check_pressed(0))
+    var _fb2 = variable_global_exists("mp_bot_active") && global.mp_bot_active == 1;
+    var _fdec = variable_global_exists("mp_final_decider") ? global.mp_final_decider : 0;
+    if (_fb2)
     {
-        event_user(0);
+        _my_f = (_fdec == 0) ? 1 : 0;
+    }
+    else
+    {
+        _my_f = ((global.mp_is_host == 1 && _fdec == 0) || (global.mp_is_host == 0 && _fdec == 1)) ? 1 : 0;
+    }
+}
+if (_my_f == 1)
+{
+    if (instance_exists(obj_fakeheart))
+    {
+        obj_fakeheart.movement = 1;
+        obj_fakeheart.sprite_index = spr_heart;
+    }
+    if (on > 0)
+    {
+        if (control_check_pressed(0))
+        {
+            event_user(0);
+        }
+    }
+}
+else if (id == instance_find(obj_anybt, 0))
+{
+    if (!variable_global_exists("mp_final_t"))
+    {
+        global.mp_final_t = 0;
+    }
+    global.mp_final_t += 1;
+    if (instance_exists(obj_fakeheart))
+    {
+        obj_fakeheart.movement = 0;
+        var _dspr = scr_mp_soul_sprite(global.mp_p_soul[0]);
+        if (sprite_exists(_dspr))
+        {
+            obj_fakeheart.sprite_index = _dspr;
+        }
+    }
+    if (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1)
+    {
+        if (global.mp_final_t == 1)
+        {
+            global.mp_final_bot_pick = irandom(max(0, instance_number(obj_anybt) - 1));
+        }
+        var _pick_id = instance_find(obj_anybt, clamp(global.mp_final_bot_pick, 0, max(0, instance_number(obj_anybt) - 1)));
+        if (instance_exists(_pick_id) && instance_exists(obj_fakeheart))
+        {
+            var _tx = _pick_id.x + 12;
+            var _ty = _pick_id.y + 14;
+            var _fdst = point_distance(obj_fakeheart.x, obj_fakeheart.y, _tx, _ty);
+            var _fspd = 3.2 / max(1, global.fps_scale);
+            if (_fdst > _fspd)
+            {
+                obj_fakeheart.x += (((_tx - obj_fakeheart.x) / _fdst) * _fspd);
+                obj_fakeheart.y += (((_ty - obj_fakeheart.y) / _fdst) * _fspd);
+            }
+            else
+            {
+                obj_fakeheart.x = _tx;
+                obj_fakeheart.y = _ty;
+            }
+        }
+        if (global.mp_final_t >= floor(75 * global.fps_scale) && instance_exists(_pick_id))
+        {
+            with (_pick_id)
+            {
+                event_user(0);
+            }
+        }
+    }
+    else
+    {
+        if (instance_exists(obj_fakeheart) && global.mp_p_x[0] > 0 && global.mp_p_y[0] > 0)
+        {
+            obj_fakeheart.x = lerp(obj_fakeheart.x, global.mp_p_x[0], 0.35);
+            obj_fakeheart.y = lerp(obj_fakeheart.y, global.mp_p_y[0], 0.35);
+        }
+        if (keyboard_check_pressed(vk_escape) || global.mp_final_t >= floor(600 * global.fps_scale))
+        {
+            global.mp_final_decider = (global.mp_is_host == 1) ? 0 : 1;
+            if (instance_exists(obj_fakeheart))
+            {
+                obj_fakeheart.movement = 1;
+                obj_fakeheart.sprite_index = spr_heart;
+            }
+            snd_play(snd_squeak);
+        }
     }
 }
```

### ~ `gml_Object_obj_asriel_overworldanim_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_asriel_overworldanim_Step_0
+++ modded/gml_Object_obj_asriel_overworldanim_Step_0
@@ -194,13 +194,16 @@
     mc.depth = depth - 1;
     con = 29;
 }
+var _hfr_as = scr_has_frisk_skin();
+var _cskin_as = _hfr_as == 0;
 if (con == 29)
 {
     mc.x -= 1 / global.fps_scale;
     mc.image_index += 0.1 / global.fps_scale;
-    if (mc.x <= (x + 2))
+    var _as_stopx = (_hfr_as == 1) ? (x + 2) : ((_hfr_as == 2) ? (x + 28) : (x + 18));
+    if (mc.x <= _as_stopx)
     {
-        mc.x = x + 2;
+        mc.x = _as_stopx;
         con = 30;
         alarm[4] = 20 * global.fps_scale;
     }
@@ -208,48 +211,108 @@
 if (con == 31)
 {
     mc.image_index = 0;
-    mc.visible = false;
-    image_index = 0;
-    sprite_index = spr_asriel_hug;
+    if (_hfr_as == 1)
+    {
+        mc.visible = false;
+        image_index = 0;
+        sprite_index = spr_asriel_hug;
+        cskin_hug = 0;
+    }
+    else if (_hfr_as == 2)
+    {
+        mc.visible = true;
+        mc.sprite_index = spr_maincharal;
+        image_index = 0;
+        sprite_index = spr_asriel_hug;
+        cskin_hug = 0;
+    }
+    else
+    {
+        mc.visible = true;
+        mc.sprite_index = spr_maincharal;
+        image_index = 0;
+        sprite_index = spr_asriel_rsad;
+        cskin_hug = 1;
+        hug_t = 0;
+    }
     con = 32;
 }
 if (con == 32)
 {
-    image_index += (0.2 / global.fps_scale);
-    if (image_index >= 4)
+    if (variable_instance_exists(id, "cskin_hug") && cskin_hug == 1)
     {
-        con = 33;
-        alarm[4] = 40 * global.fps_scale;
+        hug_t += (0.2 / global.fps_scale);
+        if (hug_t >= 4)
+        {
+            con = 33;
+            alarm[4] = 40 * global.fps_scale;
+        }
     }
+    else
+    {
+        image_index += (0.2 / global.fps_scale);
+        if (image_index >= 4)
+        {
+            con = 33;
+            alarm[4] = 40 * global.fps_scale;
+        }
+    }
 }
 if (con == 34)
 {
-    image_index += (0.2 / global.fps_scale);
-    if (image_index >= 8)
+    if (variable_instance_exists(id, "cskin_hug") && cskin_hug == 1)
     {
-        con = 35;
-        alarm[4] = 40 * global.fps_scale;
+        hug_t += (0.2 / global.fps_scale);
+        if (hug_t >= 8)
+        {
+            con = 35;
+            alarm[4] = 40 * global.fps_scale;
+        }
     }
+    else
+    {
+        image_index += (0.2 / global.fps_scale);
+        if (image_index >= 8)
+        {
+            con = 35;
+            alarm[4] = 40 * global.fps_scale;
+        }
+    }
 }
 if (con == 36)
 {
     pattimer = 0;
-    image_index += (0.2 / global.fps_scale);
-    if (image_index >= 11)
+    if (variable_instance_exists(id, "cskin_hug") && cskin_hug == 1)
     {
-        con = 37;
-        alarm[4] = 80 * global.fps_scale;
+        hug_t += (0.2 / global.fps_scale);
+        if (hug_t >= 11)
+        {
+            con = 37;
+            alarm[4] = 80 * global.fps_scale;
+        }
     }
+    else
+    {
+        image_index += (0.2 / global.fps_scale);
+        if (image_index >= 11)
+        {
+            con = 37;
+            alarm[4] = 80 * global.fps_scale;
+        }
+    }
 }
 if (con == 38 || con == 38.1)
 {
-    image_index += (0.05 / global.fps_scale);
-    if (image_index >= 11.8)
+    if (!(variable_instance_exists(id, "cskin_hug") && cskin_hug == 1))
     {
-        image_index = 10.2;
+        image_index += (0.05 / global.fps_scale);
+        if (image_index >= 11.8)
+        {
+            image_index = 10.2;
+        }
     }
     pattimer += (1 / global.fps_scale);
-    if (pattimer == 90)
+    if (pattimer >= 90 && con == 38)
     {
         con = 38.1;
         global.msc = 0;
@@ -271,14 +334,20 @@
 {
     con = 39;
     hug_rev = 11;
-    image_index = 11;
+    if (!(variable_instance_exists(id, "cskin_hug") && cskin_hug == 1))
+    {
+        image_index = 11;
+    }
 }
 if (con == 39)
 {
     if (hug_rev > 0.3)
     {
         hug_rev -= (0.1 / global.fps_scale);
-        image_index -= (0.1 / global.fps_scale);
+        if (!(variable_instance_exists(id, "cskin_hug") && cskin_hug == 1))
+        {
+            image_index -= (0.1 / global.fps_scale);
+        }
     }
     else
     {
```

### ~ `gml_Object_obj_barrierevent_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_barrierevent_Step_0
+++ modded/gml_Object_obj_barrierevent_Step_0
@@ -60,19 +60,77 @@
 {
     caster_free(all);
     snd_play(snd_spearappear);
-    h[0] = instance_create(60, 220, obj_heartcontainer);
-    h[0].image_blend = c_green;
-    h[1] = instance_create(80, 220, obj_heartcontainer);
-    h[1].image_blend = c_yellow;
-    h[2] = instance_create(100, 220, obj_heartcontainer);
-    h[2].image_blend = c_orange;
-    h[3] = instance_create(120, 220, obj_heartcontainer);
-    h[4] = instance_create(200, 220, obj_heartcontainer);
-    h[4].image_blend = c_purple;
-    h[5] = instance_create(220, 220, obj_heartcontainer);
-    h[5].image_blend = c_blue;
-    h[6] = instance_create(240, 220, obj_heartcontainer);
-    h[6].image_blend = c_aqua;
+    var _mp_pc = (variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_member_cnt")) ? clamp(global.mp_member_cnt, 1, 4) : 1;
+    if (_mp_pc <= 1)
+    {
+        h[0] = instance_create(60, 220, obj_heartcontainer);
+        h[0].image_blend = c_green;
+        h[1] = instance_create(80, 220, obj_heartcontainer);
+        h[1].image_blend = c_yellow;
+        h[2] = instance_create(100, 220, obj_heartcontainer);
+        h[2].image_blend = c_orange;
+        h[3] = instance_create(120, 220, obj_heartcontainer);
+        h[4] = instance_create(200, 220, obj_heartcontainer);
+        h[4].image_blend = c_purple;
+        h[5] = instance_create(220, 220, obj_heartcontainer);
+        h[5].image_blend = c_blue;
+        h[6] = instance_create(240, 220, obj_heartcontainer);
+        h[6].image_blend = c_aqua;
+    }
+    else if (_mp_pc == 2)
+    {
+        h[0] = instance_create(50, 220, obj_heartcontainer);
+        h[0].image_blend = c_green;
+        h[1] = instance_create(70, 220, obj_heartcontainer);
+        h[1].image_blend = c_yellow;
+        h[2] = instance_create(90, 220, obj_heartcontainer);
+        h[2].image_blend = c_orange;
+        h[3] = instance_create(130, 220, obj_heartcontainer);
+        h[7] = instance_create(170, 220, obj_heartcontainer);
+        h[4] = instance_create(210, 220, obj_heartcontainer);
+        h[4].image_blend = c_purple;
+        h[5] = instance_create(230, 220, obj_heartcontainer);
+        h[5].image_blend = c_blue;
+        h[6] = instance_create(250, 220, obj_heartcontainer);
+        h[6].image_blend = c_aqua;
+    }
+    else if (_mp_pc == 3)
+    {
+        h[0] = instance_create(42, 220, obj_heartcontainer);
+        h[0].image_blend = c_green;
+        h[1] = instance_create(62, 220, obj_heartcontainer);
+        h[1].image_blend = c_yellow;
+        h[2] = instance_create(82, 220, obj_heartcontainer);
+        h[2].image_blend = c_orange;
+        h[3] = instance_create(120, 220, obj_heartcontainer);
+        h[7] = instance_create(150, 220, obj_heartcontainer);
+        h[8] = instance_create(180, 220, obj_heartcontainer);
+        h[4] = instance_create(218, 220, obj_heartcontainer);
+        h[4].image_blend = c_purple;
+        h[5] = instance_create(238, 220, obj_heartcontainer);
+        h[5].image_blend = c_blue;
+        h[6] = instance_create(258, 220, obj_heartcontainer);
+        h[6].image_blend = c_aqua;
+    }
+    else
+    {
+        h[0] = instance_create(30, 220, obj_heartcontainer);
+        h[0].image_blend = c_green;
+        h[1] = instance_create(48, 220, obj_heartcontainer);
+        h[1].image_blend = c_yellow;
+        h[2] = instance_create(66, 220, obj_heartcontainer);
+        h[2].image_blend = c_orange;
+        h[3] = instance_create(106, 220, obj_heartcontainer);
+        h[7] = instance_create(135, 220, obj_heartcontainer);
+        h[8] = instance_create(165, 220, obj_heartcontainer);
+        h[9] = instance_create(194, 220, obj_heartcontainer);
+        h[4] = instance_create(234, 220, obj_heartcontainer);
+        h[4].image_blend = c_purple;
+        h[5] = instance_create(252, 220, obj_heartcontainer);
+        h[5].image_blend = c_blue;
+        h[6] = instance_create(270, 220, obj_heartcontainer);
+        h[6].image_blend = c_aqua;
+    }
     con = 18;
     alarm[4] = 150 * global.fps_scale;
 }
```

### ~ `gml_Object_obj_base_writer_Create_0` (changed)
```diff
--- vanilla/gml_Object_obj_base_writer_Create_0
+++ modded/gml_Object_obj_base_writer_Create_0
@@ -10,7 +10,7 @@
 sound_enable = 1;
 for (var n = 0; global.msg[n] != "%%%"; n++)
 {
-    mystring[n] = global.msg[n];
+    mystring[n] = scr_mp_plural_tr(global.msg[n]);
 }
 originalstring = scr_replace_buttons_pc(mystring[0]);
 alarm[0] = textspeed * global.fps_scale;
```

### ~ `gml_Object_obj_base_writer_Draw_0` (changed)
```diff
--- vanilla/gml_Object_obj_base_writer_Draw_0
+++ modded/gml_Object_obj_base_writer_Draw_0
@@ -309,7 +309,7 @@
         else
         {
             stringno++;
-            originalstring = scr_replace_buttons_pc(mystring[stringno]);
+            originalstring = scr_replace_buttons_pc(scr_mp_plural_tr(mystring[stringno]));
             stringpos = 0;
             myx = writingx;
             myy = writingy;
```

### ~ `gml_Object_obj_base_writer_Other_10` (changed)
```diff
--- vanilla/gml_Object_obj_base_writer_Other_10
+++ modded/gml_Object_obj_base_writer_Other_10
@@ -1,7 +1,7 @@
 if (halt == 1)
 {
     stringno++;
-    originalstring = scr_replace_buttons_pc(mystring[stringno]);
+    originalstring = scr_replace_buttons_pc(scr_mp_plural_tr(mystring[stringno]));
     stringpos = 0;
     halt = 0;
     alarm[0] = textspeed * global.fps_scale;
```

### ~ `gml_Object_obj_base_writer_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_base_writer_Step_0
+++ modded/gml_Object_obj_base_writer_Step_0
@@ -1,4 +1,12 @@
 if (control_check_pressed(0) == 1)
 {
+    if ((halt == 1 || halt == 2 || halt == 4) && variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0 && !instance_exists(obj_choicer))
+    {
+        var _is_btl_menu = room == room_battle && variable_global_exists("mnfight") && global.mnfight == 0 && variable_global_exists("myfight") && global.myfight == 0;
+        if (!_is_btl_menu)
+        {
+            external_call(global.mp_fn_send_event, "DLG_TXT|" + string(room) + "|" + string(stringno) + "|" + string(halt));
+        }
+    }
     event_user(0);
 }
```

### ~ `gml_Object_obj_battlecontroller_Create_0` (changed)
```diff
--- vanilla/gml_Object_obj_battlecontroller_Create_0
+++ modded/gml_Object_obj_battlecontroller_Create_0
@@ -66,3 +66,58 @@
         scr_enable_screen_border(0);
     }
 }
+global.mp_slice_soul = -1;
+global.mp_btl_turn_phase = 0;
+global.mp_btl_wait_t = 0;
+global.mp_btl_heal_pos = -1;
+global.mp_btl_heal_id = 0;
+global.mp_btl_heal_sel = 0;
+global.mp_btl_my_turn = 1;
+global.mp_btl_dead = 0;
+global.mp_btl_revive_left = 1;
+global.mp_btl_enemy_ping = 0;
+global.mp_btl_ping_msg = "BATTLE_TURN|ENEMY";
+global.mp_dr_my_act = 0;
+global.mp_dr_my_trg = 0;
+global.mp_dr_host_f = 0;
+global.mp_dr_host_sent_en = 0;
+global.mp_dr_bot_sel = 0;
+global.mp_dr_combo_dmg = 0;
+global.mp_dr_combo_cnt = 0;
+for (var _dri = 0; _dri < 4; _dri += 1)
+{
+    global.mp_dr_bot_act[_dri] = 0;
+    global.mp_dr_bot_trg[_dri] = 0;
+    global.mp_dr_bar_on[_dri] = 0;
+    global.mp_dr_bar_x[_dri] = 0;
+    global.mp_dr_bar_dir[_dri] = 1;
+    global.mp_dr_bar_stop[_dri] = 320;
+    global.mp_dr_bar_spd[_dri] = 10;
+    global.mp_dr_bar_fl[_dri] = 0;
+}
+for (var _bii = 0; _bii < 4; _bii += 1)
+{
+    global.mp_bot_inv[_bii] = 0;
+}
+if (variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0)
+{
+    var _is_bot0 = variable_global_exists("mp_bot_active") && global.mp_bot_active == 1;
+    if (!_is_bot0 && global.mp_is_host == 0)
+    {
+        global.mp_btl_my_turn = 0;
+    }
+    if (!_is_bot0 && global.mp_is_host == 1 && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+    {
+        var _inv_csv = string(global.item[0]) + "," + string(global.item[1]) + "," + string(global.item[2]) + "," + string(global.item[3]) + "," + string(global.item[4]) + "," + string(global.item[5]) + "," + string(global.item[6]) + "," + string(global.item[7]);
+        external_call(global.mp_fn_send_event, "BATTLE_INV|" + _inv_csv);
+    }
+    if (_is_bot0)
+    {
+        for (var _bhi = 0; _bhi < global.mp_peer_cnt; _bhi += 1)
+        {
+            global.mp_bot_hp_val[_bhi] = max(1, floor(global.maxhp));
+            global.mp_p_mhp[_bhi] = max(20, floor(global.maxhp));
+            global.mp_p_hp[_bhi] = global.mp_bot_hp_val[_bhi];
+        }
+    }
+}
```

### ~ `gml_Object_obj_battlecontroller_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_battlecontroller_Step_0
+++ modded/gml_Object_obj_battlecontroller_Step_0
@@ -9,6 +9,8 @@
             if (won == 0)
             {
                 won = 1;
+                global.mp_btl_pending_turn = "";
+                global.mp_btl_enemy_ping = 0;
                 global.xp += global.xpreward[3];
                 global.gold += global.goldreward[3];
                 tlvl = global.lv;
@@ -46,6 +48,510 @@
         }
     }
 }
+var _mp_coop = variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0 && won == 0;
+var _mp_is_bot = _mp_coop && variable_global_exists("mp_bot_active") && global.mp_bot_active == 1;
+var _any_ally_alive = 0;
+if (_mp_coop)
+{
+    for (var _aai = 0; _aai < global.mp_peer_cnt; _aai += 1)
+    {
+        if (global.mp_p_hp[_aai] > 0)
+        {
+            _any_ally_alive = 1;
+            break;
+        }
+    }
+    if (variable_global_exists("mp_btl_dead") && global.mp_btl_dead == 1)
+    {
+        if (_any_ally_alive == 0)
+        {
+            global.mp_btl_dead = 0;
+            global.hp = 0;
+            script_execute(scr_gameoverb);
+            exit;
+        }
+        global.hp = 1;
+        global.invc = 30;
+        if (instance_exists(obj_heart))
+        {
+            obj_heart.x = -400;
+        }
+    }
+    if (!variable_global_exists("mp_btl_pending_turn"))
+    {
+        global.mp_btl_pending_turn = "";
+    }
+    if (!variable_global_exists("mp_btl_enemy_ping"))
+    {
+        global.mp_btl_enemy_ping = 0;
+    }
+    var _any_m_alive = global.monster[0] == 1 || global.monster[1] == 1 || global.monster[2] == 1;
+    var _im_dead = variable_global_exists("mp_btl_dead") && global.mp_btl_dead == 1;
+    if (!_mp_is_bot && global.mp_is_host == 0 && global.mp_btl_pending_turn == "GUEST" && _any_m_alive && !_im_dead && (global.myfight == 5 || (global.mnfight == 0 && global.myfight == 0 && variable_global_exists("mp_btl_my_turn") && global.mp_btl_my_turn == 0)))
+    {
+        global.mp_btl_pending_turn = "";
+        global.mp_btl_my_turn = 1;
+        global.mp_btl_turn_phase = 0;
+        global.myfight = 0;
+        global.mnfight = 0;
+        global.bmenuno = 0;
+        with (OBJ_WRITER)
+        {
+            halt = 3;
+        }
+        with (OBJ_INSTAWRITER)
+        {
+            halt = 3;
+        }
+        global.typer = 1;
+        global.msc = 0;
+        global.msg[0] = "* Senin siran!";
+        global.msg[1] = "%%%";
+        instance_create(global.idealborder[0], global.idealborder[2], OBJ_WRITER);
+        snd_play(snd_select);
+    }
+    else if (!_mp_is_bot && global.mp_is_host == 1 && global.mp_btl_pending_turn == "GO_ATK" && global.myfight == 5)
+    {
+        global.mp_btl_pending_turn = "";
+        if (variable_global_exists("mp_dr_my_act") && global.mp_dr_my_act == 1 && _any_m_alive)
+        {
+            global.mp_dr_my_act = 0;
+            global.mp_dr_host_sent_en = 0;
+            global.mp_btl_turn_phase = 2;
+            global.mytarget = clamp(global.mp_dr_my_trg, 0, 2);
+            if (global.monster[global.mytarget] != 1)
+            {
+                for (var _ht2 = 0; _ht2 < 3; _ht2 += 1)
+                {
+                    if (global.monster[_ht2] == 1)
+                    {
+                        global.mytarget = _ht2;
+                        break;
+                    }
+                }
+            }
+            with (OBJ_WRITER)
+            {
+                halt = 3;
+            }
+            with (OBJ_INSTAWRITER)
+            {
+                halt = 3;
+            }
+            global.myfight = 1;
+            global.mnfight = 0;
+            obj_heart.x = -200;
+            script_execute(scr_attack);
+            global.mp_toast = "CO-OP AYNANDA SALDIRI!";
+            global.mp_toast_t = 90;
+        }
+    }
+    else if (!_mp_is_bot && global.mp_btl_pending_turn == "ENEMY" && global.myfight == 5)
+    {
+        global.mp_btl_pending_turn = "";
+        global.mp_btl_turn_phase = 2;
+        global.myfight = 0;
+        global.mnfight = 1;
+    }
+    if (!_mp_is_bot && global.mp_is_host == 1 && global.mnfight == 1 && global.mp_btl_turn_phase == 2 && (!variable_global_exists("mp_dr_host_sent_en") || global.mp_dr_host_sent_en == 0))
+    {
+        global.mp_dr_host_sent_en = 1;
+        if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+        {
+            external_call(global.mp_fn_send_event, "BATTLE_TURN|ENEMY");
+        }
+    }
+    if (!_mp_is_bot && global.mp_is_host == 0 && global.mp_btl_enemy_ping > 0)
+    {
+        global.mp_btl_enemy_ping -= 1;
+        if ((global.mp_btl_enemy_ping % floor(20 * global.fps_scale)) == 0 && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+        {
+            var _pmsg = variable_global_exists("mp_btl_ping_msg") ? global.mp_btl_ping_msg : "BATTLE_TURN|ENEMY";
+            external_call(global.mp_fn_send_event, _pmsg);
+        }
+    }
+    if (_im_dead && global.mnfight == 0 && global.myfight == 0 && _any_m_alive)
+    {
+        with (OBJ_WRITER)
+        {
+            halt = 3;
+        }
+        with (OBJ_INSTAWRITER)
+        {
+            halt = 3;
+        }
+        global.myfight = 5;
+        global.mp_btl_turn_phase = 1;
+        global.mp_btl_wait_t = 0;
+        if (!_mp_is_bot && global.mp_is_host == 1 && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+        {
+            external_call(global.mp_fn_send_event, "BATTLE_TURN|GUEST");
+        }
+    }
+    else if (!_mp_is_bot && global.mp_is_host == 0 && variable_global_exists("mp_btl_my_turn") && global.mp_btl_my_turn == 0 && global.mnfight == 0 && global.myfight == 0 && _any_m_alive)
+    {
+        if (_any_ally_alive == 0)
+        {
+            global.mp_btl_my_turn = 1;
+        }
+        else
+        {
+            with (OBJ_WRITER)
+            {
+                halt = 3;
+            }
+            with (OBJ_INSTAWRITER)
+            {
+                halt = 3;
+            }
+            global.myfight = 5;
+            global.mp_btl_turn_phase = 1;
+            global.mp_btl_wait_t = 0;
+        }
+    }
+    if (global.mnfight == 1 && variable_global_exists("mp_btl_turn_phase") && global.mp_btl_turn_phase == 0 && _any_m_alive)
+    {
+        if (_any_ally_alive == 0)
+        {
+            global.mp_btl_turn_phase = 2;
+        }
+        else if (!_mp_is_bot && global.mp_is_host == 0)
+        {
+            global.mp_btl_turn_phase = 2;
+            global.mp_btl_enemy_ping = floor(60 * global.fps_scale);
+            if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+            {
+                external_call(global.mp_fn_send_event, "BATTLE_TURN|ENEMY");
+            }
+        }
+        else
+        {
+            global.mnfight = 0;
+            global.myfight = 5;
+            global.mp_btl_turn_phase = 1;
+            global.mp_btl_wait_t = 0;
+            for (var _dmi = 0; _dmi < 3; _dmi += 1)
+            {
+                if (global.monster[_dmi] == 1 && instance_exists(global.monsterinstance[_dmi]))
+                {
+                    with (global.monsterinstance[_dmi])
+                    {
+                        alarm[5] = -1;
+                        alarm[6] = -1;
+                        talked = 0;
+                    }
+                }
+            }
+            with (OBJ_WRITER)
+            {
+                halt = 3;
+            }
+            with (OBJ_INSTAWRITER)
+            {
+                halt = 3;
+            }
+            if (!_mp_is_bot && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+            {
+                external_call(global.mp_fn_send_event, "BATTLE_TURN|GUEST");
+            }
+        }
+    }
+    if (global.myfight == 5)
+    {
+        obj_heart.x = -400;
+        global.mp_btl_wait_t += 1;
+        if (!_any_m_alive)
+        {
+            global.mp_btl_turn_phase = 2;
+            global.myfight = 0;
+            global.mnfight = 0;
+        }
+        else if (_any_ally_alive == 0)
+        {
+            global.mp_btl_turn_phase = 2;
+            global.myfight = 0;
+            global.mnfight = 1;
+        }
+        else if (_mp_is_bot)
+        {
+            var _bn_dr = min(3, global.mp_peer_cnt);
+            if (!variable_global_exists("mp_dr_bot_sel"))
+            {
+                global.mp_dr_bot_sel = 0;
+            }
+            if (global.mp_dr_bot_sel < _bn_dr)
+            {
+                var _bi = global.mp_dr_bot_sel;
+                if (global.mp_p_hp[_bi] <= 0)
+                {
+                    global.mp_dr_bot_act[_bi] = 0;
+                    global.mp_dr_bot_sel += 1;
+                    global.mp_btl_wait_t = 0;
+                }
+                else if (global.mp_btl_wait_t >= floor(20 * global.fps_scale))
+                {
+                    var _already_heal = 0;
+                    var _already_rev = 0;
+                    for (var _pb = 0; _pb < _bi; _pb += 1)
+                    {
+                        if (global.mp_dr_bot_act[_pb] == 2)
+                        {
+                            _already_heal = 1;
+                        }
+                        if (global.mp_dr_bot_act[_pb] == 3)
+                        {
+                            _already_rev = 1;
+                        }
+                    }
+                    var _has_hitem = 0;
+                    for (var _hi0 = 0; _hi0 < 8; _hi0 += 1)
+                    {
+                        if (global.item[_hi0] > 0 && scr_mp_item_heal(global.item[_hi0]) > 0)
+                        {
+                            _has_hitem = 1;
+                            break;
+                        }
+                    }
+                    if (_im_dead && !_already_rev && variable_global_exists("mp_btl_revive_left") && global.mp_btl_revive_left > 0)
+                    {
+                        global.mp_dr_bot_act[_bi] = 3;
+                        global.mp_toast = global.mp_p_name[_bi] + ": CANLANDIR secti!";
+                    }
+                    else if (!_im_dead && !_already_heal && _has_hitem == 1 && global.hp < floor(global.maxhp * 0.72))
+                    {
+                        global.mp_dr_bot_act[_bi] = 2;
+                        global.mp_toast = global.mp_p_name[_bi] + ": IYILESTIR secti!";
+                    }
+                    else
+                    {
+                        global.mp_dr_bot_act[_bi] = 1;
+                        var _bt0 = (variable_global_exists("mp_dr_my_act") && global.mp_dr_my_act == 1 && global.monster[global.mp_dr_my_trg] == 1) ? global.mp_dr_my_trg : 0;
+                        if (global.monster[_bt0] != 1)
+                        {
+                            for (var _m0 = 0; _m0 < 3; _m0 += 1)
+                            {
+                                if (global.monster[_m0] == 1)
+                                {
+                                    _bt0 = _m0;
+                                    break;
+                                }
+                            }
+                        }
+                        global.mp_dr_bot_trg[_bi] = _bt0;
+                        global.mp_toast = global.mp_p_name[_bi] + ": SAVAS secti!";
+                    }
+                    global.mp_toast_t = 55;
+                    snd_play(snd_squeak);
+                    global.mp_dr_bot_sel += 1;
+                    global.mp_btl_wait_t = 0;
+                }
+            }
+            else
+            {
+                var _did_support = 0;
+                var _sup_msg = "";
+                for (var _si = 0; _si < _bn_dr; _si += 1)
+                {
+                    if (global.mp_dr_bot_act[_si] == 3 && variable_global_exists("mp_btl_revive_left") && global.mp_btl_revive_left > 0)
+                    {
+                        var _rslot = -1;
+                        for (var _rhi = 0; _rhi < 8; _rhi += 1)
+                        {
+                            if (global.item[_rhi] > 0 && scr_mp_item_heal(global.item[_rhi]) > 0)
+                            {
+                                _rslot = _rhi;
+                                break;
+                            }
+                        }
+                        if (_rslot >= 0)
+                        {
+                            script_execute(scr_itemshift, _rslot, 0);
+                        }
+                        global.mp_btl_revive_left = 0;
+                        global.mp_btl_dead = 0;
+                        global.hp = max(1, floor(global.maxhp * 0.5));
+                        snd_play(snd_levelup);
+                        snd_play(snd_heal_c);
+                        _sup_msg = global.mp_p_name[_si] + " seni CANLANDIRDI!";
+                        _did_support = 1;
+                    }
+                    else if (global.mp_dr_bot_act[_si] == 2)
+                    {
+                        var _hslot = -1;
+                        for (var _hi = 0; _hi < 8; _hi += 1)
+                        {
+                            if (global.item[_hi] > 0 && scr_mp_item_heal(global.item[_hi]) > 0)
+                            {
+                                _hslot = _hi;
+                                break;
+                            }
+                        }
+                        if (_hslot >= 0)
+                        {
+                            var _hid = global.item[_hslot];
+                            var _hamt = scr_mp_item_heal(_hid);
+                            script_execute(scr_itemnameb);
+                            var _hnm = global.itemnameb[_hslot];
+                            script_execute(scr_itemshift, _hslot, 0);
+                            global.hp = min(global.maxhp, global.hp + _hamt);
+                            snd_play(snd_heal_c);
+                            _sup_msg = global.mp_p_name[_si] + " sana " + _hnm + " verdi! (+" + string(_hamt) + " HP)";
+                            _did_support = 1;
+                        }
+                    }
+                }
+                if (_did_support == 1 && _sup_msg != "")
+                {
+                    global.mp_toast = _sup_msg;
+                    global.mp_toast_t = 130;
+                }
+                global.mp_dr_combo_dmg = 0;
+                global.mp_dr_combo_cnt = 0;
+                var _batk_cnt = 0;
+                for (var _ai = 0; _ai < _bn_dr; _ai += 1)
+                {
+                    global.mp_dr_bar_on[_ai] = 0;
+                    if (global.mp_dr_bot_act[_ai] == 1 && global.mp_p_hp[_ai] > 0)
+                    {
+                        _batk_cnt += 1;
+                    }
+                }
+                if (variable_global_exists("mp_dr_my_act") && global.mp_dr_my_act == 1)
+                {
+                    for (var _bi2 = 0; _bi2 < _bn_dr; _bi2 += 1)
+                    {
+                        if (global.mp_dr_bot_act[_bi2] == 1 && global.mp_p_hp[_bi2] > 0)
+                        {
+                            global.mp_dr_bar_on[_bi2] = 1;
+                            var _bdir = ((_bi2 % 2) == 0) ? 1 : -1;
+                            global.mp_dr_bar_dir[_bi2] = _bdir;
+                            global.mp_dr_bar_x[_bi2] = (_bdir > 0) ? (38 + (_bi2 * 18)) : (590 - (_bi2 * 18));
+                            global.mp_dr_bar_spd[_bi2] = 9.5 + random(2.2);
+                            global.mp_dr_bar_stop[_bi2] = 320 + random_range(-20, 20);
+                            global.mp_dr_bar_fl[_bi2] = 0;
+                        }
+                    }
+                    global.mp_dr_my_act = 0;
+                    global.mp_btl_turn_phase = 2;
+                    global.mytarget = clamp(global.mp_dr_my_trg, 0, 2);
+                    if (global.monster[global.mytarget] != 1)
+                    {
+                        for (var _m3 = 0; _m3 < 3; _m3 += 1)
+                        {
+                            if (global.monster[_m3] == 1)
+                            {
+                                global.mytarget = _m3;
+                                break;
+                            }
+                        }
+                    }
+                    global.mp_dr_combo_dmg = 0;
+                    global.mp_dr_combo_cnt = 0;
+                    global.myfight = 1;
+                    global.mnfight = 0;
+                    obj_heart.x = -200;
+                    script_execute(scr_attack);
+                }
+                else if (_batk_cnt > 0)
+                {
+                    var _mt = -1;
+                    for (var _mi = 0; _mi < 3; _mi += 1)
+                    {
+                        if (global.monster[_mi] == 1 && instance_exists(global.monsterinstance[_mi]))
+                        {
+                            _mt = _mi;
+                            break;
+                        }
+                    }
+                    if (_mt >= 0)
+                    {
+                        var _bmons = global.monsterinstance[_mt];
+                        var _tot_bdmg = 0;
+                        global._mp_tmp_wd = 100;
+                        with (_bmons)
+                        {
+                            global._mp_tmp_wd = wd;
+                        }
+                        var _cmult3 = (_batk_cnt >= 3) ? 1.4 : ((_batk_cnt == 2) ? 1.25 : 1);
+                        for (var _bi3 = 0; _bi3 < _bn_dr; _bi3 += 1)
+                        {
+                            if (global.mp_dr_bot_act[_bi3] == 1 && global.mp_p_hp[_bi3] > 0)
+                            {
+                                global.mytarget = _mt;
+                                script_execute(scr_attackcalc);
+                                var _bw3 = (variable_global_exists("mp_bot_wstr") && array_length_1d(global.mp_bot_wstr) > _bi3) ? global.mp_bot_wstr[_bi3] : 0;
+                                var _bbase3 = max(1, damage + _bw3 + random(2));
+                                var _bd3 = max(1, round(_bbase3 * (1.45 + random(0.55)) * (_cmult3 / max(1, _batk_cnt))));
+                                _tot_bdmg += _bd3;
+                                global.stretch = 0.9;
+                                global.mp_slice_soul = global.mp_p_soul[_bi3];
+                                var _ofsx3 = (_bi3 == 0) ? -22 : ((_bi3 == 1) ? 22 : 0);
+                                var _bmx = _bmons.x + (global._mp_tmp_wd * 0.5) + _ofsx3;
+                                instance_create(_bmx - 5, _bmons.y - 5, obj_slice);
+                            }
+                        }
+                        global.damage = _tot_bdmg;
+                        with (_bmons)
+                        {
+                            takedamage = global.damage;
+                        }
+                        global.hurtanim[_mt] = 1;
+                        global.mp_btl_turn_phase = 2;
+                        global.myfight = 1;
+                        global.mp_toast = (_batk_cnt >= 2) ? ("CO-OP KOMBO x" + string(_cmult3) + "! Takim: -" + string(_tot_bdmg) + " HP") : ("Takim saldirdi! -" + string(_tot_bdmg) + " HP");
+                        global.mp_toast_t = 110;
+                        if (_batk_cnt >= 2)
+                        {
+                            trophy_unlock("coop_combo");
+                        }
+                    }
+                    else
+                    {
+                        global.mp_btl_turn_phase = 2;
+                        global.myfight = 0;
+                        global.mnfight = 1;
+                    }
+                }
+                else
+                {
+                    global.mp_btl_turn_phase = 2;
+                    global.myfight = 0;
+                    global.mnfight = 1;
+                }
+            }
+        }
+        else
+        {
+            if (global.mp_is_host == 1 && (global.mp_btl_wait_t % floor(45 * global.fps_scale)) == 0 && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+            {
+                var _htok = (variable_global_exists("mp_dr_my_act") && global.mp_dr_my_act == 1) ? "BATTLE_TURN|GUEST_F" : "BATTLE_TURN|GUEST";
+                external_call(global.mp_fn_send_event, _htok);
+            }
+            if (global.mp_btl_wait_t >= floor(540 * global.fps_scale) || keyboard_check_pressed(vk_escape))
+            {
+                if (global.mp_is_host == 0 && global.mp_btl_my_turn == 0)
+                {
+                    global.mp_btl_my_turn = 1;
+                    global.mp_btl_turn_phase = 0;
+                    global.myfight = 0;
+                    global.mnfight = 0;
+                    global.bmenuno = 0;
+                    global.typer = 1;
+                    global.msc = 0;
+                    global.msg[0] = "* Senin siran!";
+                    global.msg[1] = "%%%";
+                    instance_create(global.idealborder[0], global.idealborder[2], OBJ_WRITER);
+                }
+                else
+                {
+                    global.mp_btl_turn_phase = 2;
+                    global.myfight = 0;
+                    global.mnfight = 1;
+                }
+            }
+        }
+    }
+}
 global.inv = 30;
 if (instance_exists(obj_undyne_ex))
 {
@@ -225,10 +731,48 @@
                     global.mytarget = global.bmenucoord[1];
                     OBJ_WRITER.halt = 3;
                     OBJ_INSTAWRITER.halt = 3;
-                    global.myfight = 1;
                     obj_heart.x = -200;
                     snd_play(snd_select);
-                    script_execute(scr_attack);
+                    if (_mp_coop && _any_ally_alive == 1 && variable_global_exists("mp_btl_turn_phase") && global.mp_btl_turn_phase == 0)
+                    {
+                        if (_mp_is_bot || global.mp_is_host == 1)
+                        {
+                            global.mp_dr_my_act = 1;
+                            global.mp_dr_my_trg = global.bmenucoord[1];
+                            global.mp_dr_bot_sel = 0;
+                            global.myfight = 5;
+                            global.mnfight = 0;
+                            global.mp_btl_turn_phase = 1;
+                            global.mp_btl_wait_t = 0;
+                            global.mp_toast = "Secimin: SAVAS! Takim secimini yapiyor...";
+                            global.mp_toast_t = 90;
+                            if (!_mp_is_bot && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+                            {
+                                external_call(global.mp_fn_send_event, "BATTLE_TURN|GUEST_F");
+                            }
+                        }
+                        else
+                        {
+                            global.mp_dr_my_act = 1;
+                            global.mp_dr_my_trg = global.bmenucoord[1];
+                            global.mp_btl_turn_phase = 2;
+                            global.mp_btl_ping_msg = "BATTLE_TURN|GO_ATK";
+                            global.mp_btl_enemy_ping = floor(60 * global.fps_scale);
+                            if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+                            {
+                                external_call(global.mp_fn_send_event, "BATTLE_TURN|GO_ATK");
+                            }
+                            global.myfight = 1;
+                            script_execute(scr_attack);
+                            global.mp_toast = "CO-OP AYNANDA SALDIRI!";
+                            global.mp_toast_t = 90;
+                        }
+                    }
+                    else
+                    {
+                        global.myfight = 1;
+                        script_execute(scr_attack);
+                    }
                     control_clear(0);
                 }
                 if (global.bmenuno == 10)
@@ -261,37 +805,196 @@
                         global.bmenucoord[2] = 0;
                     }
                 }
-                if (global.bmenuno >= 3 && global.bmenuno < 4)
+                if (global.bmenuno == 12)
                 {
-                    if (obj_time.right == 0 && obj_time.left == 0)
+                    var _hpos = global.mp_btl_heal_pos;
+                    var _hid2 = global.mp_btl_heal_id;
+                    if (global.mp_btl_heal_sel == 0)
                     {
-                        OBJ_WRITER.halt = 3;
-                        itempos = global.bmenucoord[3] + ((global.bmenuno - 3) * 8);
-                        thisitemid = global.item[itempos];
-                        script_execute(scr_itemuseb, itempos, thisitemid);
+                        global.bmenuno = 0;
+                        script_execute(scr_itemuseb, _hpos, _hid2);
+                        if (_mp_coop && !_mp_is_bot && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+                        {
+                            external_call(global.mp_fn_send_event, "BATTLE_ITEM_USED|" + string(_hpos));
+                        }
                         global.talked = 91;
                         global.myfight = 4;
                         obj_heart.x = -200;
                         snd_play(snd_select);
                     }
+                    else
+                    {
+                        var _tpi = clamp(global.mp_btl_heal_sel - 1, 0, max(0, global.mp_peer_cnt - 1));
+                        var _thamt = scr_mp_item_heal(_hid2);
+                        var _tgear = scr_mp_item_gear(_hid2);
+                        script_execute(scr_itemnameb);
+                        var _tinm = global.itemnameb[_hpos];
+                        var _tpnm = global.mp_p_name[_tpi];
+                        if (_tgear != 0)
+                        {
+                            trophy_unlock("coop_gear");
+                            script_execute(scr_itemshift, _hpos, 0);
+                            snd_play(snd_item);
+                            var _gmsg = "";
+                            if (_mp_is_bot)
+                            {
+                                if (_tgear > 0)
+                                {
+                                    global.mp_bot_wstr[_tpi] = _tgear;
+                                    _gmsg = "* " + _tpnm + " " + _tinm + " kusandi!&* (+" + string(_tgear) + " SLD)/%";
+                                    global.mp_toast = _tpnm + " " + _tinm + " kusandi! (+" + string(_tgear) + " SLD)";
+                                }
+                                else
+                                {
+                                    global.mp_bot_adef[_tpi] = abs(_tgear);
+                                    _gmsg = "* " + _tpnm + " " + _tinm + " kusandi!&* (+" + string(abs(_tgear)) + " SVN)/%";
+                                    global.mp_toast = _tpnm + " " + _tinm + " kusandi! (+" + string(abs(_tgear)) + " SVN)";
+                                }
+                                global.mp_toast_t = 140;
+                            }
+                            else
+                            {
+                                if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+                                {
+                                    external_call(global.mp_fn_send_event, "BATTLE_ITEM_USED|" + string(_hpos));
+                                    external_call(global.mp_fn_send_event, "COOP_GIVE_ITEM|" + global.mp_p_sid[_tpi] + "|" + string(_hid2) + "|" + string_replace_all(_tinm, "|", " "));
+                                }
+                                _gmsg = "* " + _tpnm + " oyuncusuna " + _tinm + " verdin!/%";
+                            }
+                            global.bmenuno = 0;
+                            global.typer = 1;
+                            global.msc = 0;
+                            global.msg[0] = _gmsg;
+                            global.msg[1] = "%%%";
+                            instance_create(global.idealborder[0], global.idealborder[2], OBJ_WRITER);
+                            global.talked = 91;
+                            global.myfight = 4;
+                            obj_heart.x = -200;
+                        }
+                        else if (global.mp_p_hp[_tpi] <= 0)
+                        {
+                            if (!variable_global_exists("mp_btl_revive_left") || global.mp_btl_revive_left <= 0)
+                            {
+                                snd_play(snd_squeak);
+                                global.mp_toast = "Canlandirma hakki (1/1) zaten kullanildi!";
+                                global.mp_toast_t = 120;
+                            }
+                            else
+                            {
+                                trophy_unlock("coop_revive");
+                                global.mp_btl_revive_left = 0;
+                                script_execute(scr_itemshift, _hpos, 0);
+                                snd_play(snd_levelup);
+                                snd_play(snd_heal_c);
+                                var _rev_hp = max(floor(global.mp_p_mhp[_tpi] * 0.5), min(global.mp_p_mhp[_tpi], _thamt));
+                                global.mp_p_hp[_tpi] = _rev_hp;
+                                if (_mp_is_bot)
+                                {
+                                    global.mp_bot_hp_val[_tpi] = _rev_hp;
+                                }
+                                else if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+                                {
+                                    external_call(global.mp_fn_send_event, "BATTLE_REVIVE|" + global.mp_p_sid[_tpi] + "|" + string(_rev_hp) + "|" + string(_hpos));
+                                }
+                                global.bmenuno = 0;
+                                global.typer = 1;
+                                global.msc = 0;
+                                global.msg[0] = "* " + _tpnm + " CANLANDIRILDI! (" + string(_rev_hp) + " HP)&* (Canlandirma hakki bitti)/%";
+                                global.msg[1] = "%%%";
+                                instance_create(global.idealborder[0], global.idealborder[2], OBJ_WRITER);
+                                global.talked = 91;
+                                global.myfight = 4;
+                                obj_heart.x = -200;
+                            }
+                        }
+                        else
+                        {
+                            trophy_unlock("coop_heal");
+                            script_execute(scr_itemshift, _hpos, 0);
+                            snd_play(snd_heal_c);
+                            global.mp_p_hp[_tpi] = min(global.mp_p_mhp[_tpi], global.mp_p_hp[_tpi] + _thamt);
+                            if (_mp_is_bot)
+                            {
+                                global.mp_bot_hp_val[_tpi] = global.mp_p_hp[_tpi];
+                            }
+                            else if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+                            {
+                                external_call(global.mp_fn_send_event, "BATTLE_ACT_HEAL|" + global.mp_p_sid[_tpi] + "|" + string(_thamt) + "|" + string(_hpos) + "|" + string_replace_all(_tinm, "|", " "));
+                            }
+                            global.bmenuno = 0;
+                            global.typer = 1;
+                            global.msc = 0;
+                            global.msg[0] = "* " + _tpnm + " oyuncusuna " + _tinm + " verdin!&* (+" + string(_thamt) + " HP)/%";
+                            global.msg[1] = "%%%";
+                            instance_create(global.idealborder[0], global.idealborder[2], OBJ_WRITER);
+                            global.talked = 91;
+                            global.myfight = 4;
+                            obj_heart.x = -200;
+                        }
+                    }
                     control_clear(0);
                 }
+                else if (global.bmenuno >= 3 && global.bmenuno < 4)
+                {
+                    if (obj_time.right == 0 && obj_time.left == 0)
+                    {
+                        OBJ_WRITER.halt = 3;
+                        OBJ_INSTAWRITER.halt = 3;
+                        itempos = global.bmenucoord[3] + ((global.bmenuno - 3) * 8);
+                        thisitemid = global.item[itempos];
+                        if (_mp_coop && (scr_mp_item_heal(thisitemid) > 0 || scr_mp_item_gear(thisitemid) != 0))
+                        {
+                            global.mp_btl_heal_pos = itempos;
+                            global.mp_btl_heal_id = thisitemid;
+                            global.mp_btl_heal_sel = 0;
+                            global.bmenuno = 12;
+                            snd_play(snd_select);
+                        }
+                        else
+                        {
+                            script_execute(scr_itemuseb, itempos, thisitemid);
+                            if (_mp_coop && !_mp_is_bot && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+                            {
+                                external_call(global.mp_fn_send_event, "BATTLE_ITEM_USED|" + string(itempos));
+                            }
+                            global.talked = 91;
+                            global.myfight = 4;
+                            obj_heart.x = -200;
+                            snd_play(snd_select);
+                        }
+                    }
+                    control_clear(0);
+                }
                 if (global.bmenuno == 4)
                 {
-                    OBJ_WRITER.halt = 3;
-                    global.mercyuse = global.bmenucoord[4];
-                    if (global.mercyuse == 1)
+                    if (global.bmenucoord[4] == 1 && _mp_coop && !_mp_is_bot && global.mp_is_host == 0)
                     {
-                        script_execute(scr_runaway);
-                        global.talked = 90;
+                        snd_play(snd_squeak);
+                        global.mp_toast = "Sadece Host savastan kacabilir!";
+                        global.mp_toast_t = 120;
+                        control_clear(0);
                     }
-                    if (runaway == 0)
+                    else
                     {
-                        snd_play(snd_select);
+                        OBJ_WRITER.halt = 3;
+                        global.mercyuse = global.bmenucoord[4];
+                        if (global.mercyuse == 1)
+                        {
+                            script_execute(scr_runaway);
+                            global.talked = 90;
+                            if (runaway == 1 && _mp_coop && !_mp_is_bot && global.mp_is_host == 1 && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+                            {
+                                external_call(global.mp_fn_send_event, "HOST_FLEE|1");
+                            }
+                        }
+                        if (runaway == 0)
+                        {
+                            snd_play(snd_select);
+                        }
+                        global.myfight = 4;
+                        obj_heart.x = -200;
+                        control_clear(0);
                     }
-                    global.myfight = 4;
-                    obj_heart.x = -200;
-                    control_clear(0);
                 }
             }
         }
@@ -399,6 +1102,51 @@
         obj_heart.x = global.idealborder[0] + 32;
         obj_heart.y = scr_battlemenu_cursor_y(global.bmenucoord[4]);
     }
+    if (global.bmenuno == 12)
+    {
+        var _hmax = 1 + max(1, global.mp_peer_cnt);
+        if (keyboard_check_pressed(vk_up))
+        {
+            global.mp_btl_heal_sel = ((global.mp_btl_heal_sel - 1) + _hmax) % _hmax;
+            snd_play(snd_squeak);
+        }
+        if (keyboard_check_pressed(vk_down))
+        {
+            global.mp_btl_heal_sel = (global.mp_btl_heal_sel + 1) % _hmax;
+            snd_play(snd_squeak);
+        }
+        if (active == 1 && control_check_pressed(1))
+        {
+            global.bmenuno = 3;
+            global.typer = 1;
+            script_execute(scr_itemnameb);
+            if (global.language == "ja")
+            {
+                global.msc = 0;
+                global.msg[0] = " ";
+                global.msg[1] = "%%%";
+            }
+            else
+            {
+                var _pad2 = " ";
+                for (var _pi2 = 0; _pi2 < 8; _pi2++)
+                {
+                    var _len2 = ((_pi2 % 2) == 0) ? 10 : 9;
+                    while (string_length(global.itemnameb[_pi2]) < _len2)
+                    {
+                        global.itemnameb[_pi2] += _pad2;
+                    }
+                }
+                global.msc = 9;
+            }
+            instance_create(global.idealborder[0], global.idealborder[2], OBJ_INSTAWRITER);
+            snd_play(snd_squeak);
+            control_clear(1);
+        }
+        var _hrh_b = (_hmax <= 4) ? 18 : ((_hmax == 5) ? 15 : 13);
+        obj_heart.x = global.idealborder[0] + 28;
+        obj_heart.y = global.idealborder[2] + 36 + (global.mp_btl_heal_sel * _hrh_b);
+    }
 }
 if (active == 1)
 {
@@ -432,6 +1180,26 @@
         global.mnfight = 0;
         global.turn += 1;
         global.mercyuse = -1;
+        global.mp_btl_turn_phase = 0;
+        global.mp_btl_wait_t = 0;
+        global.mp_btl_pending_turn = "";
+        global.mp_btl_enemy_ping = 0;
+        global.mp_btl_ping_msg = "BATTLE_TURN|ENEMY";
+        global.mp_dr_my_act = 0;
+        global.mp_dr_host_f = 0;
+        global.mp_dr_host_sent_en = 0;
+        global.mp_dr_bot_sel = 0;
+        global.mp_dr_combo_dmg = 0;
+        global.mp_dr_combo_cnt = 0;
+        for (var _rbi = 0; _rbi < 4; _rbi += 1)
+        {
+            global.mp_dr_bot_act[_rbi] = 0;
+            global.mp_dr_bar_on[_rbi] = 0;
+        }
+        if (_mp_coop)
+        {
+            global.mp_btl_my_turn = (!_mp_is_bot && global.mp_is_host == 0) ? 0 : 1;
+        }
     }
 }
 if (global.myfight == 3)
@@ -468,15 +1236,82 @@
         obj_heart.x = -200;
         if (instance_exists(OBJ_WRITER) == 0)
         {
-            global.myfight = 0;
-            global.mnfight = 1;
+            var _m4_alive = global.monster[0] == 1 || global.monster[1] == 1 || global.monster[2] == 1;
+            if (_mp_coop && _m4_alive && _any_ally_alive == 1 && variable_global_exists("mp_btl_turn_phase") && global.mp_btl_turn_phase == 0)
+            {
+                if (!_mp_is_bot && global.mp_is_host == 0)
+                {
+                    global.mp_btl_turn_phase = 2;
+                    if (variable_global_exists("mp_dr_host_f") && global.mp_dr_host_f == 1)
+                    {
+                        global.myfight = 5;
+                        global.mnfight = 0;
+                        global.mp_btl_wait_t = 0;
+                        global.mp_btl_ping_msg = "BATTLE_TURN|GO_ATK";
+                        global.mp_btl_enemy_ping = floor(60 * global.fps_scale);
+                        if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+                        {
+                            external_call(global.mp_fn_send_event, "BATTLE_TURN|GO_ATK");
+                        }
+                    }
+                    else
+                    {
+                        global.myfight = 0;
+                        global.mnfight = 1;
+                        global.mp_btl_ping_msg = "BATTLE_TURN|ENEMY";
+                        global.mp_btl_enemy_ping = floor(60 * global.fps_scale);
+                        if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+                        {
+                            external_call(global.mp_fn_send_event, "BATTLE_TURN|ENEMY");
+                        }
+                    }
+                }
+                else
+                {
+                    global.mnfight = 0;
+                    global.myfight = 5;
+                    global.mp_btl_turn_phase = 1;
+                    global.mp_btl_wait_t = 0;
+                    global.mp_dr_bot_sel = 0;
+                    if (!_mp_is_bot && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+                    {
+                        external_call(global.mp_fn_send_event, "BATTLE_TURN|GUEST");
+                    }
+                }
+            }
+            else
+            {
+                global.myfight = 0;
+                global.mnfight = 1;
+            }
             control_clear(0);
         }
     }
 }
 if (global.hp <= 0)
 {
-    script_execute(scr_gameoverb);
+    if (_mp_coop && _any_ally_alive == 1)
+    {
+        global.mp_btl_dead = 1;
+        global.hp = 1;
+        global.invc = 60;
+        if (instance_exists(obj_heart))
+        {
+            obj_heart.x = -400;
+        }
+        snd_play(snd_hurt1);
+        if (!_mp_is_bot && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+        {
+            external_call(global.mp_fn_send_event, "BATTLE_DOWN|0");
+        }
+        global.mp_toast = "DUSTUN! Arkadasin devam ediyor (Izleyici Modu)!";
+        global.mp_toast_t = 180;
+    }
+    else
+    {
+        global.mp_btl_dead = 0;
+        script_execute(scr_gameoverb);
+    }
 }
 if (currentplace < global.bmenuno)
 {
```

### ~ `gml_Object_obj_battler_Alarm_3` (changed)
```diff
--- vanilla/gml_Object_obj_battler_Alarm_3
+++ modded/gml_Object_obj_battler_Alarm_3
@@ -1,3 +1,78 @@
+if (variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0)
+{
+    if (!variable_global_exists("mp_btl_sync_state") || global.mp_btl_sync_state == 0)
+    {
+        var _is_boss = scr_mp_is_major_boss(global.battlegroup);
+        global.mp_btl_sync_bg = global.battlegroup;
+        global.mp_btl_sync_target_rm = 306;
+        global.mp_btl_sync_t = 0;
+        global.mp_btl_is_boss = _is_boss;
+        global.mp_btl_ready_cnt = 0;
+        global.mp_btl_ready_sids = "|";
+        if (variable_global_exists("mp_dll_ready") && global.mp_dll_ready == 1 && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+        {
+            external_call(global.mp_fn_send_event, "BATTLE_PREP|" + string(global.battlegroup) + "|" + string(room) + "|" + string(_is_boss));
+        }
+        var _need_p = 0;
+        if (_is_boss == 1)
+        {
+            _need_p = global.mp_peer_cnt;
+        }
+        else if (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1)
+        {
+            _need_p = 1;
+        }
+        else
+        {
+            for (var _sri = 0; _sri < global.mp_peer_cnt; _sri += 1)
+            {
+                if (global.mp_p_room[_sri] == room)
+                {
+                    _need_p += 1;
+                }
+            }
+        }
+        if (_need_p > 0)
+        {
+            global.mp_btl_need_cnt = _need_p;
+            global.mp_btl_sync_state = 1;
+            with (all)
+            {
+                if (id != other.id && !persistent && object_index != obj_battler && object_index != obj_tempblack && object_index != obj_transheart)
+                {
+                    for (var _ak0 = 0; _ak0 < 12; _ak0 += 1)
+                    {
+                        if (alarm[_ak0] > 0)
+                        {
+                            alarm[_ak0] += 2;
+                        }
+                    }
+                }
+            }
+            alarm[3] = 2;
+            exit;
+        }
+    }
+    if (global.mp_btl_sync_state == 1)
+    {
+        with (all)
+        {
+            if (id != other.id && !persistent && object_index != obj_battler && object_index != obj_tempblack && object_index != obj_transheart)
+            {
+                for (var _ak1 = 0; _ak1 < 12; _ak1 += 1)
+                {
+                    if (alarm[_ak1] > 0)
+                    {
+                        alarm[_ak1] += 2;
+                    }
+                }
+            }
+        }
+        alarm[3] = 2;
+        exit;
+    }
+    global.mp_btl_sync_state = 0;
+}
 global.currentroom = room;
 if (room != room_water_undynehouse)
 {
```

### ~ `gml_Object_obj_battler_Draw_0` (changed)
```diff
--- vanilla/gml_Object_obj_battler_Draw_0
+++ modded/gml_Object_obj_battler_Draw_0
@@ -4,5 +4,13 @@
 }
 if (heartdraw == 1)
 {
-    draw_sprite(spr_heartsmall, 0, obj_mainchara.x + 5, obj_mainchara.y + 17);
+    if (variable_global_exists("soul_active_id") && (global.soul_active_id != 0 || (variable_global_exists("soul_active_png") && global.soul_active_png != "")))
+    {
+        var _hsc = 9 / max(1, sprite_get_width(spr_heart));
+        draw_sprite_ext(spr_heart, 0, obj_mainchara.x + 5, obj_mainchara.y + 17, _hsc, _hsc, 0, c_white, 1);
+    }
+    else
+    {
+        draw_sprite(spr_heartsmall, 0, obj_mainchara.x + 5, obj_mainchara.y + 17);
+    }
 }
```

### ~ `gml_Object_obj_battlerflowey_Alarm_3` (changed)
```diff
--- vanilla/gml_Object_obj_battlerflowey_Alarm_3
+++ modded/gml_Object_obj_battlerflowey_Alarm_3
@@ -1,3 +1,38 @@
+if (room == room_area1_2 && variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0)
+{
+    if (!variable_global_exists("mp_btl_sync_state") || global.mp_btl_sync_state == 0)
+    {
+        global.mp_btl_sync_state = 1;
+        global.mp_btl_sync_bg = -1;
+        global.mp_btl_sync_target_rm = 307;
+        global.mp_btl_sync_t = 0;
+        global.mp_btl_is_boss = 1;
+        global.mp_btl_need_cnt = global.mp_peer_cnt;
+        global.mp_btl_ready_cnt = 0;
+        global.mp_btl_ready_sids = "|";
+        if (variable_global_exists("mp_dll_ready") && global.mp_dll_ready == 1 && global.mp_steam_ok == 1 && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+        {
+            external_call(global.mp_fn_send_event, "BATTLE_PREP_ROOM|" + string(307) + "|" + string(room) + "|1");
+        }
+        if (instance_exists(obj_floweytrigger) && obj_floweytrigger.alarm[2] > 0)
+        {
+            obj_floweytrigger.alarm[2] = max(obj_floweytrigger.alarm[2], 8);
+        }
+        alarm[3] = 2;
+        exit;
+    }
+    if (global.mp_btl_sync_state == 1)
+    {
+        if (instance_exists(obj_floweytrigger) && obj_floweytrigger.alarm[2] > 0)
+        {
+            obj_floweytrigger.alarm[2] = max(obj_floweytrigger.alarm[2], 8);
+        }
+        alarm[3] = 2;
+        exit;
+    }
+    global.mp_btl_sync_state = 0;
+    global.mp_btl_sync_target_rm = 306;
+}
 global.currentroom = room;
 instance_create(0, 0, obj_fader);
 if (room == room_area1_2)
```

### ~ `gml_Object_obj_battlerflowey_Draw_0` (changed)
```diff
--- vanilla/gml_Object_obj_battlerflowey_Draw_0
+++ modded/gml_Object_obj_battlerflowey_Draw_0
@@ -11,5 +11,13 @@
 }
 if (heartdraw == 1)
 {
-    draw_sprite(spr_heartsmall, 0, obj_mainchara.x + 5, obj_mainchara.y + 17);
+    if (variable_global_exists("soul_active_id") && (global.soul_active_id != 0 || (variable_global_exists("soul_active_png") && global.soul_active_png != "")))
+    {
+        var _hsc = 9 / max(1, sprite_get_width(spr_heart));
+        draw_sprite_ext(spr_heart, 0, obj_mainchara.x + 5, obj_mainchara.y + 17, _hsc, _hsc, 0, c_white, 1);
+    }
+    else
+    {
+        draw_sprite(spr_heartsmall, 0, obj_mainchara.x + 5, obj_mainchara.y + 17);
+    }
 }
```

### ~ `gml_Object_obj_battlerquick_Alarm_3` (changed)
```diff
--- vanilla/gml_Object_obj_battlerquick_Alarm_3
+++ modded/gml_Object_obj_battlerquick_Alarm_3
@@ -1,3 +1,52 @@
+if (myroom == room_battle && variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0)
+{
+    if (!variable_global_exists("mp_btl_sync_state") || global.mp_btl_sync_state == 0)
+    {
+        var _is_boss2 = scr_mp_is_major_boss(global.battlegroup);
+        global.mp_btl_sync_bg = global.battlegroup;
+        global.mp_btl_sync_target_rm = 306;
+        global.mp_btl_sync_t = 0;
+        global.mp_btl_is_boss = _is_boss2;
+        global.mp_btl_ready_cnt = 0;
+        global.mp_btl_ready_sids = "|";
+        if (variable_global_exists("mp_dll_ready") && global.mp_dll_ready == 1 && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+        {
+            external_call(global.mp_fn_send_event, "BATTLE_PREP|" + string(global.battlegroup) + "|" + string(room) + "|" + string(_is_boss2));
+        }
+        var _need_p2 = 0;
+        if (_is_boss2 == 1)
+        {
+            _need_p2 = global.mp_peer_cnt;
+        }
+        else if (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1)
+        {
+            _need_p2 = 1;
+        }
+        else
+        {
+            for (var _sri2 = 0; _sri2 < global.mp_peer_cnt; _sri2 += 1)
+            {
+                if (global.mp_p_room[_sri2] == room)
+                {
+                    _need_p2 += 1;
+                }
+            }
+        }
+        if (_need_p2 > 0)
+        {
+            global.mp_btl_need_cnt = _need_p2;
+            global.mp_btl_sync_state = 1;
+            alarm[3] = 2;
+            exit;
+        }
+    }
+    if (global.mp_btl_sync_state == 1)
+    {
+        alarm[3] = 2;
+        exit;
+    }
+    global.mp_btl_sync_state = 0;
+}
 global.currentroom = room;
 room_persistent = true;
 f = instance_create(0, 0, obj_fader);
```

### ~ `gml_Object_obj_battlerquick_Draw_0` (changed)
```diff
--- vanilla/gml_Object_obj_battlerquick_Draw_0
+++ modded/gml_Object_obj_battlerquick_Draw_0
@@ -11,5 +11,13 @@
 }
 if (heartdraw == 1)
 {
-    draw_sprite(spr_heartsmall, 0, obj_mainchara.x + 5, obj_mainchara.y + 17);
+    if (variable_global_exists("soul_active_id") && (global.soul_active_id != 0 || (variable_global_exists("soul_active_png") && global.soul_active_png != "")))
+    {
+        var _hsc = 9 / max(1, sprite_get_width(spr_heart));
+        draw_sprite_ext(spr_heart, 0, obj_mainchara.x + 5, obj_mainchara.y + 17, _hsc, _hsc, 0, c_white, 1);
+    }
+    else
+    {
+        draw_sprite(spr_heartsmall, 0, obj_mainchara.x + 5, obj_mainchara.y + 17);
+    }
 }
```

### ~ `gml_Object_obj_battlerstory_Alarm_3` (changed)
```diff
--- vanilla/gml_Object_obj_battlerstory_Alarm_3
+++ modded/gml_Object_obj_battlerstory_Alarm_3
@@ -1,3 +1,52 @@
+if (myroom == room_battle && variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0)
+{
+    if (!variable_global_exists("mp_btl_sync_state") || global.mp_btl_sync_state == 0)
+    {
+        var _is_boss3 = scr_mp_is_major_boss(global.battlegroup);
+        global.mp_btl_sync_bg = global.battlegroup;
+        global.mp_btl_sync_target_rm = 306;
+        global.mp_btl_sync_t = 0;
+        global.mp_btl_is_boss = _is_boss3;
+        global.mp_btl_ready_cnt = 0;
+        global.mp_btl_ready_sids = "|";
+        if (variable_global_exists("mp_dll_ready") && global.mp_dll_ready == 1 && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+        {
+            external_call(global.mp_fn_send_event, "BATTLE_PREP|" + string(global.battlegroup) + "|" + string(room) + "|" + string(_is_boss3));
+        }
+        var _need_p3 = 0;
+        if (_is_boss3 == 1)
+        {
+            _need_p3 = global.mp_peer_cnt;
+        }
+        else if (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1)
+        {
+            _need_p3 = 1;
+        }
+        else
+        {
+            for (var _sri3 = 0; _sri3 < global.mp_peer_cnt; _sri3 += 1)
+            {
+                if (global.mp_p_room[_sri3] == room)
+                {
+                    _need_p3 += 1;
+                }
+            }
+        }
+        if (_need_p3 > 0)
+        {
+            global.mp_btl_need_cnt = _need_p3;
+            global.mp_btl_sync_state = 1;
+            alarm[3] = 2;
+            exit;
+        }
+    }
+    if (global.mp_btl_sync_state == 1)
+    {
+        alarm[3] = 2;
+        exit;
+    }
+    global.mp_btl_sync_state = 0;
+}
 global.currentroom = room;
 room_persistent = true;
 f = instance_create(0, 0, obj_fader);
```

### ~ `gml_Object_obj_battlerstory_Draw_0` (changed)
```diff
--- vanilla/gml_Object_obj_battlerstory_Draw_0
+++ modded/gml_Object_obj_battlerstory_Draw_0
@@ -11,5 +11,13 @@
 }
 if (heartdraw == 1)
 {
-    draw_sprite(spr_heartsmall, 0, obj_mainchara.x + 5, obj_mainchara.y + 17);
+    if (variable_global_exists("soul_active_id") && (global.soul_active_id != 0 || (variable_global_exists("soul_active_png") && global.soul_active_png != "")))
+    {
+        var _hsc = 9 / max(1, sprite_get_width(spr_heart));
+        draw_sprite_ext(spr_heart, 0, obj_mainchara.x + 5, obj_mainchara.y + 17, _hsc, _hsc, 0, c_white, 1);
+    }
+    else
+    {
+        draw_sprite(spr_heartsmall, 0, obj_mainchara.x + 5, obj_mainchara.y + 17);
+    }
 }
```

### ~ `gml_Object_obj_bedlump_Create_0` (changed)
```diff
--- vanilla/gml_Object_obj_bedlump_Create_0
+++ modded/gml_Object_obj_bedlump_Create_0
@@ -12,7 +12,17 @@
     obj_mainchara.visible = false;
 }
 mc = instance_create(x, y, obj_npc_marker);
-mc.sprite_index = spr_mainchara_lie_2;
+if (variable_global_exists("skin_active_name") && global.skin_active_name != "")
+{
+    mc.sprite_index = spr_maincharad;
+    mc.image_index = 0;
+    mc.image_speed = 0;
+    mc.image_angle = 90;
+}
+else
+{
+    mc.sprite_index = spr_mainchara_lie_2;
+}
 mc.depth = 500020;
 mc.visible = true;
 canmove = 0;
```

### ~ `gml_Object_obj_blueswitch_1_Alarm_0` (changed)
```diff
--- vanilla/gml_Object_obj_blueswitch_1_Alarm_0
+++ modded/gml_Object_obj_blueswitch_1_Alarm_0
@@ -2,9 +2,13 @@
 {
     global.interact = 4;
     global.phasing = 1;
-    alarm[1] = 30;
-    alarm[2] = 30;
+    alarm[1] = 30 * global.fps_scale;
+    alarm[2] = 30 * global.fps_scale;
     instance_create(obj_mainchara.x, obj_mainchara.y + 20, obj_cosmetichole);
+    if (variable_global_exists("mp_state") && global.mp_state == 3 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+    {
+        external_call(global.mp_fn_send_event, "FALL_HOLE|" + string(room) + "|" + string(round(obj_mainchara.x)) + "|" + string(round(obj_mainchara.y + 20)));
+    }
 }
 else
 {
```

### ~ `gml_Object_obj_bulletbomb_Collision_740` (changed)
```diff
--- vanilla/gml_Object_obj_bulletbomb_Collision_740
+++ modded/gml_Object_obj_bulletbomb_Collision_740
@@ -1,7 +1,10 @@
 if (visible == true && shot == 0)
 {
     playdo = 1;
+    var _svb = variable_global_exists("sfx_vol") ? global.sfx_vol : 1;
+    audio_sound_gain(snd_mtt_prebomb, _svb, 0);
     myloop = audio_play_sound(snd_mtt_prebomb, 40, true);
+    audio_sound_gain(myloop, _svb, 0);
     with (other.id)
     {
         instance_destroy();
```

### ~ `gml_Object_obj_choicer_Create_0` (changed)
```diff
--- vanilla/gml_Object_obj_choicer_Create_0
+++ modded/gml_Object_obj_choicer_Create_0
@@ -20,3 +20,53 @@
 mychoice = 0;
 global.choice = -1;
 choiced = 0;
+mp_my_choice = 1;
+mp_choice_t = 0;
+if (variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0)
+{
+    var _dm = variable_global_exists("mp_decider_mode") ? global.mp_decider_mode : 0;
+    var _dsid = variable_global_exists("mp_decider_sid") ? string(global.mp_decider_sid) : "";
+    var _c_bot = variable_global_exists("mp_bot_active") && global.mp_bot_active == 1;
+    if (_dm == 1)
+    {
+        mp_my_choice = (global.mp_is_host == 1) ? 1 : 0;
+    }
+    else if (_dm == 2 && _dsid != "")
+    {
+        if (_c_bot)
+        {
+            mp_my_choice = (_dsid == "HOST") ? 1 : 0;
+        }
+        else
+        {
+            var _is_peer_dec = 0;
+            for (var _di = 0; _di < global.mp_peer_cnt; _di += 1)
+            {
+                if (string(global.mp_p_sid[_di]) == _dsid)
+                {
+                    _is_peer_dec = 1;
+                    break;
+                }
+            }
+            mp_my_choice = (_is_peer_dec == 0) ? 1 : 0;
+        }
+    }
+    else
+    {
+        if (!variable_global_exists("mp_choice_turn"))
+        {
+            global.mp_choice_turn = 0;
+        }
+        var _c_own = global.mp_choice_turn;
+        global.mp_choice_turn = 1 - global.mp_choice_turn;
+        if (_c_bot)
+        {
+            mp_my_choice = (_c_own == 0) ? 1 : 0;
+        }
+        else
+        {
+            mp_my_choice = ((global.mp_is_host == 1 && _c_own == 0) || (global.mp_is_host == 0 && _c_own == 1)) ? 1 : 0;
+        }
+    }
+    global.mp_active_choice_mine = mp_my_choice;
+}
```

### ~ `gml_Object_obj_choicer_KeyPress_37` (changed)
```diff
--- vanilla/gml_Object_obj_choicer_KeyPress_37
+++ modded/gml_Object_obj_choicer_KeyPress_37
@@ -1,3 +1,7 @@
+if (mp_my_choice == 0)
+{
+    exit;
+}
 if (mychoice == 0)
 {
     mychoice = 1;
```

### ~ `gml_Object_obj_choicer_KeyPress_39` (changed)
```diff
--- vanilla/gml_Object_obj_choicer_KeyPress_39
+++ modded/gml_Object_obj_choicer_KeyPress_39
@@ -1,3 +1,7 @@
+if (mp_my_choice == 0)
+{
+    exit;
+}
 if (mychoice == 0)
 {
     mychoice = 1;
```

### ~ `gml_Object_obj_choicer_Other_10` (changed)
```diff
--- vanilla/gml_Object_obj_choicer_Other_10
+++ modded/gml_Object_obj_choicer_Other_10
@@ -2,5 +2,9 @@
 {
     choiced = 1;
     global.choice = mychoice;
+    if (mp_my_choice == 1 && variable_global_exists("mp_state") && global.mp_state == 3 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+    {
+        external_call(global.mp_fn_send_event, "CHOICE_PICK|" + string(mychoice));
+    }
     alarm[0] = 2;
 }
```

### ~ `gml_Object_obj_choicer_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_choicer_Step_0
+++ modded/gml_Object_obj_choicer_Step_0
@@ -1,4 +1,32 @@
-if (control_check_pressed(0) == 1)
+if (mp_my_choice == 1)
 {
-    event_perform(ev_other, ev_user0);
+    if (control_check_pressed(0) == 1)
+    {
+        event_perform(ev_other, ev_user0);
+    }
+}
+else if (canchoose == 1 && choiced == 0)
+{
+    mp_choice_t += 1;
+    var _c_bot = variable_global_exists("mp_bot_active") && global.mp_bot_active == 1;
+    if (_c_bot)
+    {
+        if (mp_choice_t == floor(20 * global.fps_scale))
+        {
+            mychoice = choose(0, 1);
+            x = (mychoice == 1) ? x1 : x0;
+            snd_play(snd_squeak);
+        }
+        if (mp_choice_t >= floor(44 * global.fps_scale))
+        {
+            snd_play(snd_select);
+            event_perform(ev_other, ev_user0);
+        }
+    }
+    else if (keyboard_check_pressed(vk_escape) || mp_choice_t >= floor(450 * global.fps_scale))
+    {
+        mp_my_choice = 1;
+        global.mp_active_choice_mine = 1;
+        snd_play(snd_squeak);
+    }
 }
```

### + `gml_Object_obj_convenientlamp_Draw_0` (added)
```diff
--- (none)
+++ gml_Object_obj_convenientlamp_Draw_0
@@ -1,0 +1,9 @@
+draw_self();
+if (variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0)
+{
+    var _lcnt = clamp(global.mp_peer_cnt, 1, 5);
+    for (var _li = 0; _li < _lcnt; _li += 1)
+    {
+        draw_sprite_ext(sprite_index, image_index, x - ((_li + 1) * 22), y, image_xscale, image_yscale, image_angle, image_blend, image_alpha);
+    }
+}
```

### ~ `gml_Object_obj_conveyorpuzzle1_Alarm_3` (changed)
```diff
--- vanilla/gml_Object_obj_conveyorpuzzle1_Alarm_3
+++ modded/gml_Object_obj_conveyorpuzzle1_Alarm_3
@@ -3,4 +3,4 @@
 {
     global.facing = 0;
 }
-alarm[3] = 4;
+alarm[3] = 4 * global.fps_scale;
```

### ~ `gml_Object_obj_conveyorpuzzle1_Alarm_4` (changed)
```diff
--- vanilla/gml_Object_obj_conveyorpuzzle1_Alarm_4
+++ modded/gml_Object_obj_conveyorpuzzle1_Alarm_4
@@ -1,2 +1,2 @@
 instance_create(0, 0, obj_unfader);
-alarm[5] = 10;
+alarm[5] = 10 * global.fps_scale;
```

### ~ `gml_Object_obj_conveyorpuzzle1_Other_10` (changed)
```diff
--- vanilla/gml_Object_obj_conveyorpuzzle1_Other_10
+++ modded/gml_Object_obj_conveyorpuzzle1_Other_10
@@ -1,7 +1,7 @@
-alarm[3] = 4;
+alarm[3] = 4 * global.fps_scale;
 obj_mainchara.image_alpha = 0.5;
-obj_mainchara.vspeed = 4;
+obj_mainchara.vspeed = 4 / global.fps_scale;
 global.interact = 3;
 global.phasing = 1;
-alarm[4] = 5;
+alarm[4] = 5 * global.fps_scale;
 global.flag[376] = obj_mainchara.x;
```

### ~ `gml_Object_obj_conveyorsnapper_Alarm_3` (changed)
```diff
--- vanilla/gml_Object_obj_conveyorsnapper_Alarm_3
+++ modded/gml_Object_obj_conveyorsnapper_Alarm_3
@@ -5,5 +5,5 @@
     {
         global.facing = 0;
     }
-    alarm[3] = 5;
+    alarm[3] = 5 * global.fps_scale;
 }
```

### ~ `gml_Object_obj_conveyorsnapper_Create_0` (changed)
```diff
--- vanilla/gml_Object_obj_conveyorsnapper_Create_0
+++ modded/gml_Object_obj_conveyorsnapper_Create_0
@@ -4,10 +4,10 @@
     obj_mainchara.x = global.flag[376] - 200;
     obj_mainchara.y = -20;
     obj_mainchara.image_alpha = 0.5;
-    obj_mainchara.vspeed = 6;
+    obj_mainchara.vspeed = 6 / global.fps_scale;
     con = 1;
-    alarm[3] = 4;
-    alarm[4] = 25;
+    alarm[3] = 4 * global.fps_scale;
+    alarm[4] = 25 * global.fps_scale;
     global.phasing = 1;
     global.flag[376] = 0;
 }
```

### + `gml_Object_obj_darksans1_Draw_0` (added)
```diff
--- (none)
+++ gml_Object_obj_darksans1_Draw_0
@@ -1,0 +1,9 @@
+if (sprite_index == spr_sans_r_darkhand && variable_global_exists("skin_active_name") && global.skin_active_name != "" && instance_exists(obj_mainchara))
+{
+    draw_sprite_part(spr_sans_r_darkhand, image_index, 0, 0, 25, 32, x, y);
+    draw_sprite_ext(spr_maincharal, 0, floor(obj_mainchara.x), floor(obj_mainchara.y), 1, 1, 0, c_white, 1);
+}
+else
+{
+    draw_self();
+}
```

### ~ `gml_Object_obj_darksans1_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_darksans1_Step_0
+++ modded/gml_Object_obj_darksans1_Step_0
@@ -70,7 +70,14 @@
     obj_mainchara_actor.image_speed = 0;
     obj_mainchara_actor.image_index = 0;
     obj_mainchara.hspeed = 0;
-    global.msg[0] = scr_gettext("obj_darksans1_399");
+    if (variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0)
+    {
+        global.msg[0] = "* çabuk^1, tam size göre&  şekillenmiş lambaların&  arkasına./%%";
+    }
+    else
+    {
+        global.msg[0] = scr_gettext("obj_darksans1_399");
+    }
     instance_create(0, 0, obj_dialoguer);
     conversation = 8;
     if (murder == 1)
@@ -126,6 +133,7 @@
         obj_papyrus_actor_mad.speed = 0;
         obj_papyrus_actor_mad.image_speed = 0;
         obj_papyrus_actor_mad.sprite_index = spr_papyrus_lt_mad;
+        global.mp_no_plural = 1;
         global.msg[0] = scr_gettext("obj_darksans1_457");
         scr_papface(1, 1);
         global.msg[2] = scr_gettext("obj_darksans1_459");
@@ -325,6 +333,7 @@
 {
     if (obj_papyrus_actor_mad.x > obj_papyrus_actor_mad.xstart)
     {
+        global.mp_no_plural = 0;
         global.faceemotion = 0;
         global.facechoice = 3;
         global.typer = 17;
@@ -408,6 +417,7 @@
         global.faceemotion = 0;
         global.typer = 5;
         global.msc = 0;
+        global.mp_no_plural = 1;
         scr_papface(0, 1);
         global.msg[1] = scr_gettext("obj_darksans1_750");
         scr_sansface(2, 2);
@@ -432,6 +442,7 @@
 {
     if (obj_papyrus_actor_mad.x > obj_papyrus_actor_mad.xstart)
     {
+        global.mp_no_plural = 0;
         global.faceemotion = 0;
         global.facechoice = 3;
         global.typer = 17;
```

### ~ `gml_Object_obj_ebottfadein_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_ebottfadein_Step_0
+++ modded/gml_Object_obj_ebottfadein_Step_0
@@ -42,7 +42,7 @@
 }
 caster_set_volume(s8, 1 - n_alpha);
 caster_set_volume(noise, n_alpha);
-audio_sound_gain(mus_f_noise, 0.9, 1);
+audio_sound_gain(mus_f_noise, 0.9 * (variable_global_exists("music_vol") ? global.music_vol : 1), 1);
 if (n_active == 1)
 {
     n_timer += (1 / global.fps_scale);
```

### ~ `gml_Object_obj_floweybattle1_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_floweybattle1_Step_0
+++ modded/gml_Object_obj_floweybattle1_Step_0
@@ -187,3 +187,18 @@
         scr_textskip();
     }
 }
+if (variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0))
+{
+    if (!variable_instance_exists(id, "mp_last_con"))
+    {
+        mp_last_con = conversation;
+    }
+    if (conversation != mp_last_con)
+    {
+        mp_last_con = conversation;
+        if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+        {
+            external_call(global.mp_fn_send_event, "FLOWEY_CON|" + string(conversation));
+        }
+    }
+}
```

### ~ `gml_Object_obj_friendc_event_Draw_0` (changed)
```diff
--- vanilla/gml_Object_obj_friendc_event_Draw_0
+++ modded/gml_Object_obj_friendc_event_Draw_0
@@ -13,7 +13,15 @@
     obj_mainchara.y = 125;
     global.facing = 3;
     obj_mainchara.visible = false;
-    mc = scr_marker(obj_mainchara.x, obj_mainchara.y, spr_mainchara_lie);
+    if (variable_global_exists("skin_active_name") && global.skin_active_name != "")
+    {
+        mc = scr_marker(obj_mainchara.x + 2, obj_mainchara.y + 22, spr_maincharad);
+        mc.image_angle = 90;
+    }
+    else
+    {
+        mc = scr_marker(obj_mainchara.x, obj_mainchara.y, spr_mainchara_lie);
+    }
     mc.visible = false;
 }
 if (con == 1.9 && instance_exists(OBJ_WRITER))
```

### ~ `gml_Object_obj_gaster_room_Create_0` (changed)
```diff
--- vanilla/gml_Object_obj_gaster_room_Create_0
+++ modded/gml_Object_obj_gaster_room_Create_0
@@ -1,5 +1,5 @@
 audio_stop_all();
-audio_play_sound(mus_smile, 50, true);
+caster_loop(mus_smile, 1, 1);
 ch = choose(0, 1, 2, 3);
 global.msc = 0;
 global.typer = 666;
```

### ~ `gml_Object_obj_greenswitch_1_Alarm_0` (changed)
```diff
--- vanilla/gml_Object_obj_greenswitch_1_Alarm_0
+++ modded/gml_Object_obj_greenswitch_1_Alarm_0
@@ -6,9 +6,13 @@
     {
         global.flag[51] += 1;
     }
-    alarm[1] = 30;
-    alarm[2] = 30;
+    alarm[1] = 30 * global.fps_scale;
+    alarm[2] = 30 * global.fps_scale;
     instance_create(obj_mainchara.x, obj_mainchara.y + 20, obj_cosmetichole);
+    if (variable_global_exists("mp_state") && global.mp_state == 3 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+    {
+        external_call(global.mp_fn_send_event, "FALL_HOLE|" + string(room) + "|" + string(round(obj_mainchara.x)) + "|" + string(round(obj_mainchara.y + 20)));
+    }
 }
 else
 {
```

### ~ `gml_Object_obj_grillbynpc_sansdate_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_grillbynpc_sansdate_Step_0
+++ modded/gml_Object_obj_grillbynpc_sansdate_Step_0
@@ -320,6 +320,14 @@
     food2 = scr_marker(208, 72, foodimg);
     food1.depth = 190000;
     food2.depth = 190000;
+    if (variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0)
+    {
+        for (var _dfi = 0; _dfi < min(5, global.mp_peer_cnt); _dfi += 1)
+        {
+            var _xfood = scr_marker(162 - (_dfi * 20), 72, foodimg);
+            _xfood.depth = 190000;
+        }
+    }
     con = 36;
     alarm[2] = 45 * global.fps_scale;
     grillby.hspeed = 0;
```

### + `gml_Object_obj_heart_Draw_0` (added)
```diff
--- (none)
+++ gml_Object_obj_heart_Draw_0
@@ -1,0 +1,94 @@
+var _is_coop = variable_global_exists("mp_state") && global.mp_state == 3;
+var _is_blue = sprite_index == spr_heartblue || sprite_index == spr_heartblue_r || sprite_index == spr_heartblue_u || sprite_index == spr_heartblue_l || movement == 2 || movement == 11 || movement == 12 || movement == 13;
+if (_is_coop && _is_blue)
+{
+    var _cx = x + 8;
+    var _cy = y + 8;
+    var _gdir = 0;
+    if (movement == 11 || sprite_index == spr_heartblue_r)
+    {
+        _gdir = 1;
+    }
+    else if (movement == 12 || sprite_index == spr_heartblue_u)
+    {
+        _gdir = 2;
+    }
+    else if (movement == 13 || sprite_index == spr_heartblue_l)
+    {
+        _gdir = 3;
+    }
+    var _in_atk = !variable_global_exists("mnfight") || global.mnfight == 2;
+    if (_in_atk)
+    {
+        var _t = current_time / 1000;
+        var _pl = 0.5 + (0.5 * sin(_t * 10));
+        var _sh = (_t * 14) % 5;
+        draw_set_alpha(0.35 + (0.25 * _pl));
+        draw_set_color(make_color_rgb(55, 130, 255));
+        draw_circle(_cx, _cy, 11 + (_pl * 1.6), 1);
+        draw_set_alpha(0.85);
+        draw_set_color(make_color_rgb(135, 220, 255));
+        draw_circle(_cx, _cy, 9.5, 1);
+        draw_set_alpha(0.95 - (_sh * 0.14));
+        draw_set_color(make_color_rgb(120, 225, 255));
+        if (_gdir == 0)
+        {
+            draw_line(_cx - 4, _cy + 9 + _sh, _cx, _cy + 13 + _sh);
+            draw_line(_cx + 4, _cy + 9 + _sh, _cx, _cy + 13 + _sh);
+            draw_line(_cx - 3, _cy + 10 + _sh, _cx, _cy + 13 + _sh);
+            draw_line(_cx + 3, _cy + 10 + _sh, _cx, _cy + 13 + _sh);
+        }
+        else if (_gdir == 1)
+        {
+            draw_line(_cx + 9 + _sh, _cy - 4, _cx + 13 + _sh, _cy);
+            draw_line(_cx + 9 + _sh, _cy + 4, _cx + 13 + _sh, _cy);
+            draw_line(_cx + 10 + _sh, _cy - 3, _cx + 13 + _sh, _cy);
+            draw_line(_cx + 10 + _sh, _cy + 3, _cx + 13 + _sh, _cy);
+        }
+        else if (_gdir == 2)
+        {
+            draw_line(_cx - 4, _cy - 9 - _sh, _cx, _cy - 13 - _sh);
+            draw_line(_cx + 4, _cy - 9 - _sh, _cx, _cy - 13 - _sh);
+            draw_line(_cx - 3, _cy - 10 - _sh, _cx, _cy - 13 - _sh);
+            draw_line(_cx + 3, _cy - 10 - _sh, _cx, _cy - 13 - _sh);
+        }
+        else
+        {
+            draw_line(_cx - 9 - _sh, _cy - 4, _cx - 13 - _sh, _cy);
+            draw_line(_cx - 9 - _sh, _cy + 4, _cx - 13 - _sh, _cy);
+            draw_line(_cx - 10 - _sh, _cy - 3, _cx - 13 - _sh, _cy);
+            draw_line(_cx - 10 - _sh, _cy + 3, _cx - 13 - _sh, _cy);
+        }
+        draw_set_alpha(1);
+        draw_set_color(c_white);
+    }
+    var _ang = 0;
+    var _hx = _cx - 8;
+    var _hy = _cy - 8;
+    if (_in_atk)
+    {
+        if (_gdir == 1)
+        {
+            _ang = 90;
+            _hx = _cx - 8;
+            _hy = _cy + 8;
+        }
+        else if (_gdir == 2)
+        {
+            _ang = 180;
+            _hx = _cx + 8;
+            _hy = _cy + 8;
+        }
+        else if (_gdir == 3)
+        {
+            _ang = 270;
+            _hx = _cx + 8;
+            _hy = _cy - 8;
+        }
+    }
+    draw_sprite_ext(spr_heart, image_index, _hx, _hy, 1, 1, _ang, c_white, image_alpha);
+}
+else
+{
+    draw_self();
+}
```

### ~ `gml_Object_obj_heart_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_heart_Step_0
+++ modded/gml_Object_obj_heart_Step_0
@@ -111,19 +111,9 @@
 }
 if (jumpstage == 2 && movement == 2)
 {
-    if (global.osflavor == 1)
-    {
-        if ((keyboard_check_direct(vk_up) == 0 && (!variable_global_exists("key_up") || keyboard_check(global.key_up) == 0)) && vspeed <= (-1 / global.fps_scale))
-        {
-            vspeed = -1 / global.fps_scale;
-        }
-    }
-    if (global.osflavor != 1)
+    if (obj_time.up == 0 && vspeed <= (-1 / global.fps_scale))
     {
-        if (obj_time.up == 0 && vspeed <= (-1 / global.fps_scale))
-        {
-            vspeed = -1 / global.fps_scale;
-        }
+        vspeed = -1 / global.fps_scale;
     }
     if (vspeed > (0.5 / global.fps_scale) && vspeed < (8 / global.fps_scale))
     {
@@ -144,19 +134,9 @@
 }
 if (jumpstage == 2 && movement == 11)
 {
-    if (global.osflavor == 1)
-    {
-        if ((keyboard_check_direct(vk_left) == 0 && (!variable_global_exists("key_left") || keyboard_check(global.key_left) == 0)) && hspeed <= (-1 / global.fps_scale))
-        {
-            hspeed = -1 / global.fps_scale;
-        }
-    }
-    if (global.osflavor != 1)
+    if (obj_time.left == 0 && hspeed <= (-1 / global.fps_scale))
     {
-        if (obj_time.left == 0 && hspeed <= (-1 / global.fps_scale))
-        {
-            hspeed = -1 / global.fps_scale;
-        }
+        hspeed = -1 / global.fps_scale;
     }
     if (hspeed > (0.5 / global.fps_scale) && hspeed < (8 / global.fps_scale))
     {
@@ -177,19 +157,9 @@
 }
 if (jumpstage == 2 && movement == 12)
 {
-    if (global.osflavor == 1)
-    {
-        if ((keyboard_check_direct(vk_down) == 0 && (!variable_global_exists("key_down") || keyboard_check(global.key_down) == 0)) && vspeed >= (1 / global.fps_scale))
-        {
-            vspeed = 1 / global.fps_scale;
-        }
-    }
-    if (global.osflavor != 1)
+    if (obj_time.down == 0 && vspeed >= (1 / global.fps_scale))
     {
-        if (obj_time.down == 0 && vspeed >= (1 / global.fps_scale))
-        {
-            vspeed = 1 / global.fps_scale;
-        }
+        vspeed = 1 / global.fps_scale;
     }
     if (vspeed < (-0.5 / global.fps_scale) && vspeed > (-8 / global.fps_scale))
     {
@@ -210,19 +180,9 @@
 }
 if (jumpstage == 2 && movement == 13)
 {
-    if (global.osflavor == 1)
-    {
-        if ((keyboard_check_direct(vk_right) == 0 && (!variable_global_exists("key_right") || keyboard_check(global.key_right) == 0)) && hspeed >= (1 / global.fps_scale))
-        {
-            hspeed = 1 / global.fps_scale;
-        }
-    }
-    if (global.osflavor != 1)
+    if (obj_time.right == 0 && hspeed >= (1 / global.fps_scale))
     {
-        if (obj_time.right == 0 && hspeed >= (1 / global.fps_scale))
-        {
-            hspeed = 1 / global.fps_scale;
-        }
+        hspeed = 1 / global.fps_scale;
     }
     if (hspeed < (-0.5 / global.fps_scale) && hspeed > (-8 / global.fps_scale))
     {
```

### + `gml_Object_obj_heart_sansbattle_Draw_0` (added)
```diff
--- (none)
+++ gml_Object_obj_heart_sansbattle_Draw_0
@@ -1,0 +1,79 @@
+var _is_coop = variable_global_exists("mp_state") && global.mp_state == 3;
+var _is_blue = sprite_index == spr_heartblue || sprite_index == spr_heartblue_r || sprite_index == spr_heartblue_u || sprite_index == spr_heartblue_l || movement == 2 || movement == 11 || movement == 12 || movement == 13;
+if (_is_coop && _is_blue)
+{
+    var _cx = x + 8;
+    var _cy = y + 8;
+    var _gdir = 0;
+    if (movement == 11 || sprite_index == spr_heartblue_r)
+    {
+        _gdir = 1;
+    }
+    else if (movement == 12 || sprite_index == spr_heartblue_u)
+    {
+        _gdir = 2;
+    }
+    else if (movement == 13 || sprite_index == spr_heartblue_l)
+    {
+        _gdir = 3;
+    }
+    var _t = current_time / 1000;
+    var _pl = 0.5 + (0.5 * sin(_t * 10));
+    var _sh = (_t * 14) % 5;
+    draw_set_alpha(0.35 + (0.25 * _pl));
+    draw_set_color(make_color_rgb(55, 130, 255));
+    draw_circle(_cx, _cy, 11 + (_pl * 1.6), 1);
+    draw_set_alpha(0.85);
+    draw_set_color(make_color_rgb(135, 220, 255));
+    draw_circle(_cx, _cy, 9.5, 1);
+    draw_set_alpha(0.95 - (_sh * 0.14));
+    draw_set_color(make_color_rgb(120, 225, 255));
+    if (_gdir == 0)
+    {
+        draw_line(_cx - 4, _cy + 9 + _sh, _cx, _cy + 13 + _sh);
+        draw_line(_cx + 4, _cy + 9 + _sh, _cx, _cy + 13 + _sh);
+    }
+    else if (_gdir == 1)
+    {
+        draw_line(_cx + 9 + _sh, _cy - 4, _cx + 13 + _sh, _cy);
+        draw_line(_cx + 9 + _sh, _cy + 4, _cx + 13 + _sh, _cy);
+    }
+    else if (_gdir == 2)
+    {
+        draw_line(_cx - 4, _cy - 9 - _sh, _cx, _cy - 13 - _sh);
+        draw_line(_cx + 4, _cy - 9 - _sh, _cx, _cy - 13 - _sh);
+    }
+    else
+    {
+        draw_line(_cx - 9 - _sh, _cy - 4, _cx - 13 - _sh, _cy);
+        draw_line(_cx - 9 - _sh, _cy + 4, _cx - 13 - _sh, _cy);
+    }
+    draw_set_alpha(1);
+    draw_set_color(c_white);
+    var _ang = 0;
+    var _hx = _cx - 8;
+    var _hy = _cy - 8;
+    if (_gdir == 1)
+    {
+        _ang = 90;
+        _hx = _cx - 8;
+        _hy = _cy + 8;
+    }
+    else if (_gdir == 2)
+    {
+        _ang = 180;
+        _hx = _cx + 8;
+        _hy = _cy + 8;
+    }
+    else if (_gdir == 3)
+    {
+        _ang = 270;
+        _hx = _cx + 8;
+        _hy = _cy - 8;
+    }
+    draw_sprite_ext(spr_heart, image_index, _hx, _hy, 1, 1, _ang, c_white, image_alpha);
+}
+else
+{
+    draw_self();
+}
```

### ~ `gml_Object_obj_heart_sansbattle_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_heart_sansbattle_Step_0
+++ modded/gml_Object_obj_heart_sansbattle_Step_0
@@ -99,19 +99,9 @@
 }
 if (jumpstage == 2 && movement == 2)
 {
-    if (global.osflavor == 1)
-    {
-        if (keyboard_check_direct(vk_up) == 0 && vspeed <= (-1 / global.fps_scale))
-        {
-            vspeed = -1 / global.fps_scale;
-        }
-    }
-    if (global.osflavor != 1)
+    if (obj_time.up == 0 && vspeed <= (-1 / global.fps_scale))
     {
-        if (obj_time.up == 0 && vspeed <= (-1 / global.fps_scale))
-        {
-            vspeed = -1 / global.fps_scale;
-        }
+        vspeed = -1 / global.fps_scale;
     }
     if (vspeed > (0.5 / global.fps_scale) && vspeed < (8 / global.fps_scale))
     {
@@ -132,19 +122,9 @@
 }
 if (jumpstage == 2 && movement == 11)
 {
-    if (global.osflavor == 1)
-    {
-        if (keyboard_check_direct(vk_left) == 0 && hspeed <= (-1 / global.fps_scale))
-        {
-            hspeed = -1 / global.fps_scale;
-        }
-    }
-    if (global.osflavor != 1)
+    if (obj_time.left == 0 && hspeed <= (-1 / global.fps_scale))
     {
-        if (obj_time.left == 0 && hspeed <= (-1 / global.fps_scale))
-        {
-            hspeed = -1 / global.fps_scale;
-        }
+        hspeed = -1 / global.fps_scale;
     }
     if (hspeed > (0.5 / global.fps_scale) && hspeed < (8 / global.fps_scale))
     {
@@ -165,19 +145,9 @@
 }
 if (jumpstage == 2 && movement == 12)
 {
-    if (global.osflavor == 1)
-    {
-        if (keyboard_check_direct(vk_down) == 0 && vspeed >= (1 / global.fps_scale))
-        {
-            vspeed = 1 / global.fps_scale;
-        }
-    }
-    if (global.osflavor != 1)
+    if (obj_time.down == 0 && vspeed >= (1 / global.fps_scale))
     {
-        if (obj_time.down == 0 && vspeed >= (1 / global.fps_scale))
-        {
-            vspeed = 1 / global.fps_scale;
-        }
+        vspeed = 1 / global.fps_scale;
     }
     if (vspeed < (-0.5 / global.fps_scale) && vspeed > (-8 / global.fps_scale))
     {
@@ -198,19 +168,9 @@
 }
 if (jumpstage == 2 && movement == 13)
 {
-    if (global.osflavor == 1)
-    {
-        if (keyboard_check_direct(vk_right) == 0 && hspeed >= (1 / global.fps_scale))
-        {
-            hspeed = 1 / global.fps_scale;
-        }
-    }
-    if (global.osflavor != 1)
+    if (obj_time.right == 0 && hspeed >= (1 / global.fps_scale))
     {
-        if (obj_time.right == 0 && hspeed >= (1 / global.fps_scale))
-        {
-            hspeed = 1 / global.fps_scale;
-        }
+        hspeed = 1 / global.fps_scale;
     }
     if (hspeed < (-0.5 / global.fps_scale) && hspeed > (-8 / global.fps_scale))
     {
```

### ~ `gml_Object_obj_holedown_Collision_1576` (changed)
```diff
--- vanilla/gml_Object_obj_holedown_Collision_1576
+++ modded/gml_Object_obj_holedown_Collision_1576
@@ -5,6 +5,10 @@
     alarm[0] = 10 * global.fps_scale;
     ns = 1;
     instance_create(other.x, other.y + 20, obj_cosmetichole);
+    if (variable_global_exists("mp_state") && global.mp_state == 3 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+    {
+        external_call(global.mp_fn_send_event, "FALL_HOLE|" + string(room) + "|" + string(round(other.x)) + "|" + string(round(other.y + 20)));
+    }
     if (instance_number(obj_cosmetichole) > 10 && room == room_ruins10)
     {
         ns = 0;
@@ -12,6 +16,10 @@
         with (obj_cosmetichole)
         {
             destroyme = 1;
+        }
+        if (variable_global_exists("mp_state") && global.mp_state == 3 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+        {
+            external_call(global.mp_fn_send_event, "FALL_SOLVE|" + string(room));
         }
         global.interact = 0;
         global.phasing = 0;
```

### ~ `gml_Object_obj_intromenu_Create_0` (changed)
```diff
--- vanilla/gml_Object_obj_intromenu_Create_0
+++ modded/gml_Object_obj_intromenu_Create_0
@@ -13,6 +13,10 @@
 global.savename = "";
 name = "";
 hasname = 0;
+if (global.gamein == 0 && (!variable_global_exists("dr_auto_newgame") || global.dr_auto_newgame == 0))
+{
+    scr_mp_restore_sp_slot();
+}
 iniread = ossafe_ini_open("undertale.ini");
 m2 = ossafe_file_exists("file0");
 global.ever_saved = 0;
```

### ~ `gml_Object_obj_intromenu_Draw_0` (changed)
```diff
--- vanilla/gml_Object_obj_intromenu_Draw_0
+++ modded/gml_Object_obj_intromenu_Draw_0
@@ -23,7 +23,16 @@
     global.konami_typing = 0;
     global.konami_ach_idx = 0;
     global.konami_show_cat = 0;
+    global.konami_tab = 0;
+    global.konami_mp_room = 0;
+    global.konami_mp_btl = 0;
 }
+if (!variable_global_exists("konami_tab"))
+{
+    global.konami_tab = 0;
+    global.konami_mp_room = 0;
+    global.konami_mp_btl = 0;
+}
 if (global.konami_open == 0)
 {
     var kexp = -1;
@@ -51,11 +60,21 @@
     {
         kexp = 65;
     }
-    if (keyboard_check_pressed(vk_anykey))
+    var _k_b = global.konami_step == 8 && control_check_pressed(1);
+    var _k_a = global.konami_step == 9 && control_check_pressed(0);
+    if (keyboard_check_pressed(vk_anykey) || _k_b || _k_a)
     {
-        if (kexp != -1 && keyboard_check_pressed(kexp))
+        if ((kexp != -1 && keyboard_check_pressed(kexp)) || _k_b || _k_a)
         {
             global.konami_step += 1;
+            if (_k_b)
+            {
+                control_clear(1);
+            }
+            if (_k_a)
+            {
+                control_clear(0);
+            }
         }
         else if (keyboard_check_pressed(vk_up))
         {
@@ -103,6 +122,17 @@
 }
 if (global.konami_open == 1)
 {
+    if (!variable_global_exists("mp_bot_cnt"))
+    {
+        global.mp_bot_cnt = 0;
+        global.mp_bot_active = 0;
+        global.mp_bot_move = 0;
+        global.mp_bot_soul = 1;
+        global.mp_bot_skin = 1;
+        global.mp_bot_sync = 0;
+        global.mp_bot_role = 0;
+        global.mp_bot_chat = 1;
+    }
     var kr_cnt = 12;
     var cur_kr_name = "Harabeler";
     var cur_kr_id = 6;
@@ -206,12 +236,88 @@
         cur_kb_bg = 22;
         cur_kb_ret = 43;
     }
+    var _mpr_cnt = 4;
+    var _mpr_name = "Harabeler (Oda 6)";
+    var _mpr_id = 6;
+    if (global.konami_mp_room == 1)
+    {
+        _mpr_name = "Harabeler Savas (Oda 12)";
+        _mpr_id = 12;
+    }
+    if (global.konami_mp_room == 2)
+    {
+        _mpr_name = "Snowdin Kasabasi";
+        _mpr_id = 68;
+    }
+    if (global.konami_mp_room == 3)
+    {
+        _mpr_name = "Hotel Onu (Hotland)";
+        _mpr_id = 182;
+    }
+    var _mpb_cnt = 7;
+    var _mpb_name = "Froggit (Test)";
+    var _mpb_bg = 5;
+    var _mpb_ret = 12;
+    if (global.konami_mp_btl == 1)
+    {
+        _mpb_name = "Toriel";
+        _mpb_bg = 22;
+        _mpb_ret = 43;
+    }
+    if (global.konami_mp_btl == 2)
+    {
+        _mpb_name = "Papyrus";
+        _mpb_bg = 27;
+        _mpb_ret = 68;
+    }
+    if (global.konami_mp_btl == 3)
+    {
+        _mpb_name = "Undyne (Olmeyen)";
+        _mpb_bg = 92;
+        _mpb_ret = 111;
+    }
+    if (global.konami_mp_btl == 4)
+    {
+        _mpb_name = "Mettaton EX";
+        _mpb_bg = 81;
+        _mpb_ret = 212;
+    }
+    if (global.konami_mp_btl == 5)
+    {
+        _mpb_name = "Sans";
+        _mpb_bg = 95;
+        _mpb_ret = 231;
+    }
+    if (global.konami_mp_btl == 6)
+    {
+        _mpb_name = "Asgore";
+        _mpb_bg = 101;
+        _mpb_ret = 235;
+    }
+    var _kw_ok = !variable_global_exists("key_up") || (global.key_up != 87 && global.key_down != 87 && global.key_left != 87 && global.key_right != 87 && global.key_confirm != 87 && global.key_cancel != 87 && global.key_menu != 87);
+    var _ks_ok = !variable_global_exists("key_up") || (global.key_up != 83 && global.key_down != 83 && global.key_left != 83 && global.key_right != 83 && global.key_confirm != 83 && global.key_cancel != 83 && global.key_menu != 83);
+    var _ka_ok = !variable_global_exists("key_up") || (global.key_up != 65 && global.key_down != 65 && global.key_left != 65 && global.key_right != 65 && global.key_confirm != 65 && global.key_cancel != 65 && global.key_menu != 65);
+    var _kd_ok = !variable_global_exists("key_up") || (global.key_up != 68 && global.key_down != 68 && global.key_left != 68 && global.key_right != 68 && global.key_confirm != 68 && global.key_cancel != 68 && global.key_menu != 68);
+    var _kgp_sh = variable_global_exists("gp_active_id") && global.gp_active_id >= 0 && (gamepad_button_check(global.gp_active_id, gp_shoulderl) || gamepad_button_check(global.gp_active_id, gp_shoulderr));
+    var _kgp_tab = variable_global_exists("gp_active_id") && global.gp_active_id >= 0 && gamepad_button_check_pressed(global.gp_active_id, gp_select);
+    if (keyboard_check_pressed(vk_tab) || _kgp_tab)
+    {
+        global.konami_tab = 1 - global.konami_tab;
+        global.konami_sel = 0;
+        global.konami_typing = 0;
+        snd_play(snd_squeak);
+    }
+    var _row_cnt = (global.konami_tab == 0) ? 11 : 12;
+    if (global.konami_sel >= _row_cnt)
+    {
+        global.konami_sel = _row_cnt - 1;
+    }
     var vdir = 0;
-    if (keyboard_check(vk_down) || keyboard_check(ord("S")))
+    if (keyboard_check(vk_down) || (_ks_ok && keyboard_check(ord("S"))))
     {
         vdir = 1;
     }
-    else if (keyboard_check(vk_up) || keyboard_check(ord("W")))
+    else if (keyboard_check(vk_up) || (_kw_ok && keyboard_check(ord("W"))))
     {
         vdir = -1;
     }
@@ -240,16 +346,16 @@
     }
     if (vstep != 0)
     {
-        global.konami_sel = (global.konami_sel + vstep + 11) % 11;
+        global.konami_sel = (global.konami_sel + vstep + _row_cnt) % _row_cnt;
         global.konami_typing = 0;
         snd_play(snd_squeak);
     }
     var hdir = 0;
-    if (keyboard_check(vk_right) || keyboard_check(ord("D")))
+    if (keyboard_check(vk_right) || (_kd_ok && keyboard_check(ord("D"))))
     {
         hdir = 1;
     }
-    else if (keyboard_check(vk_left) || keyboard_check(ord("A")))
+    else if (keyboard_check(vk_left) || (_ka_ok && keyboard_check(ord("A"))))
     {
         hdir = -1;
     }
@@ -277,73 +383,116 @@
         global.konami_rep_t = 0;
     }
     var mult = 1;
-    if (keyboard_check(vk_shift))
+    if (keyboard_check(vk_shift) || _kgp_sh)
     {
         mult = 10;
     }
     if (hstep != 0)
     {
         global.konami_typing = 0;
-        if (global.konami_sel == 0 && kr_cnt > 0)
+        if (global.konami_sel == 0)
         {
-            global.konami_preset = (global.konami_preset + hstep + kr_cnt) % kr_cnt;
+            global.konami_tab = 1 - global.konami_tab;
+            global.konami_sel = 0;
         }
-        if (global.konami_sel == 1)
+        else if (global.konami_tab == 0)
         {
-            global.konami_roomid += (hstep * mult);
-            if (global.konami_roomid < 0)
+            if (global.konami_sel == 1)
             {
-                global.konami_roomid = room_last;
+                global.mp_bot_cnt = (global.mp_bot_cnt + hstep + 4) % 4;
             }
-            if (global.konami_roomid > room_last)
+            if (global.konami_sel == 2)
             {
-                global.konami_roomid = 0;
+                global.mp_bot_role = 1 - global.mp_bot_role;
             }
-        }
-        if (global.konami_sel == 2 && kb_cnt > 0)
-        {
-            global.konami_boss = (global.konami_boss + hstep + kb_cnt) % kb_cnt;
-        }
-        if (global.konami_sel == 3)
-        {
-            global.konami_lv = clamp(global.konami_lv + hstep, 1, 20);
-        }
-        if (global.konami_sel == 4)
-        {
-            var gmul = 100;
-            if (keyboard_check(vk_shift))
+            if (global.konami_sel == 3)
             {
-                gmul = 1000;
+                global.mp_bot_move = (global.mp_bot_move + hstep + 3) % 3;
             }
-            global.konami_gold = clamp(global.konami_gold + (hstep * gmul), 0, 99999);
-        }
-        if (global.konami_sel == 5)
-        {
-            global.konami_route = (global.konami_route + hstep + 4) % 4;
-        }
-        if (global.konami_sel == 6)
-        {
-            global.konami_kit = 1 - global.konami_kit;
-        }
-        if (global.konami_sel == 7)
-        {
-            global.konami_dbg = 1 - global.konami_dbg;
-        }
-        if (global.konami_sel == 8)
-        {
-            global.konami_god = 1 - global.konami_god;
+            if (global.konami_sel == 4)
+            {
+                global.mp_bot_soul = (global.mp_bot_soul + hstep + 11) % 11;
+            }
+            if (global.konami_sel == 5)
+            {
+                global.mp_bot_skin = 1 - global.mp_bot_skin;
+            }
+            if (global.konami_sel == 6)
+            {
+                global.mp_bot_sync = (global.mp_bot_sync + hstep + 3) % 3;
+            }
+            if (global.konami_sel == 7)
+            {
+                global.konami_mp_room = (global.konami_mp_room + hstep + _mpr_cnt) % _mpr_cnt;
+            }
+            if (global.konami_sel == 8)
+            {
+                global.konami_mp_btl = (global.konami_mp_btl + hstep + _mpb_cnt) % _mpb_cnt;
+            }
         }
-        if (global.konami_sel == 9)
+        else
         {
-            if (!variable_global_exists("ach_ready") || global.ach_ready != 2)
+            if (global.konami_sel == 1 && kr_cnt > 0)
             {
-                trophy_init();
+                global.konami_preset = (global.konami_preset + hstep + kr_cnt) % kr_cnt;
             }
-            global.konami_ach_idx = (global.konami_ach_idx + hstep + global.ach_count) % global.ach_count;
+            if (global.konami_sel == 2)
+            {
+                global.konami_roomid += (hstep * mult);
+                if (global.konami_roomid < 0)
+                {
+                    global.konami_roomid = room_last;
+                }
+                if (global.konami_roomid > room_last)
+                {
+                    global.konami_roomid = 0;
+                }
+            }
+            if (global.konami_sel == 3 && kb_cnt > 0)
+            {
+                global.konami_boss = (global.konami_boss + hstep + kb_cnt) % kb_cnt;
+            }
+            if (global.konami_sel == 4)
+            {
+                global.konami_lv = clamp(global.konami_lv + hstep, 1, 20);
+            }
+            if (global.konami_sel == 5)
+            {
+                var gmul = 100;
+                if (keyboard_check(vk_shift) || _kgp_sh)
+                {
+                    gmul = 1000;
+                }
+                global.konami_gold = clamp(global.konami_gold + (hstep * gmul), 0, 99999);
+            }
+            if (global.konami_sel == 6)
+            {
+                global.konami_route = (global.konami_route + hstep + 4) % 4;
+            }
+            if (global.konami_sel == 7)
+            {
+                global.konami_kit = 1 - global.konami_kit;
+            }
+            if (global.konami_sel == 8)
+            {
+                global.konami_dbg = 1 - global.konami_dbg;
+            }
+            if (global.konami_sel == 9)
+            {
+                global.konami_god = 1 - global.konami_god;
+            }
+            if (global.konami_sel == 10)
+            {
+                if (!variable_global_exists("ach_ready") || global.ach_ready != 2)
+                {
+                    trophy_init();
+                }
+                global.konami_ach_idx = (global.konami_ach_idx + hstep + global.ach_count) % global.ach_count;
+            }
         }
         snd_play(snd_squeak);
     }
-    if (global.konami_sel == 1 || global.konami_sel == 3 || global.konami_sel == 4)
+    if (global.konami_tab == 1 && (global.konami_sel == 2 || global.konami_sel == 4 || global.konami_sel == 5))
     {
         var td = -1;
         for (var dk = 0; dk <= 9; dk++)
@@ -355,7 +504,7 @@
         }
         if (td != -1)
         {
-            if (global.konami_sel == 1)
+            if (global.konami_sel == 2)
             {
                 if (global.konami_typing == 0)
                 {
@@ -367,7 +516,7 @@
                     global.konami_roomid = min(room_last, (global.konami_roomid * 10) + td);
                 }
             }
-            if (global.konami_sel == 3)
+            if (global.konami_sel == 4)
             {
                 if (global.konami_typing == 0)
                 {
@@ -379,7 +528,7 @@
                     global.konami_lv = clamp((global.konami_lv * 10) + td, 1, 20);
                 }
             }
-            if (global.konami_sel == 4)
+            if (global.konami_sel == 5)
             {
                 if (global.konami_typing == 0)
                 {
@@ -396,38 +545,175 @@
         if (keyboard_check_pressed(vk_backspace))
         {
             global.konami_typing = 1;
-            if (global.konami_sel == 1)
+            if (global.konami_sel == 2)
             {
                 global.konami_roomid = floor(global.konami_roomid / 10);
             }
-            if (global.konami_sel == 3)
+            if (global.konami_sel == 4)
             {
                 global.konami_lv = max(1, floor(global.konami_lv / 10));
             }
-            if (global.konami_sel == 4)
+            if (global.konami_sel == 5)
             {
                 global.konami_gold = floor(global.konami_gold / 10);
             }
             snd_play(snd_squeak);
         }
     }
-    if (keyboard_check_pressed(vk_escape) || keyboard_check_pressed(ord("X")))
+    if (keyboard_check_pressed(vk_escape) || keyboard_check_pressed(ord("X")) || control_check_pressed(1))
     {
         global.konami_open = 0;
         global.konami_step = 0;
+        control_clear(1);
         snd_play(snd_squeak);
         exit;
     }
-    if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(ord("Z")))
+    if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(ord("Z")) || control_check_pressed(0))
     {
-        if (global.konami_sel == 10)
+        control_clear(0);
+        if (global.konami_sel == 0)
         {
+            global.konami_tab = 1 - global.konami_tab;
+            global.konami_sel = 0;
+            snd_play(snd_select);
+        }
+        else if (global.konami_tab == 0)
+        {
+            if (global.konami_sel == 10)
+            {
+                global.konami_open = 0;
+                global.konami_step = 0;
+                snd_play(snd_squeak);
+                exit;
+            }
+            else if (global.konami_sel == 1)
+            {
+                global.mp_bot_cnt = (global.mp_bot_cnt + 1) % 4;
+                snd_play(snd_select);
+            }
+            else if (global.konami_sel == 2)
+            {
+                global.mp_bot_role = 1 - global.mp_bot_role;
+                snd_play(snd_select);
+            }
+            else if (global.konami_sel == 3)
+            {
+                global.mp_bot_move = (global.mp_bot_move + 1) % 3;
+                snd_play(snd_select);
+            }
+            else if (global.konami_sel == 4)
+            {
+                global.mp_bot_soul = (global.mp_bot_soul + 1) % 11;
+                snd_play(snd_select);
+            }
+            else if (global.konami_sel == 5)
+            {
+                global.mp_bot_skin = 1 - global.mp_bot_skin;
+                snd_play(snd_select);
+            }
+            else if (global.konami_sel == 6)
+            {
+                global.mp_bot_sync = (global.mp_bot_sync + 1) % 3;
+                snd_play(snd_select);
+            }
+            else if (global.konami_sel == 9)
+            {
+                if (global.mp_bot_cnt <= 0)
+                {
+                    global.mp_bot_cnt = 1;
+                }
+                global.konami_open = 0;
+                global.konami_step = 0;
+                global.mp_mode = 1;
+                snd_play(snd_select);
+                caster_free(all);
+                room_goto(room_savesettings);
+                exit;
+            }
+            else if (global.konami_sel == 7 || global.konami_sel == 8)
+            {
+                if (global.mp_bot_cnt <= 0)
+                {
+                    global.mp_bot_cnt = 1;
+                }
+                snd_play(snd_select);
+                script_execute(SCR_GAMESTART);
+                if (ossafe_file_exists("file0"))
+                {
+                    script_execute(scr_load);
+                }
+                else
+                {
+                    global.charname = "Test";
+                }
+                global.lv = global.konami_lv;
+                if (global.lv >= 20)
+                {
+                    global.maxhp = 99;
+                }
+                else
+                {
+                    global.maxhp = 16 + (global.lv * 4);
+                }
+                global.hp = global.maxhp;
+                global.at = 8 + (global.lv * 2);
+                global.df = 10 + floor((global.lv - 1) / 4);
+                if (global.konami_god == 1)
+                {
+                    global.maxhp = 999;
+                    global.hp = 999;
+                }
+                global.gold = global.konami_gold;
+                global.debug = 0;
+                room_speed = 30 * global.fps_scale;
+                if (global.konami_kit == 1)
+                {
+                    global.item[0] = 11;
+                    global.item[1] = 54;
+                    global.item[2] = 43;
+                    global.item[3] = 43;
+                    global.item[4] = 43;
+                    global.item[5] = 40;
+                    global.item[6] = 21;
+                    global.item[7] = 21;
+                    global.weapon = 52;
+                    global.wstrength = 99;
+                    global.armor = 53;
+                    global.adef = 99;
+                }
+                global.konami_open = 0;
+                global.actually_in_game = 1;
+                global.gamein = 1;
+                global.interact = 0;
+                global.entrance = 0;
+                global.inbattle = 0;
+                global.mp_mode = 1;
+                global.mp_toast = "MP Test Botu aktif! [F8] Savas  [F9] Ruh";
+                global.mp_toast_t = 180;
+                caster_free(all);
+                if (global.konami_sel == 7)
+                {
+                    room_goto(_mpr_id);
+                }
+                else
+                {
+                    global.currentroom = _mpb_ret;
+                    global.inbattle = 1;
+                    global.specialbattle = 0;
+                    global.battlegroup = _mpb_bg;
+                    room_goto(room_battle);
+                }
+                exit;
+            }
+        }
+        else if (global.konami_sel == 11)
+        {
             global.konami_open = 0;
             global.konami_step = 0;
             snd_play(snd_squeak);
             exit;
         }
-        else if (global.konami_sel == 9)
+        else if (global.konami_sel == 10)
         {
             if (!variable_global_exists("ach_ready") || global.ach_ready != 2)
             {
@@ -461,29 +747,29 @@
                 }
             }
         }
-        else if (global.konami_sel == 6)
+        else if (global.konami_sel == 7)
         {
             global.konami_kit = 1 - global.konami_kit;
             snd_play(snd_select);
         }
-        else if (global.konami_sel == 7)
+        else if (global.konami_sel == 8)
         {
             global.konami_dbg = 1 - global.konami_dbg;
             snd_play(snd_select);
         }
-        else if (global.konami_sel == 8)
+        else if (global.konami_sel == 9)
         {
             global.konami_god = 1 - global.konami_god;
             snd_play(snd_select);
         }
-        else if (global.konami_sel == 0 || global.konami_sel == 1 || global.konami_sel == 2)
+        else if (global.konami_sel == 1 || global.konami_sel == 2 || global.konami_sel == 3)
         {
             var can_go = 1;
-            if (global.konami_sel == 1 && !room_exists(global.konami_roomid))
+            if (global.konami_sel == 2 && !room_exists(global.konami_roomid))
             {
                 can_go = 0;
             }
-            if (global.konami_sel == 2 && kb_cnt <= 0)
+            if (global.konami_sel == 3 && kb_cnt <= 0)
             {
                 can_go = 0;
             }
@@ -559,15 +845,15 @@
                 global.entrance = 0;
                 global.inbattle = 0;
                 caster_free(all);
-                if (global.konami_sel == 0)
+                if (global.konami_sel == 1)
                 {
                     room_goto(cur_kr_id);
                 }
-                if (global.konami_sel == 1)
+                if (global.konami_sel == 2)
                 {
                     room_goto(global.konami_roomid);
                 }
-                if (global.konami_sel == 2)
+                if (global.konami_sel == 3)
                 {
                     global.currentroom = cur_kb_ret;
                     global.inbattle = 1;
@@ -586,83 +872,210 @@
     draw_set_color(c_black);
     draw_rectangle(bx + (6 * sc), by + (6 * sc), bx + (314 * sc), by + (234 * sc), false);
     draw_set_alpha(1);
-    draw_set_color(c_white);
+    draw_set_color((global.konami_tab == 0) ? make_color_rgb(255, 165, 55) : c_white);
     draw_rectangle(bx + (6 * sc), by + (6 * sc), bx + (314 * sc), by + (234 * sc), true);
     draw_rectangle(bx + (8 * sc), by + (8 * sc), bx + (312 * sc), by + (232 * sc), true);
     scr_setfont(fnt_maintext);
     draw_set_halign(fa_left);
     draw_set_valign(fa_top);
-    draw_set_color(c_yellow);
-    draw_text_transformed(bx + (16 * sc), by + (12 * sc), "KONAMI DENEME ALANI", sc, sc, 0);
-    var rname = "GECERSIZ";
-    if (room_exists(global.konami_roomid))
-    {
-        rname = room_get_name(global.konami_roomid);
-    }
-    var rt_txt = "Kayitli";
-    if (global.konami_route == 1)
-    {
-        rt_txt = "Soykirim";
-    }
-    if (global.konami_route == 2)
-    {
-        rt_txt = "Normal";
-    }
-    if (global.konami_route == 3)
-    {
-        rt_txt = "Pasifist";
-    }
-    var kit_txt = "KAPALI";
-    if (global.konami_kit == 1)
+    if (global.konami_tab == 0)
     {
-        kit_txt = "TAM PAKET";
+        draw_set_color(make_color_rgb(255, 175, 65));
+        draw_text_transformed(bx + (16 * sc), by + (11 * sc), "KONAMI: MP TEST ALANI", 0.92 * sc, 0.92 * sc, 0);
     }
-    var dbg_txt = "KAPALI";
-    if (global.konami_dbg == 1)
+    else
     {
-        dbg_txt = "ACIK";
+        draw_set_color(c_yellow);
+        draw_text_transformed(bx + (16 * sc), by + (11 * sc), "KONAMI: GENEL DENEME", 0.92 * sc, 0.92 * sc, 0);
     }
-    var god_txt = "KAPALI";
-    if (global.konami_god == 1)
+    scr_setfont(fnt_small);
+    draw_set_halign(fa_right);
+    draw_set_color(c_gray);
+    draw_text_transformed(bx + (306 * sc), by + (14 * sc), "[TAB] Sekme", 0.85 * sc, 0.85 * sc, 0);
+    draw_set_halign(fa_left);
+    scr_setfont(fnt_maintext);
+    var row_t;
+    if (global.konami_tab == 0)
     {
-        god_txt = "ACIK (999)";
+        var _bc_txt = "KAPALI";
+        if (global.mp_bot_cnt > 0)
+        {
+            _bc_txt = string(global.mp_bot_cnt) + " BOT ACIK";
+        }
+        var _br_txt = (global.mp_bot_role == 0) ? "Ben Host" : "Misafir (Host'a Katil)";
+        var _bm_txt = "Takip Et";
+        if (global.mp_bot_move == 1)
+        {
+            _bm_txt = "Sabit Dur";
+        }
+        if (global.mp_bot_move == 2)
+        {
+            _bm_txt = "Gezin (4 Yon)";
+        }
+        var _bs_nm = "Kirmizi";
+        if (global.mp_bot_soul == 1)
+        {
+            _bs_nm = "Canavar";
+        }
+        if (global.mp_bot_soul == 2)
+        {
+            _bs_nm = "Sabir (Cyan)";
+        }
+        if (global.mp_bot_soul == 3)
+        {
+            _bs_nm = "Cesaret (Turuncu)";
+        }
+        if (global.mp_bot_soul == 4)
+        {
+            _bs_nm = "Durustluk (Mavi)";
+        }
+        if (global.mp_bot_soul == 5)
+        {
+            _bs_nm = "Azim (Mor)";
+        }
+        if (global.mp_bot_soul == 6)
+        {
+            _bs_nm = "Nezaket (Yesil)";
+        }
+        if (global.mp_bot_soul == 7)
+        {
+            _bs_nm = "Adalet (Sari)";
+        }
+        if (global.mp_bot_soul == 8)
+        {
+            _bs_nm = "Gokkusagi";
+        }
+        if (global.mp_bot_soul == 9)
+        {
+            _bs_nm = "Karanlik";
+        }
+        if (global.mp_bot_soul == 10)
+        {
+            _bs_nm = "Melez";
+        }
+        var _bsk_txt = (global.mp_bot_skin == 1) ? "Benim Skinim" : "Varsayilan (Frisk)";
+        var _bsy_txt = "Normal (1.5sn)";
+        if (global.mp_bot_sync == 1)
+        {
+            _bsy_txt = "Aninda (0.25sn)";
+        }
+        if (global.mp_bot_sync == 2)
+        {
+            _bsy_txt = "Gecikmeli (4sn)";
+        }
+        row_t[0] = "Sekme: < MP TEST | Genel >";
+        row_t[1] = "MP Test Botu: < " + _bc_txt + " >";
+        row_t[2] = "Test Rolu: < " + _br_txt + " >";
+        row_t[3] = "Bot Hareketi: < " + _bm_txt + " >";
+        row_t[4] = "Bot Ruhu: < " + _bs_nm + " >";
+        row_t[5] = "Bot Skini: < " + _bsk_txt + " >";
+        row_t[6] = "Savas Senk: < " + _bsy_txt + " >";
+        row_t[7] = "Haritada Baslat: < " + _mpr_name + " >";
+        row_t[8] = "Savasta Baslat: < " + _mpb_name + " >";
+        row_t[9] = "Cok Oyunculu Menuye Git (Slotlar)";
+        row_t[10] = "Ana Menuye Don (ESC / X)";
     }
-    var row_t;
-    row_t[0] = "Hazir Oda: < " + cur_kr_name + " >";
-    row_t[1] = "Oda ID: < " + string(global.konami_roomid) + " > " + rname;
-    row_t[2] = "Boss Testi: < " + cur_kb_name + " >";
-    row_t[3] = "Seviye (SV): < " + string(global.konami_lv) + " >";
-    row_t[4] = "Altin (G): < " + string(global.konami_gold) + " >";
-    row_t[5] = "Rota: < " + rt_txt + " >";
-    row_t[6] = "Test Cantasi: < " + kit_txt + " >";
-    row_t[7] = "Debug Modu: < " + dbg_txt + " >";
-    if (!variable_global_exists("ach_ready") || global.ach_ready != 2)
+    else
     {
-        trophy_init();
+        var rname = "GECERSIZ";
+        if (room_exists(global.konami_roomid))
+        {
+            rname = room_get_name(global.konami_roomid);
+        }
+        var rt_txt = "Kayitli";
+        if (global.konami_route == 1)
+        {
+            rt_txt = "Soykirim";
+        }
+        if (global.konami_route == 2)
+        {
+            rt_txt = "Normal";
+        }
+        if (global.konami_route == 3)
+        {
+            rt_txt = "Pasifist";
+        }
+        var kit_txt = "KAPALI";
+        if (global.konami_kit == 1)
+        {
+            kit_txt = "TAM PAKET";
+        }
+        var dbg_txt = "KAPALI";
+        if (global.konami_dbg == 1)
+        {
+            dbg_txt = "ACIK";
+        }
+        var god_txt = "KAPALI";
+        if (global.konami_god == 1)
+        {
+            god_txt = "ACIK (999)";
+        }
+        if (!variable_global_exists("ach_ready") || global.ach_ready != 2)
+        {
+            trophy_init();
+        }
+        var _ka_nm = global.ach_name[global.konami_ach_idx];
+        if (string_length(_ka_nm) > 16)
+        {
+            _ka_nm = string_copy(_ka_nm, 1, 16);
+        }
+        row_t[0] = "Sekme: < GENEL | MP Test >";
+        row_t[1] = "Hazir Oda: < " + cur_kr_name + " >";
+        row_t[2] = "Oda ID: < " + string(global.konami_roomid) + " > " + rname;
+        row_t[3] = "Boss Testi: < " + cur_kb_name + " >";
+        row_t[4] = "Seviye (SV): < " + string(global.konami_lv) + " >";
+        row_t[5] = "Altin (G): < " + string(global.konami_gold) + " >";
+        row_t[6] = "Rota: < " + rt_txt + " >";
+        row_t[7] = "Test Cantasi: < " + kit_txt + " >";
+        row_t[8] = "Debug Modu: < " + dbg_txt + " >";
+        row_t[9] = "Olumsuz: < " + god_txt + " >";
+        row_t[10] = "Basarim Test: < " + string(global.konami_ach_idx + 1) + ". " + _ka_nm + " >";
+        row_t[11] = "Ana Menuye Don (ESC / X)";
     }
-    var _ka_nm = global.ach_name[global.konami_ach_idx];
-    if (string_length(_ka_nm) > 16)
+    _row_cnt = (global.konami_tab == 0) ? 11 : 12;
+    if (global.konami_sel >= _row_cnt)
     {
-        _ka_nm = string_copy(_ka_nm, 1, 16);
+        global.konami_sel = _row_cnt - 1;
     }
-    row_t[8] = "Olumsuz: < " + god_txt + " >";
-    row_t[9] = "Basarim Test: < " + string(global.konami_ach_idx + 1) + ". " + _ka_nm + " >";
-    row_t[10] = "Ana Menuye Don (ESC / X)";
-    for (var ri = 0; ri < 11; ri++)
+    var _rstep = (global.konami_tab == 0) ? 15 : 14;
+    var _rfsc = (global.konami_tab == 0) ? 0.76 : 0.72;
+    for (var ri = 0; ri < _row_cnt; ri++)
     {
-        var ry = by + ((32 + (ri * 15)) * sc);
-        var _rmw = (global.konami_show_cat == 1 && ri >= 6) ? 215 : 280;
+        var ry = by + ((31 + (ri * _rstep)) * sc);
+        var _rmw = (global.konami_show_cat == 1 && ri >= 7) ? 215 : 280;
         var _rt = (global.konami_sel == ri) ? ("> " + row_t[ri]) : row_t[ri];
-        var _rsc = min(0.76, _rmw / max(1, string_width(_rt))) * sc;
+        var _rsc = min(_rfsc, _rmw / max(1, string_width(_rt))) * sc;
         if (global.konami_sel == ri)
         {
-            draw_set_color((ri == 9 && global.konami_ach_idx == 25) ? make_color_rgb(255, 110, 45) : c_yellow);
-            draw_text_transformed(bx + (14 * sc), ry, _rt, _rsc, 0.76 * sc, 0);
+            if (global.konami_tab == 1 && ri == 10 && global.konami_ach_idx == 25)
+            {
+                draw_set_color(make_color_rgb(255, 110, 45));
+            }
+            else if (global.konami_tab == 0 && (ri == 7 || ri == 8 || ri == 9))
+            {
+                draw_set_color(c_lime);
+            }
+            else
+            {
+                draw_set_color(c_yellow);
+            }
+            draw_text_transformed(bx + (14 * sc), ry, _rt, _rsc, _rfsc * sc, 0);
         }
         else
         {
-            draw_set_color(c_white);
-            draw_text_transformed(bx + (22 * sc), ry, _rt, _rsc, 0.76 * sc, 0);
+            if (ri == 0)
+            {
+                draw_set_color(make_color_rgb(255, 185, 90));
+            }
+            else if (global.konami_tab == 0 && (ri == 7 || ri == 8 || ri == 9))
+            {
+                draw_set_color(make_color_rgb(160, 245, 160));
+            }
+            else
+            {
+                draw_set_color(c_white);
+            }
+            draw_text_transformed(bx + (22 * sc), ry, _rt, _rsc, _rfsc * sc, 0);
         }
     }
     if (global.konami_show_cat == 1 && sprite_exists(spr_cat_hatred))
@@ -685,8 +1098,32 @@
         draw_set_halign(fa_left);
     }
     draw_set_color(c_gray);
-    draw_text_transformed(bx + (14 * sc), by + (208 * sc), "A/D-Yon: Tut=Hizli  SHIFT: x10  0-9: Yaz", 0.55 * sc, 0.55 * sc, 0);
-    draw_text_transformed(bx + (14 * sc), by + (220 * sc), "Z/ENTER: Git/Baslat  X/ESC: Kapat", 0.55 * sc, 0.55 * sc, 0);
+    if (global.konami_tab == 0)
+    {
+        draw_text_transformed(bx + (14 * sc), by + (207 * sc), "Oyun ici: [T] Sohbet  [F7] Isinlan  [F8] Savas  [F9] Ruh", 0.5 * sc, 0.5 * sc, 0);
+        if (variable_global_exists("using_gamepad") && global.using_gamepad == 1)
+        {
+            var _kgc = (variable_global_exists("gp_active_id") && global.gp_active_id >= 0 && variable_global_exists("gp_btn0")) ? scr_gpname(global.gp_btn0) : ("TUS " + string(global.button0));
+            var _kgx = (variable_global_exists("gp_active_id") && global.gp_active_id >= 0 && variable_global_exists("gp_btn1")) ? scr_gpname(global.gp_btn1) : ("TUS " + string(global.button1));
+            draw_text_transformed(bx + (14 * sc), by + (219 * sc), _kgc + ": Baslat/Sec  SELECT: Sekme  " + _kgx + ": Kapat", 0.53 * sc, 0.53 * sc, 0);
+        }
+        else
+        {
+            draw_text_transformed(bx + (14 * sc), by + (219 * sc), "Z/ENTER: Baslat/Sec  TAB: Sekme  X/ESC: Kapat", 0.53 * sc, 0.53 * sc, 0);
+        }
+    }
+    else if (variable_global_exists("using_gamepad") && global.using_gamepad == 1)
+    {
+        var _kgc = (variable_global_exists("gp_active_id") && global.gp_active_id >= 0 && variable_global_exists("gp_btn0")) ? scr_gpname(global.gp_btn0) : ("TUS " + string(global.button0));
+        var _kgx = (variable_global_exists("gp_active_id") && global.gp_active_id >= 0 && variable_global_exists("gp_btn1")) ? scr_gpname(global.gp_btn1) : ("TUS " + string(global.button1));
+        draw_text_transformed(bx + (14 * sc), by + (208 * sc), "YON: Tut=Hizli  LB/RB: x10  SELECT: Sekme", 0.53 * sc, 0.53 * sc, 0);
+        draw_text_transformed(bx + (14 * sc), by + (220 * sc), _kgc + ": Git/Baslat  " + _kgx + ": Kapat", 0.53 * sc, 0.53 * sc, 0);
+    }
+    else
+    {
+        draw_text_transformed(bx + (14 * sc), by + (208 * sc), "A/D-Yon: Tut=Hizli  SHIFT: x10  0-9: Yaz  TAB: Sekme", 0.5 * sc, 0.5 * sc, 0);
+        draw_text_transformed(bx + (14 * sc), by + (220 * sc), "Z/ENTER: Git/Baslat  X/ESC: Kapat", 0.53 * sc, 0.53 * sc, 0);
+    }
     draw_set_color(c_white);
     exit;
 }
@@ -776,8 +1213,8 @@
     }
     draw_set_color(c_gray);
     scr_setfont(fnt_small);
-    var _mv = variable_global_exists("mod_version") ? global.mod_version : "v1.5";
-    var _ftxt = "UNDERTALE: TÜRKÇE PLUS " + _mv + "  |  UT v" + version + " (C) Toby Fox";
+    var _mv = variable_global_exists("mod_version") ? global.mod_version : "v3.0";
+    var _ftxt = "UNDERTALE: TURKCE PLUS " + string_upper(_mv) + "  |  UT V" + version + " (C) TOBY FOX";
     var _fw = string_width(_ftxt);
     var _fsc = (_fw > 308) ? (308 / _fw) : 1;
     draw_set_halign(fa_center);
```

### ~ `gml_Object_obj_mainchara_Create_0` (changed)
```diff
--- vanilla/gml_Object_obj_mainchara_Create_0
+++ modded/gml_Object_obj_mainchara_Create_0
@@ -100,6 +100,14 @@
         }
     }
 }
+if (variable_global_exists("sc_load_rm") && global.sc_load_rm == room && global.sc_load_x > 0 && global.sc_load_y > 0)
+{
+    x = global.sc_load_x;
+    y = global.sc_load_y;
+    global.sc_load_rm = -1;
+    global.sc_load_x = -1;
+    global.sc_load_y = -1;
+}
 dsprite = spr_maincharad;
 rsprite = spr_maincharar;
 usprite = spr_maincharau;
```

### ~ `gml_Object_obj_mainchara_Draw_0` (changed)
```diff
--- vanilla/gml_Object_obj_mainchara_Draw_0
+++ modded/gml_Object_obj_mainchara_Draw_0
@@ -1,5 +1,6 @@
-var dx = floor(x + 0.5);
-var dy = floor(y + 0.5);
+scr_mp_draw_peers(0);
+var dx = floor(x);
+var dy = floor(y);
 if (inwater == 0)
 {
     draw_sprite_ext(sprite_index, image_index, dx, dy, 1, 1, image_angle, image_blend, image_alpha);
@@ -18,3 +19,4 @@
 {
     draw_sprite_ext(sprite_index, image_index, dx, dy, 1, 1, image_angle, c_black, image_alpha);
 }
+scr_mp_draw_peers(1);
```

### ~ `gml_Object_obj_mainchara_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_mainchara_Step_0
+++ modded/gml_Object_obj_mainchara_Step_0
@@ -1,3 +1,7 @@
+if (room != room_battle && room != room_settings && room != room_savesettings && room != room_intromenu && room != room_floweybattle && room != room_floweyx)
+{
+    global.currentroom = room;
+}
 var pstep = 3 / global.fps_scale;
 if (global.facing == 0)
 {
```

### ~ `gml_Object_obj_mainchara_Step_2` (changed)
```diff
--- vanilla/gml_Object_obj_mainchara_Step_2
+++ modded/gml_Object_obj_mainchara_Step_2
@@ -40,8 +40,8 @@
 {
     if (instance_exists(obj_shaker) == 0)
     {
-        view_xview[0] = (floor(x + 0.5) - floor(view_wview[0] / 2)) + 10;
-        view_yview[0] = (floor(y + 0.5) - floor(view_hview[0] / 2)) + 10;
+        view_xview[0] = clamp((floor(x) - floor(view_wview[0] / 2)) + 10, 0, max(0, room_width - view_wview[0]));
+        view_yview[0] = clamp((floor(y) - floor(view_hview[0] / 2)) + 10, 0, max(0, room_height - view_hview[0]));
     }
 }
 with (obj_backgrounder_parent)
```

### + `gml_Object_obj_mainchara_actor_Draw_0` (added)
```diff
--- (none)
+++ gml_Object_obj_mainchara_actor_Draw_0
@@ -1,0 +1,3 @@
+scr_mp_draw_peers(0);
+draw_self();
+scr_mp_draw_peers(1);
```

### + `gml_Object_obj_mainchara_fake_Draw_0` (added)
```diff
--- (none)
+++ gml_Object_obj_mainchara_fake_Draw_0
@@ -1,0 +1,134 @@
+draw_self();
+if (variable_global_exists("mp_state") && global.mp_state == 3)
+{
+    scr_mp_bot_ow_update();
+    draw_set_alpha(1);
+    draw_set_halign(fa_center);
+    draw_set_valign(fa_top);
+    scr_setfont(fnt_small);
+    var _hug_hide_done = 0;
+    var _in_frisk_hug = scr_has_frisk_skin() == 2 && ((instance_exists(obj_asriel_overworldanim) && obj_asriel_overworldanim.sprite_index == spr_asriel_hug) || (instance_exists(obj_toroverworld3) && (obj_toroverworld3.sprite_index == spr_toriel_hug || obj_toroverworld3.sprite_index == spr_toriel_hug2 || obj_toroverworld3.sprite_index == spr_toriel_hug3)));
+    var _in_grillby_seat = room == room_tundra_grillby && instance_exists(obj_grillbynpc_sansdate) && obj_grillbynpc_sansdate.con >= 17 && obj_grillbynpc_sansdate.con < 71;
+    var _in_mtt_seat = room == room_fire_restaurant && instance_exists(obj_sansdate3) && obj_sansdate3.con >= 20 && obj_sansdate3.con < 58 && instance_exists(obj_mainchara);
+    var _p_alp = 1;
+    if (_in_grillby_seat && obj_grillbynpc_sansdate.con >= 51 && obj_grillbynpc_sansdate.con <= 55)
+    {
+        _p_alp = 0.45;
+    }
+    for (var _mi = 0; _mi < global.mp_peer_cnt; _mi += 1)
+    {
+        if (global.mp_p_room[_mi] == room)
+        {
+            if (_in_frisk_hug && !_hug_hide_done)
+            {
+                var _is_pf = (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1) ? (variable_global_exists("mp_bot_skin") && global.mp_bot_skin == 0) : (variable_global_exists("mp_p_sown") && array_length_1d(global.mp_p_sown) > (_mi * 4) && global.mp_p_sown[_mi * 4] == 0);
+                if (_is_pf)
+                {
+                    _hug_hide_done = 1;
+                    continue;
+                }
+            }
+            var _fc = global.mp_p_face[_mi];
+            var _didx = 0;
+            if (_fc == 1)
+            {
+                _didx = 2;
+            }
+            else if (_fc == 2)
+            {
+                _didx = 1;
+            }
+            else if (_fc == 3)
+            {
+                _didx = 3;
+            }
+            var _px = floor(global.mp_p_x[_mi]);
+            var _py = floor(global.mp_p_y[_mi]);
+            var _pfr = floor(global.mp_p_frame[_mi]);
+            if (_in_grillby_seat)
+            {
+                _px = 156 - (_mi * 20);
+                _py = 73;
+                _didx = 1;
+                _pfr = 0;
+            }
+            else if (_in_mtt_seat)
+            {
+                _px = floor(obj_mainchara.x) + 14 + (floor(_mi / 2) * 18);
+                _py = floor(obj_mainchara.y) + (((_mi % 2) == 0) ? -14 : 14);
+                _didx = 3;
+                _pfr = 0;
+            }
+            var _pspr = global.mp_p_spr[(_mi * 4) + _didx];
+            if (sprite_exists(_pspr))
+            {
+                var _pnum = max(1, sprite_get_number(_pspr));
+                draw_sprite_ext(_pspr, _pfr % _pnum, _px, _py, 1, 1, 0, c_white, _p_alp);
+            }
+            var _cx = _px + 10;
+            var _ny = _py - 11;
+            var _pn = global.mp_p_name[_mi];
+            if (string_length(_pn) > 12)
+            {
+                _pn = string_copy(_pn, 1, 12);
+            }
+            var _nw = string_width(_pn);
+            var _sspr = scr_mp_soul_sprite(global.mp_p_soul[_mi]);
+            if (sprite_exists(_sspr))
+            {
+                draw_sprite_ext(_sspr, 0, _cx - (_nw * 0.5) - 11, _ny - 1, 0.55, 0.55, 0, c_white, 1);
+            }
+            draw_set_color(c_black);
+            draw_text(_cx - 1, _ny, _pn);
+            draw_text(_cx + 1, _ny, _pn);
+            draw_text(_cx, _ny - 1, _pn);
+            draw_text(_cx, _ny + 1, _pn);
+            draw_set_color(make_color_rgb(255, 195, 110));
+            draw_text(_cx, _ny, _pn);
+            if (global.mp_p_chat[_mi] != "")
+            {
+                scr_setfont(fnt_maintext);
+                var _cm = global.mp_p_chat[_mi];
+                var _cmw = max(1, string_width(_cm));
+                var _cw = min(145, (_cmw * 0.5) + 8);
+                var _bx1 = _cx - (_cw * 0.5);
+                var _bx2 = _cx + (_cw * 0.5);
+                var _by2 = _ny - 4;
+                var _by1 = _by2 - 13;
+                draw_set_alpha(0.88);
+                draw_set_color(c_black);
+                draw_rectangle(_bx1, _by1, _bx2, _by2, false);
+                draw_set_alpha(1);
+                draw_set_color(c_white);
+                draw_rectangle(_bx1, _by1, _bx2, _by2, true);
+                var _cmsc = min(0.5, (_cw - 6) / _cmw);
+                draw_text_transformed(_cx, _by1 + 2, _cm, _cmsc, 0.5, 0);
+                scr_setfont(fnt_small);
+            }
+        }
+    }
+    if (global.mp_local_chat != "" && global.mp_local_chat_t > 0)
+    {
+        scr_setfont(fnt_maintext);
+        var _lcx = floor(x + 10.5);
+        var _lby2 = floor(y) - 6;
+        var _lcm = global.mp_local_chat;
+        var _lcmw = max(1, string_width(_lcm));
+        var _lcw = min(145, (_lcmw * 0.5) + 8);
+        var _lbx1 = _lcx - (_lcw * 0.5);
+        var _lbx2 = _lcx + (_lcw * 0.5);
+        var _lby1 = _lby2 - 13;
+        draw_set_alpha(0.88);
+        draw_set_color(c_black);
+        draw_rectangle(_lbx1, _lby1, _lbx2, _lby2, false);
+        draw_set_alpha(1);
+        draw_set_color(make_color_rgb(255, 175, 65));
+        draw_rectangle(_lbx1, _lby1, _lbx2, _lby2, true);
+        draw_set_color(c_white);
+        var _lcmsc = min(0.5, (_lcw - 6) / _lcmw);
+        draw_text_transformed(_lcx, _lby1 + 2, _lcm, _lcmsc, 0.5, 0);
+    }
+    draw_set_halign(fa_left);
+    draw_set_color(c_white);
+    scr_setfont(fnt_maintext);
+}
```

### ~ `gml_Object_obj_napstablookdate_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_napstablookdate_Step_0
+++ modded/gml_Object_obj_napstablookdate_Step_0
@@ -161,7 +161,17 @@
     nap.y += 20;
     nap.fun = 1;
     obj_mainchara.visible = false;
-    mc = scr_marker(obj_mainchara.x, obj_mainchara.y, spr_maincharar_liedown);
+    if (variable_global_exists("skin_active_name") && global.skin_active_name != "")
+    {
+        mc = scr_marker(obj_mainchara.x + 14, obj_mainchara.y + 8, spr_maincharad);
+        mc.image_index = 0;
+        mc.image_speed = 0;
+        mc.image_angle = 90;
+    }
+    else
+    {
+        mc = scr_marker(obj_mainchara.x, obj_mainchara.y, spr_maincharar_liedown);
+    }
     con = 37;
     alarm[4] = 30 * global.fps_scale;
 }
```

### ~ `gml_Object_obj_outsideworld_event_Draw_0` (changed)
```diff
--- vanilla/gml_Object_obj_outsideworld_event_Draw_0
+++ modded/gml_Object_obj_outsideworld_event_Draw_0
@@ -235,9 +235,26 @@
 }
 if (con == 101 && instance_exists(OBJ_WRITER) == 0)
 {
-    tor.x -= 16 / global.fps_scale;
-    tor.sprite_index = spr_toriel_handhold_r;
-    mc.visible = false;
+    var _hfr_ow = scr_has_frisk_skin();
+    if (_hfr_ow == 1)
+    {
+        tor.x -= 16 / global.fps_scale;
+        tor.sprite_index = spr_toriel_handhold_r;
+        mc.visible = false;
+    }
+    else if (_hfr_ow == 2)
+    {
+        tor.x -= 16 / global.fps_scale;
+        tor.sprite_index = spr_toriel_handhold_r;
+        mc.visible = true;
+        mc.sprite_index = spr_maincharar;
+    }
+    else
+    {
+        tor.sprite_index = spr_toriel_r;
+        mc.visible = true;
+        mc.sprite_index = spr_maincharar;
+    }
     con = 102;
     alarm[4] = 40 * global.fps_scale;
 }
@@ -251,6 +268,12 @@
 {
     tor.x += 2 / global.fps_scale;
     tor.image_speed = 0.125 / global.fps_scale;
+    if (scr_has_frisk_skin() != 1)
+    {
+        mc.x += 2 / global.fps_scale;
+        mc.sprite_index = spr_maincharar;
+        mc.image_speed = 0.125 / global.fps_scale;
+    }
     if (tor.x > (room_width + 100))
     {
         con = 105;
```

### ~ `gml_Object_obj_overworldcontroller_Draw_0` (changed)
```diff
--- vanilla/gml_Object_obj_overworldcontroller_Draw_0
+++ modded/gml_Object_obj_overworldcontroller_Draw_0
@@ -2,6 +2,10 @@
 {
     ow_sv_init = 0;
 }
+if (variable_global_exists("mp_state") && global.mp_state == 3 && instance_exists(obj_mainchara) && !obj_mainchara.visible && !instance_exists(obj_mainchara_actor) && !instance_exists(obj_dialoguer) && !instance_exists(OBJ_WRITER))
+{
+    scr_mp_draw_peers();
+}
 global.menuchoice[3] = global.ever_saved;
 buffer += 1;
 if (global.is_dock)
@@ -47,7 +51,7 @@
         draw_set_color(c_white);
         ossafe_fill_rectangle(16 + xx, 16 + moveyy, 86 + xx, 70 + moveyy);
         ossafe_fill_rectangle(16 + xx, 74 + yy, 86 + xx, 147 + yy);
-        if (global.menuno == 1 || global.menuno == 5 || global.menuno == 6)
+        if (global.menuno == 1 || global.menuno == 5 || global.menuno == 6 || global.menuno == 11)
         {
             ossafe_fill_rectangle(94 + xx, 16 + yy, 266 + xx, 196 + yy);
         }
@@ -71,7 +75,7 @@
         draw_set_color(c_black);
         ossafe_fill_rectangle(19 + xx, 19 + moveyy, 83 + xx, 67 + moveyy);
         ossafe_fill_rectangle(19 + xx, 77 + yy, 83 + xx, 144 + yy);
-        if (global.menuno == 1 || global.menuno == 5 || global.menuno == 6)
+        if (global.menuno == 1 || global.menuno == 5 || global.menuno == 6 || global.menuno == 11)
         {
             ossafe_fill_rectangle(97 + xx, 19 + yy, 263 + xx, 193 + yy);
         }
@@ -148,10 +152,97 @@
                     draw_text_transformed(116 + xx, 30 + yy + (i * 16), scr_gettext("item_name_61"), xscale, 1, 0);
                 }
             }
-            draw_text(116 + xx, 170 + yy, scr_gettext("item_menu_use"));
-            draw_text(116 + xx + 48, 170 + yy, scr_gettext("item_menu_info"));
-            draw_text(116 + xx + 105, 170 + yy, scr_gettext("item_menu_drop"));
+            var _ow_mp_give = variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0;
+            if (_ow_mp_give)
+            {
+                draw_text(107 + xx, 170 + yy, scr_gettext("item_menu_use"));
+                draw_text(161 + xx, 170 + yy, scr_gettext("item_menu_info"));
+                draw_text(207 + xx, 170 + yy, scr_gettext("item_menu_drop"));
+                draw_set_color(make_color_rgb(255, 190, 80));
+                draw_text(233 + xx, 170 + yy, "VER");
+                draw_set_color(c_white);
+            }
+            else
+            {
+                draw_text(116 + xx, 170 + yy, scr_gettext("item_menu_use"));
+                draw_text(116 + xx + 48, 170 + yy, scr_gettext("item_menu_info"));
+                draw_text(116 + xx + 105, 170 + yy, scr_gettext("item_menu_drop"));
+            }
         }
+        if (global.menuno == 11)
+        {
+            if (!variable_instance_exists(id, "ow_give_sel"))
+            {
+                ow_give_sel = 0;
+            }
+            if (!variable_instance_exists(id, "ow_give_pos"))
+            {
+                ow_give_pos = 0;
+            }
+            if (!variable_instance_exists(id, "ow_give_id"))
+            {
+                ow_give_id = 0;
+            }
+            scr_setfont(fnt_small);
+            draw_set_color(make_color_rgb(255, 185, 75));
+            draw_text(106 + xx, 24 + yy, "KIME VERILSIN?");
+            scr_setfont(fnt_maintext);
+            draw_set_color(c_yellow);
+            draw_text(106 + xx, 36 + yy, global.itemname[ow_give_pos]);
+            var _gh_lbl = "";
+            var _gh_v = scr_mp_item_heal(ow_give_id);
+            var _gg_v = scr_mp_item_gear(ow_give_id);
+            if (_gg_v > 0)
+            {
+                _gh_lbl = "SILAH (+" + string(_gg_v) + " SLD)";
+            }
+            else if (_gg_v < 0)
+            {
+                _gh_lbl = "ZIRH (+" + string(abs(_gg_v)) + " SVN)";
+            }
+            else if (_gh_v > 0)
+            {
+                _gh_lbl = "IYILESTIRME (+" + string(_gh_v) + " HP)";
+            }
+            if (_gh_lbl != "")
+            {
+                scr_setfont(fnt_small);
+                draw_set_color(make_color_rgb(160, 235, 170));
+                draw_text(106 + xx, 54 + yy, _gh_lbl);
+            }
+            var _gcnt = variable_global_exists("mp_peer_cnt") ? global.mp_peer_cnt : 0;
+            var _gstep = (_gcnt >= 5) ? 21 : ((_gcnt == 4) ? 26 : 30);
+            var _gsc = (_gcnt >= 5) ? 0.78 : ((_gcnt == 4) ? 0.88 : 1);
+            for (var _gi = 0; _gi < _gcnt; _gi += 1)
+            {
+                var _gy = 68 + yy + (_gi * _gstep);
+                if (ow_give_sel == _gi)
+                {
+                    draw_sprite(spr_heartsmall, 0, 102 + xx, _gy + 3);
+                }
+                scr_setfont(fnt_maintext);
+                draw_set_color((ow_give_sel == _gi) ? c_yellow : c_white);
+                draw_text_transformed(114 + xx, _gy, global.mp_p_name[_gi], _gsc, _gsc, 0);
+                scr_setfont(fnt_small);
+                var _gsub = "HP " + string(floor(global.mp_p_hp[_gi])) + "/" + string(floor(global.mp_p_mhp[_gi]));
+                if (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1)
+                {
+                    var _bw_g = (variable_global_exists("mp_bot_wstr") && array_length_1d(global.mp_bot_wstr) > _gi) ? global.mp_bot_wstr[_gi] : 0;
+                    var _bd_g = (variable_global_exists("mp_bot_adef") && array_length_1d(global.mp_bot_adef) > _gi) ? global.mp_bot_adef[_gi] : 0;
+                    if (_bw_g > 0 || _bd_g > 0)
+                    {
+                        _gsub += (" S+" + string(_bw_g) + " D+" + string(_bd_g));
+                    }
+                }
+                draw_set_color(make_color_rgb(190, 190, 200));
+                draw_text(114 + xx, _gy + ((_gcnt >= 5) ? 11 : ((_gcnt == 4) ? 14 : 17)), _gsub);
+            }
+            scr_setfont(fnt_small);
+            draw_set_color(c_gray);
+            draw_text(106 + xx, 179 + yy, "[ONAY] VER   [IPTAL] GERI");
+            draw_set_color(c_white);
+            scr_setfont(fnt_maintext);
+        }
     }
     if (global.menuno == 3)
     {
@@ -350,20 +441,34 @@
                 ow_sv_using = ini_read_string("MultiSave", "ActiveSlot", "");
                 ossafe_ini_close();
             }
-            var _b0 = "Slot1";
-            if (ow_sv_using == "Default" || directory_exists("Default"))
+            var _ow_is_mp = (variable_global_exists("mp_mode") && global.mp_mode == 1) || (ow_sv_using != "" && string_copy(string_lower(ow_sv_using), 1, 7) == "mp_slot");
+            var _base;
+            if (_ow_is_mp)
             {
-                _b0 = "Default";
+                _base[0] = "MP_Slot1";
+                _base[1] = "MP_Slot2";
+                _base[2] = "MP_Slot3";
+                if (ow_sv_using == "")
+                {
+                    ow_sv_using = "MP_Slot1";
+                }
             }
-            if (ow_sv_using == "")
+            else
             {
-                ow_sv_using = _b0;
+                var _b0 = "Slot1";
+                if (ow_sv_using == "Default" || directory_exists("Default"))
+                {
+                    _b0 = "Default";
+                }
+                if (ow_sv_using == "")
+                {
+                    ow_sv_using = _b0;
+                }
+                _base[0] = _b0;
+                _base[1] = "Slot2";
+                _base[2] = "Slot3";
             }
             global.savename = ow_sv_using;
-            var _base;
-            _base[0] = _b0;
-            _base[1] = "Slot2";
-            _base[2] = "Slot3";
             ow_sv_count = 0;
             for (var _bi = 0; _bi < 3; _bi += 1)
             {
@@ -374,28 +479,35 @@
                 ow_sv_slots[ow_sv_count] = _base[_bi];
                 ow_sv_count += 1;
             }
-            var _ufnd = 0;
-            for (var _ui = 0; _ui < ow_sv_count; _ui += 1)
+            var _ow_u_mp = ow_sv_using != "" && string_copy(string_lower(ow_sv_using), 1, 7) == "mp_slot";
+            if (_ow_u_mp == _ow_is_mp)
             {
-                if (ow_sv_slots[_ui] == ow_sv_using)
+                var _ufnd = 0;
+                for (var _ui = 0; _ui < ow_sv_count; _ui += 1)
                 {
-                    _ufnd = 1;
-                    break;
+                    if (ow_sv_slots[_ui] == ow_sv_using)
+                    {
+                        _ufnd = 1;
+                        break;
+                    }
                 }
-            }
-            if (!_ufnd)
-            {
-                if (!directory_exists(ow_sv_using))
+                if (!_ufnd)
                 {
-                    directory_create(ow_sv_using);
+                    if (!directory_exists(ow_sv_using))
+                    {
+                        directory_create(ow_sv_using);
+                    }
+                    ow_sv_slots[ow_sv_count] = ow_sv_using;
+                    ow_sv_count += 1;
                 }
-                ow_sv_slots[ow_sv_count] = ow_sv_using;
-                ow_sv_count += 1;
             }
             var _ff = file_find_first(game_save_id + "*", 16);
             while (_ff != "")
             {
-                if (directory_exists(_ff) && _ff != "screenshots" && _ff != "." && _ff != "..")
+                var _ffl = string_lower(_ff);
+                var _skip_sys = _ffl == "." || _ffl == ".." || _ffl == "screenshots" || _ffl == "skins" || _ffl == "souls" || _ffl == "base" || _ffl == "_mp_cache";
+                var _ff_is_mp = string_copy(_ffl, 1, 7) == "mp_slot";
+                if (!_skip_sys && directory_exists(_ff) && _ff_is_mp == _ow_is_mp)
                 {
                     var _dup = 0;
                     for (var _di = 0; _di < ow_sv_count; _di += 1)
@@ -478,10 +590,10 @@
         }
         else
         {
-            var _sup = keyboard_check_pressed(vk_up) || (global.key_up != 87 && global.key_down != 87 && global.key_left != 87 && global.key_right != 87 && keyboard_check_pressed(ord("W")));
-            var _sdn = keyboard_check_pressed(vk_down) || (global.key_up != 83 && global.key_down != 83 && global.key_left != 83 && global.key_right != 83 && keyboard_check_pressed(ord("S")));
-            var _slt = keyboard_check_pressed(vk_left) || (global.key_up != 65 && global.key_down != 65 && global.key_left != 65 && global.key_right != 65 && keyboard_check_pressed(ord("A")));
-            var _srt = keyboard_check_pressed(vk_right) || (global.key_up != 68 && global.key_down != 68 && global.key_left != 68 && global.key_right != 68 && keyboard_check_pressed(ord("D")));
+            var _sup = keyboard_check_pressed(vk_up) || (global.key_up != 87 && global.key_down != 87 && global.key_left != 87 && global.key_right != 87 && global.key_confirm != 87 && global.key_cancel != 87 && global.key_menu != 87 && keyboard_check_pressed(ord("W")));
+            var _sdn = keyboard_check_pressed(vk_down) || (global.key_up != 83 && global.key_down != 83 && global.key_left != 83 && global.key_right != 83 && global.key_confirm != 83 && global.key_cancel != 83 && global.key_menu != 83 && keyboard_check_pressed(ord("S")));
+            var _slt = keyboard_check_pressed(vk_left) || (global.key_up != 65 && global.key_down != 65 && global.key_left != 65 && global.key_right != 65 && global.key_confirm != 65 && global.key_cancel != 65 && global.key_menu != 65 && keyboard_check_pressed(ord("A")));
+            var _srt = keyboard_check_pressed(vk_right) || (global.key_up != 68 && global.key_down != 68 && global.key_left != 68 && global.key_right != 68 && global.key_confirm != 68 && global.key_cancel != 68 && global.key_menu != 68 && keyboard_check_pressed(ord("D")));
             var _sok = control_check_pressed(0) || keyboard_check_pressed(vk_enter);
             var _sbk = control_check_pressed(1) || keyboard_check_pressed(vk_escape);
             if (ow_sv_mode == 2)
@@ -684,12 +796,14 @@
                     }
                     else if (ow_sv_btn == 0)
                     {
+                        var _is_mp_new = (variable_global_exists("mp_mode") && global.mp_mode == 1) || (variable_global_exists("savename") && string_copy(string_lower(string(global.savename)), 1, 7) == "mp_slot");
+                        var _spfx = _is_mp_new ? "MP_Slot" : "Slot";
                         var _nn = ow_sv_count + 1;
-                        var _cand = "Slot" + string(_nn);
+                        var _cand = _spfx + string(_nn);
                         while (directory_exists(_cand))
                         {
                             _nn += 1;
-                            _cand = "Slot" + string(_nn);
+                            _cand = _spfx + string(_nn);
                         }
                         directory_create(_cand);
                         ow_sv_sel = ow_sv_count;
@@ -721,16 +835,17 @@
         }
         if (global.menuno == 4)
         {
+            var _is_mp_save = (variable_global_exists("mp_mode") && global.mp_mode == 1) || (variable_global_exists("savename") && string_copy(string_lower(string(global.savename)), 1, 7) == "mp_slot");
             draw_set_alpha(1);
             draw_set_halign(fa_left);
             draw_set_valign(fa_top);
-            draw_set_color(c_white);
+            draw_set_color(_is_mp_save ? make_color_rgb(255, 155, 50) : c_white);
             ossafe_fill_rectangle(16 + _vx, 12 + _vy, 304 + _vx, 228 + _vy);
-            draw_set_color(c_black);
+            draw_set_color(_is_mp_save ? make_color_rgb(18, 9, 4) : c_black);
             ossafe_fill_rectangle(19 + _vx, 15 + _vy, 301 + _vx, 225 + _vy);
             scr_setfont(fnt_maintext);
-            draw_set_color((ow_sv_mode == 2) ? c_yellow : c_white);
-            scr_drawtext_centered(160 + _vx, 18 + _vy, (ow_sv_mode == 2) ? scr_gettext("save_menu_saved") : "KAYDET");
+            draw_set_color((ow_sv_mode == 2) ? c_yellow : (_is_mp_save ? make_color_rgb(255, 155, 45) : c_white));
+            scr_drawtext_centered(160 + _vx, 18 + _vy, (ow_sv_mode == 2) ? scr_gettext("save_menu_saved") : (_is_mp_save ? "ÇOK OYUNCULU KAYIT" : "KAYDET"));
             scr_setfont(fnt_small);
             draw_set_color(c_gray);
             draw_set_halign(fa_right);
@@ -750,12 +865,12 @@
                 var _is_sel = ow_sv_area == 0 && ow_sv_sel == _idx;
                 var _is_act = ow_sv_slots[_idx] == ow_sv_using;
                 var _is_just_saved = ow_sv_mode == 2 && _idx == ow_sv_sel;
-                draw_set_color(make_color_rgb(12, 14, 28));
+                draw_set_color(_is_mp_save ? make_color_rgb(32, 16, 8) : make_color_rgb(12, 14, 28));
                 draw_rectangle(_cx1, _cy, _cx2, _cy2, false);
-                var _bcol = make_color_rgb(100, 110, 140);
+                var _bcol = _is_mp_save ? make_color_rgb(155, 92, 42) : make_color_rgb(100, 110, 140);
                 if (_is_act)
                 {
-                    _bcol = make_color_rgb(140, 210, 255);
+                    _bcol = _is_mp_save ? make_color_rgb(255, 165, 55) : make_color_rgb(140, 210, 255);
                 }
                 if (_is_sel || _is_just_saved)
                 {
@@ -799,13 +914,13 @@
                     draw_set_color(_is_sel ? c_yellow : c_gray);
                     draw_text(_cx1 + 7, _cy + 5, _num + "[ BOŞ ]");
                     scr_setfont(fnt_small);
-                    draw_set_color(make_color_rgb(120, 125, 150));
+                    draw_set_color(_is_mp_save ? make_color_rgb(150, 105, 72) : make_color_rgb(120, 125, 150));
                     draw_text(_cx1 + 9, _cy + 25, "BU SLOTA KAYDETMEK ICIN SEC");
                 }
                 if (_is_act)
                 {
                     scr_setfont(fnt_small);
-                    draw_set_color(_is_just_saved ? c_yellow : c_aqua);
+                    draw_set_color(_is_just_saved ? c_yellow : (_is_mp_save ? make_color_rgb(255, 185, 65) : c_aqua));
                     draw_set_halign(fa_right);
                     draw_text(_cx2 - 6, _cy + 27, "[AKTIF]");
                     draw_set_halign(fa_left);
@@ -852,8 +967,19 @@
             }
             else
             {
-                var _skc = variable_global_exists("key_confirm") ? scr_keyname(global.key_confirm) : "Z";
-                var _skx = variable_global_exists("key_cancel") ? scr_keyname(global.key_cancel) : "X";
+                var _skc = "Z";
+                var _skx = "X";
+                if (variable_global_exists("using_gamepad") && global.using_gamepad == 1)
+                {
+                    var _sgi = variable_global_exists("gp_active_id") ? global.gp_active_id : -1;
+                    _skc = (_sgi >= 0 && variable_global_exists("gp_btn0")) ? scr_gpname(global.gp_btn0) : ("TUS " + string(global.button0));
+                    _skx = (_sgi >= 0 && variable_global_exists("gp_btn1")) ? scr_gpname(global.gp_btn1) : ("TUS " + string(global.button1));
+                }
+                else if (variable_global_exists("key_confirm"))
+                {
+                    _skc = scr_keyname(global.key_confirm);
+                    _skx = scr_keyname(global.key_cancel);
+                }
                 draw_set_color(c_gray);
                 if (ow_sv_mode == 2)
                 {
@@ -957,10 +1083,10 @@
         }
         else
         {
-            var _cup = keyboard_check_pressed(vk_up) || (global.key_up != 87 && global.key_down != 87 && global.key_left != 87 && global.key_right != 87 && keyboard_check_pressed(ord("W")));
-            var _cdn = keyboard_check_pressed(vk_down) || (global.key_up != 83 && global.key_down != 83 && global.key_left != 83 && global.key_right != 83 && keyboard_check_pressed(ord("S")));
-            var _clt = keyboard_check_pressed(vk_left) || (global.key_up != 65 && global.key_down != 65 && global.key_left != 65 && global.key_right != 65 && keyboard_check_pressed(ord("A")));
-            var _crt = keyboard_check_pressed(vk_right) || (global.key_up != 68 && global.key_down != 68 && global.key_left != 68 && global.key_right != 68 && keyboard_check_pressed(ord("D")));
+            var _cup = keyboard_check_pressed(vk_up) || (global.key_up != 87 && global.key_down != 87 && global.key_left != 87 && global.key_right != 87 && global.key_confirm != 87 && global.key_cancel != 87 && global.key_menu != 87 && keyboard_check_pressed(ord("W")));
+            var _cdn = keyboard_check_pressed(vk_down) || (global.key_up != 83 && global.key_down != 83 && global.key_left != 83 && global.key_right != 83 && global.key_confirm != 83 && global.key_cancel != 83 && global.key_menu != 83 && keyboard_check_pressed(ord("S")));
+            var _clt = keyboard_check_pressed(vk_left) || (global.key_up != 65 && global.key_down != 65 && global.key_left != 65 && global.key_right != 65 && global.key_confirm != 65 && global.key_cancel != 65 && global.key_menu != 65 && keyboard_check_pressed(ord("A")));
+            var _crt = keyboard_check_pressed(vk_right) || (global.key_up != 68 && global.key_down != 68 && global.key_left != 68 && global.key_right != 68 && global.key_confirm != 68 && global.key_cancel != 68 && global.key_menu != 68 && keyboard_check_pressed(ord("D")));
             var _cok = control_check_pressed(0);
             var _cbk = control_check_pressed(1) || control_check_pressed(2) || keyboard_check_pressed(vk_escape);
             if (ow_cfg_confirm == 1)
@@ -999,17 +1125,24 @@
             }
             else
             {
+                var _ow_mp_inv = variable_global_exists("mp_state") && global.mp_state == 3;
+                var _ow_cfg_n = _ow_mp_inv ? 10 : 8;
+                var _ow_back_i = _ow_mp_inv ? 9 : 7;
+                if (ow_cfg_sel >= _ow_cfg_n)
+                {
+                    ow_cfg_sel = _ow_cfg_n - 1;
+                }
                 if (_cup)
                 {
-                    ow_cfg_sel = (ow_cfg_sel + 7) % 8;
+                    ow_cfg_sel = ((ow_cfg_sel - 1) + _ow_cfg_n) % _ow_cfg_n;
                     snd_play(snd_squeak);
                 }
                 if (_cdn)
                 {
-                    ow_cfg_sel = (ow_cfg_sel + 1) % 8;
+                    ow_cfg_sel = (ow_cfg_sel + 1) % _ow_cfg_n;
                     snd_play(snd_squeak);
                 }
-                if (_cbk || (_cok && ow_cfg_sel == 7))
+                if (_cbk || (_cok && ow_cfg_sel == _ow_back_i))
                 {
                     ossafe_ini_open("config.ini");
                     ini_write_real("Audio", "music", global.music_vol);
@@ -1049,19 +1182,7 @@
                             global.music_vol = 1;
                         }
                     }
-                    if (variable_global_exists("mus_base_vol"))
-                    {
-                        var _mk = ds_map_find_first(global.mus_base_vol);
-                        var _msz = ds_map_size(global.mus_base_vol);
-                        for (var _mi = 0; _mi < _msz; _mi++)
-                        {
-                            if (audio_exists(_mk))
-                            {
-                                audio_sound_gain(_mk, ds_map_find_value(global.mus_base_vol, _mk) * global.music_vol, 0);
-                            }
-                            _mk = ds_map_find_next(global.mus_base_vol, _mk);
-                        }
-                    }
+                    scr_audio_apply_vol();
                     snd_play(snd_squeak);
                 }
                 else if (ow_cfg_sel == 1 && (_clt || _crt || _cok))
@@ -1085,6 +1206,7 @@
                             global.sfx_vol = 1;
                         }
                     }
+                    scr_audio_apply_vol();
                     snd_play(snd_select);
                 }
                 else if (ow_cfg_sel == 2 && (_clt || _crt || _cok))
@@ -1147,8 +1269,71 @@
                     }
                     snd_play(snd_squeak);
                 }
-                else if (ow_cfg_sel == 6 && _cok)
+                else if (_ow_mp_inv && ow_cfg_sel == 6 && _cok)
                 {
+                    if (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1)
+                    {
+                        global.mp_bot_cnt = 0;
+                        global.mp_bot_active = 0;
+                        global.mp_toast = "MP Test Botu kapatildi!";
+                        global.mp_toast_t = 120;
+                    }
+                    else if (variable_global_exists("mp_dll_ready") && global.mp_dll_ready == 1 && global.mp_steam_ok == 1)
+                    {
+                        external_call(global.mp_fn_open_invite);
+                        global.mp_toast = "Steam davet ekrani acildi!";
+                        global.mp_toast_t = 120;
+                    }
+                    snd_play(snd_select);
+                }
+                else if (_ow_mp_inv && ow_cfg_sel == 7 && _cok)
+                {
+                    var _ow_wi = -1;
+                    for (var _owi = 0; _owi < global.mp_peer_cnt; _owi += 1)
+                    {
+                        var _owrm = global.mp_p_room[_owi];
+                        if (_owrm >= 0 && _owrm != 306 && _owrm != 3 && _owrm != 288 && _owrm != 336 && global.mp_p_btl[_owi] == 0)
+                        {
+                            _ow_wi = _owi;
+                            break;
+                        }
+                    }
+                    if (_ow_wi >= 0)
+                    {
+                        global.mp_warp_room = global.mp_p_room[_ow_wi];
+                        global.mp_warp_x = global.mp_p_x[_ow_wi];
+                        global.mp_warp_y = global.mp_p_y[_ow_wi];
+                        global.mp_warp_pending = 1;
+                        global.menuno = 0;
+                        control_clear(0);
+                        control_clear(1);
+                        control_clear(2);
+                        snd_play(snd_select);
+                        if (room == global.mp_warp_room && instance_exists(obj_mainchara))
+                        {
+                            obj_mainchara.x = global.mp_warp_x;
+                            obj_mainchara.y = global.mp_warp_y;
+                            global.interact = 0;
+                            global.mp_warp_pending = 0;
+                            global.mp_toast = "Arkadasinin yanina isinlandin!";
+                            global.mp_toast_t = 120;
+                        }
+                        else
+                        {
+                            room_persistent = false;
+                            room_goto(global.mp_warp_room);
+                        }
+                        exit;
+                    }
+                    else
+                    {
+                        global.mp_toast = "Arkadasin su an haritada degil!";
+                        global.mp_toast_t = 120;
+                        snd_play(snd_squeak);
+                    }
+                }
+                else if (ow_cfg_sel == (_ow_mp_inv ? 8 : 6) && _cok)
+                {
                     ow_cfg_confirm = 1;
                     ow_cfg_c_sel = 0;
                     snd_play(snd_select);
@@ -1159,12 +1344,14 @@
                 ow_cfg_buf = 5;
             }
         }
+        var _ow_mp_d = variable_global_exists("mp_state") && global.mp_state == 3;
+        var _ow_cn_d = _ow_mp_d ? 10 : 8;
         scr_setfont(fnt_maintext);
         draw_set_halign(fa_left);
         draw_set_valign(fa_top);
         draw_set_color(c_yellow);
         scr_drawtext_centered(199 + xx, 24 + yy, "AYARLAR");
-        var _ow_mv = variable_global_exists("mod_version") ? global.mod_version : "v1.5";
+        var _ow_mv = variable_global_exists("mod_version") ? global.mod_version : "v3.0";
         scr_setfont(fnt_small);
         draw_set_halign(fa_right);
         draw_set_color(c_gray);
@@ -1193,8 +1380,18 @@
         _clbl[3] = "Tam Ekran";
         _clbl[4] = "Hızlı Yazı";
         _clbl[5] = "Kenarlık";
-        _clbl[6] = "Ana Menüye Dön";
-        _clbl[7] = "Geri";
+        if (_ow_mp_d)
+        {
+            _clbl[6] = (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1) ? "Test Botu Kapat" : "Steam Davet";
+            _clbl[7] = "Arkadaşa Işınlan";
+            _clbl[8] = "Ana Menüye Dön";
+            _clbl[9] = "Geri";
+        }
+        else
+        {
+            _clbl[6] = "Ana Menüye Dön";
+            _clbl[7] = "Geri";
+        }
         var _cval;
         _cval[0] = "%" + string(round(global.music_vol * 100));
         _cval[1] = "%" + string(round(global.sfx_vol * 100));
@@ -1204,10 +1401,13 @@
         _cval[5] = _bd_lbl;
         _cval[6] = "";
         _cval[7] = "";
-        for (var _ci = 0; _ci < 8; _ci++)
+        _cval[8] = "";
+        _cval[9] = "";
+        var _csp_d = _ow_mp_d ? 15 : 19;
+        for (var _ci = 0; _ci < _ow_cn_d; _ci++)
         {
-            var _ry = 46 + yy + (_ci * 19);
-            if (_ci >= 6)
+            var _ry = 44 + yy + (_ci * _csp_d);
+            if (!_ow_mp_d && _ci >= 6)
             {
                 _ry += 4;
             }
@@ -1216,6 +1416,14 @@
                 draw_set_color(c_yellow);
                 draw_sprite(spr_heartsmall, 0, 104 + xx, _ry + 4);
             }
+            else if (_ow_mp_d && _ci == 6)
+            {
+                draw_set_color(make_color_rgb(255, 175, 65));
+            }
+            else if (_ow_mp_d && _ci == 7)
+            {
+                draw_set_color(c_lime);
+            }
             else
             {
                 draw_set_color(c_white);
@@ -1275,8 +1483,14 @@
         var _ow_kr = "SAG";
         var _ow_kc = "Z";
         var _ow_kx = "X";
-        if (variable_global_exists("key_left"))
+        if (variable_global_exists("using_gamepad") && global.using_gamepad == 1)
         {
+            var _ogi = variable_global_exists("gp_active_id") ? global.gp_active_id : -1;
+            _ow_kc = (_ogi >= 0 && variable_global_exists("gp_btn0")) ? scr_gpname(global.gp_btn0) : ("TUS " + string(global.button0));
+            _ow_kx = (_ogi >= 0 && variable_global_exists("gp_btn1")) ? scr_gpname(global.gp_btn1) : ("TUS " + string(global.button1));
+        }
+        else if (variable_global_exists("key_left"))
+        {
             _ow_kl = scr_keyname(global.key_left);
             _ow_kr = scr_keyname(global.key_right);
             _ow_kc = scr_keyname(global.key_confirm);
@@ -1332,23 +1546,130 @@
         {
             heart_y -= 1;
         }
-        if (global.menucoord[5] == 0)
-        {
-            draw_sprite(spr_heartsmall, 0, 104 + xx + (45 * global.menucoord[5]), heart_y + yy);
-        }
-        if (global.menucoord[5] == 1)
+        var _ow_mp_h = variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0;
+        if (_ow_mp_h)
         {
-            draw_sprite(spr_heartsmall, 0, 104 + xx + ((45 * global.menucoord[5]) + 3), heart_y + yy);
+            if (global.menucoord[5] == 0)
+            {
+                draw_sprite(spr_heartsmall, 0, 98 + xx, heart_y + yy);
+            }
+            if (global.menucoord[5] == 1)
+            {
+                draw_sprite(spr_heartsmall, 0, 152 + xx, heart_y + yy);
+            }
+            if (global.menucoord[5] == 2)
+            {
+                draw_sprite(spr_heartsmall, 0, 198 + xx, heart_y + yy);
+            }
+            if (global.menucoord[5] == 3)
+            {
+                draw_sprite(spr_heartsmall, 0, 224 + xx, heart_y + yy);
+            }
         }
-        if (global.menucoord[5] == 2)
+        else
         {
-            draw_sprite(spr_heartsmall, 0, 104 + xx + ((45 * global.menucoord[5]) + 15), heart_y + yy);
+            if (global.menucoord[5] == 0)
+            {
+                draw_sprite(spr_heartsmall, 0, 104 + xx + (45 * global.menucoord[5]), heart_y + yy);
+            }
+            if (global.menucoord[5] == 1)
+            {
+                draw_sprite(spr_heartsmall, 0, 104 + xx + ((45 * global.menucoord[5]) + 3), heart_y + yy);
+            }
+            if (global.menucoord[5] == 2)
+            {
+                draw_sprite(spr_heartsmall, 0, 104 + xx + ((45 * global.menucoord[5]) + 15), heart_y + yy);
+            }
         }
     }
     if (control_check_pressed(0))
     {
-        if (global.menuno == 5)
+        if (global.menuno == 11)
         {
+            var _gcnt2 = variable_global_exists("mp_peer_cnt") ? global.mp_peer_cnt : 0;
+            if (_gcnt2 > 0 && ow_give_id > 0)
+            {
+                var _ti = clamp(ow_give_sel, 0, _gcnt2 - 1);
+                var _gid = ow_give_id;
+                var _gpos = ow_give_pos;
+                var _gnm = string_replace_all(global.itemname[_gpos], "|", " ");
+                var _gh2 = scr_mp_item_heal(_gid);
+                var _gg2 = scr_mp_item_gear(_gid);
+                if (_gh2 > 0)
+                {
+                    trophy_unlock("coop_heal");
+                }
+                if (_gg2 != 0)
+                {
+                    trophy_unlock("coop_gear");
+                }
+                script_execute(scr_itemshift, _gpos, 0);
+                script_execute(scr_itemname);
+                if (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1)
+                {
+                    if (_gh2 > 0)
+                    {
+                        global.mp_p_hp[_ti] = min(global.mp_p_mhp[_ti], global.mp_p_hp[_ti] + _gh2);
+                        global.mp_bot_hp_val[_ti] = global.mp_p_hp[_ti];
+                        snd_play(snd_heal_c);
+                        global.mp_toast = global.mp_p_name[_ti] + " " + _gnm + " yedi! (+" + string(_gh2) + " HP)";
+                    }
+                    else if (_gg2 > 0)
+                    {
+                        global.mp_bot_wstr[_ti] = _gg2;
+                        snd_play(snd_item);
+                        global.mp_toast = global.mp_p_name[_ti] + " " + _gnm + " kusandi! (+" + string(_gg2) + " SLD)";
+                    }
+                    else if (_gg2 < 0)
+                    {
+                        global.mp_bot_adef[_ti] = abs(_gg2);
+                        snd_play(snd_item);
+                        global.mp_toast = global.mp_p_name[_ti] + " " + _gnm + " kusandi! (+" + string(abs(_gg2)) + " SVN)";
+                    }
+                    else
+                    {
+                        snd_play(snd_item);
+                        global.mp_toast = global.mp_p_name[_ti] + " oyuncusuna " + _gnm + " verdin!";
+                    }
+                    global.mp_toast_t = 150;
+                }
+                else
+                {
+                    if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+                    {
+                        external_call(global.mp_fn_send_event, "COOP_GIVE_ITEM|" + global.mp_p_sid[_ti] + "|" + string(_gid) + "|" + _gnm);
+                    }
+                    if (_gh2 > 0)
+                    {
+                        snd_play(snd_heal_c);
+                    }
+                    else
+                    {
+                        snd_play(snd_item);
+                    }
+                    global.mp_toast = global.mp_p_name[_ti] + " oyuncusuna " + _gnm + " verdin!";
+                    global.mp_toast_t = 150;
+                }
+                if (global.item[0] == 0)
+                {
+                    global.menuno = 0;
+                }
+                else
+                {
+                    while (global.menucoord[1] > 0 && global.item[global.menucoord[1]] == 0)
+                    {
+                        global.menucoord[1] -= 1;
+                    }
+                    global.menuno = 1;
+                }
+            }
+            else
+            {
+                global.menuno = 1;
+            }
+        }
+        else if (global.menuno == 5)
+        {
             if (global.menucoord[5] == 0)
             {
                 global.menuno = 9;
@@ -1415,6 +1736,23 @@
                     script_execute(scr_itemshift, global.menucoord[1], 0);
                 }
             }
+            if (global.menucoord[5] == 3)
+            {
+                var _chk_id = global.item[global.menucoord[1]];
+                if (_chk_id == 54 || _chk_id == 56 || _chk_id == 57)
+                {
+                    snd_play(snd_squeak);
+                    global.mp_toast = "Bu onemli esya verilemez!";
+                    global.mp_toast_t = 120;
+                }
+                else if (variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0 && _chk_id > 0)
+                {
+                    ow_give_pos = global.menucoord[1];
+                    ow_give_id = _chk_id;
+                    ow_give_sel = 0;
+                    global.menuno = 11;
+                }
+            }
         }
         if (global.menuno == 3)
         {
@@ -1449,12 +1787,12 @@
                 script_execute(scr_writetext, 18, "x", 0, 0);
             }
         }
-        if (global.menuno == 1)
+        if (global.menuno == 1 && currentmenu != 11)
         {
             global.menuno = 5;
             global.menucoord[5] = 0;
         }
-        if (global.menuno == 0)
+        if (global.menuno == 0 && currentmenu != 11)
         {
             if (global.menucoord[0] == 666)
             {
@@ -1539,6 +1877,12 @@
                 global.menucoord[7] -= 1;
             }
         }
+        if (global.menuno == 11)
+        {
+            var _gm_u = max(1, variable_global_exists("mp_peer_cnt") ? global.mp_peer_cnt : 1);
+            ow_give_sel = ((ow_give_sel - 1) + _gm_u) % _gm_u;
+            snd_play(snd_squeak);
+        }
     }
     if (keyboard_check_pressed(vk_down))
     {
@@ -1604,6 +1948,12 @@
                 }
             }
         }
+        if (global.menuno == 11)
+        {
+            var _gm_d = max(1, variable_global_exists("mp_peer_cnt") ? global.mp_peer_cnt : 1);
+            ow_give_sel = (ow_give_sel + 1) % _gm_d;
+            snd_play(snd_squeak);
+        }
     }
     if (control_check_pressed(1) && buffer >= 0)
     {
@@ -1617,16 +1967,22 @@
         {
             global.menuno = 0;
         }
-        if (global.menuno == 5)
+        else if (global.menuno == 5)
         {
             global.menuno = 1;
         }
+        else if (global.menuno == 11)
+        {
+            global.menuno = 5;
+            snd_play(snd_squeak);
+        }
     }
     if (keyboard_check_pressed(vk_right))
     {
         if (global.menuno == 5)
         {
-            if (global.menucoord[5] != 2)
+            var _m5_max = (variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0) ? 3 : 2;
+            if (global.menucoord[5] < _m5_max)
             {
                 global.menucoord[5] += 1;
             }
```

### ~ `gml_Object_obj_paino_Draw_0` (changed)
```diff
--- vanilla/gml_Object_obj_paino_Draw_0
+++ modded/gml_Object_obj_paino_Draw_0
@@ -147,13 +147,66 @@
     }
     draw_set_color(c_lime);
     scr_setfont(fnt_maintext);
-    draw_text(120, 60, "X - Çık");
+    var _gp_on_old = variable_global_exists("using_gamepad") && global.using_gamepad == 1;
+    var _custom_x_old = variable_global_exists("key_cancel") && global.key_cancel != 88;
+    if (_gp_on_old || _custom_x_old)
+    {
+        var _kx_old = "X";
+        if (_gp_on_old)
+        {
+            var _gp_id_old = variable_global_exists("gp_active_id") ? global.gp_active_id : -1;
+            _kx_old = (_gp_id_old >= 0 && variable_global_exists("gp_btn1")) ? scr_gpname(global.gp_btn1) : ("TUŞ " + string(global.button1));
+        }
+        else
+        {
+            _kx_old = scr_keyname(global.key_cancel);
+        }
+        draw_text(105, 60, "[" + _kx_old + "] - Çık");
+    }
+    else
+    {
+        draw_text(120, 60, "X - Çık");
+    }
 }
 if (oldmode != 1)
 {
     if (global.osflavor <= 2)
     {
-        draw_sprite(scr_getsprite(spr_pxquit), 1, 44, 27);
+        var _gp_on = variable_global_exists("using_gamepad") && global.using_gamepad == 1;
+        var _custom_x = variable_global_exists("key_cancel") && global.key_cancel != 88;
+        if (_gp_on || _custom_x)
+        {
+            var _kx = "X";
+            if (_gp_on)
+            {
+                var _gp_id = variable_global_exists("gp_active_id") ? global.gp_active_id : -1;
+                _kx = (_gp_id >= 0 && variable_global_exists("gp_btn1")) ? scr_gpname(global.gp_btn1) : ("TUŞ " + string(global.button1));
+            }
+            else
+            {
+                _kx = scr_keyname(global.key_cancel);
+            }
+            var _old_col = draw_get_color();
+            draw_set_font(fnt_small);
+            draw_set_color(make_color_rgb(0, 175, 225));
+            draw_set_halign(fa_center);
+            var _line = "[" + _kx + "] - ÇIK";
+            if (string_width(_line) <= 66)
+            {
+                draw_text(74, 33, _line);
+            }
+            else
+            {
+                draw_text(74, 28, "[" + _kx + "]");
+                draw_text(74, 37, "ÇIKIŞ");
+            }
+            draw_set_halign(fa_left);
+            draw_set_color(_old_col);
+        }
+        else
+        {
+            draw_sprite(scr_getsprite(spr_pxquit), 1, 44, 27);
+        }
     }
     if (num == 0)
     {
```

### ~ `gml_Object_obj_papdate_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_papdate_Step_0
+++ modded/gml_Object_obj_papdate_Step_0
@@ -77,7 +77,7 @@
     global.msg[1] = scr_gettext("obj_papdate_201");
     global.msg[2] = scr_gettext("obj_papdate_202");
     global.msg[3] = scr_gettext("obj_papdate_203");
-    if (global.osflavor <= 2)
+    if (global.osflavor <= 2 && !(variable_global_exists("using_gamepad") && global.using_gamepad == 1))
     {
         if (global.flag[66] == 1)
         {
```

### ~ `gml_Object_obj_piano_Draw_0` (changed)
```diff
--- vanilla/gml_Object_obj_piano_Draw_0
+++ modded/gml_Object_obj_piano_Draw_0
@@ -1,7 +1,41 @@
 draw_sprite(sprite_index, image_index, x, y);
 if (global.osflavor <= 2)
 {
-    draw_sprite(scr_getsprite(spr_pxquit), 0, 44, 27);
+    var _gp_on = variable_global_exists("using_gamepad") && global.using_gamepad == 1;
+    var _custom_x = variable_global_exists("key_cancel") && global.key_cancel != 88;
+    if (_gp_on || _custom_x)
+    {
+        var _kx = "X";
+        if (_gp_on)
+        {
+            var _gp_id = variable_global_exists("gp_active_id") ? global.gp_active_id : -1;
+            _kx = (_gp_id >= 0 && variable_global_exists("gp_btn1")) ? scr_gpname(global.gp_btn1) : ("TUŞ " + string(global.button1));
+        }
+        else
+        {
+            _kx = scr_keyname(global.key_cancel);
+        }
+        var _old_col = draw_get_color();
+        draw_set_font(fnt_small);
+        draw_set_color(make_color_rgb(76, 68, 148));
+        draw_set_halign(fa_center);
+        var _line = "[" + _kx + "] - ÇIK";
+        if (string_width(_line) <= 66)
+        {
+            draw_text(74, 33, _line);
+        }
+        else
+        {
+            draw_text(74, 28, "[" + _kx + "]");
+            draw_text(74, 37, "ÇIKIŞ");
+        }
+        draw_set_halign(fa_left);
+        draw_set_color(_old_col);
+    }
+    else
+    {
+        draw_sprite(scr_getsprite(spr_pxquit), 0, 44, 27);
+    }
 }
 draw_sprite(spr_neutralpbutton, 0, 43, 58);
 draw_sprite(spr_leftpbutton, 0, 54, 58);
```

### ~ `gml_Object_obj_plusbomb_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_plusbomb_Step_0
+++ modded/gml_Object_obj_plusbomb_Step_0
@@ -35,7 +35,10 @@
     if (shot == 0)
     {
         playdo = 1;
+        var _svb = variable_global_exists("sfx_vol") ? global.sfx_vol : 1;
+        audio_sound_gain(snd_mtt_prebomb, _svb, 0);
         myloop = audio_play_sound(snd_mtt_prebomb, 40, true);
+        audio_sound_gain(myloop, _svb, 0);
         shot = 1;
     }
 }
```

### ~ `gml_Object_obj_pressZ_Draw_0` (changed)
```diff
--- vanilla/gml_Object_obj_pressZ_Draw_0
+++ modded/gml_Object_obj_pressZ_Draw_0
@@ -9,5 +9,47 @@
 }
 else
 {
-    draw_sprite(spr_pressz_z, 0, x, y);
+    var _gp_on = variable_global_exists("using_gamepad") && global.using_gamepad == 1;
+    var _custom_z = variable_global_exists("key_confirm") && global.key_confirm != 90;
+    if (_gp_on || _custom_z)
+    {
+        var _lbl = "Z";
+        if (_gp_on)
+        {
+            var _gp_id = variable_global_exists("gp_active_id") ? global.gp_active_id : -1;
+            _lbl = (_gp_id >= 0 && variable_global_exists("gp_btn0")) ? scr_gpname(global.gp_btn0) : ("TUŞ " + string(global.button0));
+        }
+        else
+        {
+            _lbl = scr_keyname(global.key_confirm);
+        }
+        var _old_col = draw_get_color();
+        var _txt = _lbl;
+        var _ty = y + 2;
+        if (string_length(_lbl) <= 2)
+        {
+            draw_set_font(fnt_main);
+            _ty = y - 2;
+        }
+        else
+        {
+            draw_set_font(fnt_maintext);
+            _txt = "[" + _lbl + "]";
+            _ty = y + 3;
+        }
+        draw_set_halign(fa_center);
+        draw_set_color(c_black);
+        draw_text(x + 1, _ty, _txt);
+        draw_text(x + 3, _ty, _txt);
+        draw_text(x + 2, _ty - 1, _txt);
+        draw_text(x + 2, _ty + 1, _txt);
+        draw_set_color(c_lime);
+        draw_text(x + 2, _ty, _txt);
+        draw_set_halign(fa_left);
+        draw_set_color(_old_col);
+    }
+    else
+    {
+        draw_sprite(spr_pressz_z, 0, x, y);
+    }
 }
```

### ~ `gml_Object_obj_purpledude_Step_1` (changed)
```diff
--- vanilla/gml_Object_obj_purpledude_Step_1
+++ modded/gml_Object_obj_purpledude_Step_1
@@ -3,7 +3,7 @@
 {
     global.interact = 1;
     con = 2;
-    alarm[4] = 20;
+    alarm[4] = 20 * global.fps_scale;
 }
 if (con == 2)
 {
@@ -12,7 +12,7 @@
 if (con == 3)
 {
     global.phasing = 1;
-    obj_mainchara.vspeed = 3;
+    obj_mainchara.vspeed = 3 / global.fps_scale;
     con = 4;
 }
 if (con == 4)
@@ -21,28 +21,28 @@
     {
         obj_mainchara.vspeed = 0;
         con = 5;
-        alarm[4] = 20;
+        alarm[4] = 20 * global.fps_scale;
     }
 }
 if (con == 6)
 {
     pil = instance_create(x + 10, y + 20, obj_waterpillar);
     con = 7;
-    alarm[4] = 3;
+    alarm[4] = 3 * global.fps_scale;
 }
 if (con == 8)
 {
     visible = false;
     obj_mainchara.visible = false;
     con = 9;
-    alarm[4] = 30;
+    alarm[4] = 30 * global.fps_scale;
 }
 if (con == 10)
 {
     instance_create(0, 0, obj_unfader);
     con = 11;
     global.entrance = 24;
-    alarm[4] = 10;
+    alarm[4] = 10 * global.fps_scale;
 }
 if (con == 12)
 {
@@ -60,7 +60,7 @@
 if (con == 20)
 {
     con = 21;
-    alarm[4] = 20;
+    alarm[4] = 20 * global.fps_scale;
 }
 if (con == 21)
 {
@@ -74,22 +74,22 @@
 {
     pil = instance_create(x + 10, y + 20, obj_waterpillar);
     con = 23;
-    alarm[4] = 3;
+    alarm[4] = 3 * global.fps_scale;
 }
 if (con == 24)
 {
     obj_mainchara.visible = true;
     visible = true;
     con = 25;
-    alarm[4] = 20;
+    alarm[4] = 20 * global.fps_scale;
 }
 if (con == 26)
 {
     global.phasing = 1;
-    obj_mainchara.image_speed = 0.25;
+    obj_mainchara.image_speed = 0.25 / global.fps_scale;
     global.facing = 2;
-    obj_mainchara.vspeed = -3;
-    alarm[4] = 6;
+    obj_mainchara.vspeed = -3 / global.fps_scale;
+    alarm[4] = 6 * global.fps_scale;
     con = 27;
 }
 if (con == 28)
@@ -98,7 +98,7 @@
     global.facing = 0;
     obj_mainchara.image_speed = 0;
     con = 29;
-    alarm[4] = 20;
+    alarm[4] = 20 * global.fps_scale;
     global.phasing = 0;
 }
 if (con == 30)
```

### ~ `gml_Object_obj_rainbowbolt_realgen_Create_0` (changed)
```diff
--- vanilla/gml_Object_obj_rainbowbolt_realgen_Create_0
+++ modded/gml_Object_obj_rainbowbolt_realgen_Create_0
@@ -3,8 +3,9 @@
 i = 0;
 lithit = caster_load("music/sfx/sfx_a_lithit.ogg");
 lithit2 = 169;
-audio_sound_gain(lithit, 1, 0);
-audio_sound_gain(lithit2, 1, 0);
+var _svr = variable_global_exists("sfx_vol") ? global.sfx_vol : 1;
+audio_sound_gain(lithit, _svr, 0);
+audio_sound_gain(lithit2, _svr, 0);
 audio_sound_pitch(lithit, 1);
 audio_sound_pitch(lithit2, 1);
 er = caster_load("music/sfx/sfx_menu_error.ogg");
```

### ~ `gml_Object_obj_rainbowbolt_realgen_Other_10` (changed)
```diff
--- vanilla/gml_Object_obj_rainbowbolt_realgen_Other_10
+++ modded/gml_Object_obj_rainbowbolt_realgen_Other_10
@@ -29,9 +29,11 @@
     if (lh > 0)
     {
     }
+    var _svrb = variable_global_exists("sfx_vol") ? global.sfx_vol : 1;
+    audio_sound_gain(this_hit, 0.44 * _svrb, 0);
     jr[lh] = audio_play_sound(this_hit, 70, false);
     audio_sound_pitch(jr[lh], 0.6);
-    audio_sound_gain(jr[lh], 0.44, 0);
+    audio_sound_gain(jr[lh], 0.44 * _svrb, 0);
     with (obj_rainbowbolt_realgen)
     {
         l_buffer = 1;
```

### ~ `gml_Object_obj_redswitch_1_Alarm_0` (changed)
```diff
--- vanilla/gml_Object_obj_redswitch_1_Alarm_0
+++ modded/gml_Object_obj_redswitch_1_Alarm_0
@@ -6,10 +6,14 @@
     {
         global.flag[51] += 1;
     }
-    alarm[1] = 30;
-    alarm[2] = 30;
+    alarm[1] = 30 * global.fps_scale;
+    alarm[2] = 30 * global.fps_scale;
     snd_play(snd_noise);
     instance_create(obj_mainchara.x, obj_mainchara.y + 20, obj_cosmetichole);
+    if (variable_global_exists("mp_state") && global.mp_state == 3 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+    {
+        external_call(global.mp_fn_send_event, "FALL_HOLE|" + string(room) + "|" + string(round(obj_mainchara.x)) + "|" + string(round(obj_mainchara.y + 20)));
+    }
 }
 else
 {
```

### ~ `gml_Object_obj_redswitch_1_Alarm_1` (changed)
```diff
--- vanilla/gml_Object_obj_redswitch_1_Alarm_1
+++ modded/gml_Object_obj_redswitch_1_Alarm_1
@@ -3,11 +3,11 @@
     global.facing += 1;
     obj_solidparent.solid = 0;
     obj_readablesolid.solid = 0;
-    obj_mainchara.vspeed = 5;
+    obj_mainchara.vspeed = 5 / global.fps_scale;
     obj_mainchara.image_alpha = 0.5;
     if (global.facing > 3)
     {
         global.facing = 0;
     }
-    alarm[1] = 4;
+    alarm[1] = 4 * global.fps_scale;
 }
```

### ~ `gml_Object_obj_redswitch_1_Alarm_2` (changed)
```diff
--- vanilla/gml_Object_obj_redswitch_1_Alarm_2
+++ modded/gml_Object_obj_redswitch_1_Alarm_2
@@ -1,4 +1,4 @@
 snd_play(snd_fall2);
 global.interact = 3;
 instance_create(0, 0, obj_unfader);
-alarm[3] = 20;
+alarm[3] = 20 * global.fps_scale;
```

### ~ `gml_Object_obj_sans_prefinaldate_Alarm_2` (changed)
```diff
--- vanilla/gml_Object_obj_sans_prefinaldate_Alarm_2
+++ modded/gml_Object_obj_sans_prefinaldate_Alarm_2
@@ -1,3 +1,7 @@
+if (variable_global_exists("mp_state") && global.mp_state == 3 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+{
+    external_call(global.mp_fn_send_event, "SANS_DINNER|mtt");
+}
 global.entrance = 23;
 instance_create(0, 0, obj_persistentfader);
 room_goto(room_fire_restaurant);
```

### ~ `gml_Object_obj_sans_sentry2_Alarm_2` (changed)
```diff
--- vanilla/gml_Object_obj_sans_sentry2_Alarm_2
+++ modded/gml_Object_obj_sans_sentry2_Alarm_2
@@ -1,3 +1,7 @@
+if (variable_global_exists("mp_state") && global.mp_state == 3 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+{
+    external_call(global.mp_fn_send_event, "SANS_DINNER|grillby");
+}
 global.entrance = 23;
 instance_create(0, 0, obj_persistentfader);
 room_goto(room_tundra_grillby);
```

### ~ `gml_Object_obj_savemanager_Create_0` (changed)
```diff
--- vanilla/gml_Object_obj_savemanager_Create_0
+++ modded/gml_Object_obj_savemanager_Create_0
@@ -21,3 +21,30 @@
 dr_room[0] = 0;
 dr_unsaved[0] = 0;
 dr_first_focus = 1;
+mp_sub = 0;
+mp_top_btn = 0;
+mp_fr_sel = 0;
+mp_fr_scroll = 0;
+mp_fr_cnt = 0;
+mp_fr_need = 0;
+mp_code_in = "";
+mp_code_sel = 0;
+mp_inited = 0;
+mp_prev_state = 0;
+mp_cfg_sel = 0;
+mp_cfg_max = 6;
+mp_cfg_type = 2;
+mp_cfg_tidx = 0;
+mp_cfg_title = (variable_global_exists("mp_my_name") && global.mp_my_name != "") ? (global.mp_my_name + " Lobisi") : "";
+mp_cfg_typing = 0;
+mp_cfg_prev_title = mp_cfg_title;
+mp_lb_sel = 0;
+mp_lb_scroll = 0;
+mp_lb_cnt = 0;
+mp_lb_wait = 0;
+mp_lb_need = 0;
+mp_lb_id[0] = "";
+mp_lb_title[0] = "";
+mp_lb_host[0] = "";
+mp_lb_cur[0] = 0;
+mp_lb_max[0] = 6;
```

### ~ `gml_Object_obj_savemanager_Draw_0` (changed)
```diff
--- vanilla/gml_Object_obj_savemanager_Draw_0
+++ modded/gml_Object_obj_savemanager_Draw_0
@@ -1,3 +1,4 @@
+var _is_mp = variable_global_exists("mp_mode") && global.mp_mode == 1;
 dr_siner += (1 / global.fps_scale);
 if (dr_buf > 0)
 {
@@ -31,15 +32,24 @@
         dr_using = ini_read_string("MultiSave", "ActiveSlot", "");
         ossafe_ini_close();
     }
-    var _b0 = "Slot1";
-    if (dr_using == "Default" || directory_exists("Default"))
+    var _base;
+    if (_is_mp)
     {
-        _b0 = "Default";
+        _base[0] = "MP_Slot1";
+        _base[1] = "MP_Slot2";
+        _base[2] = "MP_Slot3";
     }
-    var _base;
-    _base[0] = _b0;
-    _base[1] = "Slot2";
-    _base[2] = "Slot3";
+    else
+    {
+        var _b0 = "Slot1";
+        if (dr_using == "Default" || directory_exists("Default"))
+        {
+            _b0 = "Default";
+        }
+        _base[0] = _b0;
+        _base[1] = "Slot2";
+        _base[2] = "Slot3";
+    }
     dr_count = 0;
     for (var _bi = 0; _bi < 3; _bi++)
     {
@@ -50,7 +60,8 @@
         dr_slots[dr_count] = _base[_bi];
         dr_count += 1;
     }
-    if (dr_using != "")
+    var _using_is_mp = dr_using != "" && string_copy(string_lower(dr_using), 1, 7) == "mp_slot";
+    if (dr_using != "" && _using_is_mp == _is_mp)
     {
         var _ufound = 0;
         for (var _ui = 0; _ui < dr_count; _ui++)
@@ -74,7 +85,10 @@
     var _ff = file_find_first(game_save_id + "*", 16);
     while (_ff != "")
     {
-        if (directory_exists(_ff) && _ff != "screenshots" && _ff != "." && _ff != "..")
+        var _ffl = string_lower(_ff);
+        var _skip_sys = _ffl == "." || _ffl == ".." || _ffl == "screenshots" || _ffl == "skins" || _ffl == "souls" || _ffl == "base" || _ffl == "_mp_cache";
+        var _ff_is_mp = string_copy(_ffl, 1, 7) == "mp_slot";
+        if (!_skip_sys && directory_exists(_ff) && _ff_is_mp == _is_mp)
         {
             var _dup = 0;
             for (var _di = 0; _di < dr_count; _di++)
@@ -174,13 +188,1071 @@
 var _bk = 0;
 if (dr_buf <= 0)
 {
-    _up = keyboard_check_pressed(vk_up) || keyboard_check_pressed(ord("W"));
-    _dn = keyboard_check_pressed(vk_down) || keyboard_check_pressed(ord("S"));
-    _lt = keyboard_check_pressed(vk_left) || keyboard_check_pressed(ord("A"));
-    _rt = keyboard_check_pressed(vk_right) || keyboard_check_pressed(ord("D"));
+    var _dw_ok = !variable_global_exists("key_up") || (global.key_up != 87 && global.key_down != 87 && global.key_left != 87 && global.key_right != 87 && global.key_confirm != 87 && global.key_cancel != 87 && global.key_menu != 87);
+    var _ds_ok = !variable_global_exists("key_up") || (global.key_up != 83 && global.key_down != 83 && global.key_left != 83 && global.key_right != 83 && global.key_confirm != 83 && global.key_cancel != 83 && global.key_menu != 83);
+    var _da_ok = !variable_global_exists("key_up") || (global.key_up != 65 && global.key_down != 65 && global.key_left != 65 && global.key_right != 65 && global.key_confirm != 65 && global.key_cancel != 65 && global.key_menu != 65);
+    var _dd_ok = !variable_global_exists("key_up") || (global.key_up != 68 && global.key_down != 68 && global.key_left != 68 && global.key_right != 68 && global.key_confirm != 68 && global.key_cancel != 68 && global.key_menu != 68);
+    _up = keyboard_check_pressed(vk_up) || (_dw_ok && keyboard_check_pressed(ord("W")));
+    _dn = keyboard_check_pressed(vk_down) || (_ds_ok && keyboard_check_pressed(ord("S")));
+    _lt = keyboard_check_pressed(vk_left) || (_da_ok && keyboard_check_pressed(ord("A")));
+    _rt = keyboard_check_pressed(vk_right) || (_dd_ok && keyboard_check_pressed(ord("D")));
     _ok = control_check_pressed(0) || keyboard_check_pressed(vk_enter);
     _bk = control_check_pressed(1) || keyboard_check_pressed(vk_escape);
 }
+if (_is_mp && mp_inited == 0)
+{
+    mp_inited = 1;
+    scr_mp_init();
+}
+if (_is_mp && mp_sub == 1)
+{
+    if (mp_fr_need == 1)
+    {
+        mp_fr_need = 0;
+        mp_fr_cnt = 0;
+        mp_fr_sel = 0;
+        mp_fr_scroll = 0;
+        if (global.mp_steam_ok != 1)
+        {
+            scr_mp_init();
+        }
+        if (global.mp_steam_ok == 1)
+        {
+            var _fl = external_call(global.mp_fn_get_friends);
+            var _frem = string_replace_all(_fl, "", "");
+            while (_frem != "" && mp_fr_cnt < 64)
+            {
+                var _nl = string_pos("
+", _frem);
+                var _ln = _frem;
+                if (_nl > 0)
+                {
+                    _ln = string_copy(_frem, 1, _nl - 1);
+                    _frem = string_delete(_frem, 1, _nl);
+                }
+                else
+                {
+                    _frem = "";
+                }
+                if (_ln != "")
+                {
+                    var _fc = 0;
+                    var _lr = _ln;
+                    var _fp;
+                    while (_fc < 5)
+                    {
+                        var _bp = string_pos("|", _lr);
+                        if (_bp > 0 && _fc < 4)
+                        {
+                            _fp[_fc] = string_copy(_lr, 1, _bp - 1);
+                            _lr = string_delete(_lr, 1, _bp);
+                        }
+                        else
+                        {
+                            _fp[_fc] = _lr;
+                            _lr = "";
+                        }
+                        _fc += 1;
+                    }
+                    mp_fr_sid[mp_fr_cnt] = _fp[0];
+                    mp_fr_name[mp_fr_cnt] = _fp[1];
+                    mp_fr_state[mp_fr_cnt] = (_fp[2] != "") ? floor(real(_fp[2])) : 0;
+                    mp_fr_ut[mp_fr_cnt] = (_fp[3] != "") ? floor(real(_fp[3])) : 0;
+                    mp_fr_lobby[mp_fr_cnt] = _fp[4];
+                    mp_fr_cnt += 1;
+                }
+            }
+        }
+    }
+    var _fr_in_lob = global.mp_state == 3;
+    var _fr_tot = mp_fr_cnt + (_fr_in_lob ? 3 : 2);
+    var _fr_vis = 7;
+    if (_up)
+    {
+        mp_fr_sel = ((mp_fr_sel - 1) + _fr_tot) % _fr_tot;
+        snd_play(snd_squeak);
+        dr_buf = 4;
+    }
+    if (_dn)
+    {
+        mp_fr_sel = (mp_fr_sel + 1) % _fr_tot;
+        snd_play(snd_squeak);
+        dr_buf = 4;
+    }
+    if (mp_fr_sel < mp_fr_scroll)
+    {
+        mp_fr_scroll = mp_fr_sel;
+    }
+    if (mp_fr_sel >= (mp_fr_scroll + _fr_vis))
+    {
+        mp_fr_scroll = (mp_fr_sel - _fr_vis) + 1;
+    }
+    if (_bk)
+    {
+        control_clear(1);
+        mp_sub = 0;
+        dr_buf = 6;
+        snd_play(snd_squeak);
+        exit;
+    }
+    if (_ok)
+    {
+        control_clear(0);
+        if (mp_fr_sel < mp_fr_cnt)
+        {
+            var _flob = mp_fr_lobby[mp_fr_sel];
+            if (_flob != "" && _flob != "0")
+            {
+                external_call(global.mp_fn_join_lobby, _flob);
+                dr_msg = "Lobiye katiliniyor: " + mp_fr_name[mp_fr_sel];
+                dr_msg_t = 150;
+                mp_sub = 0;
+                snd_play(snd_select);
+            }
+            else if (global.mp_state == 3)
+            {
+                external_call(global.mp_fn_invite_friend, mp_fr_sid[mp_fr_sel]);
+                dr_msg = "Davet gonderildi: " + mp_fr_name[mp_fr_sel];
+                dr_msg_t = 150;
+                snd_play(snd_select);
+            }
+            else if (global.mp_steam_ok == 1)
+            {
+                external_call(global.mp_fn_create_lobby, 4);
+                dr_msg = "Lobi olusturuluyor! Sonra davet et.";
+                dr_msg_t = 180;
+                mp_sub = 0;
+                snd_play(snd_select);
+            }
+            else
+            {
+                dr_msg = "Steam bagli degil!";
+                dr_msg_t = 120;
+                snd_play(snd_squeak);
+            }
+        }
+        else if (mp_fr_sel == mp_fr_cnt)
+        {
+            mp_fr_need = 1;
+            snd_play(snd_select);
+        }
+        else if (_fr_in_lob && mp_fr_sel == (mp_fr_cnt + 1))
+        {
+            external_call(global.mp_fn_open_invite);
+            dr_msg = "Steam davet ekrani acildi!";
+            dr_msg_t = 120;
+            snd_play(snd_select);
+        }
+        else
+        {
+            mp_sub = 0;
+            dr_buf = 6;
+            snd_play(snd_squeak);
+            exit;
+        }
+        dr_buf = 6;
+    }
+    draw_set_alpha(1);
+    draw_set_halign(fa_left);
+    draw_set_valign(fa_top);
+    draw_set_color(make_color_rgb(22, 11, 5));
+    draw_rectangle(0, 0, 320, 240, false);
+    scr_setfont(fnt_maintext);
+    draw_set_color(make_color_rgb(255, 165, 55));
+    scr_drawtext_centered(160, 8, "STEAM ARKADAŞLARI");
+    scr_setfont(fnt_small);
+    draw_set_color(c_gray);
+    draw_set_halign(fa_right);
+    draw_text(308, 12, string(mp_fr_cnt) + " arkadas");
+    draw_set_halign(fa_left);
+    draw_set_color(make_color_rgb(120, 65, 25));
+    draw_rectangle(14, 30, 306, 31, false);
+    if (mp_fr_cnt == 0 && global.mp_steam_ok != 1)
+    {
+        draw_set_color(make_color_rgb(255, 110, 90));
+        scr_drawtext_centered(160, 34, "Steam bagli degil! Oyunu Steam'den baslat.");
+    }
+    for (var _vi = 0; _vi < _fr_vis; _vi += 1)
+    {
+        var _idx = mp_fr_scroll + _vi;
+        if (_idx >= _fr_tot)
+        {
+            break;
+        }
+        var _ry = 44 + (_vi * 22);
+        var _isel = _idx == mp_fr_sel;
+        if (_isel)
+        {
+            draw_sprite(spr_heartsmall, 0, 14, _ry + 4);
+        }
+        scr_setfont(fnt_maintext);
+        if (_idx < mp_fr_cnt)
+        {
+            var _fnm = mp_fr_name[_idx];
+            var _fst = mp_fr_state[_idx];
+            var _fut = mp_fr_ut[_idx];
+            var _flb = mp_fr_lobby[_idx];
+            draw_set_color(_isel ? c_yellow : ((_fst > 0) ? c_white : c_gray));
+            var _fw = string_width(_fnm);
+            var _fsc = (_fw > 158) ? (158 / _fw) : 1;
+            draw_text_transformed(28, _ry, _fnm, _fsc, 1, 0);
+            scr_setfont(fnt_small);
+            draw_set_halign(fa_right);
+            if (_flb != "" && _flb != "0")
+            {
+                draw_set_color(c_lime);
+                draw_text(304, _ry + 4, "[LOBIDE - KATIL]");
+            }
+            else if (_fut == 1)
+            {
+                draw_set_color(c_aqua);
+                draw_text(304, _ry + 4, (global.mp_state == 3) ? "[UNDERTALE - DAVET]" : "[UNDERTALE]");
+            }
+            else if (_fst > 0)
+            {
+                draw_set_color(make_color_rgb(255, 175, 70));
+                draw_text(304, _ry + 4, (global.mp_state == 3) ? "[CEVRIMICI - DAVET]" : "[CEVRIMICI]");
+            }
+            else
+            {
+                draw_set_color(c_dkgray);
+                draw_text(304, _ry + 4, "[CEVRIMDISI]");
+            }
+            draw_set_halign(fa_left);
+        }
+        else if (_idx == mp_fr_cnt)
+        {
+            draw_set_color(_isel ? c_yellow : c_aqua);
+            draw_text(28, _ry, "LİSTEYİ YENİLE");
+        }
+        else if (_fr_in_lob && _idx == (mp_fr_cnt + 1))
+        {
+            draw_set_color(_isel ? c_yellow : make_color_rgb(255, 185, 65));
+            draw_text(28, _ry, "STEAM OVERLAY DAVET");
+        }
+        else
+        {
+            draw_set_color(_isel ? c_yellow : c_ltgray);
+            draw_text(28, _ry, "GERİ");
+        }
+    }
+    scr_setfont(fnt_small);
+    draw_set_color(c_yellow);
+    if (mp_fr_scroll > 0)
+    {
+        draw_text(308, 42, "^");
+    }
+    if ((mp_fr_scroll + _fr_vis) < _fr_tot)
+    {
+        draw_text(308, 182, "v");
+    }
+    if (dr_msg_t > 0)
+    {
+        draw_set_color(c_lime);
+        scr_drawtext_centered(160, 206, dr_msg);
+    }
+    draw_set_color(c_gray);
+    scr_drawtext_centered(160, 222, "ONAY: KATIL/DAVET   IPTAL: GERI");
+    draw_set_color(c_white);
+    exit;
+}
+if (_is_mp && mp_sub == 2)
+{
+    global.ut_typing = 1;
+    if (keyboard_check(vk_control) && keyboard_check_pressed(ord("V")))
+    {
+        var _cb = clipboard_get_text();
+        var _clean = "";
+        for (var _ci = 1; _ci <= string_length(_cb); _ci += 1)
+        {
+            var _ch = string_char_at(_cb, _ci);
+            if (_ch >= "0" && _ch <= "9")
+            {
+                _clean += _ch;
+            }
+        }
+        if (_clean != "")
+        {
+            mp_code_in = string_copy(_clean, 1, 24);
+            snd_play(snd_select);
+        }
+    }
+    else
+    {
+        for (var _dk = 0; _dk <= 9; _dk += 1)
+        {
+            if (keyboard_check_pressed(ord("0") + _dk) || keyboard_check_pressed(vk_numpad0 + _dk))
+            {
+                if (string_length(mp_code_in) < 24)
+                {
+                    mp_code_in += string(_dk);
+                    snd_play(snd_squeak);
+                }
+            }
+        }
+        if (keyboard_check_pressed(vk_backspace) && string_length(mp_code_in) > 0)
+        {
+            mp_code_in = string_copy(mp_code_in, 1, string_length(mp_code_in) - 1);
+            snd_play(snd_squeak);
+        }
+    }
+    if (dr_buf <= 0)
+    {
+        var _clt = keyboard_check_pressed(vk_left);
+        var _crt = keyboard_check_pressed(vk_right);
+        var _cup = keyboard_check_pressed(vk_up);
+        var _cdn = keyboard_check_pressed(vk_down);
+        if (_clt || _cup)
+        {
+            mp_code_sel = (mp_code_sel + 2) % 3;
+            snd_play(snd_squeak);
+            dr_buf = 4;
+        }
+        if (_crt || _cdn)
+        {
+            mp_code_sel = (mp_code_sel + 1) % 3;
+            snd_play(snd_squeak);
+            dr_buf = 4;
+        }
+        if (keyboard_check_pressed(vk_escape) || control_check_pressed(1))
+        {
+            global.ut_typing = 0;
+            mp_sub = 0;
+            dr_buf = 6;
+            control_clear(1);
+            snd_play(snd_squeak);
+            exit;
+        }
+        if (keyboard_check_pressed(vk_enter) || control_check_pressed(0))
+        {
+            control_clear(0);
+            if (mp_code_sel == 0)
+            {
+                var _cb2 = clipboard_get_text();
+                var _cl2 = "";
+                for (var _ci2 = 1; _ci2 <= string_length(_cb2); _ci2 += 1)
+                {
+                    var _ch2 = string_char_at(_cb2, _ci2);
+                    if (_ch2 >= "0" && _ch2 <= "9")
+                    {
+                        _cl2 += _ch2;
+                    }
+                }
+                if (_cl2 != "")
+                {
+                    mp_code_in = string_copy(_cl2, 1, 24);
+                    mp_code_sel = 1;
+                    snd_play(snd_select);
+                }
+                else
+                {
+                    dr_msg = "Panoda gecerli lobi kodu yok!";
+                    dr_msg_t = 120;
+                    snd_play(snd_squeak);
+                }
+            }
+            else if (mp_code_sel == 1)
+            {
+                if (mp_code_in != "" && global.mp_steam_ok == 1)
+                {
+                    external_call(global.mp_fn_join_lobby, mp_code_in);
+                    global.ut_typing = 0;
+                    mp_sub = 0;
+                    dr_msg = "Lobiye katiliniyor...";
+                    dr_msg_t = 150;
+                    snd_play(snd_select);
+                    dr_buf = 6;
+                    exit;
+                }
+                else
+                {
+                    dr_msg = (global.mp_steam_ok != 1) ? "Steam bagli degil!" : "Once lobi kodu gir veya yapistir!";
+                    dr_msg_t = 120;
+                    snd_play(snd_squeak);
+                }
+            }
+            else
+            {
+                global.ut_typing = 0;
+                mp_sub = 0;
+                dr_buf = 6;
+                snd_play(snd_squeak);
+                exit;
+            }
+            dr_buf = 6;
+        }
+    }
+    draw_set_alpha(1);
+    draw_set_halign(fa_left);
+    draw_set_valign(fa_top);
+    draw_set_color(make_color_rgb(22, 11, 5));
+    draw_rectangle(0, 0, 320, 240, false);
+    draw_set_color(make_color_rgb(34, 18, 8));
+    draw_rectangle(24, 38, 296, 198, false);
+    draw_set_color(make_color_rgb(255, 155, 50));
+    draw_rectangle(24, 38, 296, 198, true);
+    draw_rectangle(26, 40, 294, 196, true);
+    scr_setfont(fnt_maintext);
+    draw_set_color(make_color_rgb(255, 165, 55));
+    scr_drawtext_centered(160, 48, "LOBİ KODU İLE KATIL");
+    draw_set_color(c_black);
+    draw_rectangle(40, 78, 280, 108, false);
+    draw_set_color(c_yellow);
+    draw_rectangle(40, 78, 280, 108, true);
+    var _cdisp = (mp_code_in == "") ? "(Kod yaz veya yapistir)" : (mp_code_in + "_");
+    draw_set_color((mp_code_in == "") ? c_gray : c_white);
+    var _cdw = string_width(_cdisp);
+    var _cdsc = (_cdw > 226) ? (226 / _cdw) : 1;
+    draw_set_halign(fa_center);
+    draw_text_transformed(160, 86, _cdisp, _cdsc, 1, 0);
+    draw_set_halign(fa_left);
+    var _cbl;
+    _cbl[0] = "PANODAN YAPIŞTIR";
+    _cbl[1] = "KATIL";
+    _cbl[2] = "GERİ";
+    for (var _bi = 0; _bi < 3; _bi += 1)
+    {
+        var _by = 122 + (_bi * 22);
+        var _bsel = mp_code_sel == _bi;
+        draw_set_color(_bsel ? c_yellow : ((_bi == 1) ? c_lime : c_white));
+        if (_bsel)
+        {
+            draw_sprite(spr_heartsmall, 0, 62, _by + 4);
+        }
+        scr_drawtext_centered(160, _by, _cbl[_bi]);
+    }
+    scr_setfont(fnt_small);
+    if (dr_msg_t > 0)
+    {
+        draw_set_color(make_color_rgb(255, 120, 80));
+        scr_drawtext_centered(160, 206, dr_msg);
+    }
+    draw_set_color(c_gray);
+    scr_drawtext_centered(160, 222, "0-9: YAZ   CTRL+V: YAPISTIR   ESC: GERI");
+    draw_set_color(c_white);
+    exit;
+}
+if (_is_mp && mp_sub == 3)
+{
+    var _gp_cfg = variable_global_exists("using_gamepad") && global.using_gamepad == 1;
+    var _k_ok = _gp_cfg ? ((variable_global_exists("gp_active_id") && global.gp_active_id >= 0 && variable_global_exists("gp_btn0")) ? scr_gpname(global.gp_btn0) : "A") : (variable_global_exists("key_confirm") ? scr_keyname(global.key_confirm) : "Z");
+    var _k_bk = _gp_cfg ? ((variable_global_exists("gp_active_id") && global.gp_active_id >= 0 && variable_global_exists("gp_btn1")) ? scr_gpname(global.gp_btn1) : "B") : (variable_global_exists("key_cancel") ? scr_keyname(global.key_cancel) : "X");
+    if (!variable_instance_exists(id, "mp_cfg_typing"))
+    {
+        mp_cfg_typing = 0;
+        mp_cfg_prev_title = mp_cfg_title;
+    }
+    if (mp_cfg_typing == 1)
+    {
+        global.ut_typing = 1;
+        if (keyboard_check_pressed(vk_escape))
+        {
+            mp_cfg_title = mp_cfg_prev_title;
+            mp_cfg_typing = 0;
+            global.ut_typing = 0;
+            keyboard_string = "";
+            dr_buf = 6;
+            snd_play(snd_squeak);
+        }
+        else if (keyboard_check_pressed(vk_enter))
+        {
+            mp_cfg_title = string_replace_all(mp_cfg_title, "|", "");
+            mp_cfg_typing = 0;
+            global.ut_typing = 0;
+            keyboard_string = "";
+            control_clear(0);
+            dr_buf = 6;
+            snd_play(snd_select);
+        }
+        else
+        {
+            var _ks = keyboard_string;
+            if (string_length(_ks) > 26)
+            {
+                _ks = string_copy(_ks, 1, 26);
+                keyboard_string = _ks;
+            }
+            mp_cfg_title = string_replace_all(_ks, "|", "");
+        }
+    }
+    else
+    {
+        if (_bk)
+        {
+            mp_sub = 0;
+            global.ut_typing = 0;
+            dr_buf = 6;
+            snd_play(snd_squeak);
+            exit;
+        }
+        if (_up)
+        {
+            mp_cfg_sel = (mp_cfg_sel + 4) % 5;
+            snd_play(snd_squeak);
+            dr_buf = 4;
+        }
+        if (_dn)
+        {
+            mp_cfg_sel = (mp_cfg_sel + 1) % 5;
+            snd_play(snd_squeak);
+            dr_buf = 4;
+        }
+        if (_lt || _rt)
+        {
+            var _cd = _rt ? 1 : -1;
+            if (mp_cfg_sel == 0)
+            {
+                mp_cfg_max = clamp(mp_cfg_max + _cd, 2, 6);
+                snd_play(snd_squeak);
+            }
+            else if (mp_cfg_sel == 1)
+            {
+                mp_cfg_type = (mp_cfg_type + _cd + 3) % 3;
+                snd_play(snd_squeak);
+            }
+            dr_buf = 4;
+        }
+        if (_ok)
+        {
+            control_clear(0);
+            if (mp_cfg_sel == 0)
+            {
+                mp_cfg_max = (mp_cfg_max >= 6) ? 2 : (mp_cfg_max + 1);
+                snd_play(snd_squeak);
+            }
+            else if (mp_cfg_sel == 1)
+            {
+                mp_cfg_type = (mp_cfg_type + 1) % 3;
+                snd_play(snd_squeak);
+            }
+            else if (mp_cfg_sel == 2)
+            {
+                mp_cfg_prev_title = mp_cfg_title;
+                mp_cfg_typing = 1;
+                global.ut_typing = 1;
+                keyboard_string = mp_cfg_title;
+                snd_play(snd_select);
+                dr_buf = 6;
+            }
+            else if (mp_cfg_sel == 3)
+            {
+                if (global.mp_steam_ok != 1)
+                {
+                    scr_mp_init();
+                }
+                if (global.mp_steam_ok == 1)
+                {
+                    var _send_title = (mp_cfg_title != "") ? mp_cfg_title : ((variable_global_exists("mp_my_name") && global.mp_my_name != "") ? (global.mp_my_name + " Lobisi") : "Co-op Lobisi");
+                    global.mp_lobby_max = mp_cfg_max;
+                    global.mp_lobby_type = mp_cfg_type;
+                    if (variable_global_exists("mp_fn_create_lobby_ex") && global.mp_fn_create_lobby_ex >= 0)
+                    {
+                        external_call(global.mp_fn_create_lobby_ex, mp_cfg_max, mp_cfg_type, _send_title);
+                    }
+                    else
+                    {
+                        external_call(global.mp_fn_create_lobby, mp_cfg_max);
+                    }
+                    dr_msg = "STEAM LOBISI OLUSTURULUYOR (" + string(mp_cfg_max) + " KISI)...";
+                    dr_msg_t = 150;
+                    mp_sub = 0;
+                    snd_play(snd_select);
+                    dr_buf = 6;
+                    exit;
+                }
+                else
+                {
+                    dr_msg = "STEAM BAGLI DEGIL! OYUNU STEAM'DEN AC.";
+                    dr_msg_t = 150;
+                    snd_play(snd_squeak);
+                }
+            }
+            else
+            {
+                mp_sub = 0;
+                snd_play(snd_squeak);
+                dr_buf = 6;
+                exit;
+            }
+            dr_buf = 6;
+        }
+    }
+    draw_set_alpha(1);
+    draw_set_halign(fa_left);
+    draw_set_valign(fa_top);
+    draw_set_color(make_color_rgb(22, 11, 5));
+    draw_rectangle(0, 0, 320, 240, false);
+    draw_set_color(make_color_rgb(34, 18, 8));
+    draw_rectangle(20, 24, 300, 206, false);
+    draw_set_color(make_color_rgb(255, 155, 50));
+    draw_rectangle(20, 24, 300, 206, true);
+    draw_rectangle(22, 26, 298, 204, true);
+    scr_setfont(fnt_maintext);
+    draw_set_color(make_color_rgb(255, 175, 65));
+    scr_drawtext_centered(160, 34, "LOBİ AYARLARI");
+    var _vis_txt = (mp_cfg_type == 2) ? "< HERKESE AÇIK >" : ((mp_cfg_type == 1) ? "< ARKADAŞLAR >" : "< ÖZEL (KOD) >");
+    var _cfg_l;
+    _cfg_l[0] = "MAKS. OYUNCU";
+    _cfg_l[1] = "LOBİ TÜRÜ";
+    _cfg_l[2] = (mp_cfg_typing == 1) ? "LOBİ ADI (YAZ)" : ("LOBİ ADI [" + _k_ok + ":YAZ]");
+    var _cfg_v;
+    _cfg_v[0] = "< " + string(mp_cfg_max) + " KİŞİ >";
+    _cfg_v[1] = _vis_txt;
+    _cfg_v[2] = (mp_cfg_typing == 1) ? (mp_cfg_title + "_") : ((mp_cfg_title != "") ? mp_cfg_title : "(Yazmak için bas)");
+    for (var _ci = 0; _ci < 3; _ci += 1)
+    {
+        var _cy3 = 64 + (_ci * 28);
+        var _csel = mp_cfg_sel == _ci;
+        if (_csel)
+        {
+            draw_sprite(spr_heartsmall, 0, 30, _cy3 + 4);
+        }
+        draw_set_color(_csel ? c_yellow : c_white);
+        draw_text_transformed(42, _cy3, _cfg_l[_ci], 0.85, 0.85, 0);
+        draw_set_halign(fa_right);
+        draw_set_color(_csel ? c_lime : make_color_rgb(255, 210, 140));
+        var _vw = string_width(_cfg_v[_ci]);
+        var _vsc = min(0.85, 134 / max(1, _vw));
+        draw_text_transformed(286, _cy3, _cfg_v[_ci], _vsc, _vsc, 0);
+        draw_set_halign(fa_left);
+    }
+    var _ok_sel = mp_cfg_sel == 3;
+    draw_set_color(_ok_sel ? make_color_rgb(24, 68, 28) : make_color_rgb(16, 42, 18));
+    draw_rectangle(64, 152, 256, 174, false);
+    draw_set_color(_ok_sel ? c_yellow : c_lime);
+    draw_rectangle(64, 152, 256, 174, true);
+    if (_ok_sel)
+    {
+        draw_sprite(spr_heartsmall, 0, 50, 159);
+    }
+    draw_set_color(_ok_sel ? c_yellow : c_lime);
+    scr_drawtext_centered(160, 155, "LOBİYİ OLUŞTUR");
+    var _bk_sel = mp_cfg_sel == 4;
+    if (_bk_sel)
+    {
+        draw_sprite(spr_heartsmall, 0, 118, 184);
+    }
+    draw_set_color(_bk_sel ? c_yellow : c_ltgray);
+    scr_drawtext_centered(160, 180, "GERİ");
+    scr_setfont(fnt_small);
+    if (dr_msg_t > 0)
+    {
+        draw_set_color(make_color_rgb(255, 120, 80));
+        scr_drawtext_centered(160, 212, dr_msg);
+    }
+    draw_set_color(c_gray);
+    var _cfg_ftr = (mp_cfg_typing == 1) ? "KLAVYE ILE YAZ  |  ENTER: KAYDET  |  ESC: IPTAL" : ("SOL/SAG: AYARLA   " + _k_ok + ": SEC/YAZ   " + _k_bk + ": GERI");
+    scr_drawtext_centered(160, 224, _cfg_ftr);
+    draw_set_color(c_white);
+    exit;
+}
+if (_is_mp && mp_sub == 4)
+{
+    if (mp_lb_need == 1)
+    {
+        mp_lb_need = 0;
+        mp_lb_cnt = 0;
+        mp_lb_sel = 0;
+        mp_lb_scroll = 0;
+        if (global.mp_steam_ok != 1)
+        {
+            scr_mp_init();
+        }
+        if (global.mp_steam_ok == 1 && variable_global_exists("mp_fn_request_lobbies") && global.mp_fn_request_lobbies >= 0)
+        {
+            external_call(global.mp_fn_request_lobbies);
+            mp_lb_wait = 1;
+        }
+        else
+        {
+            mp_lb_wait = 0;
+        }
+    }
+    if (mp_lb_wait == 1 && global.mp_steam_ok == 1 && variable_global_exists("mp_fn_get_lobbies_list") && global.mp_fn_get_lobbies_list >= 0)
+    {
+        var _lraw = external_call(global.mp_fn_get_lobbies_list);
+        if (_lraw != "WAIT")
+        {
+            mp_lb_wait = 0;
+            mp_lb_cnt = 0;
+            var _lrem = _lraw;
+            while (_lrem != "" && mp_lb_cnt < 24)
+            {
+                var _lnl = string_pos("
+", _lrem);
+                var _lline = "";
+                if (_lnl > 0)
+                {
+                    _lline = string_copy(_lrem, 1, _lnl - 1);
+                    _lrem = string_delete(_lrem, 1, _lnl);
+                }
+                else
+                {
+                    _lline = _lrem;
+                    _lrem = "";
+                }
+                if (_lline != "")
+                {
+                    var _lpc = 0;
+                    var _lr2 = _lline;
+                    var _lp;
+                    while (_lpc < 5)
+                    {
+                        var _lpp = string_pos("|", _lr2);
+                        if (_lpp > 0 && _lpc < 4)
+                        {
+                            _lp[_lpc] = string_copy(_lr2, 1, _lpp - 1);
+                            _lr2 = string_delete(_lr2, 1, _lpp);
+                        }
+                        else
+                        {
+                            _lp[_lpc] = _lr2;
+                            _lr2 = "";
+                        }
+                        _lpc += 1;
+                    }
+                    if (_lp[0] != "")
+                    {
+                        mp_lb_id[mp_lb_cnt] = _lp[0];
+                        mp_lb_title[mp_lb_cnt] = _lp[1];
+                        mp_lb_host[mp_lb_cnt] = _lp[2];
+                        mp_lb_cur[mp_lb_cnt] = (_lp[3] != "") ? floor(real(_lp[3])) : 1;
+                        mp_lb_max[mp_lb_cnt] = (_lp[4] != "") ? clamp(floor(real(_lp[4])), 2, 6) : 6;
+                        mp_lb_cnt += 1;
+                    }
+                }
+            }
+        }
+    }
+    if (_bk)
+    {
+        mp_sub = 0;
+        dr_buf = 6;
+        snd_play(snd_squeak);
+        exit;
+    }
+    if (keyboard_check_pressed(ord("R")))
+    {
+        mp_lb_need = 1;
+        snd_play(snd_select);
+        dr_buf = 6;
+    }
+    if (mp_lb_cnt > 0)
+    {
+        if (_up)
+        {
+            mp_lb_sel = ((mp_lb_sel - 1) + mp_lb_cnt) % mp_lb_cnt;
+            snd_play(snd_squeak);
+            dr_buf = 4;
+        }
+        if (_dn)
+        {
+            mp_lb_sel = (mp_lb_sel + 1) % mp_lb_cnt;
+            snd_play(snd_squeak);
+            dr_buf = 4;
+        }
+        if (mp_lb_sel < mp_lb_scroll)
+        {
+            mp_lb_scroll = mp_lb_sel;
+        }
+        if (mp_lb_sel >= (mp_lb_scroll + 4))
+        {
+            mp_lb_scroll = mp_lb_sel - 3;
+        }
+        if (_ok)
+        {
+            control_clear(0);
+            if (mp_lb_cur[mp_lb_sel] >= mp_lb_max[mp_lb_sel])
+            {
+                dr_msg = "BU LOBI DOLU!";
+                dr_msg_t = 120;
+                snd_play(snd_squeak);
+            }
+            else if (global.mp_steam_ok == 1)
+            {
+                external_call(global.mp_fn_join_lobby, mp_lb_id[mp_lb_sel]);
+                dr_msg = "CEVRIMICI LOBIYE KATILINIYOR...";
+                dr_msg_t = 150;
+                mp_sub = 0;
+                snd_play(snd_select);
+                dr_buf = 6;
+                exit;
+            }
+            dr_buf = 6;
+        }
+    }
+    draw_set_alpha(1);
+    draw_set_halign(fa_left);
+    draw_set_valign(fa_top);
+    draw_set_color(make_color_rgb(22, 11, 5));
+    draw_rectangle(0, 0, 320, 240, false);
+    scr_setfont(fnt_maintext);
+    draw_set_color(make_color_rgb(255, 165, 55));
+    scr_drawtext_centered(160, 8, "ÇEVRİMİÇİ LOBİLER");
+    scr_setfont(fnt_small);
+    if (global.mp_steam_ok != 1)
+    {
+        draw_set_color(make_color_rgb(255, 115, 85));
+        scr_drawtext_centered(160, 100, "STEAM BAGLI DEGIL! OYUNU STEAM'DEN BASLAT.");
+    }
+    else if (mp_lb_wait == 1)
+    {
+        draw_set_color(c_yellow);
+        scr_drawtext_centered(160, 100, "ACIK LOBILER ARANIYOR...");
+    }
+    else if (mp_lb_cnt == 0)
+    {
+        draw_set_color(c_ltgray);
+        scr_drawtext_centered(160, 92, "SU AN ACIK CEVRIMICI LOBI BULUNAMADI.");
+        draw_set_color(make_color_rgb(255, 185, 80));
+        scr_drawtext_centered(160, 108, "[LOBI OLUSTUR] -> HERKESE ACIK ILE ILK SEN AC!");
+    }
+    else
+    {
+        for (var _lvi = 0; _lvi < 4; _lvi += 1)
+        {
+            var _li2 = mp_lb_scroll + _lvi;
+            if (_li2 >= mp_lb_cnt)
+            {
+                break;
+            }
+            var _ly = 34 + (_lvi * 41);
+            var _lsel = _li2 == mp_lb_sel;
+            var _lfull = mp_lb_cur[_li2] >= mp_lb_max[_li2];
+            draw_set_color(_lsel ? make_color_rgb(56, 30, 10) : make_color_rgb(34, 18, 8));
+            draw_rectangle(18, _ly, 302, _ly + 36, false);
+            draw_set_color(_lsel ? c_yellow : make_color_rgb(175, 105, 45));
+            draw_rectangle(18, _ly, 302, _ly + 36, true);
+            if (_lsel)
+            {
+                draw_sprite(spr_heartsmall, 0, 7, _ly + 14);
+            }
+            scr_setfont(fnt_maintext);
+            draw_set_color(_lsel ? c_yellow : c_white);
+            draw_text_transformed(26, _ly + 3, mp_lb_title[_li2], 0.82, 0.82, 0);
+            scr_setfont(fnt_small);
+            draw_set_color(c_ltgray);
+            draw_text(26, _ly + 22, "HOST: " + string_upper(mp_lb_host[_li2]));
+            draw_set_halign(fa_right);
+            draw_set_color(_lfull ? make_color_rgb(255, 95, 85) : c_lime);
+            draw_text(294, _ly + 12, string(mp_lb_cur[_li2]) + "/" + string(mp_lb_max[_li2]) + " OYUNCU");
+            draw_set_halign(fa_left);
+        }
+    }
+    scr_setfont(fnt_small);
+    if (dr_msg_t > 0)
+    {
+        draw_set_color(make_color_rgb(255, 120, 80));
+        scr_drawtext_centered(160, 206, dr_msg);
+    }
+    draw_set_color(c_gray);
+    scr_drawtext_centered(160, 222, "Z: KATIL   R: YENILE   X/ESC: GERI");
+    draw_set_color(c_white);
+    exit;
+}
+if (_is_mp && mp_sub == 5)
+{
+    if (!variable_instance_exists(id, "mp_hp_sel"))
+    {
+        mp_hp_sel = 0;
+    }
+    var _hp_tot = 5 + global.mp_peer_cnt;
+    if (mp_hp_sel >= _hp_tot)
+    {
+        mp_hp_sel = max(0, _hp_tot - 1);
+    }
+    if (_bk || global.mp_state != 3 || global.mp_is_host != 1)
+    {
+        mp_sub = 0;
+        dr_buf = 6;
+        snd_play(snd_squeak);
+        exit;
+    }
+    if (_up)
+    {
+        mp_hp_sel = ((mp_hp_sel - 1) + _hp_tot) % _hp_tot;
+        snd_play(snd_squeak);
+        dr_buf = 4;
+    }
+    if (_dn)
+    {
+        mp_hp_sel = (mp_hp_sel + 1) % _hp_tot;
+        snd_play(snd_squeak);
+        dr_buf = 4;
+    }
+    if (keyboard_check_pressed(ord("H")) && mp_hp_sel >= 5 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0))
+    {
+        var _tpi5 = mp_hp_sel - 5;
+        if (_tpi5 >= 0 && _tpi5 < global.mp_peer_cnt && variable_global_exists("mp_fn_set_lobby_owner") && global.mp_fn_set_lobby_owner >= 0)
+        {
+            external_call(global.mp_fn_set_lobby_owner, global.mp_p_sid[_tpi5]);
+            dr_msg = "HOST YETKISI DEVREDILDI: " + string_upper(global.mp_p_name[_tpi5]);
+            dr_msg_t = 150;
+            mp_sub = 0;
+            snd_play(snd_select);
+            dr_buf = 6;
+            exit;
+        }
+    }
+    if (_ok || _lt || _rt)
+    {
+        if (_ok)
+        {
+            control_clear(0);
+        }
+        if (mp_hp_sel == 0)
+        {
+            global.mp_lobby_locked = 1 - global.mp_lobby_locked;
+            if ((!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_set_lobby_joinable") && global.mp_fn_set_lobby_joinable >= 0)
+            {
+                external_call(global.mp_fn_set_lobby_joinable, 1 - global.mp_lobby_locked);
+            }
+            dr_msg = (global.mp_lobby_locked == 1) ? "LOBI KILITLENDI!" : "LOBI KILIDI ACILDI!";
+            dr_msg_t = 120;
+            snd_play(snd_select);
+        }
+        else if (mp_hp_sel == 1)
+        {
+            var _hd5 = _lt ? -1 : 1;
+            global.mp_lobby_type = (global.mp_lobby_type + _hd5 + 3) % 3;
+            if ((!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_set_lobby_type") && global.mp_fn_set_lobby_type >= 0)
+            {
+                external_call(global.mp_fn_set_lobby_type, global.mp_lobby_type);
+            }
+            snd_play(snd_select);
+        }
+        else if (mp_hp_sel == 2)
+        {
+            var _dc_cnt = 2 + global.mp_peer_cnt;
+            if (!variable_global_exists("mp_decider_idx"))
+            {
+                global.mp_decider_idx = 0;
+            }
+            var _dc_d = _lt ? -1 : 1;
+            global.mp_decider_idx = (global.mp_decider_idx + _dc_d + _dc_cnt) % _dc_cnt;
+            if (global.mp_decider_idx == 0)
+            {
+                global.mp_decider_mode = 0;
+                global.mp_decider_sid = "";
+                global.mp_decider_name = "";
+            }
+            else if (global.mp_decider_idx == 1)
+            {
+                global.mp_decider_mode = 1;
+                global.mp_decider_sid = "HOST";
+                global.mp_decider_name = "HOST";
+            }
+            else
+            {
+                var _dpi = global.mp_decider_idx - 2;
+                global.mp_decider_mode = 2;
+                global.mp_decider_sid = string(global.mp_p_sid[_dpi]);
+                global.mp_decider_name = global.mp_p_name[_dpi];
+            }
+            if ((!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+            {
+                external_call(global.mp_fn_send_event, "HOST_DECIDER|" + string(global.mp_decider_mode) + "|" + global.mp_decider_sid + "|" + global.mp_decider_name);
+            }
+            snd_play(snd_select);
+        }
+        else if (_ok && mp_hp_sel == 3)
+        {
+            if (global.mp_steam_ok == 1 && variable_global_exists("mp_fn_open_invite") && global.mp_fn_open_invite >= 0)
+            {
+                external_call(global.mp_fn_open_invite);
+                dr_msg = "STEAM DAVET PENCERESI ACILDI!";
+                dr_msg_t = 120;
+            }
+            snd_play(snd_select);
+        }
+        else if (_ok && mp_hp_sel == 4)
+        {
+            mp_sub = 1;
+            mp_fr_need = 1;
+            snd_play(snd_select);
+            dr_buf = 6;
+            exit;
+        }
+        else if (_ok && mp_hp_sel >= 5)
+        {
+            var _kpi5 = mp_hp_sel - 5;
+            if (_kpi5 >= 0 && _kpi5 < global.mp_peer_cnt)
+            {
+                var _knm5 = global.mp_p_name[_kpi5];
+                if (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1)
+                {
+                    global.mp_bot_cnt = max(0, global.mp_bot_cnt - 1);
+                    dr_msg = string_upper(_knm5) + " CIKARILDI!";
+                }
+                else if (variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+                {
+                    external_call(global.mp_fn_send_event, "HOST_KICK|" + global.mp_p_sid[_kpi5]);
+                    dr_msg = string_upper(_knm5) + " LOBIDEN ATILDI!";
+                }
+                dr_msg_t = 150;
+                snd_play(snd_hurt1);
+            }
+        }
+        dr_buf = 6;
+    }
+    draw_set_alpha(1);
+    draw_set_halign(fa_left);
+    draw_set_valign(fa_top);
+    draw_set_color(make_color_rgb(22, 11, 5));
+    draw_rectangle(0, 0, 320, 240, false);
+    draw_set_color(make_color_rgb(34, 18, 8));
+    draw_rectangle(20, 22, 300, 206, false);
+    draw_set_color(make_color_rgb(255, 165, 55));
+    draw_rectangle(20, 22, 300, 206, true);
+    draw_rectangle(22, 24, 298, 204, true);
+    scr_setfont(fnt_maintext);
+    draw_set_color(make_color_rgb(255, 185, 70));
+    scr_drawtext_centered(160, 30, "HOST YÖNETİMİ");
+    var _hp_lck = (variable_global_exists("mp_lobby_locked") && global.mp_lobby_locked == 1) ? "< KİLİTLİ >" : "< AÇIK >";
+    var _hp_vis = (global.mp_lobby_type == 2) ? "< HERKESE AÇIK >" : ((global.mp_lobby_type == 1) ? "< ARKADAŞLAR >" : "< ÖZEL >");
+    var _hp_dec = "< RASTGELE >";
+    if (variable_global_exists("mp_decider_mode") && global.mp_decider_mode == 1)
+    {
+        _hp_dec = "< SADECE HOST >";
+    }
+    else if (variable_global_exists("mp_decider_mode") && global.mp_decider_mode == 2 && variable_global_exists("mp_decider_name") && global.mp_decider_name != "")
+    {
+        _hp_dec = "< " + global.mp_decider_name + " >";
+    }
+    var _hpl;
+    _hpl[0] = "Lobi Kilidi: " + _hp_lck;
+    _hpl[1] = "Lobi Türü: " + _hp_vis;
+    _hpl[2] = "Karar Yetkisi: " + _hp_dec;
+    _hpl[3] = "Steam Davet Penceresini Aç";
+    _hpl[4] = "Steam Arkadaş Listesi";
+    for (var _hpi5 = 0; _hpi5 < global.mp_peer_cnt; _hpi5 += 1)
+    {
+        _hpl[5 + _hpi5] = "OYUNCUYU AT: " + global.mp_p_name[_hpi5];
+    }
+    var _hps = (_hp_tot <= 7) ? 20 : 15;
+    for (var _hi5 = 0; _hi5 < _hp_tot; _hi5 += 1)
+    {
+        var _hy5 = 54 + (_hi5 * _hps);
+        var _hs5 = mp_hp_sel == _hi5;
+        if (_hs5)
+        {
+            draw_sprite(spr_heartsmall, 0, 28, _hy5 + 3);
+        }
+        draw_set_color(_hs5 ? c_yellow : ((_hi5 >= 5) ? make_color_rgb(255, 130, 110) : ((_hi5 == 2) ? c_aqua : c_white)));
+        var _hsc5 = min((_hp_tot <= 7) ? 0.78 : 0.66, 250 / max(1, string_width(_hpl[_hi5])));
+        draw_text_transformed(40, _hy5, _hpl[_hi5], _hsc5, _hsc5, 0);
+    }
+    scr_setfont(fnt_small);
+    if (dr_msg_t > 0)
+    {
+        draw_set_color(c_lime);
+        scr_drawtext_centered(160, 211, dr_msg);
+    }
+    draw_set_color(c_gray);
+    scr_drawtext_centered(160, 224, "Z: UYGULA   H: HOST DEVRET   X: GERI");
+    draw_set_color(c_white);
+    exit;
+}
 if (dr_mode >= 10)
 {
     if (_lt || _rt)
@@ -207,6 +1279,16 @@
         }
         else if (dr_mode == 10)
         {
+            var _mp_has_ally2 = (global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt >= 1) || (variable_global_exists("mp_bot_cnt") && global.mp_bot_cnt >= 1);
+            if (_is_mp && !_mp_has_ally2)
+            {
+                dr_mode = 0;
+                dr_msg = "CO-OP ICIN LOBIDE EN AZ 1 ARKADASIN OLMALI!";
+                dr_msg_t = 180;
+                snd_play(snd_squeak);
+                dr_buf = 6;
+                exit;
+            }
             var _tname = dr_slots[dr_target];
             var _thas = dr_has[dr_target];
             var _tuns = dr_unsaved[dr_target];
@@ -341,6 +1423,14 @@
                 }
                 global.savename = _tname;
                 ossafe_ini_open("config.ini");
+                if (dr_using != "" && string_copy(string_lower(dr_using), 1, 7) != "mp_slot")
+                {
+                    ini_write_string("MultiSave", "LastSPSlot", dr_using);
+                }
+                if (string_copy(string_lower(_tname), 1, 7) != "mp_slot")
+                {
+                    ini_write_string("MultiSave", "LastSPSlot", _tname);
+                }
                 ini_write_string("MultiSave", "ActiveSlot", _tname);
                 ossafe_ini_close();
             }
@@ -390,6 +1480,14 @@
                 }
                 global.savename = _tname;
                 ossafe_ini_open("config.ini");
+                if (dr_using != "" && string_copy(string_lower(dr_using), 1, 7) != "mp_slot")
+                {
+                    ini_write_string("MultiSave", "LastSPSlot", dr_using);
+                }
+                if (string_copy(string_lower(_tname), 1, 7) != "mp_slot")
+                {
+                    ini_write_string("MultiSave", "LastSPSlot", _tname);
+                }
                 ini_write_string("MultiSave", "ActiveSlot", _tname);
                 ossafe_ini_close();
                 global.dr_target_slot = _tname;
@@ -531,6 +1629,30 @@
     }
     else
     {
+        if (global.mp_state != 3)
+        {
+            global.mp_mode = 0;
+            if (global.gamein == 1 && variable_global_exists("savename") && string_copy(string_lower(string(global.savename)), 1, 7) == "mp_slot")
+            {
+                if (variable_global_exists("menu_room_id") && global.menu_room_id > 0)
+                {
+                    room_set_persistent(global.menu_room_id, 0);
+                }
+                with (obj_mainchara)
+                {
+                    instance_destroy();
+                }
+                with (obj_overworldcontroller)
+                {
+                    instance_destroy();
+                }
+                caster_free(all);
+                global.gamein = 0;
+                global.menu_room_id = 0;
+                global.actually_in_game = 0;
+                global.menuStated = 0;
+            }
+        }
         room_goto(room_intromenu);
         exit;
     }
@@ -614,14 +1736,46 @@
 }
 else
 {
+    var _mp_tcnt = 4;
+    if (mp_top_btn >= _mp_tcnt)
+    {
+        mp_top_btn = _mp_tcnt - 1;
+    }
+    var _mp_top_fire = -1;
+    if (_is_mp && dr_mode == 0 && mouse_check_button_pressed(mb_left) && variable_global_exists("window_scale") && global.window_scale > 0 && surface_exists(application_surface))
+    {
+        var _musc = (surface_get_width(application_surface) * global.window_scale) / 320;
+        if (_musc > 0)
+        {
+            var _mmx = (window_mouse_get_x() - global.window_xofs) / _musc;
+            var _mmy = (window_mouse_get_y() - global.window_yofs) / _musc;
+            if (_mmy >= 21 && _mmy <= 37 && _mmx >= 12 && _mmx <= 308)
+            {
+                var _mbw = floor(296 / _mp_tcnt);
+                var _mbi = clamp(floor((_mmx - 12) / _mbw), 0, _mp_tcnt - 1);
+                dr_area = 3;
+                mp_top_btn = _mbi;
+                _mp_top_fire = _mbi;
+            }
+        }
+    }
     if (_up)
     {
-        if (dr_area == 0)
+        if (dr_area == 3)
         {
+            dr_area = 2;
+            dr_btn = 0;
+        }
+        else if (dr_area == 0)
+        {
             if (dr_sel > 0)
             {
                 dr_sel -= 1;
             }
+            else if (_is_mp)
+            {
+                dr_area = 3;
+            }
             else
             {
                 dr_area = 2;
@@ -643,8 +1797,13 @@
     }
     if (_dn)
     {
-        if (dr_area == 0)
+        if (dr_area == 3)
         {
+            dr_area = 0;
+            dr_sel = 0;
+        }
+        else if (dr_area == 0)
+        {
             if (dr_sel < (dr_count - 1))
             {
                 dr_sel += 1;
@@ -658,42 +1817,63 @@
         else if (dr_area == 1)
         {
             dr_area = 2;
-            dr_btn = min(dr_btn, 1);
+            dr_btn = min(dr_btn, _is_mp ? 2 : 1);
         }
         else if (dr_area == 2)
         {
-            dr_area = 0;
-            dr_sel = 0;
+            if (_is_mp)
+            {
+                dr_area = 3;
+            }
+            else
+            {
+                dr_area = 0;
+                dr_sel = 0;
+            }
         }
         snd_play(snd_squeak);
         dr_buf = 4;
     }
     if (_lt)
     {
-        if (dr_area == 1)
+        if (dr_area == 3)
         {
+            mp_top_btn = ((mp_top_btn - 1) + _mp_tcnt) % _mp_tcnt;
+            snd_play(snd_squeak);
+            dr_buf = 4;
+        }
+        else if (dr_area == 1)
+        {
             dr_btn = (dr_btn + 2) % 3;
             snd_play(snd_squeak);
             dr_buf = 4;
         }
         else if (dr_area == 2)
         {
-            dr_btn = 1 - dr_btn;
+            var _r2c_l = _is_mp ? 3 : 2;
+            dr_btn = ((dr_btn - 1) + _r2c_l) % _r2c_l;
             snd_play(snd_squeak);
             dr_buf = 4;
         }
     }
     if (_rt)
     {
-        if (dr_area == 1)
+        if (dr_area == 3)
         {
+            mp_top_btn = (mp_top_btn + 1) % _mp_tcnt;
+            snd_play(snd_squeak);
+            dr_buf = 4;
+        }
+        else if (dr_area == 1)
+        {
             dr_btn = (dr_btn + 1) % 3;
             snd_play(snd_squeak);
             dr_buf = 4;
         }
         else if (dr_area == 2)
         {
-            dr_btn = 1 - dr_btn;
+            var _r2c_r = _is_mp ? 3 : 2;
+            dr_btn = (dr_btn + 1) % _r2c_r;
             snd_play(snd_squeak);
             dr_buf = 4;
         }
@@ -706,21 +1886,315 @@
     {
         dr_scroll = dr_sel - 2;
     }
-    if (_ok)
+    if (_is_mp && global.mp_state == 3 && global.mp_is_host == 0 && mp_sub == 0 && variable_global_exists("mp_auto_join_host") && global.mp_auto_join_host == 1)
     {
+        _mp_top_fire = 0;
+    }
+    if (_ok || _mp_top_fire >= 0)
+    {
         control_clear(0);
-        if (dr_area == 0)
+        if (dr_area == 3 || _mp_top_fire >= 0)
         {
-            dr_target = dr_sel;
-            dr_confirm_sel = 1;
-            dr_mode = 10;
-            snd_play(snd_select);
+            var _tb = (_mp_top_fire >= 0) ? _mp_top_fire : mp_top_btn;
+            if (global.mp_steam_ok != 1)
+            {
+                scr_mp_init();
+            }
+            if (global.mp_state != 3)
+            {
+                if (_tb == 0)
+                {
+                    mp_sub = 3;
+                    mp_cfg_sel = 0;
+                    snd_play(snd_select);
+                }
+                else if (_tb == 1)
+                {
+                    mp_sub = 4;
+                    mp_lb_need = 1;
+                    snd_play(snd_select);
+                }
+                else if (_tb == 2)
+                {
+                    mp_sub = 1;
+                    mp_fr_need = 1;
+                    snd_play(snd_select);
+                }
+                else
+                {
+                    mp_sub = 2;
+                    mp_code_in = "";
+                    mp_code_sel = 0;
+                    snd_play(snd_select);
+                }
+            }
+            else if (_tb == 0 && global.mp_is_host == 0)
+            {
+                var _use_aj = variable_global_exists("mp_auto_join_host") && global.mp_auto_join_host == 1 && variable_global_exists("mp_auto_join_room") && room_exists(global.mp_auto_join_room) && global.mp_auto_join_room > 3;
+                global.mp_auto_join_host = 0;
+                var _hj_i = -1;
+                var _hj_btl = 0;
+                for (var _hi2 = 0; _hi2 < global.mp_peer_cnt; _hi2 += 1)
+                {
+                    var _hrm = global.mp_p_room[_hi2];
+                    if (global.mp_p_btl[_hi2] == 1)
+                    {
+                        _hj_btl = 1;
+                    }
+                    else if (_hrm >= 0 && _hrm != 306 && _hrm != 3 && _hrm != 288 && _hrm != 336)
+                    {
+                        _hj_i = _hi2;
+                        break;
+                    }
+                }
+                if (_hj_i >= 0 || _use_aj)
+                {
+                    var _target_slot = "MP_Slot1";
+                    if (dr_using == "" && (file_exists("file0") || file_exists("undertale.ini")))
+                    {
+                        dr_using = "Default";
+                    }
+                    if (_target_slot != dr_using)
+                    {
+                        if (dr_using != "")
+                        {
+                            if (!directory_exists(dr_using))
+                            {
+                                directory_create(dr_using);
+                            }
+                            if (file_exists("undertale.ini"))
+                            {
+                                if (file_exists(dr_using + "/undertale.ini"))
+                                {
+                                    file_delete(dr_using + "/undertale.ini");
+                                }
+                                file_rename("undertale.ini", dr_using + "/undertale.ini");
+                            }
+                            for (var _hfi = 0; _hfi < 10; _hfi++)
+                            {
+                                var _hfn = "file" + string(_hfi);
+                                if (file_exists(_hfn))
+                                {
+                                    if (file_exists(dr_using + "/" + _hfn))
+                                    {
+                                        file_delete(dr_using + "/" + _hfn);
+                                    }
+                                    file_rename(_hfn, dr_using + "/" + _hfn);
+                                }
+                            }
+                            if (file_exists("system_information_962"))
+                            {
+                                if (file_exists(dr_using + "/system_information_962"))
+                                {
+                                    file_delete(dr_using + "/system_information_962");
+                                }
+                                file_rename("system_information_962", dr_using + "/system_information_962");
+                            }
+                            if (file_exists("system_information_963"))
+                            {
+                                if (file_exists(dr_using + "/system_information_963"))
+                                {
+                                    file_delete(dr_using + "/system_information_963");
+                                }
+                                file_rename("system_information_963", dr_using + "/system_information_963");
+                            }
+                        }
+                        if (!directory_exists(_target_slot))
+                        {
+                            directory_create(_target_slot);
+                        }
+                        if (file_exists(_target_slot + "/undertale.ini"))
+                        {
+                            if (file_exists("undertale.ini"))
+                            {
+                                file_delete("undertale.ini");
+                            }
+                            file_rename(_target_slot + "/undertale.ini", "undertale.ini");
+                        }
+                        for (var _hfi2 = 0; _hfi2 < 10; _hfi2++)
+                        {
+                            var _hfn2 = "file" + string(_hfi2);
+                            if (file_exists(_target_slot + "/" + _hfn2))
+                            {
+                                if (file_exists(_hfn2))
+                                {
+                                    file_delete(_hfn2);
+                                }
+                                file_rename(_target_slot + "/" + _hfn2, _hfn2);
+                            }
+                        }
+                        if (file_exists(_target_slot + "/system_information_962"))
+                        {
+                            if (file_exists("system_information_962"))
+                            {
+                                file_delete("system_information_962");
+                            }
+                            file_rename(_target_slot + "/system_information_962", "system_information_962");
+                        }
+                        if (file_exists(_target_slot + "/system_information_963"))
+                        {
+                            if (file_exists("system_information_963"))
+                            {
+                                file_delete("system_information_963");
+                            }
+                            file_rename(_target_slot + "/system_information_963", "system_information_963");
+                        }
+                    }
+                    global.savename = _target_slot;
+                    ossafe_ini_open("config.ini");
+                    if (dr_using != "" && string_copy(string_lower(dr_using), 1, 7) != "mp_slot")
+                    {
+                        ini_write_string("MultiSave", "LastSPSlot", dr_using);
+                    }
+                    ini_write_string("MultiSave", "ActiveSlot", _target_slot);
+                    ossafe_ini_close();
+                    if (variable_global_exists("menu_room_id") && global.menu_room_id > 0)
+                    {
+                        room_set_persistent(global.menu_room_id, 0);
+                    }
+                    with (obj_mainchara)
+                    {
+                        instance_destroy();
+                    }
+                    with (obj_overworldcontroller)
+                    {
+                        instance_destroy();
+                    }
+                    caster_free(all);
+                    global.ow_paused_song = 0;
+                    global.ow_paused_song2 = 0;
+                    global.active_menusong = 0;
+                    global.menuStated = 0;
+                    global.menu_room_id = 0;
+                    global.persistent_music = 0;
+                    global.persistent_music_playing = 0;
+                    global.inbattle = 0;
+                    global.battle_settings_return = 0;
+                    global.contned = 0;
+                    global.mp_warp_room = (_hj_i >= 0) ? global.mp_p_room[_hj_i] : global.mp_auto_join_room;
+                    global.mp_warp_x = (_hj_i >= 0) ? global.mp_p_x[_hj_i] : global.mp_auto_join_x;
+                    global.mp_warp_y = (_hj_i >= 0) ? global.mp_p_y[_hj_i] : global.mp_auto_join_y;
+                    global.mp_warp_pending = 1;
+                    global.filechoice = 0;
+                    global.gamein = 1;
+                    global.actually_in_game = 1;
+                    if (file_exists("file0"))
+                    {
+                        script_execute(scr_load);
+                    }
+                    else
+                    {
+                        script_execute(SCR_GAMESTART);
+                        global.charname = (global.mp_my_name != "") ? string_copy(global.mp_my_name, 1, 12) : "Frisk";
+                        global.lv = (_hj_i >= 0) ? max(1, global.mp_p_lv[_hj_i]) : max(1, global.mp_auto_join_lv);
+                        global.maxhp = (_hj_i >= 0) ? max(20, global.mp_p_mhp[_hj_i]) : max(20, global.mp_auto_join_mhp);
+                        global.hp = global.maxhp;
+                    }
+                    if (_use_aj && variable_global_exists("mp_auto_join_plot") && global.mp_auto_join_plot >= 0)
+                    {
+                        global.plot = global.mp_auto_join_plot;
+                        global.mp_auto_join_plot = -1;
+                    }
+                    global.mp_sync_plot = global.plot;
+                    global.mp_sync_fready = 0;
+                    global.mp_prev_plot = global.plot;
+                    snd_play(snd_select);
+                    room_goto(global.mp_warp_room);
+                    exit;
+                }
+                else if (_hj_btl == 1)
+                {
+                    dr_msg = "Host su an savasta! Bitince tekrar bas.";
+                    dr_msg_t = 150;
+                    snd_play(snd_squeak);
+                }
+                else
+                {
+                    dr_msg = "Host once bir MP slota girsin!";
+                    dr_msg_t = 150;
+                    snd_play(snd_squeak);
+                }
+            }
+            else if (_tb == 0)
+            {
+                mp_sub = 5;
+                mp_hp_sel = 0;
+                snd_play(snd_select);
+            }
+            else if (_tb == 1)
+            {
+                mp_sub = 1;
+                mp_fr_need = 1;
+                snd_play(snd_select);
+            }
+            else if (_tb == 2)
+            {
+                clipboard_set_text(global.mp_lobby_id);
+                dr_msg = "Lobi kodu kopyalandi!";
+                dr_msg_t = 150;
+                snd_play(snd_select);
+            }
+            else
+            {
+                if (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1)
+                {
+                    global.mp_bot_cnt = 0;
+                    global.mp_bot_active = 0;
+                    global.mp_state = 0;
+                    global.mp_peer_cnt = 0;
+                    global.mp_member_cnt = 0;
+                    dr_msg = "MP Test Botu kapatildi.";
+                }
+                else if (global.mp_steam_ok == 1)
+                {
+                    external_call(global.mp_fn_leave_lobby);
+                    dr_msg = "Lobiden ayrildin.";
+                }
+                dr_msg_t = 120;
+                mp_top_btn = 0;
+                snd_play(snd_squeak);
+            }
             dr_buf = 6;
         }
+        else if (dr_area == 0)
+        {
+            var _mp_has_ally = (global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt >= 1) || (variable_global_exists("mp_bot_cnt") && global.mp_bot_cnt >= 1);
+            if (_is_mp && global.mp_state == 3 && global.mp_is_host == 0 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0))
+            {
+                dr_area = 3;
+                mp_top_btn = 0;
+                dr_msg = "SADECE HOST OYUNU BASLATABILIR! HOST BEKLENIYOR...";
+                dr_msg_t = 180;
+                snd_play(snd_squeak);
+                dr_buf = 6;
+            }
+            else if (_is_mp && !_mp_has_ally)
+            {
+                dr_msg = "CO-OP ICIN LOBIDE EN AZ 1 ARKADASIN OLMALI!";
+                dr_msg_t = 180;
+                snd_play(snd_squeak);
+                dr_buf = 6;
+            }
+            else
+            {
+                dr_target = dr_sel;
+                dr_confirm_sel = 1;
+                dr_mode = 10;
+                snd_play(snd_select);
+                dr_buf = 6;
+            }
+        }
         else if (dr_area == 1)
         {
-            if (dr_btn == 0)
+            if (_is_mp && global.mp_state == 3 && global.mp_is_host == 0 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0))
             {
+                dr_msg = "SADECE HOST CO-OP KAYITLARINI YONETEBILIR!";
+                dr_msg_t = 150;
+                snd_play(snd_squeak);
+                dr_buf = 6;
+            }
+            else if (dr_btn == 0)
+            {
                 dr_mode = 1;
                 dr_area = 0;
                 snd_play(snd_select);
@@ -735,12 +2209,13 @@
             }
             else if (dr_btn == 2)
             {
+                var _npfx = _is_mp ? "MP_Slot" : "Slot";
                 var _nn = dr_count + 1;
-                var _cand = "Slot" + string(_nn);
+                var _cand = _npfx + string(_nn);
                 while (directory_exists(_cand))
                 {
                     _nn += 1;
-                    _cand = "Slot" + string(_nn);
+                    _cand = _npfx + string(_nn);
                 }
                 directory_create(_cand);
                 dr_sel = dr_count;
@@ -761,8 +2236,39 @@
                 room_goto(room_settings);
                 exit;
             }
+            else if (_is_mp && dr_btn == 1)
+            {
+                snd_play(snd_select);
+                global.open_skin_studio = 2;
+                room_goto(room_settings);
+                exit;
+            }
             else
             {
+                if (global.mp_state != 3)
+                {
+                    global.mp_mode = 0;
+                    if (global.gamein == 1 && variable_global_exists("savename") && string_copy(string_lower(string(global.savename)), 1, 7) == "mp_slot")
+                    {
+                        if (variable_global_exists("menu_room_id") && global.menu_room_id > 0)
+                        {
+                            room_set_persistent(global.menu_room_id, 0);
+                        }
+                        with (obj_mainchara)
+                        {
+                            instance_destroy();
+                        }
+                        with (obj_overworldcontroller)
+                        {
+                            instance_destroy();
+                        }
+                        caster_free(all);
+                        global.gamein = 0;
+                        global.menu_room_id = 0;
+                        global.actually_in_game = 0;
+                        global.menuStated = 0;
+                    }
+                }
                 snd_play(snd_squeak);
                 room_goto(room_intromenu);
                 exit;
@@ -773,9 +2279,9 @@
 draw_set_alpha(1);
 draw_set_halign(fa_left);
 draw_set_valign(fa_top);
-draw_set_color(make_color_rgb(8, 10, 24));
+draw_set_color(_is_mp ? make_color_rgb(22, 11, 5) : make_color_rgb(8, 10, 24));
 draw_rectangle(0, 0, 320, 240, false);
-draw_set_color(make_color_rgb(35, 45, 85));
+draw_set_color(_is_mp ? make_color_rgb(105, 55, 22) : make_color_rgb(35, 45, 85));
 for (var _st = 0; _st < 10; _st++)
 {
     var _sx = ((_st * 37) + 19) % 312;
@@ -783,8 +2289,8 @@
     draw_rectangle(_sx, _sy, _sx + 1, _sy + 1, false);
 }
 scr_setfont(fnt_maintext);
-var _hdr = "KAYIT DOSYALARI";
-var _hcol = 16777215;
+var _hdr = _is_mp ? "ÇOK OYUNCULU" : "KAYIT DOSYALARI";
+var _hcol = _is_mp ? make_color_rgb(255, 155, 45) : 16777215;
 if (dr_mode == 1)
 {
     _hdr = "KOPYALANACAK KAYDI SEÇ";
@@ -801,12 +2307,143 @@
     _hcol = 255;
 }
 draw_set_color(_hcol);
-scr_drawtext_centered(160, 6, _hdr);
+scr_drawtext_centered(160, _is_mp ? 2 : 6, _hdr);
 scr_setfont(fnt_small);
+var _dr_mv = variable_global_exists("mod_version") ? global.mod_version : "v3.0";
 draw_set_color(c_gray);
-draw_text(272, 10, string(dr_sel + 1) + "/" + string(dr_count));
-var _dr_mv = variable_global_exists("mod_version") ? global.mod_version : "v1.5";
-draw_text(18, 10, "PLUS " + _dr_mv);
+draw_text(14, _is_mp ? 6 : 10, "PLUS " + _dr_mv);
+var _host_ready_rm;
+if (_is_mp)
+{
+    draw_set_halign(fa_right);
+    var _lmax_sm = variable_global_exists("mp_lobby_max") ? clamp(global.mp_lobby_max, 2, 6) : 6;
+    if (global.mp_state == 3)
+    {
+        if (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1)
+        {
+            draw_set_color(c_aqua);
+            draw_text(308, 6, "TEST BOT (" + string(global.mp_member_cnt) + "/" + string(_lmax_sm) + ")");
+        }
+        else
+        {
+            draw_set_color((global.mp_member_cnt >= 2) ? c_lime : c_yellow);
+            draw_text(308, 6, "LOBIDE (" + string(global.mp_member_cnt) + "/" + string(_lmax_sm) + ")");
+        }
+    }
+    else if (global.mp_steam_ok == 1)
+    {
+        draw_set_color(make_color_rgb(255, 195, 110));
+        var _sn_top = (string_length(global.mp_my_name) > 12) ? string_copy(global.mp_my_name, 1, 12) : global.mp_my_name;
+        draw_text(308, 6, "STEAM: " + _sn_top);
+    }
+    else
+    {
+        draw_set_color(make_color_rgb(255, 100, 80));
+        draw_text(308, 6, "STEAM YOK");
+    }
+    draw_set_halign(fa_left);
+    if (mp_prev_state != global.mp_state)
+    {
+        if (global.mp_state == 3 && global.mp_is_host == 0)
+        {
+            dr_area = 3;
+            mp_top_btn = 0;
+        }
+        mp_prev_state = global.mp_state;
+    }
+    _host_ready_rm = 0;
+    if (global.mp_state == 3 && global.mp_is_host == 0)
+    {
+        for (var _hri = 0; _hri < global.mp_peer_cnt; _hri += 1)
+        {
+            var _hrv = global.mp_p_room[_hri];
+            if (_hrv >= 0 && _hrv != 306 && _hrv != 3 && _hrv != 288 && _hrv != 336 && global.mp_p_btl[_hri] == 0)
+            {
+                _host_ready_rm = 1;
+                break;
+            }
+        }
+    }
+    var _tcnt2 = 4;
+    var _tlbl;
+    if (global.mp_state == 3)
+    {
+        _tlbl[0] = (global.mp_is_host == 0) ? "HOST'A KATIL" : "HOST PANEL";
+        _tlbl[1] = "ARKADASLAR";
+        _tlbl[2] = "KOD KOPYALA";
+        _tlbl[3] = "AYRIL";
+    }
+    else
+    {
+        _tlbl[0] = "LOBI OLUSTUR";
+        _tlbl[1] = "CEVRIMICI";
+        _tlbl[2] = "ARKADASLAR";
+        _tlbl[3] = "KOD KATIL";
+    }
+    var _tbw = floor(296 / _tcnt2);
+    for (var _ti = 0; _ti < _tcnt2; _ti += 1)
+    {
+        var _tx1 = 12 + (_ti * _tbw) + 2;
+        var _tx2 = (12 + ((_ti + 1) * _tbw)) - 2;
+        var _tsel = dr_mode == 0 && dr_area == 3 && mp_top_btn == _ti;
+        var _is_hj = global.mp_state == 3 && global.mp_is_host == 0 && _ti == 0;
+        draw_set_color(_tsel ? make_color_rgb(72, 38, 12) : (_is_hj ? make_color_rgb(18, 48, 22) : make_color_rgb(38, 20, 8)));
+        draw_rectangle(_tx1, 21, _tx2, 37, false);
+        draw_set_color(_tsel ? c_yellow : (_is_hj ? c_lime : ((global.mp_state == 3 && _ti == 3) ? make_color_rgb(230, 85, 70) : make_color_rgb(255, 155, 50))));
+        draw_rectangle(_tx1, 21, _tx2, 37, true);
+        draw_set_halign(fa_center);
+        var _tw = string_width(_tlbl[_ti]);
+        var _tmax = _tx2 - _tx1 - 6;
+        var _tsc = (_tw > _tmax) ? (_tmax / _tw) : 1;
+        draw_set_color(_tsel ? c_yellow : (_is_hj ? c_lime : c_white));
+        draw_text_transformed((_tx1 + _tx2) * 0.5, 25, _tlbl[_ti], _tsc, 1, 0);
+        draw_set_halign(fa_left);
+    }
+    var _stline = global.mp_status_msg;
+    if (global.mp_state == 3)
+    {
+        if (global.mp_is_host == 0 && _host_ready_rm == 1)
+        {
+            _stline = "HOST OYUNDA! [HOST'A KATIL] ile yanina isinlan!";
+        }
+        else if (global.mp_is_host == 0)
+        {
+            _stline = "LOBIDE (" + string(global.mp_member_cnt) + "/" + string(_lmax_sm) + ") - HOST OYUNA GIRINCE [HOST'A KATIL] BAS!";
+        }
+        else if (global.mp_peer_cnt <= 0)
+        {
+            _stline = "KOD: " + global.mp_lobby_id + " (1/" + string(_lmax_sm) + ") - BASLAMAK ICIN EN AZ 1 ARKADAS BEKLE!";
+        }
+        else
+        {
+            _stline = "LOBI KODU: " + global.mp_lobby_id + "  (" + string(global.mp_member_cnt) + "/" + string(_lmax_sm) + " OYUNCU)";
+        }
+        draw_set_color(c_lime);
+    }
+    else if (global.mp_steam_ok != 1)
+    {
+        _stline = "STEAM BAGLI DEGIL! OYUNU STEAM'DEN BASLAT.";
+        draw_set_color(make_color_rgb(255, 115, 85));
+    }
+    else
+    {
+        if (_stline == "")
+        {
+            _stline = "Lobi olustur veya bir arkadasina katil! (Turuncu Slotlar)";
+        }
+        draw_set_color(make_color_rgb(255, 195, 110));
+    }
+    var _slw = string_width(_stline);
+    var _slsc = (_slw > 298) ? (298 / _slw) : 1;
+    draw_set_halign(fa_center);
+    draw_text_transformed(160, 41, _stline, _slsc, 1, 0);
+    draw_set_halign(fa_left);
+}
+else
+{
+    draw_set_color(c_gray);
+    draw_text(272, 10, string(dr_sel + 1) + "/" + string(dr_count));
+}
 for (var _vi = 0; _vi < 3; _vi++)
 {
     var _idx = dr_scroll + _vi;
@@ -814,19 +2451,19 @@
     {
         break;
     }
-    var _cy = 27 + (_vi * 48);
+    var _cy = _is_mp ? (52 + (_vi * 41)) : (27 + (_vi * 48));
     var _cx1 = 18;
     var _cx2 = 302;
-    var _cy2 = _cy + 43;
+    var _cy2 = _cy + (_is_mp ? 37 : 43);
     var _is_sel = dr_area == 0 && dr_sel == _idx && dr_mode < 10;
     var _is_src = dr_mode == 2 && dr_src == _idx;
     var _is_act = dr_slots[_idx] == dr_using;
-    draw_set_color(make_color_rgb(12, 14, 30));
+    draw_set_color(_is_mp ? make_color_rgb(34, 18, 8) : make_color_rgb(12, 14, 30));
     draw_rectangle(_cx1, _cy, _cx2, _cy2, false);
-    var _bcol = make_color_rgb(100, 110, 140);
+    var _bcol = _is_mp ? make_color_rgb(155, 92, 42) : make_color_rgb(100, 110, 140);
     if (_is_act)
     {
-        _bcol = make_color_rgb(150, 210, 255);
+        _bcol = _is_mp ? make_color_rgb(255, 165, 55) : make_color_rgb(150, 210, 255);
     }
     if (_is_src)
     {
@@ -841,7 +2478,7 @@
     draw_rectangle(_cx1 + 1, _cy + 1, _cx2 - 1, _cy2 - 1, true);
     if (_is_sel)
     {
-        draw_sprite(spr_heartsmall, 0, _cx1 - 12, _cy + 17);
+        draw_sprite(spr_heartsmall, 0, _cx1 - 12, _cy + (_is_mp ? 14 : 17));
     }
     scr_setfont(fnt_maintext);
     var _num = "[" + string(_idx + 1) + "] ";
@@ -854,8 +2491,8 @@
         {
             _nm = string_copy(_nm, 1, 9);
         }
-        draw_text(_cx1 + 8, _cy + 4, _num + _nm);
-        draw_text(_cx1 + 148, _cy + 4, "SV " + string(dr_lv[_idx]));
+        draw_text(_cx1 + 8, _cy + (_is_mp ? 2 : 4), _num + _nm);
+        draw_text(_cx1 + 148, _cy + (_is_mp ? 2 : 4), "SV " + string(dr_lv[_idx]));
         var _tm = dr_time[_idx];
         var _mn = floor(_tm / 1800);
         var _sc = floor(((_tm / 1800) - _mn) * 60);
@@ -865,30 +2502,58 @@
         }
         var _scs = (_sc < 10) ? ("0" + string(_sc)) : string(_sc);
         var _ts = string(_mn) + ":" + _scs;
-        draw_text(_cx2 - 8 - string_width(_ts), _cy + 4, _ts);
+        draw_text(_cx2 - 8 - string_width(_ts), _cy + (_is_mp ? 2 : 4), _ts);
         var _rnm = scr_roomname(dr_room[_idx]);
         if (dr_unsaved[_idx] == 1)
         {
             _rnm += " *";
         }
         draw_set_color(_is_sel ? c_white : c_ltgray);
-        draw_text(_cx1 + 8, _cy + 22, _rnm);
+        draw_text(_cx1 + 8, _cy + (_is_mp ? 18 : 22), _rnm);
     }
     else
     {
         draw_set_color(_is_sel ? c_yellow : c_gray);
-        draw_text(_cx1 + 8, _cy + 6, _num + "[ BOŞ ]");
+        draw_text(_cx1 + 8, _cy + (_is_mp ? 4 : 6), _num + "[ BOŞ ]");
         scr_setfont(fnt_small);
-        draw_set_color(make_color_rgb(120, 125, 150));
-        draw_text(_cx1 + 10, _cy + 26, "YENI OYUN BASLATMAK ICIN SEC");
+        draw_set_color(_is_mp ? make_color_rgb(150, 105, 72) : make_color_rgb(120, 125, 150));
+        draw_text(_cx1 + 10, _cy + (_is_mp ? 22 : 26), "YENI OYUN BASLATMAK ICIN SEC");
     }
     if (_is_act)
     {
         scr_setfont(fnt_small);
-        draw_set_color(c_aqua);
-        draw_text(_cx2 - 48, _cy + 28, "[AKTIF]");
+        draw_set_color(_is_mp ? make_color_rgb(255, 185, 65) : c_aqua);
+        draw_text(_cx2 - 48, _cy + (_is_mp ? 23 : 28), "[AKTIF]");
     }
 }
+if (_is_mp && global.mp_state == 3 && global.mp_is_host == 0 && dr_mode == 0 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0))
+{
+    draw_set_alpha(0.92);
+    draw_set_color(make_color_rgb(24, 14, 6));
+    draw_rectangle(16, 51, 304, 171, false);
+    draw_set_alpha(1);
+    draw_set_color(_host_ready_rm ? c_lime : make_color_rgb(255, 165, 55));
+    draw_rectangle(16, 51, 304, 171, true);
+    draw_rectangle(18, 53, 302, 169, true);
+    scr_setfont(fnt_maintext);
+    draw_set_color(_host_ready_rm ? c_lime : c_yellow);
+    scr_drawtext_centered(160, 74, _host_ready_rm ? "HOST OYUNDA!" : "HOST BEKLENİYOR...");
+    scr_setfont(fnt_small);
+    draw_set_color(c_white);
+    if (_host_ready_rm)
+    {
+        scr_drawtext_centered(160, 106, "YUKARIDAKI [HOST'A KATIL] BUTONUNA BAS");
+        scr_drawtext_centered(160, 122, "VE HOST'UN ODASINA ANINDA ISINLAN!");
+    }
+    else
+    {
+        scr_drawtext_centered(160, 102, "SADECE HOST OYUNU BASLATABILIR.");
+        scr_drawtext_centered(160, 118, "HOST BIR KAYIT SECTIGINDE OTOMATIK");
+        scr_drawtext_centered(160, 132, "OLARAK OYUNA KATILACAKSIN!");
+    }
+    draw_set_color(c_gray);
+    scr_drawtext_centered(160, 152, "BU SIRADA ASAGIDAN SKIN / RUH SECEBILIRSIN");
+}
 scr_setfont(fnt_small);
 draw_set_color(c_yellow);
 if (dr_scroll > 0)
@@ -918,21 +2583,39 @@
     }
     draw_text(_r1x[_b1], 175, _r1lbl[_b1]);
 }
-var _r2lbl;
-_r2lbl[0] = "Kayıt Araçları";
-_r2lbl[1] = "Geri";
-var _r2x;
-_r2x[0] = 28;
-_r2x[1] = 232;
-for (var _b2 = 0; _b2 < 2; _b2++)
+var _r2cnt = _is_mp ? 3 : 2;
+var _r2x, _r2lbl;
+if (_is_mp)
 {
+    _r2lbl[0] = "Kayıt Araçları";
+    _r2lbl[1] = "Skin / Ruh";
+    _r2lbl[2] = "Geri";
+    _r2x[0] = 22;
+    _r2x[1] = 160;
+    _r2x[2] = 266;
+}
+else
+{
+    _r2lbl[0] = "Kayıt Araçları";
+    _r2lbl[1] = "Geri";
+    _r2x[0] = 28;
+    _r2x[1] = 232;
+}
+for (var _b2 = 0; _b2 < _r2cnt; _b2++)
+{
     var _sel2 = dr_mode == 0 && dr_area == 2 && dr_btn == _b2;
-    draw_set_color(_sel2 ? c_yellow : ((dr_mode == 0) ? c_white : c_dkgray));
+    var _r2col = 16777215;
+    if (_is_mp && _b2 == 1)
+    {
+        _r2col = make_color_rgb(100, 235, 255);
+    }
+    draw_set_color(_sel2 ? c_yellow : ((dr_mode == 0) ? _r2col : c_dkgray));
     if (_sel2)
     {
-        draw_sprite(spr_heartsmall, 0, _r2x[_b2] - 12, 199);
+        draw_sprite(spr_heartsmall, 0, _r2x[_b2] - 11, 199);
     }
-    draw_text(_r2x[_b2], 195, _r2lbl[_b2]);
+    var _r2sc = (_is_mp && _b2 == 0) ? 0.86 : 1;
+    draw_text_transformed(_r2x[_b2], 195, _r2lbl[_b2], _r2sc, 1, 0);
 }
 scr_setfont(fnt_small);
 if (dr_msg_t > 0)
@@ -945,12 +2628,22 @@
     draw_set_color(c_gray);
     var _dkc = "Z";
     var _dkx = "X";
-    if (variable_global_exists("key_confirm"))
+    if (variable_global_exists("using_gamepad") && global.using_gamepad == 1)
     {
-        _dkc = scr_keyname(global.key_confirm);
-        _dkx = scr_keyname(global.key_cancel);
+        var _dgi = variable_global_exists("gp_active_id") ? global.gp_active_id : -1;
+        _dkc = (_dgi >= 0 && variable_global_exists("gp_btn0")) ? scr_gpname(global.gp_btn0) : ("TUS " + string(global.button0));
+        _dkx = (_dgi >= 0 && variable_global_exists("gp_btn1")) ? scr_gpname(global.gp_btn1) : ("TUS " + string(global.button1));
+        scr_drawtext_centered(160, 222, _dkc + ": SEC    " + _dkx + ": GERI");
     }
-    scr_drawtext_centered(160, 222, _dkc + "/ENTER: SEC    " + _dkx + "/ESC: GERI");
+    else
+    {
+        if (variable_global_exists("key_confirm"))
+        {
+            _dkc = scr_keyname(global.key_confirm);
+            _dkx = scr_keyname(global.key_cancel);
+        }
+        scr_drawtext_centered(160, 222, _dkc + "/ENTER: SEC    " + _dkx + "/ESC: GERI");
+    }
 }
 if (dr_mode >= 10)
 {
```

### ~ `gml_Object_obj_savepoint_fake_Draw_0` (changed)
```diff
--- vanilla/gml_Object_obj_savepoint_fake_Draw_0
+++ modded/gml_Object_obj_savepoint_fake_Draw_0
@@ -6,7 +6,7 @@
 {
     if (con == 0)
     {
-        audio_play_sound(snd_heal_c, 90, false);
+        snd_play(snd_heal_c);
         con = 1;
         drawthis = 1;
         alarm[4] = 90 * global.fps_scale;
```

### ~ `gml_Object_obj_screen_Other_4` (changed)
```diff
--- vanilla/gml_Object_obj_screen_Other_4
+++ modded/gml_Object_obj_screen_Other_4
@@ -1,4 +1,5 @@
-window_set_caption("UNDERTALE");
+global.mp_no_plural = 0;
+window_set_caption("UNDERTALE: TÜRKÇE PLUS v3.1.3");
 if (room == room_fire_operatest)
 {
     window_set_caption("UNDERTALE Müzikali");
```

### ~ `gml_Object_obj_settingsmenu_Create_0` (changed)
```diff
--- vanilla/gml_Object_obj_settingsmenu_Create_0
+++ modded/gml_Object_obj_settingsmenu_Create_0
@@ -154,6 +154,7 @@
 se_bag_sel = 0;
 se_wait_key = -1;
 se_wait_gp = -1;
+se_wait_gp_t = 0;
 se_room_max = 337;
 global.ut_typing = 0;
 global.ut_rebinding = 0;
@@ -358,6 +359,35 @@
     menu_engage = 0;
     IsTobyIs = 0;
 }
+sk_sel = 0;
+sk_scroll = 0;
+sk_cnt = 0;
+sk_need_scan = 0;
+sk_prev_idx = -1;
+sk_prev_dir = 0;
+sk_prev_t = 0;
+sk_prev_f = 0;
+sk_msg = "";
+sk_msg_t = 0;
+sk_xd_err = "";
+sk_pending_apply_name = "";
+sk_pending_apply_cnt = "";
+sl_sel = 0;
+sl_scroll = 0;
+sl_cnt = 0;
+sl_need_scan = 0;
+sl_prev_idx = -1;
+sl_prev_spr = -1;
+sl_prev_owned = 0;
+sl_prev_t = 0;
+sl_prev_frame = 0;
+sl_msg = "";
+sl_msg_t = 0;
+for (var _pi = 0; _pi < 4; _pi += 1)
+{
+    sk_prev_spr[_pi] = -1;
+    sk_prev_owned[_pi] = 0;
+}
 finish = 0;
 cr_scroll = 0;
 cr_auto = 1;
@@ -366,6 +396,8 @@
 ach_rst_mode = 0;
 ach_rst_sel = 0;
 se_return_main = 0;
+se_return_coop = 0;
+se_return_game = 0;
 if (variable_global_exists("open_achievements") && global.open_achievements == 1)
 {
     global.open_achievements = 0;
@@ -373,6 +405,79 @@
     custom_menu = 21;
     ach_sel = 0;
     ach_scroll = 0;
+    se_buf = 6;
+    intro = 0;
+    menu_engage = 0;
+    IsTobyIs = 0;
+}
+if (variable_global_exists("open_skin_studio") && global.open_skin_studio > 0)
+{
+    var _oss = global.open_skin_studio;
+    global.open_skin_studio = 0;
+    if (_oss == 3)
+    {
+        se_return_game = 1;
+    }
+    else if (_oss == 2)
+    {
+        se_return_coop = 1;
+    }
+    else
+    {
+        se_return_main = 1;
+    }
+    custom_menu = 22;
+    sk_need_scan = 1;
+    sk_sel = 0;
+    sk_scroll = 0;
+    sk_msg = "";
+    sk_msg_t = 0;
+    sk_xd_err = "";
+    se_buf = 6;
+    intro = 0;
+    menu_engage = 0;
+    IsTobyIs = 0;
+}
+bug_sel = 0;
+bug_typing = 0;
+bug_where = "";
+if (variable_global_exists("menu_room_id") && global.menu_room_id > 0 && room_exists(global.menu_room_id))
+{
+    bug_where = "Oda: " + room_get_name(global.menu_room_id) + " (ID " + string(global.menu_room_id) + ")";
+}
+bug_desc = "";
+bug_sender = (variable_global_exists("mp_my_name") && global.mp_my_name != "") ? global.mp_my_name : "";
+bug_files_cnt = 0;
+bug_file[0] = "";
+bug_file[1] = "";
+bug_file[2] = "";
+bug_sending = 0;
+bug_send_t = 0;
+bug_msg = "";
+bug_msg_col = 65280;
+bug_msg_t = 0;
+if (variable_global_exists("open_bug_report") && global.open_bug_report == 1)
+{
+    global.open_bug_report = 0;
+    se_return_main = 1;
+    custom_menu = 24;
+    bug_sel = 0;
+    bug_typing = 0;
+    se_buf = 6;
+    intro = 0;
+    menu_engage = 0;
+    IsTobyIs = 0;
+}
+upd_sel = 0;
+upd_restart_t = 0;
+upd_auto_trig = 0;
+if (variable_global_exists("open_updater") && global.open_updater == 1)
+{
+    global.open_updater = 0;
+    se_return_main = 1;
+    custom_menu = 25;
+    upd_sel = 0;
+    upd_restart_t = 0;
     se_buf = 6;
     intro = 0;
     menu_engage = 0;
```

### ~ `gml_Object_obj_settingsmenu_Draw_0` (changed)
```diff
--- vanilla/gml_Object_obj_settingsmenu_Draw_0
+++ modded/gml_Object_obj_settingsmenu_Draw_0
@@ -1,20 +1,30 @@
 if (custom_menu >= 10)
 {
+    var _is_gp = variable_global_exists("using_gamepad") && global.using_gamepad == 1;
+    var _gp_cur = variable_global_exists("gp_active_id") ? global.gp_active_id : -1;
     var _hku = "YUKARI";
     var _hkd = "ASAGI";
     var _hkl = "SOL";
     var _hkr = "SAG";
     var _hkc = "Z";
     var _hkx = "X";
-    if (variable_global_exists("key_up"))
+    var _hkm = "C";
+    if (_is_gp)
     {
-        _hku = scr_keyname(global.key_up);
-        _hkd = scr_keyname(global.key_down);
-        _hkl = scr_keyname(global.key_left);
-        _hkr = scr_keyname(global.key_right);
-        _hkc = scr_keyname(global.key_confirm);
-        _hkx = scr_keyname(global.key_cancel);
+        _hkc = (_gp_cur >= 0 && variable_global_exists("gp_btn0")) ? scr_gpname(global.gp_btn0) : ("TUS " + string(global.button0));
+        _hkx = (_gp_cur >= 0 && variable_global_exists("gp_btn1")) ? scr_gpname(global.gp_btn1) : ("TUS " + string(global.button1));
+        _hkm = (_gp_cur >= 0 && variable_global_exists("gp_btn2")) ? scr_gpname(global.gp_btn2) : ("TUS " + string(global.button2));
     }
+    else if (variable_global_exists("key_up"))
+    {
+        _hku = string_replace_all(string_replace_all(scr_keyname(global.key_up), "Ş", "S"), "Ğ", "G");
+        _hkd = string_replace_all(string_replace_all(scr_keyname(global.key_down), "Ş", "S"), "Ğ", "G");
+        _hkl = string_replace_all(string_replace_all(scr_keyname(global.key_left), "Ş", "S"), "Ğ", "G");
+        _hkr = string_replace_all(string_replace_all(scr_keyname(global.key_right), "Ş", "S"), "Ğ", "G");
+        _hkc = string_replace_all(string_replace_all(scr_keyname(global.key_confirm), "Ş", "S"), "Ğ", "G");
+        _hkx = string_replace_all(string_replace_all(scr_keyname(global.key_cancel), "Ş", "S"), "Ğ", "G");
+        _hkm = string_replace_all(string_replace_all(scr_keyname(global.key_menu), "Ş", "S"), "Ğ", "G");
+    }
     draw_set_alpha(1);
     draw_set_color(c_black);
     ossafe_fill_rectangle(0, 0, 320, 240);
@@ -33,7 +43,7 @@
     var _ok = 0;
     var _bk = 0;
     var _bs = 0;
-    var _sh = keyboard_check(vk_shift);
+    var _sh = keyboard_check(vk_shift) || (_gp_cur >= 0 && (gamepad_button_check(_gp_cur, gp_shoulderl) || gamepad_button_check(_gp_cur, gp_shoulderr)));
     var _step = 1;
     if (_sh)
     {
@@ -43,14 +53,18 @@
     {
         se_buf -= 1;
     }
-    else if (custom_menu != 14 && se_wait_key < 0 && se_wait_gp < 0)
+    else if (custom_menu != 14 && se_wait_key < 0 && se_wait_gp < 0 && bug_typing == 0)
     {
+        var _w_ok = global.key_up != 87 && global.key_down != 87 && global.key_left != 87 && global.key_right != 87 && global.key_confirm != 87 && global.key_cancel != 87 && global.key_menu != 87;
+        var _s_ok = global.key_up != 83 && global.key_down != 83 && global.key_left != 83 && global.key_right != 83 && global.key_confirm != 83 && global.key_cancel != 83 && global.key_menu != 83;
+        var _a_ok = global.key_up != 65 && global.key_down != 65 && global.key_left != 65 && global.key_right != 65 && global.key_confirm != 65 && global.key_cancel != 65 && global.key_menu != 65;
+        var _d_ok = global.key_up != 68 && global.key_down != 68 && global.key_left != 68 && global.key_right != 68 && global.key_confirm != 68 && global.key_cancel != 68 && global.key_menu != 68;
         var _vd = 0;
-        if (keyboard_check(vk_down) || keyboard_check(ord("S")))
+        if (keyboard_check(vk_down) || (_s_ok && keyboard_check(ord("S"))))
         {
             _vd = 1;
         }
-        else if (keyboard_check(vk_up) || keyboard_check(ord("W")))
+        else if (keyboard_check(vk_up) || (_w_ok && keyboard_check(ord("W"))))
         {
             _vd = -1;
         }
@@ -91,11 +105,11 @@
             se_rep_vt = 0;
         }
         var _hd = 0;
-        if (keyboard_check(vk_right) || keyboard_check(ord("D")))
+        if (keyboard_check(vk_right) || (_d_ok && keyboard_check(ord("D"))))
         {
             _hd = 1;
         }
-        else if (keyboard_check(vk_left) || keyboard_check(ord("A")))
+        else if (keyboard_check(vk_left) || (_a_ok && keyboard_check(ord("A"))))
         {
             _hd = -1;
         }
@@ -139,6 +153,26 @@
         _bk = control_check_pressed(1) || keyboard_check_pressed(vk_escape);
         _bs = keyboard_check_pressed(vk_backspace);
     }
+    if (custom_menu >= 10 && custom_menu < 21)
+    {
+        var _is_sfx_row = custom_menu == 10 && se_sel == 2;
+        if (_up || _dn)
+        {
+            snd_play(snd_squeak);
+        }
+        else if ((_lt || _rt) && !_is_sfx_row)
+        {
+            snd_play(snd_squeak);
+        }
+        else if (_ok && !_is_sfx_row)
+        {
+            snd_play(snd_select);
+        }
+        else if (_bk)
+        {
+            snd_play(snd_squeak);
+        }
+    }
     if (custom_menu == 10)
     {
         if (_up)
@@ -151,6 +185,11 @@
         }
         if (_bk || (se_sel == 0 && _ok))
         {
+            ossafe_ini_open("config.ini");
+            ini_write_real("Audio", "music", global.music_vol);
+            ini_write_real("Audio", "sfx", global.sfx_vol);
+            ini_write_real("General", "fps", 30 * global.fps_scale);
+            ossafe_ini_close();
             custom_menu = 0;
             buffer = 5;
             menu_engage = 0;
@@ -181,18 +220,12 @@
                 }
                 _mv_chg = 1;
             }
-            if (_mv_chg && variable_global_exists("mus_base_vol"))
+            if (_mv_chg)
             {
-                var _mk = ds_map_find_first(global.mus_base_vol);
-                var _msz = ds_map_size(global.mus_base_vol);
-                for (var _mi = 0; _mi < _msz; _mi++)
-                {
-                    if (audio_exists(_mk))
-                    {
-                        audio_sound_gain(_mk, ds_map_find_value(global.mus_base_vol, _mk) * global.music_vol, 0);
-                    }
-                    _mk = ds_map_find_next(global.mus_base_vol, _mk);
-                }
+                scr_audio_apply_vol();
+                ossafe_ini_open("config.ini");
+                ini_write_real("Audio", "music", global.music_vol);
+                ossafe_ini_close();
             }
         }
         else if (se_sel == 2)
@@ -222,6 +255,10 @@
             }
             if (_sv_chg)
             {
+                scr_audio_apply_vol();
+                ossafe_ini_open("config.ini");
+                ini_write_real("Audio", "sfx", global.sfx_vol);
+                ossafe_ini_close();
                 snd_play(snd_select);
             }
         }
@@ -545,7 +582,7 @@
         {
             _gm_s = "AÇIK";
         }
-        var _mk_lbl = scr_keyname(global.key_menu);
+        var _mk_lbl = _hkm;
         var _it;
         _it[0] = scr_gettext("joyconfig_exit");
         _it[1] = "KAYIT EDİTÖRÜ";
@@ -1043,7 +1080,7 @@
             draw_text(16, 206, "Oda: " + room_get_name(se_room));
         }
         draw_set_color(c_gray);
-        draw_text(16, 224, "A/D-YON: TUT=HIZLI  0-9: YAZ  SHIFT: x10");
+        draw_text(16, 224, _is_gp ? ("YON: DEGISTIR  LB/RB: x10  " + _hkx + ": GERI") : "A/D-YON: TUT=HIZLI  0-9: YAZ  SHIFT: x10");
     }
     else if (custom_menu == 13)
     {
@@ -1149,14 +1186,17 @@
                         se_name = string_copy(se_name, 1, _ln_d - 1);
                     }
                 }
-                if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_escape) || keyboard_check_pressed(vk_tab))
+                var _gp_kb_exit = _gp_cur >= 0 && (gamepad_button_check_pressed(_gp_cur, global.gp_btn1) || gamepad_button_check_pressed(_gp_cur, gp_start));
+                if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_escape) || keyboard_check_pressed(vk_tab) || _gp_kb_exit)
                 {
                     se_kb_direct = 0;
                     global.ut_typing = 0;
                     se_kb_i = 38;
                     se_buf = 6;
                     keyboard_string = "";
-                    control_clear();
+                    control_clear(0);
+                    control_clear(1);
+                    control_clear(2);
                 }
             }
             else
@@ -1431,14 +1471,16 @@
                                 if (_pid == 0)
                                 {
                                     global.gold = 100;
-                                    global.plot = 22;
+                                    global.plot = 24;
+                                    global.flag[45] = 0;
                                 }
                                 else if (_pid == 1)
                                 {
                                     global.lv = 7;
                                     global.kills = 20;
                                     global.gold = 350;
-                                    global.plot = 22;
+                                    global.plot = 24;
+                                    global.flag[45] = 0;
                                     global.flag[202] = 20;
                                     global.item[0] = 11;
                                     global.item[1] = 7;
@@ -2045,7 +2087,7 @@
         }
         scr_setfont(fnt_small);
         draw_set_color(c_gray);
-        draw_text(16, 224, "A/D-YON: TUT=HIZLI  0-9: YAZ  SHIFT: x10");
+        draw_text(16, 224, _is_gp ? ("YON: DEGISTIR  LB/RB: x10  " + _hkx + ": GERI") : "A/D-YON: TUT=HIZLI  0-9: YAZ  SHIFT: x10");
     }
     else if (custom_menu == 16)
     {
@@ -2112,9 +2154,10 @@
         scr_setfont(fnt_small);
         draw_set_color(c_gray);
         draw_set_color(c_aqua);
-        draw_text(16, 188, "SAVAS ICINDE [F6] ILE AYARLAR ACILABILIR.");
+        var _c16_btl = (_is_gp && _gp_cur >= 0 && variable_global_exists("gp_pause_btn") && global.gp_pause_btn >= 0) ? ("[" + scr_gpname(global.gp_pause_btn) + "]") : "[F6]";
+        draw_text(16, 188, "SAVAS ICINDE " + _c16_btl + " ILE AYARLAR ACILABILIR.");
         draw_set_color(c_gray);
-        draw_text(16, 206, "Atanan tuslar oyun ici uyarilarda da degisir.");
+        draw_text(16, 206, "ATANAN TUSLAR OYUN ICI UYARILARDA DA DEGISIR.");
         draw_text(16, 224, _hkc + ": SEC   " + _hkx + ": GERI");
     }
     else if (custom_menu == 17)
@@ -2239,7 +2282,9 @@
                         ossafe_ini_close();
                         ossafe_savedata_save();
                         keyboard_clear(_picked);
-                        control_clear();
+                        control_clear(0);
+                        control_clear(1);
+                        control_clear(2);
                         se_wait_key = -1;
                         global.ut_rebinding = 0;
                         se_buf = 8;
@@ -2359,52 +2404,71 @@
     }
     else if (custom_menu == 18)
     {
-        var _gpid = -1;
-        for (var _gi2 = 0; _gi2 < 4; _gi2++)
+        var _gpid = _gp_cur;
+        if (_gpid < 0)
         {
-            if (gamepad_is_connected(_gi2))
+            for (var _gi2 = 0; _gi2 < 12; _gi2++)
             {
-                _gpid = _gi2;
-                break;
+                if (gamepad_is_connected(_gi2))
+                {
+                    _gpid = _gi2;
+                    break;
+                }
             }
         }
         var _has_pad = _gpid >= 0 || obj_time.j_ch > 0;
         if (se_wait_gp >= 0)
         {
-            if (se_buf <= 0)
+            global.ut_rebinding = 1;
+            se_wait_gp_t -= 1;
+            if (se_wait_gp_t <= 0 || keyboard_check_pressed(vk_escape))
             {
-                if (keyboard_check_pressed(vk_escape))
-                {
-                    se_wait_gp = -1;
-                    se_buf = 6;
-                }
-                else if (_gpid >= 0)
+                se_wait_gp = -1;
+                global.ut_rebinding = 0;
+                se_buf = 6;
+                se_msg = "Tuş atama iptal edildi.";
+                se_msg_t = 90;
+                control_clear(0);
+                control_clear(1);
+                control_clear(2);
+            }
+            else if (se_buf <= 0)
+            {
+                if (_gpid >= 0)
                 {
                     for (var _gb = 0; _gb < 12; _gb++)
                     {
                         var _btn_c = se_gp_list[_gb];
-                        if (gamepad_button_check(_gpid, _btn_c))
+                        if (gamepad_button_check_pressed(_gpid, _btn_c))
                         {
-                            if (se_wait_gp == 0)
-                            {
-                                global.gp_btn0 = _btn_c;
-                            }
-                            if (se_wait_gp == 1)
-                            {
-                                global.gp_btn1 = _btn_c;
-                            }
-                            if (se_wait_gp == 2)
+                            var _gcur;
+                            _gcur[0] = global.gp_btn0;
+                            _gcur[1] = global.gp_btn1;
+                            _gcur[2] = global.gp_btn2;
+                            var _gold = _gcur[se_wait_gp];
+                            for (var _gsw = 0; _gsw < 3; _gsw++)
                             {
-                                global.gp_btn2 = _btn_c;
+                                if (_gsw != se_wait_gp && _gcur[_gsw] == _btn_c)
+                                {
+                                    _gcur[_gsw] = _gold;
+                                }
                             }
+                            _gcur[se_wait_gp] = _btn_c;
+                            global.gp_btn0 = _gcur[0];
+                            global.gp_btn1 = _gcur[1];
+                            global.gp_btn2 = _gcur[2];
                             ossafe_ini_open("config.ini");
                             ini_write_real("Gamepad", "b0", global.gp_btn0);
                             ini_write_real("Gamepad", "b1", global.gp_btn1);
                             ini_write_real("Gamepad", "b2", global.gp_btn2);
                             ossafe_ini_close();
                             ossafe_savedata_save();
+                            control_clear(0);
+                            control_clear(1);
+                            control_clear(2);
                             se_wait_gp = -1;
-                            se_buf = 12;
+                            global.ut_rebinding = 0;
+                            se_buf = 10;
                             se_msg = "Kontrolcü tuşu atandı: " + scr_gpname(_btn_c);
                             se_msg_t = 120;
                             break;
@@ -2417,25 +2481,33 @@
                     {
                         if (joystick_check_button(obj_time.j_ch, _jb))
                         {
-                            if (se_wait_gp == 0)
-                            {
-                                global.button0 = _jb;
-                            }
-                            if (se_wait_gp == 1)
-                            {
-                                global.button1 = _jb;
-                            }
-                            if (se_wait_gp == 2)
+                            var _jcur;
+                            _jcur[0] = global.button0;
+                            _jcur[1] = global.button1;
+                            _jcur[2] = global.button2;
+                            var _jold = _jcur[se_wait_gp];
+                            for (var _jsw = 0; _jsw < 3; _jsw++)
                             {
-                                global.button2 = _jb;
+                                if (_jsw != se_wait_gp && _jcur[_jsw] == _jb)
+                                {
+                                    _jcur[_jsw] = _jold;
+                                }
                             }
+                            _jcur[se_wait_gp] = _jb;
+                            global.button0 = _jcur[0];
+                            global.button1 = _jcur[1];
+                            global.button2 = _jcur[2];
                             ossafe_ini_open("config.ini");
                             ini_write_real("joypad1", "b0", global.button0);
                             ini_write_real("joypad1", "b1", global.button1);
                             ini_write_real("joypad1", "b2", global.button2);
                             ossafe_ini_close();
                             ossafe_savedata_save();
+                            control_clear(0);
+                            control_clear(1);
+                            control_clear(2);
                             se_wait_gp = -1;
+                            global.ut_rebinding = 0;
                             se_buf = 12;
                             se_msg = "Joystick tuşu atandı: " + string(_jb);
                             se_msg_t = 120;
@@ -2447,6 +2519,7 @@
         }
         else
         {
+            global.ut_rebinding = 0;
             if (_up)
             {
                 se_sel = (se_sel + 5) % 6;
@@ -2457,6 +2530,7 @@
             }
             if (_bk || (se_sel == 0 && _ok))
             {
+                global.ut_rebinding = 0;
                 custom_menu = 16;
                 se_sel = 2;
                 se_buf = 5;
@@ -2467,6 +2541,8 @@
                 if (_has_pad)
                 {
                     se_wait_gp = se_sel - 1;
+                    se_wait_gp_t = 150 * global.fps_scale;
+                    global.ut_rebinding = 1;
                     se_buf = 10;
                 }
                 else
@@ -2477,14 +2553,27 @@
             }
             else if (se_sel == 4)
             {
+                var _as_chg = 0;
                 if (_rt)
                 {
                     global.analog_sense = clamp(global.analog_sense + 0.05, 0.05, 0.6);
+                    _as_chg = 1;
                 }
                 if (_lt)
                 {
                     global.analog_sense = clamp(global.analog_sense - 0.05, 0.05, 0.6);
+                    _as_chg = 1;
                 }
+                if (_as_chg)
+                {
+                    if (_gpid >= 0)
+                    {
+                        gamepad_set_axis_deadzone(_gpid, global.analog_sense);
+                    }
+                    ossafe_ini_open("config.ini");
+                    ini_write_real("joypad1", "as", global.analog_sense);
+                    ossafe_ini_close();
+                }
             }
             else if (se_sel == 5 && _ok)
             {
@@ -2571,7 +2660,8 @@
         if (se_wait_gp >= 0)
         {
             draw_set_color(c_lime);
-            draw_text(16, 206, "Kontrolcude atamak istedigin tusa bas (ESC: iptal)");
+            var _rem_s = max(1, ceil(se_wait_gp_t / (30 * global.fps_scale)));
+            draw_text(16, 206, "Tusa bas... (ESC / " + string(_rem_s) + " sn: iptal)");
         }
         else if (se_msg_t > 0)
         {
@@ -2579,18 +2669,18 @@
             draw_text(16, 206, se_msg);
         }
         draw_set_color(c_gray);
-        draw_text(16, 224, _hkc + ": TUS ATA  " + _hkl + "/" + _hkr + ": ANALOG  ESC: GERI");
+        draw_text(16, 224, _hkc + ": TUS ATA  " + _hkl + "/" + _hkr + ": ANALOG  " + _hkx + ": GERI");
     }
     else if (custom_menu == 19)
     {
         if (_up)
         {
-            se_sel = (se_sel + 3) % 4;
+            se_sel = (se_sel + 4) % 5;
             snd_play(snd_squeak);
         }
         if (_dn)
         {
-            se_sel = (se_sel + 1) % 4;
+            se_sel = (se_sel + 1) % 5;
             snd_play(snd_squeak);
         }
         if (_bk || (se_sel == 0 && _ok))
@@ -2621,29 +2711,37 @@
         }
         if (se_sel == 3 && _ok)
         {
-            var _ml = "4hesap677@gmail.com";
-            var _rinfo = (variable_global_exists("menu_room_id") && global.menu_room_id > 0) ? string(global.menu_room_id) : string(room);
-            clipboard_set_text(_ml);
-            url_open("mailto:4hesap677@gmail.com?subject=Undertale%20TR%20Hata%20Bildirimi&body=Oda%20ID:%20" + _rinfo + "%0ASurum:%20UNDERTALE%3A%20T%C3%9CRK%C3%87E%20PLUS%20v1.5%0AHata%20Aciklamasi:%20");
+            custom_menu = 24;
+            bug_sel = 0;
+            bug_typing = 0;
+            se_buf = 6;
             snd_play(snd_select);
-            se_msg = "Mail acildi ve 4hesap677@gmail.com kopyalandi!";
-            se_msg_t = 180;
-            se_buf = 8;
+            exit;
         }
+        if (se_sel == 4 && _ok)
+        {
+            custom_menu = 25;
+            upd_sel = 0;
+            upd_restart_t = 0;
+            upd_auto_trig = 0;
+            se_buf = 6;
+            snd_play(snd_select);
+            exit;
+        }
         draw_set_color(c_yellow);
-        scr_drawtext_centered(160, 10, "HAKKINDA VE İLETİŞİM");
-        var _ab_mv = variable_global_exists("mod_version") ? global.mod_version : "v1.5";
+        scr_drawtext_centered(160, 8, "HAKKINDA VE İLETİŞİM");
+        var _ab_mv = variable_global_exists("mod_version") ? global.mod_version : "v3.0";
         scr_setfont(fnt_small);
         draw_set_color(c_aqua);
-        scr_drawtext_centered(160, 27, "UNDERTALE: TÜRKÇE PLUS " + _ab_mv);
+        scr_drawtext_centered(160, 24, "UNDERTALE: TÜRKÇE PLUS " + _ab_mv);
         scr_setfont(fnt_maintext);
         draw_set_color((se_sel == 0) ? c_yellow : c_white);
         if (se_sel == 0)
         {
-            draw_sprite(spr_heartsmall, 0, 10, 46);
+            draw_sprite(spr_heartsmall, 0, 10, 42);
         }
-        draw_text(24, 42, scr_gettext("joyconfig_exit"));
-        var _sy1 = 76;
+        draw_text(24, 38, scr_gettext("joyconfig_exit"));
+        var _sy1 = 68;
         draw_set_color(c_yellow);
         draw_rectangle(24, _sy1 + 5, 36, _sy1 + 7, false);
         draw_rectangle(29, _sy1, 31, _sy1 + 12, false);
@@ -2653,7 +2751,7 @@
             draw_sprite(spr_heartsmall, 0, 10, _sy1 + 3);
         }
         draw_text(48, _sy1, "EMEĞİ GEÇENLER (CREDITS)");
-        var _sy2 = 112;
+        var _sy2 = 98;
         var _lx = 22;
         var _ly = _sy2 + 1;
         if (se_sel == 2)
@@ -2672,9 +2770,9 @@
         draw_text(50, _sy2 - 1, "YouTube: @HatredTr");
         scr_setfont(fnt_small);
         draw_set_color(c_ltgray);
-        draw_text(50, _sy2 + 16, "youtube.com/@HatredTr");
+        draw_text(50, _sy2 + 15, "youtube.com/@HatredTr");
         scr_setfont(fnt_maintext);
-        var _sy3 = 154;
+        var _sy3 = 132;
         var _mx = 22;
         var _my = _sy3 + 2;
         if (se_sel == 3)
@@ -2686,10 +2784,27 @@
         draw_line(_mx, _my, _mx + 10, _my + 7);
         draw_line(_mx + 21, _my, _mx + 11, _my + 7);
         draw_set_color((se_sel == 3) ? c_yellow : c_white);
-        draw_text(50, _sy3 - 1, "Hata Bildir (E-posta)");
+        draw_text(50, _sy3 - 1, "Hata Bildir / Öneri Gönder");
         scr_setfont(fnt_small);
         draw_set_color(c_aqua);
-        draw_text(50, _sy3 + 16, "4hesap677@gmail.com");
+        draw_text(50, _sy3 + 15, "E-POSTA KOPYALA & HATA / ONERI GONDER");
+        scr_setfont(fnt_maintext);
+        var _sy4 = 166;
+        if (se_sel == 4)
+        {
+            draw_sprite(spr_heartsmall, 0, 8, _sy4 + 4);
+        }
+        var _u_av = variable_global_exists("upd_avail") && global.upd_avail == 1;
+        draw_set_color((se_sel == 4) ? c_yellow : (_u_av ? c_lime : c_aqua));
+        draw_rectangle(24, _sy4 + 2, 41, _sy4 + 14, true);
+        draw_line(32, _sy4 + 4, 32, _sy4 + 11);
+        draw_line(29, _sy4 + 8, 32, _sy4 + 12);
+        draw_line(35, _sy4 + 8, 32, _sy4 + 12);
+        draw_set_color((se_sel == 4) ? c_yellow : (_u_av ? c_lime : c_white));
+        draw_text(50, _sy4 - 1, _u_av ? ("Güncelleme Var! (" + global.upd_ver + ")") : "Güncellemeleri Kontrol Et");
+        scr_setfont(fnt_small);
+        draw_set_color(_u_av ? c_lime : c_gray);
+        draw_text(50, _sy4 + 15, _u_av ? "TEK TIKLA OTOMATIK INDIR VE KUR!" : "GITHUB RELEASES OTOMATIK GUNCELLEYICI");
         if (se_msg_t > 0)
         {
             draw_set_color(c_lime);
@@ -2701,12 +2816,14 @@
     else if (custom_menu == 20)
     {
         var _sp_f = 1 / global.fps_scale;
-        if (keyboard_check(vk_down) || keyboard_check(ord("S")))
+        var _cw_ok = global.key_up != 87 && global.key_down != 87 && global.key_left != 87 && global.key_right != 87 && global.key_confirm != 87 && global.key_cancel != 87 && global.key_menu != 87;
+        var _cs_ok = global.key_up != 83 && global.key_down != 83 && global.key_left != 83 && global.key_right != 83 && global.key_confirm != 83 && global.key_cancel != 83 && global.key_menu != 83;
+        if (keyboard_check(vk_down) || (_cs_ok && keyboard_check(ord("S"))))
         {
             cr_scroll += (2.5 * _sp_f);
             cr_auto = 0;
         }
-        else if (keyboard_check(vk_up) || keyboard_check(ord("W")))
+        else if (keyboard_check(vk_up) || (_cw_ok && keyboard_check(ord("W"))))
         {
             cr_scroll -= (2.5 * _sp_f);
             cr_auto = 0;
@@ -2736,7 +2853,7 @@
         var _cc;
         _cc[_cn] = 65535;
         _cn++;
-        _cl[_cn] = "Sürüm v1.5  |  60 FPS + SaveMod";
+        _cl[_cn] = "Sürüm v3.1  |  60 FPS + SaveMod + Co-op";
         _cc[_cn] = 16776960;
         _cn++;
         _cl[_cn] = "";
@@ -2757,6 +2874,33 @@
         _cl[_cn] = "";
         _cc[_cn] = 16777215;
         _cn++;
+        _cl[_cn] = "- KODLAMA YARDIMI -";
+        _cc[_cn] = 65535;
+        _cn++;
+        _cl[_cn] = "Mercimekcik";
+        _cc[_cn] = 16777215;
+        _cn++;
+        _cl[_cn] = "Kodlamada Yardımcı";
+        _cc[_cn] = 12632256;
+        _cn++;
+        _cl[_cn] = "";
+        _cc[_cn] = 16777215;
+        _cn++;
+        _cl[_cn] = "- PLAYTESTERS -";
+        _cc[_cn] = 65535;
+        _cn++;
+        _cl[_cn] = "Neon";
+        _cc[_cn] = 16777215;
+        _cn++;
+        _cl[_cn] = "Combine Elit";
+        _cc[_cn] = 16777215;
+        _cn++;
+        _cl[_cn] = "Bug Bulma & Test Yardımı";
+        _cc[_cn] = 12632256;
+        _cn++;
+        _cl[_cn] = "";
+        _cc[_cn] = 16777215;
+        _cn++;
         _cl[_cn] = "- 60 FPS MODU -";
         _cc[_cn] = 65535;
         _cn++;
@@ -2862,6 +3006,17 @@
         {
             trophy_init();
         }
+        if (!variable_instance_exists(id, "ach_tab"))
+        {
+            ach_tab = 0;
+        }
+        var _tab_start = (ach_tab == 1) ? 26 : 0;
+        var _tab_len = (ach_tab == 1) ? global.ach_coop_count : 26;
+        if (ach_sel < 0 || ach_sel >= _tab_len)
+        {
+            ach_sel = 0;
+            ach_scroll = 0;
+        }
         if (ach_rst_mode == 1)
         {
             if (_lt || _rt)
@@ -2885,13 +3040,14 @@
                 }
                 ossafe_ini_close();
                 global.ach_unlocked_cnt = 0;
+                global.ach_coop_unlocked_cnt = 0;
                 global.ach_q_cnt = 0;
                 global.ach_hud_id = -1;
                 global.ach_hud_t = 0;
                 ach_rst_mode = 0;
                 se_buf = 6;
                 snd_play(snd_select);
-                se_msg = "Tum basarimlar sifirlandi!";
+                se_msg = "TUM BASARIMLAR SIFIRLANDI!";
                 se_msg_t = 120;
             }
         }
@@ -2914,13 +3070,23 @@
                 se_buf = 5;
                 exit;
             }
-            if (se_buf == 0 && (keyboard_check_pressed(ord("R")) || _bs))
+            if (se_buf == 0 && (keyboard_check_pressed(ord("R")) || _bs || control_check_pressed(2)))
             {
                 ach_rst_mode = 1;
                 ach_rst_sel = 0;
                 se_buf = 5;
+                control_clear(2);
                 snd_play(snd_select);
             }
+            if (_lt || _rt || keyboard_check_pressed(vk_tab))
+            {
+                ach_tab = 1 - ach_tab;
+                ach_sel = 0;
+                ach_scroll = 0;
+                _tab_start = (ach_tab == 1) ? 26 : 0;
+                _tab_len = (ach_tab == 1) ? global.ach_coop_count : 26;
+                snd_play(snd_squeak);
+            }
             if (_up)
             {
                 if (ach_sel > 0)
@@ -2929,13 +3095,13 @@
                 }
                 else
                 {
-                    ach_sel = global.ach_count - 1;
+                    ach_sel = _tab_len - 1;
                 }
                 snd_play(snd_squeak);
             }
             if (_dn)
             {
-                if (ach_sel < (global.ach_count - 1))
+                if (ach_sel < (_tab_len - 1))
                 {
                     ach_sel += 1;
                 }
@@ -2945,46 +3111,37 @@
                 }
                 snd_play(snd_squeak);
             }
-            if (_lt)
-            {
-                ach_sel = max(0, ach_sel - 4);
-                snd_play(snd_squeak);
-            }
-            if (_rt)
-            {
-                ach_sel = min(global.ach_count - 1, ach_sel + 4);
-                snd_play(snd_squeak);
-            }
             if (_ok)
             {
-                if (global.ach_got[ach_sel] == 1)
+                var _abs_sel = _tab_start + ach_sel;
+                if (global.ach_got[_abs_sel] == 1)
                 {
-                    global.ach_hud_id = ach_sel;
+                    global.ach_hud_id = _abs_sel;
                     global.ach_hud_t = 0;
-                    var _psnd = global.ach_snd[ach_sel];
+                    var _psnd = global.ach_snd[_abs_sel];
                     if (audio_exists(_psnd))
                     {
                         snd_play(_psnd);
                     }
-                    if (ach_sel == 25 && audio_exists(snd_mysterygo))
+                    if (_abs_sel == 25 && audio_exists(snd_mysterygo))
                     {
                         snd_play(snd_mysterygo);
                     }
-                    else if (ach_sel == 24 && audio_exists(snd_sparkle1))
+                    else if ((_abs_sel == 24 || _abs_sel == 37) && audio_exists(snd_sparkle1))
                     {
                         snd_play(snd_sparkle1);
                     }
-                    else if (ach_sel == 21 && audio_exists(snd_mysterygo))
+                    else if (_abs_sel == 21 && audio_exists(snd_mysterygo))
                     {
                         snd_play(snd_mysterygo);
                     }
-                    se_msg = "Basarim sesi ve HUD oynatiliyor!";
+                    se_msg = "BASARIM SESI VE HUD OYNATILIYOR!";
                     se_msg_t = 90;
                 }
                 else
                 {
                     snd_play(snd_squeak);
-                    se_msg = (ach_sel == 25) ? "Gizli basarim henuz kesfedilmedi!" : "Bu basarim henuz kilitli!";
+                    se_msg = (_abs_sel == 25) ? "GIZLI BASARIM HENUZ KESFEDILMEDI!" : "BU BASARIM HENUZ KILITLI!";
                     se_msg_t = 90;
                 }
             }
@@ -2997,9 +3154,6 @@
         {
             ach_scroll = ach_sel - 3;
         }
-        scr_setfont(fnt_maintext);
-        draw_set_color(c_yellow);
-        draw_text(14, 6, "BAŞARIMLAR");
         var _ucnt = 0;
         for (var _ui = 0; _ui < global.ach_normal_count; _ui += 1)
         {
@@ -3009,22 +3163,38 @@
             }
         }
         global.ach_unlocked_cnt = _ucnt;
-        var _pct = round((_ucnt * 100) / max(1, global.ach_normal_count));
-        var _ptxt = string(_ucnt) + "/" + string(global.ach_normal_count) + " (%" + string(_pct) + ")";
-        if (global.ach_got[25] == 1)
+        var _ccnt = 0;
+        for (var _ci2 = 26; _ci2 < global.ach_count; _ci2 += 1)
         {
-            _ptxt += " +1";
+            if (global.ach_got[_ci2] == 1)
+            {
+                _ccnt += 1;
+            }
         }
-        draw_set_halign(fa_right);
-        draw_set_color((global.ach_got[25] == 1 && _ucnt >= global.ach_normal_count) ? make_color_rgb(255, 120, 40) : c_aqua);
-        draw_text_transformed(306, 9, _ptxt, 0.72, 0.72, 0);
+        global.ach_coop_unlocked_cnt = _ccnt;
+        scr_setfont(fnt_maintext);
+        var _t0_col = (ach_tab == 0) ? 65535 : 8421504;
+        var _t1_col = (ach_tab == 1) ? make_color_rgb(255, 175, 65) : 8421504;
+        draw_set_color((ach_tab == 0) ? make_color_rgb(28, 28, 12) : c_black);
+        ossafe_fill_rectangle(14, 4, 156, 21);
+        draw_set_color(_t0_col);
+        draw_rectangle(14, 4, 156, 21, true);
+        draw_set_halign(fa_center);
+        draw_text_transformed(85, 6, "NORMAL (" + string(_ucnt) + "/25)", 0.62, 0.62, 0);
+        draw_set_color((ach_tab == 1) ? make_color_rgb(38, 18, 6) : c_black);
+        ossafe_fill_rectangle(164, 4, 306, 21);
+        draw_set_color(_t1_col);
+        draw_rectangle(164, 4, 306, 21, true);
+        draw_text_transformed(235, 6, "CO-OP (" + string(_ccnt) + "/12)", 0.62, 0.62, 0);
         draw_set_halign(fa_left);
+        var _cur_u = (ach_tab == 1) ? _ccnt : _ucnt;
+        var _cur_m = (ach_tab == 1) ? global.ach_coop_count : global.ach_normal_count;
         draw_set_color(c_black);
         ossafe_fill_rectangle(14, 24, 306, 29);
-        if (_ucnt > 0)
+        if (_cur_u > 0)
         {
-            var _pw = round((292 * _ucnt) / max(1, global.ach_normal_count));
-            draw_set_color((_ucnt >= global.ach_normal_count) ? c_aqua : c_yellow);
+            var _pw = round((292 * _cur_u) / max(1, _cur_m));
+            draw_set_color((_cur_u >= _cur_m) ? c_aqua : ((ach_tab == 1) ? make_color_rgb(255, 165, 55) : c_yellow));
             ossafe_fill_rectangle(14, 24, 14 + _pw, 29);
         }
         draw_set_color(c_white);
@@ -3032,19 +3202,21 @@
         var _flk = 0.5 + (0.5 * sin(current_time / 70));
         for (var _vi = 0; _vi < 4; _vi += 1)
         {
-            var _idx = ach_scroll + _vi;
-            if (_idx >= global.ach_count)
+            var _loc = ach_scroll + _vi;
+            if (_loc >= _tab_len)
             {
                 break;
             }
+            var _idx = _tab_start + _loc;
             var _cy = 35 + (_vi * 44);
             var _cx1 = 14;
             var _cx2 = 302;
             var _cy2 = _cy + 40;
             var _got = global.ach_got[_idx];
-            var _sel = _idx == ach_sel;
+            var _sel = _loc == ach_sel;
             var _rk = global.ach_rank[_idx];
             var _is_fire = _rk == 4;
+            var _is_cp = _idx >= 26 && _idx <= 37;
             var _rcol = make_color_rgb(205, 127, 50);
             var _rtxt = "BRONZ";
             if (_rk == 1)
@@ -3059,15 +3231,15 @@
             }
             else if (_rk == 3)
             {
-                _rcol = make_color_rgb(115, 245, 255);
-                _rtxt = "PLATİN";
+                _rcol = _is_cp ? merge_color(make_color_rgb(255, 185, 65), make_color_rgb(115, 245, 255), _flk) : make_color_rgb(115, 245, 255);
+                _rtxt = _is_cp ? "CO-OP PLATİN" : "PLATİN";
             }
             else if (_is_fire)
             {
                 _rcol = merge_color(make_color_rgb(235, 30, 15), make_color_rgb(255, 145, 20), _flk);
                 _rtxt = "GİZLİ";
             }
-            draw_set_color((_is_fire && _got) ? make_color_rgb(26, 5, 3) : c_black);
+            draw_set_color((_is_fire && _got) ? make_color_rgb(26, 5, 3) : ((_is_cp && _got) ? make_color_rgb(20, 11, 5) : c_black));
             ossafe_fill_rectangle(_cx1, _cy, _cx2, _cy2);
             if (_is_fire && _got)
             {
@@ -3079,7 +3251,7 @@
                     ossafe_fill_rectangle(_fx, _cy - _fh, _fx + 2, _cy);
                 }
             }
-            var _brd = _sel ? (_is_fire ? make_color_rgb(255, 195, 45) : 65535) : (_got ? _rcol : (_is_fire ? make_color_rgb(110, 25, 20) : make_color_rgb(70, 70, 78)));
+            var _brd = _sel ? (_is_fire ? make_color_rgb(255, 195, 45) : (_is_cp ? make_color_rgb(255, 185, 65) : 65535)) : (_got ? _rcol : (_is_fire ? make_color_rgb(110, 25, 20) : make_color_rgb(70, 70, 78)));
             draw_set_color(_brd);
             draw_rectangle(_cx1, _cy, _cx2, _cy2, true);
             if (_sel || (_is_fire && _got))
@@ -3123,7 +3295,7 @@
             var _nm = (_is_fire && !_got) ? "??? (GİZLİ BAŞARIM)" : global.ach_name[_idx];
             var _ncol = _sel ? (_is_fire ? make_color_rgb(255, 210, 70) : 65535) : (_got ? (_is_fire ? make_color_rgb(255, 120, 60) : 16777215) : 8421504);
             draw_set_color(_ncol);
-            var _nsc = min(0.9, 196 / max(1, string_width(_nm)));
+            var _nsc = min(0.86, 178 / max(1, string_width(_nm)));
             draw_text_transformed(_tx0, _cy + 4, _nm, _nsc, _nsc, 0);
             if (_is_fire && _got)
             {
@@ -3145,7 +3317,7 @@
             draw_set_halign(fa_right);
             draw_set_color(_got ? _rcol : c_gray);
             _rt = _got ? _rtxt : "KİLİTLİ";
-            draw_text_transformed(_cx2 - 5, _cy + 5, _rt, 0.56, 0.56, 0);
+            draw_text_transformed(_cx2 - 5, _cy + 5, _rt, 0.52, 0.52, 0);
             draw_set_halign(fa_left);
         }
         scr_setfont(fnt_small);
@@ -3154,7 +3326,7 @@
         {
             draw_text(306, 36, "^");
         }
-        if ((ach_scroll + 4) < global.ach_count)
+        if ((ach_scroll + 4) < _tab_len)
         {
             draw_text(306, 198, "v");
         }
@@ -3166,7 +3338,7 @@
         else
         {
             draw_set_color(c_gray);
-            var _ah = _hkc + ": SES/HUD   R: SIFIRLA   " + _hkx + ": GERI";
+            var _ah = _is_gp ? ("SOL/SAG: SEKME   " + _hkc + ": SES   " + _hkm + ": SIFIRLA   " + _hkx + ": GERI") : (_hkl + "/" + _hkr + ": SEKME   " + _hkc + ": SES   R: SIFIRLA   " + _hkx + ": GERI");
             var _ahw = string_width(_ah);
             var _ahsc = (_ahw > 304) ? (304 / _ahw) : 1;
             draw_set_halign(fa_center);
@@ -3200,6 +3372,2313 @@
             draw_text(188, 134, "Sıfırla");
         }
     }
+    else if (custom_menu == 22)
+    {
+        if (sk_msg_t > 0)
+        {
+            sk_msg_t -= 1;
+        }
+        var _sep = "\";
+        if (string_pos("/", game_save_id) > 0 && string_pos("\", game_save_id) == 0)
+        {
+            _sep = "/";
+        }
+        if (sk_need_scan == 1)
+        {
+            sk_need_scan = 0;
+            scr_skin_init();
+            for (var _pi = 0; _pi < 4; _pi += 1)
+            {
+                if (sk_prev_owned[_pi] == 1 && sprite_exists(sk_prev_spr[_pi]))
+                {
+                    sprite_delete(sk_prev_spr[_pi]);
+                }
+                sk_prev_spr[_pi] = -1;
+                sk_prev_owned[_pi] = 0;
+            }
+            sk_prev_idx = -1;
+            sk_name[0] = "VARSAYILAN (FRISK)";
+            sk_dir[0] = "";
+            sk_author[0] = "Toby Fox / Temmie";
+            sk_key[0] = "";
+            sk_is_xdelta[0] = 0;
+            sk_cnt = 1;
+            var _roots_ns;
+            _roots_ns[0] = working_directory + "skins";
+            var _roots;
+            _roots[0] = _roots_ns[0] + _sep;
+            _roots_ns[1] = game_save_id + "skins";
+            _roots[1] = _roots_ns[1] + _sep;
+            for (var _ri = 0; _ri < 2; _ri += 1)
+            {
+                if (directory_exists(_roots_ns[_ri]))
+                {
+                    var _cc = 0;
+                    var _ff = file_find_first(_roots[_ri] + "*", 16);
+                    var _cand;
+                    while (_ff != "")
+                    {
+                        if (_ff != "." && _ff != "..")
+                        {
+                            _cand[_cc] = _ff;
+                            _cc += 1;
+                        }
+                        _ff = file_find_next();
+                    }
+                    file_find_close();
+                    for (var _ci = 0; _ci < _cc; _ci += 1)
+                    {
+                        var _cn = _cand[_ci];
+                        var _sub_ns = _roots[_ri] + _cn;
+                        if (directory_exists(_sub_ns))
+                        {
+                            var _lk = string_lower(_cn);
+                            var _dup = 0;
+                            for (var _di = 1; _di < sk_cnt; _di += 1)
+                            {
+                                if (sk_key[_di] == _lk)
+                                {
+                                    _dup = 1;
+                                    break;
+                                }
+                            }
+                            if (_dup == 0)
+                            {
+                                var _sub = _sub_ns + _sep;
+                                var _has_png = file_exists(_sub + "spr_maincharad.png") || file_exists(_sub + "down.png") || file_exists(_sub + "spr_maincharau.png") || file_exists(_sub + "up.png") || file_exists(_sub + "spr_maincharar.png") || file_exists(_sub + "right.png") || file_exists(_sub + "spr_maincharal.png") || file_exists(_sub + "left.png") || file_exists(_sub + "spr_heart.png") || file_exists(_sub + "heart.png");
+                                if (!_has_png)
+                                {
+                                    var _pf = file_find_first(_sub + "spr_*.png", 0);
+                                    if (_pf != "")
+                                    {
+                                        _has_png = 1;
+                                    }
+                                    file_find_close();
+                                }
+                                if (_has_png)
+                                {
+                                    var _sn = _cn;
+                                    var _sa = "";
+                                    if (file_exists(_sub + "skin.ini"))
+                                    {
+                                        ini_open(_sub + "skin.ini");
+                                        var _inm = ini_read_string("skin", "name", "");
+                                        var _iau = ini_read_string("skin", "author", "");
+                                        ini_close();
+                                        if (_inm != "")
+                                        {
+                                            _sn = _inm;
+                                        }
+                                        _sa = _iau;
+                                    }
+                                    sk_name[sk_cnt] = _sn;
+                                    sk_dir[sk_cnt] = _sub;
+                                    sk_author[sk_cnt] = _sa;
+                                    sk_key[sk_cnt] = _lk;
+                                    sk_is_xdelta[sk_cnt] = 0;
+                                    sk_cnt += 1;
+                                }
+                            }
+                        }
+                    }
+                }
+            }
+            for (var _ri = 0; _ri < 2; _ri += 1)
+            {
+                if (directory_exists(_roots_ns[_ri]))
+                {
+                    var _xc = 0;
+                    var _xf = file_find_first(_roots[_ri] + "*.xdelta", 0);
+                    var _xfiles;
+                    while (_xf != "")
+                    {
+                        _xfiles[_xc] = _xf;
+                        _xc += 1;
+                        _xf = file_find_next();
+                    }
+                    file_find_close();
+                    for (var _xi = 0; _xi < _xc; _xi += 1)
+                    {
+                        var _xfn = _xfiles[_xi];
+                        var _xstem = string_copy(_xfn, 1, max(1, string_length(_xfn) - 7));
+                        var _xlk = string_lower(_xstem);
+                        var _xdup = 0;
+                        for (var _di = 1; _di < sk_cnt; _di += 1)
+                        {
+                            if (sk_key[_di] == _xlk || string_lower(sk_name[_di]) == _xlk || sk_key[_di] == string_lower(_xfn))
+                            {
+                                _xdup = 1;
+                                break;
+                            }
+                        }
+                        if (_xdup == 0)
+                        {
+                            sk_name[sk_cnt] = _xfn;
+                            sk_dir[sk_cnt] = _roots[_ri] + _xfn;
+                            sk_author[sk_cnt] = "Cikarilmamis .xdelta";
+                            sk_key[sk_cnt] = _xlk;
+                            sk_is_xdelta[sk_cnt] = 1;
+                            sk_cnt += 1;
+                        }
+                    }
+                    var _sc2 = 0;
+                    var _sf2 = file_find_first(_roots[_ri] + "*", 16);
+                    var _scand;
+                    while (_sf2 != "")
+                    {
+                        if (_sf2 != "." && _sf2 != "..")
+                        {
+                            _scand[_sc2] = _sf2;
+                            _sc2 += 1;
+                        }
+                        _sf2 = file_find_next();
+                    }
+                    file_find_close();
+                    for (var _si = 0; _si < _sc2; _si += 1)
+                    {
+                        var _scn = _scand[_si];
+                        var _ssub_ns = _roots[_ri] + _scn;
+                        if (directory_exists(_ssub_ns))
+                        {
+                            var _slk = string_lower(_scn);
+                            var _sdup = 0;
+                            for (var _di = 1; _di < sk_cnt; _di += 1)
+                            {
+                                if (sk_key[_di] == _slk)
+                                {
+                                    _sdup = 1;
+                                    break;
+                                }
+                            }
+                            if (_sdup == 0)
+                            {
+                                var _ssub = _ssub_ns + _sep;
+                                var _sxf = file_find_first(_ssub + "*.xdelta", 0);
+                                file_find_close();
+                                if (_sxf != "")
+                                {
+                                    var _sstem = string_lower(string_copy(_sxf, 1, max(1, string_length(_sxf) - 7)));
+                                    var _sdup2 = 0;
+                                    for (var _di = 1; _di < sk_cnt; _di += 1)
+                                    {
+                                        if (sk_key[_di] == _sstem)
+                                        {
+                                            _sdup2 = 1;
+                                            break;
+                                        }
+                                    }
+                                    if (_sdup2 == 0)
+                                    {
+                                        sk_name[sk_cnt] = _scn + " (.xdelta)";
+                                        sk_dir[sk_cnt] = _ssub + _sxf;
+                                        sk_author[sk_cnt] = "Cikarilmamis .xdelta";
+                                        sk_key[sk_cnt] = _slk;
+                                        sk_is_xdelta[sk_cnt] = 1;
+                                        sk_cnt += 1;
+                                    }
+                                }
+                            }
+                        }
+                    }
+                }
+            }
+            sk_sel = 0;
+            sk_scroll = 0;
+            if (sk_pending_apply_name != "")
+            {
+                var _pa_lo = string_lower(sk_pending_apply_name);
+                var _pa_found = -1;
+                for (var _ai = 1; _ai < sk_cnt; _ai += 1)
+                {
+                    if (sk_is_xdelta[_ai] == 0 && (sk_key[_ai] == _pa_lo || string_lower(sk_name[_ai]) == _pa_lo))
+                    {
+                        _pa_found = _ai;
+                        break;
+                    }
+                }
+                if (_pa_found > 0)
+                {
+                    sk_sel = _pa_found;
+                    scr_skin_apply(sk_dir[_pa_found], sk_name[_pa_found]);
+                    ossafe_ini_open("config.ini");
+                    ini_write_string("CustomSkin", "name", global.skin_active_name);
+                    ini_write_string("CustomSkin", "dir", global.skin_active_dir);
+                    ossafe_ini_close();
+                    ossafe_savedata_save();
+                    snd_play(snd_select);
+                    sk_msg = "XDELTA SKIN UYGULANDI (" + string(sk_pending_apply_cnt) + " SPRITE)!";
+                    sk_msg_t = 180;
+                }
+                sk_pending_apply_name = "";
+                sk_pending_apply_cnt = "";
+            }
+            else if (variable_global_exists("skin_active_dir") && global.skin_active_dir != "")
+            {
+                var _ad_lo = string_lower(global.skin_active_dir);
+                for (var _ai = 1; _ai < sk_cnt; _ai += 1)
+                {
+                    if (sk_is_xdelta[_ai] == 0 && string_lower(sk_dir[_ai]) == _ad_lo)
+                    {
+                        sk_sel = _ai;
+                        break;
+                    }
+                }
+            }
+            if (sk_sel >= 7)
+            {
+                sk_scroll = sk_sel - 6;
+            }
+        }
+        var _sk_total = sk_cnt + 5;
+        var _sk_vis = 7;
+        if (_up)
+        {
+            sk_sel = (sk_sel > 0) ? (sk_sel - 1) : (_sk_total - 1);
+            snd_play(snd_squeak);
+        }
+        if (_dn)
+        {
+            sk_sel = (sk_sel < (_sk_total - 1)) ? (sk_sel + 1) : 0;
+            snd_play(snd_squeak);
+        }
+        if (sk_sel < sk_scroll)
+        {
+            sk_scroll = sk_sel;
+        }
+        if (sk_sel >= (sk_scroll + _sk_vis))
+        {
+            sk_scroll = (sk_sel - _sk_vis) + 1;
+        }
+        if (sk_scroll < 0)
+        {
+            sk_scroll = 0;
+        }
+        if (_lt)
+        {
+            sk_prev_dir = (sk_prev_dir + 3) % 4;
+            sk_prev_t = 0;
+            snd_play(snd_squeak);
+        }
+        if (_rt)
+        {
+            sk_prev_dir = (sk_prev_dir + 1) % 4;
+            sk_prev_t = 0;
+            snd_play(snd_squeak);
+        }
+        var _sk_tab_sw = 0;
+        if (keyboard_check_pressed(vk_tab) || control_check_pressed(2))
+        {
+            _sk_tab_sw = 1;
+            control_clear(2);
+        }
+        if (mouse_check_button_pressed(mb_left) && variable_global_exists("window_scale") && global.window_scale > 0 && surface_exists(application_surface))
+        {
+            var _sk_usc = (surface_get_width(application_surface) * global.window_scale) / 320;
+            if (_sk_usc > 0)
+            {
+                var _sk_mx = (window_mouse_get_x() - global.window_xofs) / _sk_usc;
+                var _sk_my = (window_mouse_get_y() - global.window_yofs) / _sk_usc;
+                if (_sk_mx >= 164 && _sk_mx <= 308 && _sk_my >= 5 && _sk_my <= 24)
+                {
+                    _sk_tab_sw = 1;
+                }
+            }
+        }
+        if (_sk_tab_sw == 1)
+        {
+            for (var _pi = 0; _pi < 4; _pi += 1)
+            {
+                if (sk_prev_owned[_pi] == 1 && sprite_exists(sk_prev_spr[_pi]))
+                {
+                    sprite_delete(sk_prev_spr[_pi]);
+                }
+                sk_prev_spr[_pi] = -1;
+                sk_prev_owned[_pi] = 0;
+            }
+            sk_prev_idx = -1;
+            custom_menu = 23;
+            sl_need_scan = 1;
+            sl_msg = "";
+            sl_msg_t = 0;
+            se_buf = 5;
+            snd_play(snd_select);
+            draw_set_color(c_white);
+            exit;
+        }
+        var _sk_exit = 0;
+        var _xd_run_path = "";
+        if (_bk)
+        {
+            _sk_exit = 1;
+        }
+        else if (_ok)
+        {
+            if (sk_sel < sk_cnt)
+            {
+                if (sk_is_xdelta[sk_sel] == 1)
+                {
+                    _xd_run_path = sk_dir[sk_sel];
+                }
+                else
+                {
+                    sk_xd_err = "";
+                    scr_skin_apply(sk_dir[sk_sel], (sk_sel == 0) ? "" : sk_name[sk_sel]);
+                    ossafe_ini_open("config.ini");
+                    ini_write_string("CustomSkin", "name", global.skin_active_name);
+                    ini_write_string("CustomSkin", "dir", global.skin_active_dir);
+                    ossafe_ini_close();
+                    ossafe_savedata_save();
+                    snd_play(snd_select);
+                    if (sk_sel == 0)
+                    {
+                        sk_msg = "VARSAYILAN FRISK YUKLENDI!";
+                    }
+                    else
+                    {
+                        sk_msg = "SKIN UYGULANDI: " + sk_name[sk_sel];
+                    }
+                    sk_msg_t = 120;
+                }
+            }
+            else if (sk_sel == sk_cnt)
+            {
+                for (var _pi = 0; _pi < 4; _pi += 1)
+                {
+                    if (sk_prev_owned[_pi] == 1 && sprite_exists(sk_prev_spr[_pi]))
+                    {
+                        sprite_delete(sk_prev_spr[_pi]);
+                    }
+                    sk_prev_spr[_pi] = -1;
+                    sk_prev_owned[_pi] = 0;
+                }
+                sk_prev_idx = -1;
+                custom_menu = 23;
+                sl_need_scan = 1;
+                sl_msg = "";
+                sl_msg_t = 0;
+                se_buf = 5;
+                snd_play(snd_select);
+                draw_set_color(c_white);
+                exit;
+            }
+            else if (sk_sel == (sk_cnt + 1))
+            {
+                var _xd_open = game_save_id + "skins";
+                if (directory_exists(working_directory + "skins"))
+                {
+                    _xd_open = working_directory + "skins";
+                }
+                else if (!directory_exists(_xd_open))
+                {
+                    directory_create(_xd_open);
+                }
+                var _was_fs_xd = window_get_fullscreen();
+                if (_was_fs_xd)
+                {
+                    window_set_fullscreen(false);
+                }
+                var _picked = get_open_filename_ext("XDelta Mod|*.xdelta", "", _xd_open, "XDelta Skin Modu Sec");
+                if (_was_fs_xd)
+                {
+                    window_set_fullscreen(true);
+                }
+                control_clear(0);
+                control_clear(1);
+                control_clear(2);
+                se_buf = 6;
+                if (_picked != "")
+                {
+                    _xd_run_path = _picked;
+                }
+            }
+            else if (sk_sel == (sk_cnt + 2))
+            {
+                sk_need_scan = 1;
+                snd_play(snd_select);
+                sk_msg = "LISTE YENILENDI!";
+                sk_msg_t = 100;
+            }
+            else if (sk_sel == (sk_cnt + 3))
+            {
+                var _open_sk = game_save_id + "skins";
+                if (!directory_exists(_open_sk))
+                {
+                    directory_create(_open_sk);
+                }
+                clipboard_set_text(_open_sk);
+                var _was_fs = window_get_fullscreen();
+                if (_was_fs)
+                {
+                    window_set_fullscreen(false);
+                }
+                get_open_filename_ext("PNG Dosyalari (*.png)|*.png|Tum Dosyalar (*.*)|*.*", "", _open_sk, "Undertale Ozel Skin Klasoru");
+                if (_was_fs)
+                {
+                    window_set_fullscreen(true);
+                }
+                control_clear(0);
+                control_clear(1);
+                control_clear(2);
+                se_buf = 6;
+                sk_need_scan = 1;
+                sk_msg = "Klasor acildi & yolu kopyalandi!";
+                sk_msg_t = 150;
+            }
+            else
+            {
+                _sk_exit = 1;
+            }
+        }
+        if (_xd_run_path != "")
+        {
+            var _xres = scr_skin_extract_xdelta(_xd_run_path);
+            if (string_copy(_xres, 1, 3) == "OK|")
+            {
+                var _xrest = string_delete(_xres, 1, 3);
+                var _xbar = string_pos("|", _xrest);
+                var _xsn = _xrest;
+                var _xsc = "?";
+                if (_xbar > 0)
+                {
+                    _xsn = string_copy(_xrest, 1, _xbar - 1);
+                    _xsc = string_delete(_xrest, 1, _xbar);
+                }
+                sk_xd_err = "";
+                sk_pending_apply_name = _xsn;
+                sk_pending_apply_cnt = _xsc;
+                sk_need_scan = 1;
+            }
+            else
+            {
+                if (string_copy(_xres, 1, 4) == "ERR|")
+                {
+                    sk_xd_err = string_delete(_xres, 1, 4);
+                }
+                else
+                {
+                    sk_xd_err = _xres;
+                }
+                snd_play(snd_squeak);
+                sk_msg = "XDELTA HATASI!";
+                sk_msg_t = 180;
+            }
+        }
+        if (_sk_exit == 1)
+        {
+            for (var _pi = 0; _pi < 4; _pi += 1)
+            {
+                if (sk_prev_owned[_pi] == 1 && sprite_exists(sk_prev_spr[_pi]))
+                {
+                    sprite_delete(sk_prev_spr[_pi]);
+                }
+                sk_prev_spr[_pi] = -1;
+                sk_prev_owned[_pi] = 0;
+            }
+            sk_prev_idx = -1;
+            sk_xd_err = "";
+            snd_play(snd_squeak);
+            if (se_return_game == 1 && variable_global_exists("skin_return_room") && global.skin_return_room > 0)
+            {
+                se_return_game = 0;
+                room_goto(global.skin_return_room);
+                draw_set_color(c_white);
+                exit;
+            }
+            if (se_return_coop == 1)
+            {
+                se_return_coop = 0;
+                room_goto(room_savesettings);
+                draw_set_color(c_white);
+                exit;
+            }
+            if (se_return_main == 1)
+            {
+                se_return_main = 0;
+                if (global.gamein == 0)
+                {
+                    caster_free(all);
+                }
+                room_goto(room_intromenu);
+                draw_set_color(c_white);
+                exit;
+            }
+            custom_menu = 0;
+            buffer = 5;
+            menu_engage = 0;
+            draw_set_color(c_white);
+            exit;
+        }
+        var _active_idx = 0;
+        if (variable_global_exists("skin_active_dir") && global.skin_active_dir != "")
+        {
+            var _act_lo = string_lower(global.skin_active_dir);
+            for (var _ai = 1; _ai < sk_cnt; _ai += 1)
+            {
+                if (sk_is_xdelta[_ai] == 0 && string_lower(sk_dir[_ai]) == _act_lo)
+                {
+                    _active_idx = _ai;
+                    break;
+                }
+            }
+        }
+        var _pidx = (sk_sel < sk_cnt) ? sk_sel : _active_idx;
+        if (sk_prev_idx != _pidx)
+        {
+            for (var _pi = 0; _pi < 4; _pi += 1)
+            {
+                if (sk_prev_owned[_pi] == 1 && sprite_exists(sk_prev_spr[_pi]))
+                {
+                    sprite_delete(sk_prev_spr[_pi]);
+                }
+                sk_prev_spr[_pi] = -1;
+                sk_prev_owned[_pi] = 0;
+            }
+            var _omap;
+            _omap[0] = 0;
+            _omap[1] = 2;
+            _omap[2] = 1;
+            _omap[3] = 3;
+            if (sk_is_xdelta[_pidx] == 1)
+            {
+                for (var _d = 0; _d < 4; _d += 1)
+                {
+                    sk_prev_spr[_d] = -1;
+                    sk_prev_owned[_d] = 0;
+                }
+            }
+            else if (_pidx == 0)
+            {
+                for (var _d = 0; _d < 4; _d += 1)
+                {
+                    sk_prev_spr[_d] = global.skin_orig[_omap[_d]];
+                    sk_prev_owned[_d] = 0;
+                }
+            }
+            else
+            {
+                var _pdir = sk_dir[_pidx];
+                var _pfr_ov;
+                _pfr_ov[0] = 0;
+                _pfr_ov[1] = 0;
+                _pfr_ov[2] = 0;
+                _pfr_ov[3] = 0;
+                if (file_exists(_pdir + "skin.ini"))
+                {
+                    ini_open(_pdir + "skin.ini");
+                    _pfr_ov[0] = floor(ini_read_real("skin", "frames_d", 0));
+                    _pfr_ov[1] = floor(ini_read_real("skin", "frames_r", 0));
+                    _pfr_ov[2] = floor(ini_read_real("skin", "frames_u", 0));
+                    _pfr_ov[3] = floor(ini_read_real("skin", "frames_l", 0));
+                    ini_close();
+                }
+                for (var _d = 0; _d < 4; _d += 1)
+                {
+                    var _oi = _omap[_d];
+                    var _pfp = _pdir + global.skin_spr_name[_oi] + ".png";
+                    if (!file_exists(_pfp) && global.skin_spr_alias[_oi] != "")
+                    {
+                        _pfp = _pdir + global.skin_spr_alias[_oi] + ".png";
+                    }
+                    if (file_exists(_pfp))
+                    {
+                        var _pfr = (_pfr_ov[_d] > 0) ? _pfr_ov[_d] : global.skin_spr_frames[_oi];
+                        sk_prev_spr[_d] = sprite_add(_pfp, _pfr, false, false, 0, 0);
+                        sk_prev_owned[_d] = 1;
+                    }
+                    else
+                    {
+                        sk_prev_spr[_d] = global.skin_orig[_oi];
+                        sk_prev_owned[_d] = 0;
+                    }
+                }
+            }
+            sk_prev_idx = _pidx;
+            sk_prev_f = 0;
+            sk_prev_t = 0;
+        }
+        sk_prev_f += (0.14 / global.fps_scale);
+        sk_prev_t += (1 / global.fps_scale);
+        if (sk_prev_t >= 90)
+        {
+            sk_prev_t = 0;
+            sk_prev_dir = (sk_prev_dir + 1) % 4;
+        }
+        draw_set_color(make_color_rgb(12, 34, 46));
+        ossafe_fill_rectangle(12, 5, 156, 24);
+        draw_set_color(c_aqua);
+        draw_rectangle(12, 5, 156, 24, true);
+        draw_set_color(make_color_rgb(20, 12, 24));
+        ossafe_fill_rectangle(164, 5, 308, 24);
+        draw_set_color(make_color_rgb(155, 95, 135));
+        draw_rectangle(164, 5, 308, 24, true);
+        scr_setfont(fnt_maintext);
+        draw_set_halign(fa_center);
+        draw_set_color(c_yellow);
+        draw_text_transformed(84, 8, "SKİNLER (" + string(sk_cnt - 1) + ")", 0.78, 0.78, 0);
+        draw_set_color(make_color_rgb(235, 175, 215));
+        draw_text_transformed(236, 8, "RUHLAR  [TAB]", 0.74, 0.74, 0);
+        draw_set_halign(fa_left);
+        draw_set_color(make_color_rgb(14, 18, 28));
+        ossafe_fill_rectangle(12, 27, 308, 38);
+        draw_set_color(make_color_rgb(45, 70, 95));
+        draw_rectangle(12, 27, 308, 38, true);
+        if (sprite_exists(spr_heartsmall))
+        {
+            draw_sprite(spr_heartsmall, 0, 16, 29);
+        }
+        var _as_nm = (variable_global_exists("skin_active_name") && global.skin_active_name != "") ? global.skin_active_name : "Frisk (Varsayılan)";
+        var _as_sid = variable_global_exists("soul_active_id") ? global.soul_active_id : 0;
+        var _as_sl = "Azim";
+        if (_as_sid == 1)
+        {
+            _as_sl = "Canavar";
+        }
+        else if (_as_sid == 2)
+        {
+            _as_sl = "Sabır";
+        }
+        else if (_as_sid == 3)
+        {
+            _as_sl = "Cesaret";
+        }
+        else if (_as_sid == 4)
+        {
+            _as_sl = "Bütünlük";
+        }
+        else if (_as_sid == 5)
+        {
+            _as_sl = "Sebat";
+        }
+        else if (_as_sid == 6)
+        {
+            _as_sl = "Nezaket";
+        }
+        else if (_as_sid == 7)
+        {
+            _as_sl = "Adalet";
+        }
+        else if (_as_sid == 8)
+        {
+            _as_sl = "Gökkuşağı";
+        }
+        else if (_as_sid == 9)
+        {
+            _as_sl = "Gölge";
+        }
+        else if (_as_sid == 10)
+        {
+            _as_sl = "Çift Ruh";
+        }
+        else if (_as_sid == -1)
+        {
+            _as_sl = "Özel PNG";
+        }
+        var _as_txt = "Aktif Skin: " + _as_nm + "   |   Ruh: " + _as_sl;
+        var _as_tw = string_width(_as_txt);
+        var _as_sc = min(0.54, 278 / max(1, _as_tw));
+        draw_set_color(make_color_rgb(185, 235, 255));
+        draw_text_transformed(28, 29, _as_txt, _as_sc, 0.54, 0);
+        for (var _vi = 0; _vi < _sk_vis; _vi += 1)
+        {
+            var _idx = sk_scroll + _vi;
+            if (_idx >= _sk_total)
+            {
+                break;
+            }
+            var _ry = 44 + (_vi * 21);
+            var _is_sel = _idx == sk_sel;
+            if (_is_sel)
+            {
+                draw_set_color(make_color_rgb(20, 44, 58));
+                ossafe_fill_rectangle(12, _ry - 1, 188, _ry + 17);
+                draw_set_color(c_aqua);
+                ossafe_fill_rectangle(12, _ry - 1, 14, _ry + 17);
+                draw_sprite(spr_heartsmall, 0, 17, _ry + 4);
+            }
+            scr_setfont(fnt_maintext);
+            var _lbl = "";
+            var _col = 16777215;
+            if (_idx < sk_cnt)
+            {
+                if (sk_is_xdelta[_idx] == 1)
+                {
+                    _lbl = "[XD] " + sk_name[_idx];
+                    _col = _is_sel ? 65535 : make_color_rgb(255, 165, 60);
+                }
+                else
+                {
+                    _lbl = sk_name[_idx];
+                    if (_idx == _active_idx)
+                    {
+                        _lbl = "* " + _lbl;
+                        _col = _is_sel ? 65535 : 65280;
+                    }
+                    else
+                    {
+                        _col = _is_sel ? 65535 : 16777215;
+                    }
+                }
+            }
+            else if (_idx == sk_cnt)
+            {
+                _lbl = "RUHLAR (ÖZEL KALP)";
+                _col = _is_sel ? 65535 : make_color_rgb(255, 190, 225);
+            }
+            else if (_idx == (sk_cnt + 1))
+            {
+                _lbl = "XDELTA DOSYASI SEÇ";
+                _col = _is_sel ? 65535 : make_color_rgb(255, 200, 80);
+            }
+            else if (_idx == (sk_cnt + 2))
+            {
+                _lbl = "LİSTEYİ YENİLE";
+                _col = _is_sel ? 65535 : 16776960;
+            }
+            else if (_idx == (sk_cnt + 3))
+            {
+                _lbl = "SKİN KLASÖRÜNÜ AÇ";
+                _col = _is_sel ? 65535 : 16776960;
+            }
+            else
+            {
+                _lbl = "GERİ";
+                _col = _is_sel ? 65535 : 12632256;
+            }
+            draw_set_color(_col);
+            var _lw = string_width(_lbl);
+            var _lsc = (_lw > 152) ? (152 / _lw) : 1;
+            draw_text_transformed(30, _ry, _lbl, _lsc, 1, 0);
+        }
+        scr_setfont(fnt_small);
+        draw_set_color(c_yellow);
+        if (sk_scroll > 0)
+        {
+            draw_text(184, 42, "^");
+        }
+        if ((sk_scroll + _sk_vis) < _sk_total)
+        {
+            draw_text(184, 180, "v");
+        }
+        draw_set_color(c_aqua);
+        ossafe_fill_rectangle(194, 42, 308, 198);
+        draw_set_color(make_color_rgb(8, 14, 22));
+        ossafe_fill_rectangle(196, 44, 306, 196);
+        scr_setfont(fnt_small);
+        draw_set_halign(fa_center);
+        if (sk_sel == sk_cnt)
+        {
+            draw_set_color(make_color_rgb(255, 190, 225));
+            draw_text(251, 48, "OZEL RUHLAR");
+            draw_sprite_ext(spr_heart, 0, 235, 72, 2, 2, 0, c_white, 1);
+            draw_set_halign(fa_left);
+            draw_set_color(c_white);
+            draw_text_ext(200, 114, "CANAVAR RUHU, 6 INSAN RUHU, ASRIEL VE OZEL PNG KALP!", 10, 102);
+            draw_set_color(c_gray);
+            draw_text_ext(200, 166, "TAB/C ILE HIZLI GECIS.", 9, 102);
+            draw_set_halign(fa_center);
+        }
+        else if (sk_sel == (sk_cnt + 1))
+        {
+            draw_set_color(make_color_rgb(255, 200, 80));
+            draw_text(251, 48, "XDELTA EKLE");
+            draw_set_halign(fa_left);
+            draw_set_color(c_white);
+            draw_text_ext(200, 64, "BILGISAYARDAN .XDELTA SECIP OTOMATIK SKIN YUKLER.", 10, 102);
+            if (sk_xd_err != "")
+            {
+                draw_set_color(make_color_rgb(255, 110, 90));
+                draw_text_ext(200, 108, sk_xd_err, 10, 102);
+                draw_set_color(c_gray);
+                draw_text_ext(200, 162, "BAZ .WIN -> SKINS/BASE/", 9, 102);
+            }
+            else
+            {
+                draw_set_color(c_aqua);
+                draw_text_ext(200, 118, "ONAY'A BAS: DOSYA SECICI ACILIR.", 10, 102);
+                draw_set_color(c_gray);
+                draw_text_ext(200, 160, "BAZ .WIN -> SKINS/BASE/", 9, 102);
+            }
+            draw_set_halign(fa_center);
+        }
+        else if (sk_is_xdelta[_pidx] == 1)
+        {
+            draw_set_color(make_color_rgb(255, 165, 60));
+            draw_text(251, 48, "XDELTA MODU");
+            draw_set_halign(fa_left);
+            draw_set_color(c_yellow);
+            draw_text(200, 64, "ONAY'A BAS:");
+            draw_set_color(c_white);
+            draw_text_ext(200, 76, "OTOMATIK PNG SKIN'E CEVIRIP UYGULAR!", 10, 102);
+            if (sk_xd_err != "")
+            {
+                draw_set_color(make_color_rgb(255, 110, 90));
+                draw_text_ext(200, 110, sk_xd_err, 10, 102);
+                draw_set_color(c_gray);
+                draw_text_ext(200, 158, "BAZ .WIN -> SKINS/BASE/", 9, 102);
+            }
+            else
+            {
+                draw_set_color(c_gray);
+                draw_text_ext(200, 120, "BAZ .WIN -> SKINS/BASE/", 9, 102);
+            }
+            draw_set_halign(fa_center);
+            scr_setfont(fnt_maintext);
+            var _pnm = sk_name[_pidx];
+            var _pnmw = string_width(_pnm);
+            var _pnmsc = min(0.62, 102 / max(1, _pnmw));
+            draw_set_color(make_color_rgb(255, 165, 60));
+            draw_text_transformed(251, 180, _pnm, _pnmsc, 0.62, 0);
+            scr_setfont(fnt_small);
+        }
+        else
+        {
+            draw_set_color(c_aqua);
+            draw_text(251, 48, "CANLI ONIZLEME");
+            draw_set_color(make_color_rgb(35, 65, 85));
+            draw_rectangle(210, 60, 292, 138, true);
+            draw_set_color(make_color_rgb(4, 8, 14));
+            ossafe_fill_rectangle(211, 61, 291, 137);
+            var _ps = sk_prev_spr[sk_prev_dir];
+            if (sprite_exists(_ps))
+            {
+                var _psw = max(1, sprite_get_width(_ps));
+                var _psh = max(1, sprite_get_height(_ps));
+                var _pnum = max(1, sprite_get_number(_ps));
+                var _psc = min(2, 68 / _psw, 68 / _psh);
+                var _px = (251 - (_psw * _psc * 0.5)) + (sprite_get_xoffset(_ps) * _psc);
+                var _py = (99 - (_psh * _psc * 0.5)) + (sprite_get_yoffset(_ps) * _psc);
+                draw_sprite_ext(_ps, floor(sk_prev_f) % _pnum, _px, _py, _psc, _psc, 0, c_white, 1);
+            }
+            var _dtxt = "< ASAGI >";
+            if (sk_prev_dir == 1)
+            {
+                _dtxt = "< SAG >";
+            }
+            else if (sk_prev_dir == 2)
+            {
+                _dtxt = "< YUKARI >";
+            }
+            else if (sk_prev_dir == 3)
+            {
+                _dtxt = "< SOL >";
+            }
+            draw_set_color(c_yellow);
+            draw_text(251, 143, _dtxt);
+            scr_setfont(fnt_maintext);
+            var _pnm = sk_name[_pidx];
+            var _pnmw = string_width(_pnm);
+            var _pnmsc = min(0.62, 102 / max(1, _pnmw));
+            draw_set_color(c_white);
+            draw_text_transformed(251, 155, _pnm, _pnmsc, 0.62, 0);
+            if (sk_author[_pidx] != "")
+            {
+                var _pau = sk_author[_pidx];
+                var _pauw = string_width(_pau);
+                var _pausc = min(0.52, 102 / max(1, _pauw));
+                draw_set_color(c_ltgray);
+                draw_text_transformed(251, 168, _pau, _pausc, 0.52, 0);
+            }
+            scr_setfont(fnt_small);
+            if (_pidx == _active_idx)
+            {
+                draw_set_color(c_lime);
+                draw_text(251, 183, "[AKTIF]");
+            }
+            else
+            {
+                draw_set_color(c_gray);
+                draw_text(251, 183, "ONAYLA: UYGULA");
+            }
+        }
+        if (sk_msg_t > 0)
+        {
+            scr_setfont(fnt_maintext);
+            draw_set_color(c_lime);
+            var _mw = string_width(sk_msg);
+            var _msc = min(0.58, 304 / max(1, _mw));
+            draw_text_transformed(160, 203, sk_msg, _msc, 0.58, 0);
+            scr_setfont(fnt_small);
+        }
+        else if (sk_cnt == 1)
+        {
+            draw_set_color(c_gray);
+            draw_text(160, 205, "SKINS/ KLASORUNE ALT KLASOR + PNG EKLE");
+        }
+        draw_set_color(c_gray);
+        var _skf = _is_gp ? ("C/TAB: RUH  " + _hkc + ": UYGULA  SOL/SAG: YON  " + _hkx + ": GERI") : ("TAB/C: RUH  " + _hkc + ": UYGULA  " + _hkl + "/" + _hkr + ": YON  " + _hkx + ": GERI");
+        var _skfw = string_width(_skf);
+        var _skfsc = (_skfw > 304) ? (304 / _skfw) : 1;
+        draw_text_transformed(160, 224, _skf, _skfsc, 1, 0);
+        draw_set_halign(fa_left);
+        scr_setfont(fnt_maintext);
+    }
+    else if (custom_menu == 23)
+    {
+        if (sl_msg_t > 0)
+        {
+            sl_msg_t -= 1;
+        }
+        var _ssep = "\";
+        if (string_pos("/", game_save_id) > 0 && string_pos("\", game_save_id) == 0)
+        {
+            _ssep = "/";
+        }
+        if (sl_need_scan == 1)
+        {
+            sl_need_scan = 0;
+            scr_skin_init();
+            if (sl_prev_owned == 1 && sprite_exists(sl_prev_spr))
+            {
+                sprite_delete(sl_prev_spr);
+            }
+            sl_prev_spr = -1;
+            sl_prev_owned = 0;
+            sl_prev_idx = -1;
+            sl_name[0] = "AZİM (VARSAYILAN)";
+            sl_desc[0] = "Klasik kırmızı insan ruhu";
+            sl_id[0] = 0;
+            sl_png[0] = "";
+            sl_spr[0] = global.skin_orig[24];
+            sl_col[0] = make_color_rgb(255, 65, 65);
+            sl_name[1] = "CANAVAR RUHU";
+            sl_desc[1] = "Ters beyaz canavar ruhu";
+            sl_id[1] = 1;
+            sl_png[1] = "";
+            sl_spr[1] = 2592;
+            sl_col[1] = 16777215;
+            sl_name[2] = "SABIR (AÇIK MAVİ)";
+            sl_desc[2] = "Sabır ruhu (Açık Mavi)";
+            sl_id[2] = 2;
+            sl_png[2] = "";
+            sl_spr[2] = 2593;
+            sl_col[2] = make_color_rgb(75, 240, 255);
+            sl_name[3] = "CESARET (TURUNCU)";
+            sl_desc[3] = "Cesaret ruhu (Turuncu)";
+            sl_id[3] = 3;
+            sl_png[3] = "";
+            sl_spr[3] = 2594;
+            sl_col[3] = make_color_rgb(255, 165, 45);
+            sl_name[4] = "BÜTÜNLÜK (KOYU MAVİ)";
+            sl_desc[4] = "Bütünlük ruhu (Koyu Mavi)";
+            sl_id[4] = 4;
+            sl_png[4] = "";
+            sl_spr[4] = 2595;
+            sl_col[4] = make_color_rgb(95, 130, 255);
+            sl_name[5] = "SEBAT (MOR)";
+            sl_desc[5] = "Sebat ruhu (Mor)";
+            sl_id[5] = 5;
+            sl_png[5] = "";
+            sl_spr[5] = 2596;
+            sl_col[5] = make_color_rgb(220, 110, 255);
+            sl_name[6] = "NEZAKET (YEŞİL)";
+            sl_desc[6] = "Nezaket ruhu (Yeşil)";
+            sl_id[6] = 6;
+            sl_png[6] = "";
+            sl_spr[6] = 2597;
+            sl_col[6] = make_color_rgb(75, 240, 95);
+            sl_name[7] = "ADALET (SARI)";
+            sl_desc[7] = "Adalet ruhu (Sarı)";
+            sl_id[7] = 7;
+            sl_png[7] = "";
+            sl_spr[7] = 2598;
+            sl_col[7] = make_color_rgb(255, 245, 70);
+            sl_name[8] = "GÖKKUŞAĞI (ASRIEL)";
+            sl_desc[8] = "Gökkuşağı hiper ruh";
+            sl_id[8] = 8;
+            sl_png[8] = "";
+            sl_spr[8] = 2599;
+            sl_col[8] = make_color_rgb(255, 180, 255);
+            sl_name[9] = "GÖLGE / NEFRET";
+            sl_desc[9] = "Karanlık gölge ruhu";
+            sl_id[9] = 9;
+            sl_png[9] = "";
+            sl_spr[9] = 2600;
+            sl_col[9] = make_color_rgb(185, 135, 195);
+            sl_name[10] = "ÇİFT RUH (İNSAN+CNVR)";
+            sl_desc[10] = "İnsan + Canavar birleşimi";
+            sl_id[10] = 10;
+            sl_png[10] = "";
+            sl_spr[10] = 2601;
+            sl_col[10] = make_color_rgb(255, 155, 155);
+            sl_cnt = 11;
+            var _sroots_ns;
+            _sroots_ns[0] = working_directory + "skins" + _ssep + "souls";
+            var _sroots;
+            _sroots[0] = _sroots_ns[0] + _ssep;
+            _sroots_ns[1] = game_save_id + "skins" + _ssep + "souls";
+            _sroots[1] = _sroots_ns[1] + _ssep;
+            for (var _sri = 0; _sri < 2; _sri += 1)
+            {
+                if (directory_exists(_sroots_ns[_sri]))
+                {
+                    var _sfc = 0;
+                    var _sff = file_find_first(_sroots[_sri] + "*.png", 0);
+                    var _sfn;
+                    while (_sff != "")
+                    {
+                        _sfn[_sfc] = _sff;
+                        _sfc += 1;
+                        _sff = file_find_next();
+                    }
+                    file_find_close();
+                    for (var _sfi = 0; _sfi < _sfc; _sfi += 1)
+                    {
+                        var _fnm = _sfn[_sfi];
+                        var _flk = string_lower(_fnm);
+                        var _sdup = 0;
+                        for (var _sdi = 11; _sdi < sl_cnt; _sdi += 1)
+                        {
+                            if (_skey[_sdi] == _flk)
+                            {
+                                _sdup = 1;
+                                break;
+                            }
+                        }
+                        if (_sdup == 0)
+                        {
+                            var _snm = string_copy(_fnm, 1, max(1, string_length(_fnm) - 4));
+                            sl_name[sl_cnt] = _snm;
+                            sl_desc[sl_cnt] = "Özel PNG ruh";
+                            sl_id[sl_cnt] = -1;
+                            sl_png[sl_cnt] = _sroots[_sri] + _fnm;
+                            sl_spr[sl_cnt] = -1;
+                            sl_col[sl_cnt] = 16776960;
+                            var _skey;
+                            _skey[sl_cnt] = _flk;
+                            sl_cnt += 1;
+                        }
+                    }
+                }
+            }
+            sl_sel = 0;
+            sl_scroll = 0;
+            var _cur_sid = variable_global_exists("soul_active_id") ? global.soul_active_id : 0;
+            var _cur_spng = variable_global_exists("soul_active_png") ? string_lower(global.soul_active_png) : "";
+            for (var _sai = 0; _sai < sl_cnt; _sai += 1)
+            {
+                if ((_cur_sid >= 0 && sl_id[_sai] == _cur_sid) || (_cur_sid == -1 && sl_id[_sai] == -1 && string_lower(sl_png[_sai]) == _cur_spng))
+                {
+                    sl_sel = _sai;
+                    break;
+                }
+            }
+            if (sl_sel >= 7)
+            {
+                sl_scroll = sl_sel - 6;
+            }
+        }
+        var _sl_total = sl_cnt + 1;
+        var _sl_vis = 7;
+        if (_up)
+        {
+            sl_sel = (sl_sel > 0) ? (sl_sel - 1) : (_sl_total - 1);
+            snd_play(snd_squeak);
+        }
+        if (_dn)
+        {
+            sl_sel = (sl_sel < (_sl_total - 1)) ? (sl_sel + 1) : 0;
+            snd_play(snd_squeak);
+        }
+        if (sl_sel < sl_scroll)
+        {
+            sl_scroll = sl_sel;
+        }
+        if (sl_sel >= (sl_scroll + _sl_vis))
+        {
+            sl_scroll = (sl_sel - _sl_vis) + 1;
+        }
+        if (sl_scroll < 0)
+        {
+            sl_scroll = 0;
+        }
+        if (_lt || _rt)
+        {
+            sl_prev_frame = 1 - sl_prev_frame;
+            sl_prev_t = 0;
+            snd_play(snd_squeak);
+        }
+        var _sl_tab_sw = 0;
+        if (keyboard_check_pressed(vk_tab) || control_check_pressed(2))
+        {
+            _sl_tab_sw = 1;
+            control_clear(2);
+        }
+        if (mouse_check_button_pressed(mb_left) && variable_global_exists("window_scale") && global.window_scale > 0 && surface_exists(application_surface))
+        {
+            var _sl_usc = (surface_get_width(application_surface) * global.window_scale) / 320;
+            if (_sl_usc > 0)
+            {
+                var _sl_mx = (window_mouse_get_x() - global.window_xofs) / _sl_usc;
+                var _sl_my = (window_mouse_get_y() - global.window_yofs) / _sl_usc;
+                if (_sl_mx >= 12 && _sl_mx <= 156 && _sl_my >= 5 && _sl_my <= 24)
+                {
+                    _sl_tab_sw = 1;
+                }
+            }
+        }
+        if (_sl_tab_sw == 1)
+        {
+            if (sl_prev_owned == 1 && sprite_exists(sl_prev_spr))
+            {
+                sprite_delete(sl_prev_spr);
+            }
+            sl_prev_spr = -1;
+            sl_prev_owned = 0;
+            sl_prev_idx = -1;
+            custom_menu = 22;
+            sk_prev_idx = -1;
+            se_buf = 5;
+            snd_play(snd_select);
+            draw_set_color(c_white);
+            exit;
+        }
+        var _sl_exit = 0;
+        if (_bk)
+        {
+            _sl_exit = 1;
+        }
+        else if (_ok)
+        {
+            if (sl_sel < sl_cnt)
+            {
+                scr_soul_apply(sl_id[sl_sel], sl_png[sl_sel]);
+                ossafe_ini_open("config.ini");
+                ini_write_real("CustomSoul", "id", global.soul_active_id);
+                ini_write_string("CustomSoul", "png", global.soul_active_png);
+                ossafe_ini_close();
+                ossafe_savedata_save();
+                snd_play(snd_select);
+                sl_msg = "RUH UYGULANDI: " + sl_name[sl_sel];
+                sl_msg_t = 120;
+            }
+            else
+            {
+                _sl_exit = 1;
+            }
+        }
+        if (_sl_exit == 1)
+        {
+            if (sl_prev_owned == 1 && sprite_exists(sl_prev_spr))
+            {
+                sprite_delete(sl_prev_spr);
+            }
+            sl_prev_spr = -1;
+            sl_prev_owned = 0;
+            sl_prev_idx = -1;
+            snd_play(snd_squeak);
+            if (se_return_game == 1 && variable_global_exists("skin_return_room") && global.skin_return_room > 0)
+            {
+                se_return_game = 0;
+                room_goto(global.skin_return_room);
+                draw_set_color(c_white);
+                exit;
+            }
+            if (se_return_coop == 1)
+            {
+                se_return_coop = 0;
+                room_goto(room_savesettings);
+                draw_set_color(c_white);
+                exit;
+            }
+            if (se_return_main == 1)
+            {
+                se_return_main = 0;
+                if (global.gamein == 0)
+                {
+                    caster_free(all);
+                }
+                room_goto(room_intromenu);
+                draw_set_color(c_white);
+                exit;
+            }
+            custom_menu = 0;
+            buffer = 5;
+            menu_engage = 0;
+            draw_set_color(c_white);
+            exit;
+        }
+        var _sl_act = 0;
+        var _csid2 = variable_global_exists("soul_active_id") ? global.soul_active_id : 0;
+        var _cspng2 = variable_global_exists("soul_active_png") ? string_lower(global.soul_active_png) : "";
+        for (var _sai2 = 0; _sai2 < sl_cnt; _sai2 += 1)
+        {
+            if ((_csid2 >= 0 && sl_id[_sai2] == _csid2) || (_csid2 == -1 && sl_id[_sai2] == -1 && string_lower(sl_png[_sai2]) == _cspng2))
+            {
+                _sl_act = _sai2;
+                break;
+            }
+        }
+        var _spidx = (sl_sel < sl_cnt) ? sl_sel : _sl_act;
+        if (sl_prev_idx != _spidx)
+        {
+            if (sl_prev_owned == 1 && sprite_exists(sl_prev_spr))
+            {
+                sprite_delete(sl_prev_spr);
+            }
+            sl_prev_spr = -1;
+            sl_prev_owned = 0;
+            if (sl_id[_spidx] >= 0)
+            {
+                sl_prev_spr = sl_spr[_spidx];
+                sl_prev_owned = 0;
+            }
+            else if (file_exists(sl_png[_spidx]))
+            {
+                var _stmp = sprite_add(sl_png[_spidx], 1, false, false, 0, 0);
+                var _sfr = 2;
+                if (sprite_exists(_stmp))
+                {
+                    _sfr = (sprite_get_width(_stmp) >= (max(1, sprite_get_height(_stmp)) * 1.8)) ? 2 : 1;
+                    sprite_delete(_stmp);
+                }
+                sl_prev_spr = sprite_add(sl_png[_spidx], _sfr, false, false, 0, 0);
+                sl_prev_owned = 1;
+            }
+            sl_prev_idx = _spidx;
+            sl_prev_frame = 0;
+        }
+        sl_prev_t += (1 / global.fps_scale);
+        if ((floor(sl_prev_t) % 120) == 119 && global.tick30)
+        {
+            sl_prev_frame = 1 - sl_prev_frame;
+        }
+        draw_set_color(make_color_rgb(10, 20, 28));
+        ossafe_fill_rectangle(12, 5, 156, 24);
+        draw_set_color(make_color_rgb(75, 140, 165));
+        draw_rectangle(12, 5, 156, 24, true);
+        draw_set_color(make_color_rgb(44, 14, 34));
+        ossafe_fill_rectangle(164, 5, 308, 24);
+        draw_set_color(make_color_rgb(255, 140, 210));
+        draw_rectangle(164, 5, 308, 24, true);
+        scr_setfont(fnt_maintext);
+        draw_set_halign(fa_center);
+        draw_set_color(make_color_rgb(155, 220, 240));
+        draw_text_transformed(84, 8, "SKİNLER  [TAB]", 0.74, 0.74, 0);
+        draw_set_color(c_yellow);
+        draw_text_transformed(236, 8, "RUHLAR (" + string(sl_cnt) + ")", 0.78, 0.78, 0);
+        draw_set_halign(fa_left);
+        draw_set_color(make_color_rgb(24, 12, 22));
+        ossafe_fill_rectangle(12, 27, 308, 38);
+        draw_set_color(make_color_rgb(110, 55, 90));
+        draw_rectangle(12, 27, 308, 38, true);
+        if (sprite_exists(spr_heartsmall))
+        {
+            draw_sprite(spr_heartsmall, 0, 16, 29);
+        }
+        var _sl_snm = (variable_global_exists("skin_active_name") && global.skin_active_name != "") ? global.skin_active_name : "Frisk (Varsayılan)";
+        var _sl_txt = "Aktif Skin: " + _sl_snm + "   |   Ruh: " + sl_name[_sl_act];
+        var _sl_tw = string_width(_sl_txt);
+        var _sl_sc = min(0.54, 278 / max(1, _sl_tw));
+        draw_set_color(make_color_rgb(255, 200, 235));
+        draw_text_transformed(28, 29, _sl_txt, _sl_sc, 0.54, 0);
+        for (var _vi = 0; _vi < _sl_vis; _vi += 1)
+        {
+            var _idx = sl_scroll + _vi;
+            if (_idx >= _sl_total)
+            {
+                break;
+            }
+            var _ry = 44 + (_vi * 21);
+            var _is_sel = _idx == sl_sel;
+            if (_is_sel)
+            {
+                draw_set_color(make_color_rgb(48, 20, 38));
+                ossafe_fill_rectangle(12, _ry - 1, 188, _ry + 17);
+                draw_set_color(make_color_rgb(255, 140, 210));
+                ossafe_fill_rectangle(12, _ry - 1, 14, _ry + 17);
+                draw_sprite(spr_heartsmall, 0, 17, _ry + 4);
+            }
+            scr_setfont(fnt_maintext);
+            var _lbl = "";
+            var _col = 16777215;
+            if (_idx < sl_cnt)
+            {
+                _lbl = sl_name[_idx];
+                if (_idx == _sl_act)
+                {
+                    _lbl = "* " + _lbl;
+                    _col = _is_sel ? 65535 : 65280;
+                }
+                else
+                {
+                    _col = _is_sel ? 65535 : sl_col[_idx];
+                }
+            }
+            else
+            {
+                _lbl = "GERİ";
+                _col = _is_sel ? 65535 : 12632256;
+            }
+            draw_set_color(_col);
+            var _lw = string_width(_lbl);
+            var _lsc = (_lw > 152) ? (152 / _lw) : 1;
+            draw_text_transformed(30, _ry, _lbl, _lsc, 1, 0);
+        }
+        scr_setfont(fnt_small);
+        draw_set_color(c_yellow);
+        if (sl_scroll > 0)
+        {
+            draw_text(184, 42, "^");
+        }
+        if ((sl_scroll + _sl_vis) < _sl_total)
+        {
+            draw_text(184, 180, "v");
+        }
+        draw_set_color(make_color_rgb(255, 140, 210));
+        ossafe_fill_rectangle(194, 42, 308, 198);
+        draw_set_color(make_color_rgb(16, 8, 16));
+        ossafe_fill_rectangle(196, 44, 306, 196);
+        scr_setfont(fnt_small);
+        draw_set_halign(fa_center);
+        draw_set_color(make_color_rgb(255, 175, 225));
+        draw_text(251, 47, "CANLI RUH ONIZLEME");
+        draw_set_color(make_color_rgb(130, 70, 110));
+        draw_rectangle(218, 60, 284, 124, true);
+        draw_set_color(c_black);
+        ossafe_fill_rectangle(219, 61, 283, 123);
+        if (sprite_exists(sl_prev_spr))
+        {
+            var _spw = max(1, sprite_get_width(sl_prev_spr));
+            var _sph = max(1, sprite_get_height(sl_prev_spr));
+            var _spn = max(1, sprite_get_number(sl_prev_spr));
+            var _spsc = min(2.5, 44 / _spw, 44 / _sph);
+            var _bob = sin(sl_prev_t * 0.08) * 2.5;
+            var _spx = 251 - (_spw * _spsc * 0.5);
+            var _spy = (92 + _bob) - (_sph * _spsc * 0.5);
+            draw_sprite_ext(sl_prev_spr, sl_prev_frame % _spn, _spx, _spy, _spsc, _spsc, 0, c_white, 1);
+        }
+        scr_setfont(fnt_maintext);
+        var _snm2 = sl_name[_spidx];
+        var _snmw = string_width(_snm2);
+        var _snmsc = min(0.6, 102 / max(1, _snmw));
+        draw_set_color(c_white);
+        draw_text_transformed(251, 129, _snm2, _snmsc, 0.6, 0);
+        var _sds = sl_desc[_spidx];
+        var _sdsw = string_width(_sds);
+        var _sdssc = min(0.5, 102 / max(1, _sdsw));
+        draw_set_color(c_ltgray);
+        draw_text_transformed(251, 142, _sds, _sdssc, 0.5, 0);
+        scr_setfont(fnt_small);
+        draw_set_color(c_gray);
+        draw_text(251, 156, "MEKANIK RUH RENKLERI");
+        draw_text(251, 166, "KORUNUR");
+        if (_spidx == _sl_act)
+        {
+            draw_set_color(c_lime);
+            draw_text(251, 182, "[AKTIF]");
+        }
+        else
+        {
+            draw_set_color(c_gray);
+            draw_text(251, 182, "ONAYLA: UYGULA");
+        }
+        if (sl_msg_t > 0)
+        {
+            scr_setfont(fnt_maintext);
+            draw_set_color(c_lime);
+            var _smw = string_width(sl_msg);
+            var _smsc = min(0.58, 304 / max(1, _smw));
+            draw_text_transformed(160, 203, sl_msg, _smsc, 0.58, 0);
+            scr_setfont(fnt_small);
+        }
+        else
+        {
+            draw_set_color(c_gray);
+            draw_text(160, 205, "OZEL KALP PNG ICIN: SKINS/SOULS/");
+        }
+        draw_set_color(c_gray);
+        var _slf = _is_gp ? ("C/TAB: SKIN  " + _hkc + ": UYGULA  SOL/SAG: KARE  " + _hkx + ": GERI") : ("TAB/C: SKIN  " + _hkc + ": UYGULA  " + _hkl + "/" + _hkr + ": KARE  " + _hkx + ": GERI");
+        var _slfw = string_width(_slf);
+        var _slfsc = (_slfw > 304) ? (304 / _slfw) : 1;
+        draw_text_transformed(160, 224, _slf, _slfsc, 1, 0);
+        draw_set_halign(fa_left);
+        scr_setfont(fnt_maintext);
+    }
+    else if (custom_menu == 24)
+    {
+        if (!variable_global_exists("mp_dll_ready") || global.mp_dll_ready == 0)
+        {
+            scr_mp_init();
+        }
+        if (bug_msg_t > 0)
+        {
+            bug_msg_t -= 1;
+        }
+        if (bug_sending == 1)
+        {
+            bug_send_t += (1 / global.fps_scale);
+            if (variable_global_exists("mp_dll_ready") && global.mp_dll_ready == 1 && variable_global_exists("mp_fn_bug_poll"))
+            {
+                var _bpoll = external_call(global.mp_fn_bug_poll);
+                if (_bpoll != "SENDING" && _bpoll != "IDLE" && _bpoll != "")
+                {
+                    bug_sending = 0;
+                    external_call(global.mp_fn_bug_reset);
+                    if (string_copy(_bpoll, 1, 12) == "OK_ACTIVATE|")
+                    {
+                        bug_msg = string_delete(_bpoll, 1, 12);
+                        bug_msg_col = 65535;
+                        bug_msg_t = 360;
+                        snd_play(snd_select);
+                    }
+                    else if (string_copy(_bpoll, 1, 3) == "OK|")
+                    {
+                        bug_msg = "Mail gönderildi!";
+                        bug_msg_col = 65280;
+                        bug_msg_t = 240;
+                        bug_desc = "";
+                        bug_files_cnt = 0;
+                        bug_file[0] = "";
+                        bug_file[1] = "";
+                        bug_file[2] = "";
+                        snd_play(snd_select);
+                    }
+                    else
+                    {
+                        bug_msg = (string_copy(_bpoll, 1, 4) == "ERR|") ? string_delete(_bpoll, 1, 4) : _bpoll;
+                        bug_msg_col = make_color_rgb(255, 105, 95);
+                        bug_msg_t = 260;
+                        snd_play(snd_squeak);
+                    }
+                }
+            }
+            else
+            {
+                bug_sending = 0;
+                bug_msg = "ut_steam_mp.dll bulunamadi!";
+                bug_msg_col = make_color_rgb(255, 105, 95);
+                bug_msg_t = 200;
+            }
+        }
+        var _bug_fire = -1;
+        var _bug_clr_files = 0;
+        if (mouse_check_button_pressed(mb_left) && bug_sending == 0 && variable_global_exists("window_scale") && global.window_scale > 0 && surface_exists(application_surface))
+        {
+            var _busc = (surface_get_width(application_surface) * global.window_scale) / 320;
+            if (_busc > 0)
+            {
+                var _bmx = (window_mouse_get_x() - global.window_xofs) / _busc;
+                var _bmy = (window_mouse_get_y() - global.window_yofs) / _busc;
+                if (_bmx >= 12 && _bmx <= 308)
+                {
+                    if (_bmy >= 26 && _bmy <= 48)
+                    {
+                        bug_typing = 0;
+                        bug_sel = 0;
+                        _bug_fire = 0;
+                    }
+                    else if (_bmy >= 68 && _bmy <= 89)
+                    {
+                        bug_typing = 0;
+                        bug_sel = 1;
+                        _bug_fire = 1;
+                    }
+                    else if (_bmy >= 92 && _bmy <= 126)
+                    {
+                        bug_typing = 0;
+                        bug_sel = 2;
+                        _bug_fire = 2;
+                    }
+                    else if (_bmy >= 129 && _bmy <= 149)
+                    {
+                        bug_typing = 0;
+                        bug_sel = 3;
+                        _bug_fire = 3;
+                    }
+                    else if (_bmy >= 152 && _bmy <= 172)
+                    {
+                        bug_typing = 0;
+                        bug_sel = 4;
+                        if (_bmx >= 246 && bug_files_cnt > 0)
+                        {
+                            _bug_clr_files = 1;
+                        }
+                        else
+                        {
+                            _bug_fire = 4;
+                        }
+                    }
+                    else if (_bmy >= 176 && _bmy <= 195)
+                    {
+                        bug_typing = 0;
+                        if (_bmx <= 222)
+                        {
+                            bug_sel = 5;
+                            _bug_fire = 5;
+                        }
+                        else if (_bmx >= 228)
+                        {
+                            bug_sel = 6;
+                            _bug_fire = 6;
+                        }
+                    }
+                    else
+                    {
+                        bug_typing = 0;
+                    }
+                }
+            }
+        }
+        if (bug_typing > 0)
+        {
+            var _ks = string_replace_all(string_replace_all(keyboard_string, "
+", " "), "", " ");
+            var _kmax = (bug_typing == 2) ? 320 : ((bug_typing == 1) ? 120 : 48);
+            if (string_length(_ks) > _kmax)
+            {
+                _ks = string_copy(_ks, 1, _kmax);
+                keyboard_string = _ks;
+            }
+            if (bug_typing == 1)
+            {
+                bug_where = _ks;
+            }
+            else if (bug_typing == 2)
+            {
+                bug_desc = _ks;
+            }
+            else if (bug_typing == 3)
+            {
+                bug_sender = _ks;
+            }
+            if (keyboard_check_pressed(vk_enter) || keyboard_check_pressed(vk_escape))
+            {
+                bug_typing = 0;
+                se_buf = 6;
+                snd_play(snd_select);
+                keyboard_clear(vk_enter);
+                keyboard_clear(vk_escape);
+            }
+            else if (keyboard_check_pressed(vk_tab))
+            {
+                if (bug_typing == 1)
+                {
+                    bug_typing = 2;
+                    bug_sel = 2;
+                    keyboard_string = bug_desc;
+                }
+                else if (bug_typing == 2)
+                {
+                    bug_typing = 3;
+                    bug_sel = 3;
+                    keyboard_string = bug_sender;
+                }
+                else
+                {
+                    bug_typing = 0;
+                    bug_sel = 4;
+                    se_buf = 5;
+                }
+                snd_play(snd_squeak);
+                keyboard_clear(vk_tab);
+            }
+        }
+        else if (bug_sending == 0)
+        {
+            if (_up)
+            {
+                bug_sel = (bug_sel > 0) ? (bug_sel - 1) : 6;
+                snd_play(snd_squeak);
+            }
+            if (_dn)
+            {
+                bug_sel = (bug_sel < 6) ? (bug_sel + 1) : 0;
+                snd_play(snd_squeak);
+            }
+            if ((_lt || _rt) && (bug_sel == 5 || bug_sel == 6))
+            {
+                bug_sel = (bug_sel == 5) ? 6 : 5;
+                snd_play(snd_squeak);
+            }
+            if (bug_sel == 4 && (keyboard_check_pressed(vk_delete) || keyboard_check_pressed(vk_backspace) || control_check_pressed(2)))
+            {
+                control_clear(2);
+                _bug_clr_files = 1;
+            }
+            if (_bk)
+            {
+                _bug_fire = 6;
+            }
+            else if (_ok && _bug_fire < 0)
+            {
+                _bug_fire = bug_sel;
+            }
+        }
+        if (_bug_clr_files == 1 && bug_files_cnt > 0)
+        {
+            bug_files_cnt = 0;
+            bug_file[0] = "";
+            bug_file[1] = "";
+            bug_file[2] = "";
+            bug_msg = "Eklenen dosyalar temizlendi.";
+            bug_msg_col = 65535;
+            bug_msg_t = 120;
+            snd_play(snd_squeak);
+        }
+        if (_bug_fire == 0)
+        {
+            clipboard_set_text("4hesap677@gmail.com");
+            snd_play(snd_select);
+            bug_msg = "E-posta kopyalandı: 4hesap677@gmail.com";
+            bug_msg_col = 65280;
+            bug_msg_t = 180;
+            se_buf = 6;
+        }
+        else if (_bug_fire == 1)
+        {
+            bug_typing = 1;
+            keyboard_string = bug_where;
+            snd_play(snd_select);
+            se_buf = 5;
+        }
+        else if (_bug_fire == 2)
+        {
+            bug_typing = 2;
+            keyboard_string = bug_desc;
+            snd_play(snd_select);
+            se_buf = 5;
+        }
+        else if (_bug_fire == 3)
+        {
+            bug_typing = 3;
+            keyboard_string = bug_sender;
+            snd_play(snd_select);
+            se_buf = 5;
+        }
+        else if (_bug_fire == 4)
+        {
+            if (bug_files_cnt >= 3)
+            {
+                bug_msg = "En fazla 3 dosya eklenebilir! (C/DEL ile temizle)";
+                bug_msg_col = 65535;
+                bug_msg_t = 150;
+                snd_play(snd_squeak);
+            }
+            else if (variable_global_exists("mp_dll_ready") && global.mp_dll_ready == 1 && variable_global_exists("mp_fn_bug_pick"))
+            {
+                var _fpick = external_call(global.mp_fn_bug_pick);
+                if (_fpick != "")
+                {
+                    bug_file[bug_files_cnt] = _fpick;
+                    bug_files_cnt += 1;
+                    bug_msg = "Dosya eklendi (" + string(bug_files_cnt) + "/3)!";
+                    bug_msg_col = 65280;
+                    bug_msg_t = 140;
+                    snd_play(snd_select);
+                }
+            }
+            else
+            {
+                bug_msg = "Dosya secici hazir degil (ut_steam_mp.dll eksik).";
+                bug_msg_col = make_color_rgb(255, 105, 95);
+                bug_msg_t = 160;
+                snd_play(snd_squeak);
+            }
+            se_buf = 6;
+        }
+        else if (_bug_fire == 5)
+        {
+            if (string_length(string_replace_all(bug_where, " ", "")) == 0 && string_length(string_replace_all(bug_desc, " ", "")) == 0)
+            {
+                bug_msg = "Lütfen konu veya açıklama/öneri yaz!";
+                bug_msg_col = 65535;
+                bug_msg_t = 160;
+                snd_play(snd_squeak);
+            }
+            else if (variable_global_exists("mp_dll_ready") && global.mp_dll_ready == 1 && variable_global_exists("mp_fn_bug_send"))
+            {
+                var _fpipe = "";
+                for (var _bfi = 0; _bfi < bug_files_cnt; _bfi += 1)
+                {
+                    if (_bfi > 0)
+                    {
+                        _fpipe += "|";
+                    }
+                    _fpipe += bug_file[_bfi];
+                }
+                var _wh_full = bug_where;
+                var _mv_b = variable_global_exists("mod_version") ? global.mod_version : "v3.0";
+                var _coop_b = (variable_global_exists("mp_state") && global.mp_state == 3) ? ("Co-op (" + string(global.mp_member_cnt) + " kisi)") : "Tekli Oyun";
+                _wh_full += ("  [Surum: " + _mv_b + " | Mod: " + _coop_b + "]");
+                var _ok_s = external_call(global.mp_fn_bug_send, bug_sender, _wh_full, bug_desc, _fpipe);
+                if (_ok_s >= 1)
+                {
+                    bug_sending = 1;
+                    bug_send_t = 0;
+                    bug_msg = "Gönderiliyor...";
+                    bug_msg_col = 16776960;
+                    bug_msg_t = 600;
+                    snd_play(snd_select);
+                }
+                else
+                {
+                    bug_msg = "Gonderim zaten suruyor veya baslatilamadi.";
+                    bug_msg_col = 65535;
+                    bug_msg_t = 150;
+                    snd_play(snd_squeak);
+                }
+            }
+            else
+            {
+                bug_msg = "Gonderici DLL bulunamadi! Maili kopyalayip gonderebilirsin.";
+                bug_msg_col = make_color_rgb(255, 105, 95);
+                bug_msg_t = 200;
+                snd_play(snd_squeak);
+            }
+            se_buf = 6;
+        }
+        else if (_bug_fire == 6)
+        {
+            bug_typing = 0;
+            snd_play(snd_squeak);
+            if (se_return_main == 1)
+            {
+                se_return_main = 0;
+                if (global.gamein == 0)
+                {
+                    caster_free(all);
+                }
+                room_goto(room_intromenu);
+                draw_set_color(c_white);
+                exit;
+            }
+            custom_menu = 19;
+            se_sel = 3;
+            se_buf = 6;
+            draw_set_color(c_white);
+            exit;
+        }
+        scr_setfont(fnt_maintext);
+        draw_set_halign(fa_center);
+        draw_set_color(c_aqua);
+        draw_text_transformed(160, 5, "HATA & ÖNERİ BİLDİR", 0.88, 0.88, 0);
+        draw_set_halign(fa_left);
+        var _sel0 = bug_sel == 0 && bug_typing == 0;
+        draw_set_color(_sel0 ? make_color_rgb(16, 42, 58) : make_color_rgb(10, 22, 32));
+        ossafe_fill_rectangle(12, 26, 308, 48);
+        draw_set_color(_sel0 ? c_yellow : c_aqua);
+        draw_rectangle(12, 26, 308, 48, true);
+        if (_sel0)
+        {
+            draw_sprite(spr_heartsmall, 0, 16, 33);
+        }
+        else
+        {
+            draw_set_color(c_aqua);
+            draw_rectangle(16, 32, 28, 41, true);
+            draw_line(16, 32, 22, 37);
+            draw_line(28, 32, 22, 37);
+        }
+        scr_setfont(fnt_maintext);
+        draw_set_color(_sel0 ? c_yellow : c_white);
+        draw_text_transformed(32, 30, "E-posta: 4hesap677@gmail.com", 0.68, 0.68, 0);
+        draw_set_color(_sel0 ? c_yellow : c_aqua);
+        draw_set_halign(fa_right);
+        scr_setfont(fnt_small);
+        draw_text(302, 33, "[KOPYALA]");
+        draw_set_halign(fa_left);
+        draw_set_color(make_color_rgb(10, 14, 22));
+        ossafe_fill_rectangle(12, 53, 308, 198);
+        draw_set_color(make_color_rgb(70, 115, 145));
+        draw_rectangle(12, 53, 308, 198, true);
+        scr_setfont(fnt_small);
+        draw_set_color(c_yellow);
+        draw_set_halign(fa_center);
+        draw_text(160, 56, "HATA / ONERI GONDER (YAZ + DOSYA -> MAILE GIDER)");
+        draw_set_halign(fa_left);
+        var _cur_on = (floor(siner / 15) % 2) == 0;
+        var _sel1 = bug_sel == 1;
+        var _act1 = bug_typing == 1;
+        draw_set_color(_act1 ? make_color_rgb(36, 36, 12) : (_sel1 ? make_color_rgb(20, 32, 46) : make_color_rgb(6, 8, 14)));
+        ossafe_fill_rectangle(18, 68, 302, 89);
+        draw_set_color(_act1 ? c_yellow : (_sel1 ? c_aqua : c_dkgray));
+        draw_rectangle(18, 68, 302, 89, true);
+        if (_sel1 && !_act1)
+        {
+            draw_sprite(spr_heartsmall, 0, 21, 74);
+        }
+        scr_setfont(fnt_maintext);
+        draw_set_color(_act1 ? c_yellow : make_color_rgb(160, 215, 240));
+        draw_text_transformed(32, 69, "Konu / Nerede Bulundu:", 0.48, 0.48, 0);
+        var _v1 = bug_where;
+        if (_act1 && _cur_on)
+        {
+            _v1 += "|";
+        }
+        if (bug_where == "" && !_act1)
+        {
+            draw_set_color(c_gray);
+            draw_text_transformed(32, 78, "Örn: Harabeler bug / Yeni özellik önerisi...", 0.5, 0.5, 0);
+        }
+        else
+        {
+            draw_set_color(c_white);
+            var _w1 = string_width(_v1);
+            var _sc1 = min(0.54, 264 / max(1, _w1));
+            draw_text_transformed(32, 78, _v1, _sc1, 0.54, 0);
+        }
+        var _sel2 = bug_sel == 2;
+        var _act2 = bug_typing == 2;
+        draw_set_color(_act2 ? make_color_rgb(36, 36, 12) : (_sel2 ? make_color_rgb(20, 32, 46) : make_color_rgb(6, 8, 14)));
+        ossafe_fill_rectangle(18, 92, 302, 126);
+        draw_set_color(_act2 ? c_yellow : (_sel2 ? c_aqua : c_dkgray));
+        draw_rectangle(18, 92, 302, 126, true);
+        if (_sel2 && !_act2)
+        {
+            draw_sprite(spr_heartsmall, 0, 21, 98);
+        }
+        draw_set_color(_act2 ? c_yellow : make_color_rgb(160, 215, 240));
+        draw_text_transformed(32, 93, "Hata Açıklaması / Önerin:", 0.48, 0.48, 0);
+        var _v2 = bug_desc;
+        if (_act2 && _cur_on)
+        {
+            _v2 += "|";
+        }
+        if (bug_desc == "" && !_act2)
+        {
+            draw_set_color(c_gray);
+            draw_text_transformed(32, 103, "Hatayı veya önerini buraya yaz...", 0.5, 0.5, 0);
+        }
+        else
+        {
+            draw_set_color(c_white);
+            var _v2s = (string_length(_v2) > 130) ? ("..." + string_copy(_v2, string_length(_v2) - 126, 127)) : _v2;
+            draw_text_ext_transformed(32, 102, _v2s, 18, 520, 0.5, 0.5, 0);
+        }
+        var _sel3 = bug_sel == 3;
+        var _act3 = bug_typing == 3;
+        draw_set_color(_act3 ? make_color_rgb(36, 36, 12) : (_sel3 ? make_color_rgb(20, 32, 46) : make_color_rgb(6, 8, 14)));
+        ossafe_fill_rectangle(18, 129, 302, 149);
+        draw_set_color(_act3 ? c_yellow : (_sel3 ? c_aqua : c_dkgray));
+        draw_rectangle(18, 129, 302, 149, true);
+        if (_sel3 && !_act3)
+        {
+            draw_sprite(spr_heartsmall, 0, 21, 135);
+        }
+        draw_set_color(_act3 ? c_yellow : make_color_rgb(160, 215, 240));
+        draw_text_transformed(32, 130, "Adın / Discord (İsteğe bağlı):", 0.48, 0.48, 0);
+        var _v3 = bug_sender;
+        if (_act3 && _cur_on)
+        {
+            _v3 += "|";
+        }
+        if (bug_sender == "" && !_act3)
+        {
+            draw_set_color(c_gray);
+            draw_text_transformed(32, 139, "Anonim (istersen isim veya Discord yaz)", 0.48, 0.48, 0);
+        }
+        else
+        {
+            draw_set_color(c_white);
+            var _w3 = string_width(_v3);
+            var _sc3 = min(0.52, 264 / max(1, _w3));
+            draw_text_transformed(32, 139, _v3, _sc3, 0.52, 0);
+        }
+        var _sel4 = bug_sel == 4;
+        draw_set_color(_sel4 ? make_color_rgb(20, 32, 46) : make_color_rgb(6, 8, 14));
+        ossafe_fill_rectangle(18, 152, 302, 172);
+        draw_set_color(_sel4 ? c_yellow : c_dkgray);
+        draw_rectangle(18, 152, 302, 172, true);
+        if (_sel4)
+        {
+            draw_sprite(spr_heartsmall, 0, 21, 158);
+        }
+        draw_set_color(make_color_rgb(255, 200, 95));
+        draw_text_transformed(32, 153, "Dosya Ekle (" + string(bug_files_cnt) + "/3) [Z: EKLE]:", 0.48, 0.48, 0);
+        if (bug_files_cnt == 0)
+        {
+            draw_set_color(c_gray);
+            draw_text_transformed(32, 162, "Ekran görüntüsü, save veya log dosyası ekle...", 0.48, 0.48, 0);
+        }
+        else
+        {
+            var _flist = "";
+            for (var _fj = 0; _fj < bug_files_cnt; _fj += 1)
+            {
+                var _fp = bug_file[_fj];
+                var _fn = _fp;
+                var _lsl = 0;
+                for (var _fk = 1; _fk <= string_length(_fp); _fk += 1)
+                {
+                    var _fch = string_char_at(_fp, _fk);
+                    if (_fch == "\" || _fch == "/")
+                    {
+                        _lsl = _fk;
+                    }
+                }
+                if (_lsl > 0)
+                {
+                    _fn = string_delete(_fp, 1, _lsl);
+                }
+                if (_fj > 0)
+                {
+                    _flist += ", ";
+                }
+                _flist += _fn;
+            }
+            draw_set_color(c_lime);
+            var _flw = string_width(_flist);
+            var _flsc = min(0.5, 206 / max(1, _flw));
+            draw_text_transformed(32, 162, _flist, _flsc, 0.5, 0);
+            draw_set_color(make_color_rgb(55, 18, 18));
+            ossafe_fill_rectangle(248, 155, 298, 169);
+            draw_set_color(make_color_rgb(255, 110, 95));
+            draw_rectangle(248, 155, 298, 169, true);
+            scr_setfont(fnt_small);
+            draw_set_halign(fa_center);
+            draw_text(273, 158, "TEMIZLE");
+            draw_set_halign(fa_left);
+            scr_setfont(fnt_maintext);
+        }
+        var _sel5 = bug_sel == 5;
+        draw_set_color(bug_sending ? make_color_rgb(16, 46, 56) : (_sel5 ? make_color_rgb(18, 66, 28) : make_color_rgb(12, 42, 20)));
+        ossafe_fill_rectangle(18, 176, 222, 194);
+        draw_set_color(bug_sending ? c_aqua : (_sel5 ? c_yellow : c_lime));
+        draw_rectangle(18, 176, 222, 194, true);
+        if (_sel5 && !bug_sending)
+        {
+            draw_sprite(spr_heartsmall, 0, 23, 181);
+        }
+        draw_set_halign(fa_center);
+        draw_set_color(bug_sending ? c_aqua : (_sel5 ? c_yellow : c_lime));
+        var _sb_lbl = bug_sending ? ("GÖNDERİLİYOR" + string_repeat(".", 1 + (floor(bug_send_t / 15) % 3))) : "HATA / ÖNERİ GÖNDER";
+        draw_text_transformed(124, 179, _sb_lbl, 0.68, 0.68, 0);
+        var _sel6 = bug_sel == 6;
+        draw_set_color(_sel6 ? make_color_rgb(48, 22, 22) : make_color_rgb(20, 14, 18));
+        ossafe_fill_rectangle(228, 176, 302, 194);
+        draw_set_color(_sel6 ? c_yellow : c_gray);
+        draw_rectangle(228, 176, 302, 194, true);
+        if (_sel6)
+        {
+            draw_sprite(spr_heartsmall, 0, 234, 181);
+        }
+        draw_set_color(_sel6 ? c_yellow : c_ltgray);
+        draw_text_transformed(269, 179, "GERİ", 0.72, 0.72, 0);
+        if (bug_msg_t > 0)
+        {
+            draw_set_color(bug_msg_col);
+            var _bmw = string_width(bug_msg);
+            var _bmsc = min(0.58, 302 / max(1, _bmw));
+            draw_text_transformed(160, 203, bug_msg, _bmsc, 0.58, 0);
+        }
+        else
+        {
+            scr_setfont(fnt_small);
+            draw_set_color(c_gray);
+            draw_text(160, 205, "HATA RAPORU, ONERI VE DOSYALAR MAILE ILETILIR");
+        }
+        scr_setfont(fnt_small);
+        draw_set_color(c_gray);
+        var _bftr = (bug_typing > 0) ? "YAZIYORSUN: ENTER/ESC BITIR   TAB: SONRAKI ALAN" : ("Z/TIKLA: SEC   C/DEL: DOSYA SIL   " + _hkx + "/ESC: GERI");
+        var _bfw = string_width(_bftr);
+        var _bfsc = (_bfw > 304) ? (304 / _bfw) : 1;
+        draw_text_transformed(160, 223, _bftr, _bfsc, 1, 0);
+        draw_set_halign(fa_left);
+        scr_setfont(fnt_maintext);
+    }
+    else if (custom_menu == 25)
+    {
+        if (!variable_global_exists("mp_dll_ready") || global.mp_dll_ready == 0)
+        {
+            scr_mp_init();
+        }
+        var _cur_v = variable_global_exists("mod_version") ? global.mod_version : "v3.0";
+        var _ust = "IDLE";
+        if (variable_global_exists("mp_dll_ready") && global.mp_dll_ready == 1 && variable_global_exists("mp_fn_upd_poll"))
+        {
+            _ust = external_call(global.mp_fn_upd_poll);
+            if (_ust == "IDLE" && upd_auto_trig == 0)
+            {
+                upd_auto_trig = 1;
+                external_call(global.mp_fn_upd_check, _cur_v);
+                _ust = "CHECKING";
+            }
+        }
+        else
+        {
+            _ust = "ERR|ut_steam_mp.dll bulunamadi!";
+        }
+        var _is_busy = _ust == "CHECKING" || string_copy(_ust, 1, 3) == "DL|" || string_copy(_ust, 1, 14) == "READY_RESTART|";
+        var _is_upd = string_copy(_ust, 1, 7) == "UPDATE|";
+        var _is_utd = string_copy(_ust, 1, 11) == "UP_TO_DATE|";
+        var _dl_pct = 0;
+        var _dl_lbl = "";
+        if (string_copy(_ust, 1, 3) == "DL|")
+        {
+            var _dr = string_delete(_ust, 1, 3);
+            var _dp1 = string_pos("|", _dr);
+            if (_dp1 > 0)
+            {
+                _dl_pct = clamp(floor(real(string_copy(_dr, 1, _dp1 - 1))), 0, 100);
+                _dl_lbl = string_delete(_dr, 1, _dp1);
+            }
+        }
+        if (_is_upd)
+        {
+            var _ur2 = string_delete(_ust, 1, 7);
+            var _p1 = string_pos("|", _ur2);
+            if (_p1 > 0)
+            {
+                global.upd_ver = string_copy(_ur2, 1, _p1 - 1);
+                _ur2 = string_delete(_ur2, 1, _p1);
+                var _p2 = string_pos("|", _ur2);
+                if (_p2 > 0)
+                {
+                    global.upd_notes = string_copy(_ur2, 1, _p2 - 1);
+                    global.upd_has_xd = real(string_delete(_ur2, 1, _p2));
+                }
+                global.upd_avail = 1;
+                if (variable_global_exists("mp_fn_upd_url"))
+                {
+                    global.upd_url = external_call(global.mp_fn_upd_url);
+                }
+            }
+        }
+        if (string_copy(_ust, 1, 14) == "READY_RESTART|")
+        {
+            upd_restart_t += (1 / global.fps_scale);
+            if (upd_restart_t >= 45)
+            {
+                game_end();
+                exit;
+            }
+        }
+        var _ufire = -1;
+        if (!_is_busy)
+        {
+            if (_up)
+            {
+                upd_sel = (upd_sel + 3) % 4;
+                snd_play(snd_squeak);
+            }
+            if (_dn)
+            {
+                upd_sel = (upd_sel + 1) % 4;
+                snd_play(snd_squeak);
+            }
+            if (_bk)
+            {
+                _ufire = 3;
+            }
+            else if (_ok)
+            {
+                _ufire = upd_sel;
+            }
+            if (mouse_check_button_pressed(mb_left) && variable_global_exists("window_scale") && global.window_scale > 0 && surface_exists(application_surface))
+            {
+                var _uusc2 = (surface_get_width(application_surface) * global.window_scale) / 320;
+                if (_uusc2 > 0)
+                {
+                    var _umx2 = (window_mouse_get_x() - global.window_xofs) / _uusc2;
+                    var _umy2 = (window_mouse_get_y() - global.window_yofs) / _uusc2;
+                    if (_umx2 >= 24 && _umx2 <= 296)
+                    {
+                        if (_umy2 >= 134 && _umy2 <= 152)
+                        {
+                            upd_sel = 0;
+                            _ufire = 0;
+                        }
+                        else if (_umy2 >= 156 && _umy2 <= 172)
+                        {
+                            upd_sel = 1;
+                            _ufire = 1;
+                        }
+                        else if (_umy2 >= 176 && _umy2 <= 192)
+                        {
+                            upd_sel = 2;
+                            _ufire = 2;
+                        }
+                        else if (_umy2 >= 196 && _umy2 <= 212)
+                        {
+                            upd_sel = 3;
+                            _ufire = 3;
+                        }
+                    }
+                }
+            }
+        }
+        if (_ufire == 0)
+        {
+            if (((_is_upd && global.upd_has_xd == 1) || _is_utd) && variable_global_exists("mp_fn_upd_start"))
+            {
+                external_call(global.mp_fn_upd_start, working_directory);
+                snd_play(snd_select);
+            }
+            else if (_is_upd)
+            {
+                url_open(global.upd_url);
+                snd_play(snd_select);
+            }
+            else
+            {
+                snd_play(snd_squeak);
+            }
+            se_buf = 6;
+        }
+        else if (_ufire == 1)
+        {
+            if (variable_global_exists("mp_dll_ready") && global.mp_dll_ready == 1 && variable_global_exists("mp_fn_upd_check"))
+            {
+                external_call(global.mp_fn_upd_check, _cur_v);
+                snd_play(snd_select);
+            }
+            se_buf = 6;
+        }
+        else if (_ufire == 2)
+        {
+            var _gurl = variable_global_exists("upd_url") ? global.upd_url : "https://github.com/HatredTR/-undertale-turkce-plus/releases";
+            clipboard_set_text(_gurl);
+            url_open(_gurl);
+            snd_play(snd_select);
+            se_buf = 6;
+        }
+        else if (_ufire == 3)
+        {
+            snd_play(snd_squeak);
+            if (se_return_main == 1)
+            {
+                se_return_main = 0;
+                if (global.gamein == 0)
+                {
+                    caster_free(all);
+                }
+                room_goto(room_intromenu);
+                draw_set_color(c_white);
+                exit;
+            }
+            custom_menu = 19;
+            se_sel = 4;
+            se_buf = 6;
+            draw_set_color(c_white);
+            exit;
+        }
+        scr_setfont(fnt_maintext);
+        draw_set_halign(fa_center);
+        draw_set_color(c_aqua);
+        draw_text_transformed(160, 6, "OTOMATİK GÜNCELLEYİCİ", 0.86, 0.86, 0);
+        scr_setfont(fnt_small);
+        draw_set_color(c_gray);
+        draw_text(160, 23, "GITHUB: HATREDTR/-UNDERTALE-TURKCE-PLUS");
+        draw_set_color(make_color_rgb(10, 18, 28));
+        ossafe_fill_rectangle(18, 36, 302, 126);
+        draw_set_color(_is_upd ? c_lime : c_aqua);
+        draw_rectangle(18, 36, 302, 126, true);
+        scr_setfont(fnt_maintext);
+        draw_set_halign(fa_left);
+        draw_set_color(c_ltgray);
+        draw_text_transformed(28, 43, "Mevcut Sürüm:", 0.58, 0.58, 0);
+        draw_set_color(c_white);
+        draw_text_transformed(120, 43, _cur_v, 0.62, 0.62, 0);
+        draw_set_halign(fa_center);
+        if (_ust == "CHECKING")
+        {
+            var _cd = string_repeat(".", 1 + (floor(siner / 15) % 3));
+            draw_set_color(c_aqua);
+            draw_text_transformed(160, 74, "GitHub kontrol ediliyor" + _cd, 0.66, 0.66, 0);
+        }
+        else if (string_copy(_ust, 1, 3) == "DL|")
+        {
+            draw_set_color(c_yellow);
+            draw_text_transformed(160, 64, _dl_lbl + " (" + string(_dl_pct) + "%)", 0.6, 0.6, 0);
+            draw_set_color(make_color_rgb(20, 32, 44));
+            ossafe_fill_rectangle(36, 86, 284, 102);
+            draw_set_color(c_lime);
+            var _bw_p = floor((246 * _dl_pct) / 100);
+            if (_bw_p > 0)
+            {
+                ossafe_fill_rectangle(37, 87, 37 + _bw_p, 101);
+            }
+            draw_set_color(c_white);
+            draw_rectangle(36, 86, 284, 102, true);
+            scr_setfont(fnt_small);
+            draw_set_color(c_gray);
+            draw_text(160, 109, "LUTFEN OYUNU KAPATMA...");
+        }
+        else if (string_copy(_ust, 1, 14) == "READY_RESTART|")
+        {
+            draw_set_color(c_lime);
+            draw_text_transformed(160, 68, "GÜNCELLEME HAZIR!", 0.78, 0.78, 0);
+            draw_set_color(c_yellow);
+            draw_text_transformed(160, 92, "Oyun yeni sürümle yeniden başlatılıyor...", 0.56, 0.56, 0);
+        }
+        else if (_is_upd)
+        {
+            draw_set_color(c_lime);
+            draw_text_transformed(160, 61, "YENİ SÜRÜM BULUNDU: " + global.upd_ver, 0.7, 0.7, 0);
+            draw_set_color(c_white);
+            var _un = (global.upd_notes != "") ? global.upd_notes : "Yeni özellikler ve hata düzeltmeleri!";
+            draw_text_ext_transformed(160, 82, _un, 18, 500, 0.5, 0.5, 0);
+        }
+        else if (string_copy(_ust, 1, 11) == "UP_TO_DATE|")
+        {
+            draw_set_color(c_lime);
+            draw_text_transformed(160, 70, "OYUNUN GÜNCEL! (" + _cur_v + ")", 0.72, 0.72, 0);
+            scr_setfont(fnt_small);
+            draw_set_color(c_gray);
+            draw_text(160, 96, "EN SON SURUMU KULLANIYORSUN.");
+        }
+        else if (_ust == "NO_RELEASE")
+        {
+            draw_set_color(c_aqua);
+            draw_text_transformed(160, 68, "Henüz yeni sürüm yayınlanmadı.", 0.64, 0.64, 0);
+            scr_setfont(fnt_small);
+            draw_set_color(c_gray);
+            draw_text(160, 94, "GITHUB RELEASES YAYINLANINCA OTOMATIK ALGILANIR.");
+        }
+        else
+        {
+            var _uerr = (string_copy(_ust, 1, 4) == "ERR|") ? string_delete(_ust, 1, 4) : _ust;
+            draw_set_color(make_color_rgb(255, 110, 95));
+            draw_text_ext_transformed(160, 70, _uerr, 18, 490, 0.56, 0.56, 0);
+        }
+        scr_setfont(fnt_maintext);
+        var _ulbl;
+        _ulbl[0] = _is_upd ? ("OTOMATİK GÜNCELLE (" + global.upd_ver + ")") : (_is_utd ? ("HOTFİX / YENİDEN KUR (" + _cur_v + ")") : "OTOMATİK GÜNCELLE (YENİ SÜRÜM YOK)");
+        _ulbl[1] = "TEKRAR KONTROL ET";
+        _ulbl[2] = "GITHUB RELEASES SAYFASINI AÇ";
+        _ulbl[3] = "GERİ";
+        var _uy;
+        _uy[0] = 134;
+        _uy[1] = 156;
+        _uy[2] = 176;
+        _uy[3] = 196;
+        for (var _ui = 0; _ui < 4; _ui += 1)
+        {
+            var _uh = (_ui == 0) ? 18 : 16;
+            var _usel = !_is_busy && upd_sel == _ui;
+            var _ubg = make_color_rgb(14, 18, 26);
+            var _ubd = 4210752;
+            var _utc = 16777215;
+            if (_ui == 0)
+            {
+                _ubg = _is_upd ? (_usel ? make_color_rgb(20, 72, 32) : make_color_rgb(12, 46, 20)) : (_is_utd ? (_usel ? make_color_rgb(16, 48, 64) : make_color_rgb(12, 30, 42)) : make_color_rgb(16, 16, 20));
+                _ubd = _is_upd ? (_usel ? 65535 : 65280) : (_is_utd ? (_usel ? 65535 : 16776960) : 4210752);
+                _utc = _is_upd ? (_usel ? 65535 : 65280) : (_is_utd ? (_usel ? 65535 : 16776960) : 8421504);
+            }
+            else if (_usel)
+            {
+                _ubg = make_color_rgb(20, 38, 52);
+                _ubd = 65535;
+                _utc = 65535;
+            }
+            draw_set_color(_ubg);
+            ossafe_fill_rectangle(24, _uy[_ui], 296, _uy[_ui] + _uh);
+            draw_set_color(_ubd);
+            draw_rectangle(24, _uy[_ui], 296, _uy[_ui] + _uh, true);
+            if (_usel)
+            {
+                draw_sprite(spr_heartsmall, 0, 30, _uy[_ui] + 4);
+            }
+            draw_set_color(_utc);
+            var _usc_b = min(0.62, 240 / max(1, string_width(_ulbl[_ui])));
+            draw_text_transformed(160, _uy[_ui] + 3, _ulbl[_ui], _usc_b, 0.62, 0);
+        }
+        scr_setfont(fnt_small);
+        draw_set_color(c_gray);
+        draw_text(160, 223, _hkc + "/TIKLA: SEC    " + _hkx + "/ESC: GERI");
+        draw_set_halign(fa_left);
+        scr_setfont(fnt_maintext);
+    }
     draw_set_color(c_white);
     exit;
 }
@@ -3281,44 +5760,48 @@
     var menu_drw = 6;
     if (global.osflavor <= 2)
     {
-        menu_drw = 3;
-        if (obj_time.j_ch == 0)
-        {
-            menu_drw = 2;
-        }
+        menu_drw = 1;
     }
     var menu_max = menu_drw + 1;
     if (global.osflavor <= 2)
     {
         if (global.gamein == 1)
         {
-            menu_max = menu_drw + 6;
+            menu_max = 8;
         }
         else
         {
-            menu_max = menu_drw + 5;
+            menu_max = 7;
         }
     }
     if (menu_engage == 0)
     {
         if (keyboard_check_pressed(vk_down))
         {
-            menu += 1;
+            menu = (menu + 1) % (menu_max + 1);
+            snd_play(snd_squeak);
         }
         if (keyboard_check_pressed(vk_up))
         {
-            menu -= 1;
+            menu = (menu + menu_max) % (menu_max + 1);
+            snd_play(snd_squeak);
         }
-        if (menu <= 0)
+        if (menu < 0)
         {
             menu = 0;
         }
-        if (menu >= menu_max)
+        if (menu > menu_max)
         {
             menu = menu_max;
         }
-        if (buffer < 0 && control_check_pressed(0))
+        if (buffer < 0 && (control_check_pressed(1) || keyboard_check_pressed(vk_escape)))
         {
+            snd_play(snd_select);
+            control_clear(1);
+            finish = 1;
+        }
+        else if (buffer < 0 && control_check_pressed(0))
+        {
             if (!(global.osflavor >= 4 && menu >= 2 && menu <= menu_drw))
             {
                 menu_engage = 1;
@@ -3326,40 +5809,6 @@
                 buffer = 4;
             }
         }
-        if (menu == 1)
-        {
-            if ((global.osflavor <= 2 && menu_engage == 1) || keyboard_check_pressed(vk_right))
-            {
-                if (global.language == "en")
-                {
-                    global.language = "ja";
-                }
-                else if (global.language == "ja")
-                {
-                    global.language = "ru";
-                }
-                else
-                {
-                    global.language = "en";
-                }
-            }
-            if (keyboard_check_pressed(vk_left))
-            {
-                if (global.language == "en")
-                {
-                    global.language = "ru";
-                }
-                else if (global.language == "ru")
-                {
-                    global.language = "ja";
-                }
-                else
-                {
-                    global.language = "en";
-                }
-            }
-            menu_engage = 0;
-        }
         if (menu == menu_drw)
         {
             if ((global.osflavor <= 2 && menu_engage == 1) || keyboard_check_pressed(vk_right))
@@ -3428,22 +5877,34 @@
                 menu_engage = 0;
             }
         }
-        if (global.osflavor <= 2 && global.gamein == 1 && menu == (menu_drw + 4))
+        if (global.osflavor <= 2 && menu == (menu_drw + 4))
         {
             if (menu_engage == 1)
             {
+                custom_menu = 22;
+                sk_need_scan = 1;
+                sk_msg = "";
+                sk_msg_t = 0;
+                se_buf = 5;
+                menu_engage = 0;
+            }
+        }
+        if (global.osflavor <= 2 && global.gamein == 1 && menu == (menu_drw + 5))
+        {
+            if (menu_engage == 1)
+            {
                 custom_menu = 11;
                 se_sel = 0;
                 se_buf = 5;
                 menu_engage = 0;
             }
         }
-        var _ach_idx = menu_drw + 4;
-        var _about_idx = menu_drw + 5;
+        var _ach_idx = menu_drw + 5;
+        var _about_idx = menu_drw + 6;
         if (global.gamein == 1)
         {
-            _ach_idx = menu_drw + 5;
-            _about_idx = menu_drw + 6;
+            _ach_idx = menu_drw + 6;
+            _about_idx = menu_drw + 7;
         }
         if (global.osflavor <= 2 && menu == _ach_idx)
         {
@@ -3514,11 +5975,11 @@
     draw_set_color(c_white);
     scr_setfont(fnt_maintext);
     scr_drawtext_centered_scaled(160, 10, scr_gettext("settings_title"), 2, 2);
-    var _sm_mv = variable_global_exists("mod_version") ? global.mod_version : "v1.5";
+    var _sm_mv = variable_global_exists("mod_version") ? global.mod_version : "v3.0";
     scr_setfont(fnt_small);
     draw_set_halign(fa_right);
     draw_set_color(c_gray);
-    draw_text(314, 4, "TÜRKÇE PLUS " + _sm_mv);
+    draw_text(314, 4, "TURKCE PLUS " + string_upper(_sm_mv));
     draw_set_halign(fa_left);
     scr_setfont(fnt_maintext);
     draw_set_color(c_white);
@@ -3530,17 +5991,7 @@
     {
         draw_set_color(c_yellow);
     }
-    draw_text(20, 40, scr_gettext("joyconfig_exit"));
-    if (menu != 1)
-    {
-        draw_set_color(c_white);
-    }
-    else
-    {
-        draw_set_color(c_yellow);
-    }
-    draw_text(20, 70, scr_gettext("settings_language"));
-    draw_text(92, 70, scr_gettext("settings_language_" + global.language));
+    draw_text(20, (global.osflavor <= 2) ? 38 : 40, scr_gettext("joyconfig_exit"));
     if (global.osflavor >= 4)
     {
         draw_set_color(c_white);
@@ -3714,6 +6165,8 @@
     }
     else
     {
+        var _y0 = 38;
+        var _sp0 = 21;
         if (menu != menu_drw)
         {
             draw_set_color(c_white);
@@ -3722,7 +6175,7 @@
         {
             draw_set_color(c_yellow);
         }
-        draw_text(20, 40 + (menu_drw * 30), scr_gettext("settings_drawer") + "    " + scr_gettext("settings_drawer_" + global.drawer));
+        draw_text(20, _y0 + _sp0, scr_gettext("settings_drawer") + "    " + scr_gettext("settings_drawer_" + global.drawer));
         if (menu != (menu_drw + 1))
         {
             draw_set_color(c_white);
@@ -3731,18 +6184,17 @@
         {
             draw_set_color(c_yellow);
         }
-        draw_text(20, 70 + (menu_drw * 30), scr_gettext("settings_dock"));
-        var _sy0 = 70 + (menu_drw * 30);
-        var _sp0 = 18;
-        if (_sy0 > 140)
+        draw_text(20, _y0 + (_sp0 * 2), scr_gettext("settings_dock"));
+        if (menu == (menu_drw + 2))
         {
-            _sp0 = 14;
+            draw_set_color(c_yellow);
         }
-        else if (global.gamein == 1)
+        else
         {
-            _sp0 = 16;
+            draw_set_color(c_white);
         }
-        if (menu == (menu_drw + 2))
+        draw_text(20, _y0 + (_sp0 * 3), "SES VE GÖRÜNTÜ");
+        if (menu == (menu_drw + 3))
         {
             draw_set_color(c_yellow);
         }
@@ -3750,8 +6202,8 @@
         {
             draw_set_color(c_white);
         }
-        draw_text(20, _sy0 + _sp0, "SES VE GÖRÜNTÜ");
-        if (menu == (menu_drw + 3))
+        draw_text(20, _y0 + (_sp0 * 4), "KONTROLLER");
+        if (menu == (menu_drw + 4))
         {
             draw_set_color(c_yellow);
         }
@@ -3759,10 +6211,10 @@
         {
             draw_set_color(c_white);
         }
-        draw_text(20, _sy0 + (_sp0 * 2), "KONTROLLER");
+        draw_text(20, _y0 + (_sp0 * 5), "SKİNLER");
         if (global.gamein == 1)
         {
-            if (menu == (menu_drw + 4))
+            if (menu == (menu_drw + 5))
             {
                 draw_set_color(c_yellow);
             }
@@ -3770,14 +6222,14 @@
             {
                 draw_set_color(c_white);
             }
-            draw_text(20, _sy0 + (_sp0 * 3), "KAYIT VE ARAÇLAR");
+            draw_text(20, _y0 + (_sp0 * 6), "KAYIT VE ARAÇLAR");
         }
         if (!variable_global_exists("ach_ready") || global.ach_ready != 2)
         {
             trophy_init();
         }
-        var _ach_d_idx = (global.gamein == 1) ? (menu_drw + 5) : (menu_drw + 4);
-        var _ach_d_row = (global.gamein == 1) ? 4 : 3;
+        var _ach_d_idx = (global.gamein == 1) ? (menu_drw + 6) : (menu_drw + 5);
+        var _ach_d_row = (global.gamein == 1) ? 7 : 6;
         if (menu == _ach_d_idx)
         {
             draw_set_color(c_yellow);
@@ -3786,9 +6238,10 @@
         {
             draw_set_color(c_white);
         }
-        draw_text(20, _sy0 + (_sp0 * _ach_d_row), "BAŞARIMLAR (" + string(global.ach_unlocked_cnt) + "/" + string(global.ach_normal_count) + ((global.ach_got[25] == 1) ? " +1)" : ")"));
-        var _ab_idx = (global.gamein == 1) ? (menu_drw + 6) : (menu_drw + 5);
-        var _ab_row = (global.gamein == 1) ? 5 : 4;
+        var _ach_all_u = global.ach_unlocked_cnt + (variable_global_exists("ach_coop_unlocked_cnt") ? global.ach_coop_unlocked_cnt : 0);
+        draw_text(20, _y0 + (_sp0 * _ach_d_row), "BAŞARIMLAR (" + string(_ach_all_u) + "/37" + ((global.ach_got[25] == 1) ? " +1)" : ")"));
+        var _ab_idx = (global.gamein == 1) ? (menu_drw + 7) : (menu_drw + 6);
+        var _ab_row = (global.gamein == 1) ? 8 : 7;
         if (menu == _ab_idx)
         {
             draw_set_color(c_yellow);
@@ -3797,19 +6250,25 @@
         {
             draw_set_color(c_white);
         }
-        draw_text(20, _sy0 + (_sp0 * _ab_row), "HAKKINDA / CREDITS");
-        if (obj_time.j_ch > 0)
+        draw_text(20, _y0 + (_sp0 * _ab_row), "HAKKINDA / CREDITS");
+        scr_setfont(fnt_small);
+        draw_set_color(c_gray);
+        var _sm_c = "Z";
+        var _sm_x = "X";
+        if (variable_global_exists("using_gamepad") && global.using_gamepad == 1)
         {
-            if (menu != 2)
-            {
-                draw_set_color(c_white);
-            }
-            else
-            {
-                draw_set_color(c_yellow);
-            }
-            draw_text(20, 100, scr_gettext("settings_joyconfig"));
+            var _sm_gi = variable_global_exists("gp_active_id") ? global.gp_active_id : -1;
+            _sm_c = (_sm_gi >= 0 && variable_global_exists("gp_btn0")) ? scr_gpname(global.gp_btn0) : ("TUS " + string(global.button0));
+            _sm_x = (_sm_gi >= 0 && variable_global_exists("gp_btn1")) ? scr_gpname(global.gp_btn1) : ("TUS " + string(global.button1));
         }
+        else if (variable_global_exists("key_confirm"))
+        {
+            _sm_c = scr_keyname(global.key_confirm);
+            _sm_x = scr_keyname(global.key_cancel);
+        }
+        draw_text(20, 228, _sm_c + ": SEC   " + _sm_x + ": CIKIS");
+        scr_setfont(fnt_maintext);
+        draw_set_color(c_white);
     }
     if (intro == 1)
     {
@@ -3829,21 +6288,6 @@
             buffer = 5;
             intro = -1;
         }
-    }
-    if (global.osflavor <= 2 && menu == (menu_drw - 1) && menu_engage == 1)
-    {
-        jc = instance_create(0, 0, obj_joypadmenu);
-        jc.menu_engage = 0;
-        jc.buffer = buffer;
-        jc.intro = intro;
-        jc.rectile = rectile;
-        jc.buffer = buffer;
-        jc.weather = weather;
-        jc.extreme = extreme;
-        jc.extreme2 = extreme2;
-        jc.harp = harp;
-        jc.weathermusic = weathermusic;
-        instance_destroy();
     }
 }
 else if (custom_menu == 1)
```

### ~ `gml_Object_obj_settingsmenu_Other_5` (changed)
```diff
--- vanilla/gml_Object_obj_settingsmenu_Other_5
+++ modded/gml_Object_obj_settingsmenu_Other_5
@@ -1,3 +1,18 @@
+for (var _pi = 0; _pi < 4; _pi += 1)
+{
+    if (sk_prev_owned[_pi] == 1 && sprite_exists(sk_prev_spr[_pi]))
+    {
+        sprite_delete(sk_prev_spr[_pi]);
+    }
+    sk_prev_spr[_pi] = -1;
+    sk_prev_owned[_pi] = 0;
+}
+if (sl_prev_owned == 1 && sprite_exists(sl_prev_spr))
+{
+    sprite_delete(sl_prev_spr);
+}
+sl_prev_spr = -1;
+sl_prev_owned = 0;
 if (fun == 1)
 {
     if (harp != 0)
```

### ~ `gml_Object_obj_settingsmenu_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_settingsmenu_Step_0
+++ modded/gml_Object_obj_settingsmenu_Step_0
@@ -1,7 +1,8 @@
 if (finish)
 {
     ossafe_ini_open("config.ini");
-    ini_write_string("General", "lang", global.language);
+    global.language = "en";
+    ini_write_string("General", "lang", "en");
     ini_write_string("General", "drawer", global.drawer);
     ini_write_real("Audio", "music", global.music_vol);
     ini_write_real("Audio", "sfx", global.sfx_vol);
@@ -23,6 +24,17 @@
     ini_write_real("joypad1", "b0", global.button0);
     ini_write_real("joypad1", "b1", global.button1);
     ini_write_real("joypad1", "b2", global.button2);
+    ini_write_real("joypad1", "as", global.analog_sense);
+    if (variable_global_exists("skin_active_dir"))
+    {
+        ini_write_string("CustomSkin", "name", global.skin_active_name);
+        ini_write_string("CustomSkin", "dir", global.skin_active_dir);
+    }
+    if (variable_global_exists("soul_active_id"))
+    {
+        ini_write_real("CustomSoul", "id", global.soul_active_id);
+        ini_write_string("CustomSoul", "png", global.soul_active_png);
+    }
     if (ini_dock_changes)
     {
         for (i = 0; i < 8; i++)
```

### ~ `gml_Object_obj_slice_Create_0` (changed)
```diff
--- vanilla/gml_Object_obj_slice_Create_0
+++ modded/gml_Object_obj_slice_Create_0
@@ -1,8 +1,18 @@
+if (!variable_global_exists("stretch"))
+{
+    global.stretch = 1;
+}
 image_speed = (0.5 - (global.stretch / 4)) / global.fps_scale;
 image_xscale = (global.stretch * 2) - 0.5;
 image_yscale = (global.stretch * 2) - 0.5;
 x -= ((image_xscale - 1) * (sprite_width / 2));
 y -= ((image_yscale - 1) * (sprite_height / 2));
+var _sl_sid = (variable_global_exists("mp_slice_soul") && global.mp_slice_soul >= 0) ? global.mp_slice_soul : (variable_global_exists("soul_active_id") ? global.soul_active_id : 0);
+if (variable_global_exists("mp_slice_soul") && global.mp_slice_soul >= 0)
+{
+    global.mp_slice_soul = -1;
+}
+image_blend = scr_mp_soul_color(_sl_sid);
 snd_play(snd_laz);
 if (image_speed == 0)
 {
```

### ~ `gml_Object_obj_soundtest_Draw_0` (changed)
```diff
--- vanilla/gml_Object_obj_soundtest_Draw_0
+++ modded/gml_Object_obj_soundtest_Draw_0
@@ -11,7 +11,7 @@
             buffer = -10;
             con = 1;
             songno = 0;
-            audio_play_sound(mus_st_happytown, 50, true);
+            caster_loop(mus_st_happytown, 1, 1);
         }
     }
 }
@@ -27,8 +27,8 @@
         }
         else if (control_check_pressed(0) && gaster == 0)
         {
-            audio_stop_all();
-            audio_play_sound(mus_st_happytown, 50, true);
+            caster_free(all);
+            caster_loop(mus_st_happytown, 1, 1);
         }
         scr_drawtext_centered(320, 200, scr_gettext("soundtest_track_happytown"));
     }
@@ -40,8 +40,8 @@
         }
         else if (control_check_pressed(0) && gaster == 0)
         {
-            audio_stop_all();
-            audio_play_sound(mus_st_meatfactory, 50, true);
+            caster_free(all);
+            caster_loop(mus_st_meatfactory, 1, 1);
         }
         scr_drawtext_centered(320, 200, scr_gettext("soundtest_track_meatfactory"));
     }
@@ -53,8 +53,8 @@
         }
         else if (control_check_pressed(0) && gaster == 0)
         {
-            audio_stop_all();
-            audio_play_sound(mus_st_troubledingle, 50, true);
+            caster_free(all);
+            caster_loop(mus_st_troubledingle, 1, 1);
         }
         scr_drawtext_centered(320, 200, scr_gettext("soundtest_track_troubledingle"));
     }
@@ -67,8 +67,8 @@
         else if (control_check_pressed(0) && gaster == 0)
         {
             gaster = 1;
-            audio_stop_all();
-            audio_play_sound(mus_st_him, 50, true);
+            caster_free(all);
+            caster_loop(mus_st_him, 1, 1);
         }
         scr_drawtext_centered(320, 200, scr_gettext("soundtest_track_him"));
     }
```

### ~ `gml_Object_obj_spiketile1_Collision_1576` (changed)
```diff
--- vanilla/gml_Object_obj_spiketile1_Collision_1576
+++ modded/gml_Object_obj_spiketile1_Collision_1576
@@ -1,5 +1,5 @@
 if (global.phasing == 0)
 {
-    alarm[0] = 6;
+    alarm[0] = 6 * global.fps_scale;
     image_index = 1;
 }
```

### ~ `gml_Object_obj_spiketile1_Collision_865` (changed)
```diff
--- vanilla/gml_Object_obj_spiketile1_Collision_865
+++ modded/gml_Object_obj_spiketile1_Collision_865
@@ -1,2 +1,2 @@
-alarm[0] = 6;
+alarm[0] = (instance_exists(obj_torhandhold1) ? 45 : 6) * global.fps_scale;
 image_index = 1;
```

### + `gml_Object_obj_spiketile1_Step_0` (added)
```diff
--- (none)
+++ gml_Object_obj_spiketile1_Step_0
@@ -1,0 +1,43 @@
+var _any_on = 0;
+if (global.phasing == 0 && instance_exists(obj_mainchara))
+{
+    var _mx = obj_mainchara.x;
+    if (abs(_mx - x) <= 24)
+    {
+        var _my = obj_mainchara.y;
+        if ((_mx + 18) >= x && _mx <= (x + 20) && (_my + 29) >= y && (_my + 14) <= (y + 20))
+        {
+            _any_on = 1;
+        }
+    }
+}
+if (_any_on == 0 && instance_exists(obj_torhandhold1))
+{
+    var _tx = obj_torhandhold1.x;
+    var _ty = obj_torhandhold1.y;
+    if ((_tx + 28) >= x && (_tx - 4) <= (x + 20) && (_ty + 54) >= y && (_ty + 28) <= (y + 20))
+    {
+        _any_on = 1;
+    }
+}
+if (_any_on == 0 && variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0)
+{
+    for (var _spi = 0; _spi < global.mp_peer_cnt; _spi += 1)
+    {
+        if (global.mp_p_room[_spi] == room)
+        {
+            var _px = global.mp_p_x[_spi];
+            var _py = global.mp_p_y[_spi];
+            if ((_px + 18) >= x && _px <= (x + 20) && (_py + 29) >= y && (_py + 14) <= (y + 20))
+            {
+                _any_on = 1;
+                break;
+            }
+        }
+    }
+}
+if (_any_on == 1)
+{
+    image_index = 1;
+    alarm[0] = 6 * max(1, global.fps_scale);
+}
```

### + `gml_Object_obj_spiketile2_Step_0` (added)
```diff
--- (none)
+++ gml_Object_obj_spiketile2_Step_0
@@ -1,0 +1,27 @@
+var _any_on2 = 0;
+if (instance_exists(obj_torhandhold1) && instance_exists(obj_mainchara))
+{
+    var _mx2 = obj_mainchara.x;
+    var _my2 = obj_mainchara.y;
+    if ((_mx2 + 18) >= x && _mx2 <= (x + 20) && (_my2 + 29) >= y && (_my2 + 14) <= (y + 20))
+    {
+        _any_on2 = 1;
+    }
+}
+if (_any_on2 == 0 && variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0)
+{
+    for (var _sp2 = 0; _sp2 < global.mp_peer_cnt; _sp2 += 1)
+    {
+        if (global.mp_p_room[_sp2] == room)
+        {
+            var _px2 = global.mp_p_x[_sp2];
+            var _py2 = global.mp_p_y[_sp2];
+            if ((_px2 + 18) >= x && _px2 <= (x + 20) && (_py2 + 29) >= y && (_py2 + 14) <= (y + 20))
+            {
+                _any_on2 = 1;
+                break;
+            }
+        }
+    }
+}
+image_index = (_any_on2 == 1) ? 1 : 0;
```

### ~ `gml_Object_obj_switch_room_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_switch_room_Step_0
+++ modded/gml_Object_obj_switch_room_Step_0
@@ -10,4 +10,8 @@
     }
     myinteract = 0;
     snd_play(snd_switchpull_n);
+    if (variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+    {
+        external_call(global.mp_fn_send_event, "ROOM_SW|" + string(room) + "|" + string(round(x)) + "|" + string(round(y)) + "|" + string(on));
+    }
 }
```

### + `gml_Object_obj_target_Draw_0` (added)
```diff
--- (none)
+++ gml_Object_obj_target_Draw_0
@@ -1,0 +1,109 @@
+draw_self();
+if (fade == 0 && variable_global_exists("mp_bot_active") && global.mp_bot_active == 1 && variable_global_exists("mp_dr_bar_on"))
+{
+    var _bn = min(3, variable_global_exists("mp_peer_cnt") ? global.mp_peer_cnt : 0);
+    var _bfps = max(1, global.fps_scale);
+    var _tw = sprite_width;
+    var _th = sprite_height;
+    var _center_x = x + (_tw * 0.5);
+    for (var _bi = 0; _bi < _bn; _bi += 1)
+    {
+        if (array_length_1d(global.mp_dr_bar_on) > _bi && global.mp_dr_bar_on[_bi] > 0)
+        {
+            var _scol = scr_mp_soul_color(global.mp_p_soul[_bi]);
+            var _lane_h = floor(_th / max(2, _bn + 1));
+            var _ly1 = y + ((_bi + 1) * _lane_h);
+            var _ly2 = min((y + _th) - 4, (_ly1 + _lane_h) - 4);
+            if (global.mp_dr_bar_on[_bi] == 1)
+            {
+                global.mp_dr_bar_x[_bi] += (global.mp_dr_bar_dir[_bi] * global.mp_dr_bar_spd[_bi]) / _bfps;
+                var _bx = global.mp_dr_bar_x[_bi];
+                var _hit_now = (global.mp_dr_bar_dir[_bi] > 0 && _bx >= global.mp_dr_bar_stop[_bi]) || (global.mp_dr_bar_dir[_bi] < 0 && _bx <= global.mp_dr_bar_stop[_bi]);
+                if (_hit_now)
+                {
+                    global.mp_dr_bar_x[_bi] = global.mp_dr_bar_stop[_bi];
+                    global.mp_dr_bar_on[_bi] = 2;
+                    global.mp_dr_bar_fl[_bi] = floor(14 * _bfps);
+                    var _mt = clamp(global.mp_dr_bot_trg[_bi], 0, 2);
+                    if (global.monster[_mt] != 1 || !instance_exists(global.monsterinstance[_mt]))
+                    {
+                        _mt = -1;
+                        for (var _m2 = 0; _m2 < 3; _m2 += 1)
+                        {
+                            if (global.monster[_m2] == 1 && instance_exists(global.monsterinstance[_m2]))
+                            {
+                                _mt = _m2;
+                                break;
+                            }
+                        }
+                    }
+                    if (_mt >= 0)
+                    {
+                        var _bmons = global.monsterinstance[_mt];
+                        var _sv_trg = global.mytarget;
+                        global.mytarget = _mt;
+                        script_execute(scr_attackcalc);
+                        global.mytarget = _sv_trg;
+                        var _dist_c = abs(global.mp_dr_bar_x[_bi] - _center_x);
+                        var _mult = (_dist_c <= 14) ? 2.15 : max(1.1, ((_tw - _dist_c) / max(1, _tw)) * 2);
+                        var _bw_extra = (variable_global_exists("mp_bot_wstr") && array_length_1d(global.mp_bot_wstr) > _bi) ? global.mp_bot_wstr[_bi] : 0;
+                        var _sim_cnt2 = 1;
+                        for (var _ck = 0; _ck < _bn; _ck += 1)
+                        {
+                            if (array_length_1d(global.mp_dr_bar_on) > _ck && global.mp_dr_bar_on[_ck] > 0)
+                            {
+                                _sim_cnt2 += 1;
+                            }
+                        }
+                        var _cmult2 = (_sim_cnt2 >= 4) ? 1.55 : ((_sim_cnt2 == 3) ? 1.4 : ((_sim_cnt2 == 2) ? 1.25 : 1));
+                        var _bbase = max(1, damage + _bw_extra + random(2));
+                        var _bdmg = max(1, round(_bbase * _mult * (_cmult2 / max(1, _sim_cnt2))));
+                        if (!variable_global_exists("stretch"))
+                        {
+                            global.stretch = 1;
+                        }
+                        global.mp_slice_soul = global.mp_p_soul[_bi];
+                        global._mp_tmp_wd = 100;
+                        with (_bmons)
+                        {
+                            global._mp_tmp_wd = wd;
+                        }
+                        var _ofsx = (_bi == 0) ? -22 : ((_bi == 1) ? 22 : 0);
+                        var _bmx = _bmons.x + (global._mp_tmp_wd * 0.5) + _ofsx;
+                        instance_create(_bmx - 5, _bmons.y - 5, obj_slice);
+                        global.monsterhp[_mt] = max(0, global.monsterhp[_mt] - _bdmg);
+                        snd_play(snd_damage);
+                        global.mp_dr_combo_dmg += _bdmg;
+                        global.mp_dr_combo_cnt += 1;
+                        global.mp_toast = "CO-OP KOMBO x" + string(_cmult2) + "! Takim: -" + string(global.mp_dr_combo_dmg) + " HP";
+                        global.mp_toast_t = 110;
+                        if (_sim_cnt2 >= 2)
+                        {
+                            trophy_unlock("coop_combo");
+                        }
+                    }
+                }
+            }
+            else if (global.mp_dr_bar_fl[_bi] > 0)
+            {
+                global.mp_dr_bar_fl[_bi] -= 1;
+            }
+            var _dx = clamp(global.mp_dr_bar_x[_bi], x + 2, (x + _tw) - 10);
+            var _bcol = (global.mp_dr_bar_on[_bi] == 2 && (floor(global.mp_dr_bar_fl[_bi] / 2) % 2) == 0) ? 16777215 : _scol;
+            draw_set_alpha(0.28);
+            draw_set_color(_scol);
+            draw_rectangle(x + 4, _ly1, (x + _tw) - 4, _ly2, false);
+            draw_set_alpha(1);
+            draw_set_color(c_black);
+            draw_rectangle(_dx - 1, _ly1 - 1, _dx + 9, _ly2 + 1, false);
+            draw_set_color(_bcol);
+            draw_rectangle(_dx, _ly1, _dx + 8, _ly2, false);
+            var _sspr = scr_mp_soul_sprite(global.mp_p_soul[_bi]);
+            if (sprite_exists(_sspr))
+            {
+                draw_sprite_ext(_sspr, 0, x + 8, _ly1 + 2, 0.75, 0.75, 0, c_white, 1);
+            }
+            draw_set_color(c_white);
+        }
+    }
+}
```

### ~ `gml_Object_obj_targetchoice_Create_0` (changed)
```diff
--- vanilla/gml_Object_obj_targetchoice_Create_0
+++ modded/gml_Object_obj_targetchoice_Create_0
@@ -12,3 +12,7 @@
 {
     hspeed *= 1.25;
 }
+if (variable_global_exists("soul_active_id") && global.soul_active_id > 0)
+{
+    image_blend = scr_mp_soul_color(global.soul_active_id);
+}
```

### ~ `gml_Object_obj_targetchoice_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_targetchoice_Step_0
+++ modded/gml_Object_obj_targetchoice_Step_0
@@ -56,11 +56,58 @@
         {
             global.damage = round(global.damage * global.stretch * 2);
         }
+        var _sim_cnt = 1;
+        if (variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0)
+        {
+            if (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1 && variable_global_exists("mp_dr_bar_on"))
+            {
+                var _bcnt = min(3, array_length_1d(global.mp_dr_bar_on));
+                for (var _ci = 0; _ci < _bcnt; _ci += 1)
+                {
+                    if (global.mp_dr_bar_on[_ci] > 0)
+                    {
+                        _sim_cnt += 1;
+                    }
+                }
+            }
+            else if ((global.mp_is_host == 1 && variable_global_exists("mp_btl_turn_phase") && global.mp_btl_turn_phase == 2) || (global.mp_is_host == 0 && variable_global_exists("mp_dr_host_f") && global.mp_dr_host_f == 1))
+            {
+                var _rp_atk = 0;
+                for (var _ri = 0; _ri < global.mp_peer_cnt; _ri += 1)
+                {
+                    if (global.mp_p_hp[_ri] > 0)
+                    {
+                        _rp_atk += 1;
+                    }
+                }
+                _sim_cnt += max(1, _rp_atk);
+            }
+        }
+        if (_sim_cnt >= 2)
+        {
+            var _tmult = (_sim_cnt >= 4) ? 1.55 : ((_sim_cnt == 3) ? 1.4 : 1.25);
+            var _share = _tmult / _sim_cnt;
+            global.damage = max(1, round(global.damage * _share));
+            if (!variable_global_exists("mp_dr_combo_dmg"))
+            {
+                global.mp_dr_combo_dmg = 0;
+            }
+            global.mp_dr_combo_dmg += global.damage;
+            global.mp_toast = "CO-OP KOMBO x" + string(_tmult) + "! Takim: -" + string(global.mp_dr_combo_dmg) + " HP";
+            global.mp_toast_t = 110;
+            trophy_unlock("coop_combo");
+        }
+        var _my_sl = variable_global_exists("soul_active_id") ? global.soul_active_id : 0;
         with (mons)
         {
             takedamage = global.damage;
         }
+        global.mp_slice_soul = _my_sl;
         instance_create((mons.x + (wd / 2)) - 5, mons.y - 5, obj_slice);
+        if (variable_global_exists("mp_state") && global.mp_state == 3 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+        {
+            external_call(global.mp_fn_send_event, "BATTLE_ACT_ATK|" + string(global.mytarget) + "|" + string(floor(global.damage)) + "|" + string(_my_sl));
+        }
         global.hurtanim[global.mytarget] = 1;
         image_speed = 0.4 / global.fps_scale;
     }
```

### ~ `gml_Object_obj_targetchoiceshoe_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_targetchoiceshoe_Step_0
+++ modded/gml_Object_obj_targetchoiceshoe_Step_0
@@ -44,11 +44,57 @@
         {
             global.damage = round(global.damage * global.stretch * 2);
         }
+        var _sim_s = 1;
+        if (variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt > 0)
+        {
+            if (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1 && variable_global_exists("mp_dr_bar_on"))
+            {
+                var _bcnt_s = min(3, array_length_1d(global.mp_dr_bar_on));
+                for (var _ci_s = 0; _ci_s < _bcnt_s; _ci_s += 1)
+                {
+                    if (global.mp_dr_bar_on[_ci_s] > 0)
+                    {
+                        _sim_s += 1;
+                    }
+                }
+            }
+            else if ((global.mp_is_host == 1 && variable_global_exists("mp_btl_turn_phase") && global.mp_btl_turn_phase == 2) || (global.mp_is_host == 0 && variable_global_exists("mp_dr_host_f") && global.mp_dr_host_f == 1))
+            {
+                var _rp_s = 0;
+                for (var _ri_s = 0; _ri_s < global.mp_peer_cnt; _ri_s += 1)
+                {
+                    if (global.mp_p_hp[_ri_s] > 0)
+                    {
+                        _rp_s += 1;
+                    }
+                }
+                _sim_s += max(1, _rp_s);
+            }
+        }
+        if (_sim_s >= 2)
+        {
+            var _tmult_s = (_sim_s >= 4) ? 1.55 : ((_sim_s == 3) ? 1.4 : 1.25);
+            global.damage = max(1, round(global.damage * (_tmult_s / _sim_s)));
+            if (!variable_global_exists("mp_dr_combo_dmg"))
+            {
+                global.mp_dr_combo_dmg = 0;
+            }
+            global.mp_dr_combo_dmg += global.damage;
+            global.mp_toast = "CO-OP KOMBO x" + string(_tmult_s) + "! Takim: -" + string(global.mp_dr_combo_dmg) + " HP";
+            global.mp_toast_t = 110;
+            trophy_unlock("coop_combo");
+        }
+        var _my_sl = variable_global_exists("soul_active_id") ? global.soul_active_id : 0;
         with (mons)
         {
             takedamage = global.damage;
         }
+        global.mp_slice_soul = _my_sl;
         instance_create((mons.x + (mons.sprite_width / 2)) - 5, mons.y - 5, obj_slice);
+        if (variable_global_exists("mp_state") && global.mp_state == 3 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+        {
+            external_call(global.mp_fn_send_event, "BATTLE_ACT_ATK|" + string(global.mytarget) + "|" + string(floor(global.damage)) + "|" + string(_my_sl));
+        }
         global.hurtanim[global.mytarget] = 1;
         image_speed = 0.4 / global.fps_scale;
     }
```

### ~ `gml_Object_obj_tembody_Alarm_9` (changed)
```diff
--- vanilla/gml_Object_obj_tembody_Alarm_9
+++ modded/gml_Object_obj_tembody_Alarm_9
@@ -1,1 +1,1 @@
-audio_play_sound(snd_grandpatemi, 50, false);
+snd_play(snd_grandpatemi);
```

### ~ `gml_Object_obj_time_Create_0` (changed)
```diff
--- vanilla/gml_Object_obj_time_Create_0
+++ modded/gml_Object_obj_time_Create_0
@@ -118,20 +118,51 @@
 global.endsong_loaded = 0;
 control_init();
 scr_kanatype_init();
+global.gp_active_id = -1;
+global.gp_connected = 0;
+global.using_gamepad = 0;
+global.gp_prev_conn = 0;
+global.gp_scan_t = 0;
+global.gp_pause_btn = 32778;
+global.skin_orig_saved = 0;
+global.skin_active_name = "";
+global.skin_active_dir = "";
+global.skin_boot_loaded = 0;
+global.soul_active_id = 0;
+global.soul_active_png = "";
+global.mp_mode = 0;
+global.mp_dll_ready = 0;
+global.mp_steam_ok = 0;
+global.mp_my_name = "";
+global.mp_state = 0;
+global.mp_lobby_id = "0";
+global.mp_is_host = 0;
+global.mp_member_cnt = 0;
+global.mp_status_msg = "";
+global.mp_peer_cnt = 0;
+global.mp_toast = "";
+global.mp_toast_t = 0;
+global.mp_chat_open = 0;
+global.mp_chat_str = "";
+global.mp_local_chat = "";
+global.mp_local_chat_t = 0;
+global.mp_btl_sync_state = 0;
+global.mp_btl_sync_bg = 0;
+global.mp_btl_sync_t = 0;
+global.mp_warp_pending = 0;
+global.mp_warp_room = -1;
+global.mp_warp_x = 0;
+global.mp_warp_y = 0;
 if (!variable_global_exists("text_data_en"))
 {
     script_execute(textdata_en);
 }
-global.language = substr(global.locale, 1, 2);
-if (global.language != "ja" && global.language != "ru")
-{
-    global.language = "en";
-}
+global.language = "en";
 if (!variable_global_exists("trophy_init_complete"))
 {
     global.trophy_init_complete = 0;
     trophy_ts = -1;
 }
 global.mod_name = "UNDERTALE: TÜRKÇE PLUS";
-global.mod_version = "v1.5";
-window_set_caption("UNDERTALE: TÜRKÇE PLUS v1.5");
+global.mod_version = "v3.1.3";
+window_set_caption("UNDERTALE: TÜRKÇE PLUS v3.1.3");
```

### ~ `gml_Object_obj_time_Draw_77` (changed)
```diff
--- vanilla/gml_Object_obj_time_Draw_77
+++ modded/gml_Object_obj_time_Draw_77
@@ -1,3 +1,36 @@
+if (variable_global_exists("soul_small_dirty") && global.soul_small_dirty == 1)
+{
+    global.soul_small_dirty = 0;
+    if ((!variable_global_exists("soul_active_id") || global.soul_active_id == 0) && (!variable_global_exists("soul_active_png") || global.soul_active_png == ""))
+    {
+        if (variable_global_exists("skin_orig_hsm") && sprite_exists(global.skin_orig_hsm))
+        {
+            sprite_assign(spr_heartsmall, global.skin_orig_hsm);
+            sprite_set_offset(spr_heartsmall, 0, 0);
+        }
+    }
+    else
+    {
+        var _hsf = surface_create(9, 9);
+        if (surface_exists(_hsf))
+        {
+            surface_set_target(_hsf);
+            draw_clear_alpha(c_black, 0);
+            draw_set_alpha(1);
+            draw_set_color(c_white);
+            draw_sprite_stretched(spr_heart, 0, 0, 0, 9, 9);
+            surface_reset_target();
+            var _hns = sprite_create_from_surface(_hsf, 0, 0, 9, 9, false, false, 0, 0);
+            if (sprite_exists(_hns))
+            {
+                sprite_assign(spr_heartsmall, _hns);
+                sprite_set_offset(spr_heartsmall, 0, 0);
+                sprite_delete(_hns);
+            }
+            surface_free(_hsf);
+        }
+    }
+}
 var ww = window_get_width();
 var wh = window_get_height();
 if (ww <= 0 || wh <= 0 || !surface_exists(application_surface))
@@ -21,9 +54,12 @@
 shader_reset();
 draw_set_blend_mode(bm_normal);
 texture_set_interpolation(false);
-draw_set_color(c_black);
 draw_set_alpha(1);
-ossafe_fill_rectangle(0, 0, ww - 1, wh - 1);
+if (xx > 0 || yy > 0 || (sw * global.window_scale) < ww || (sh * global.window_scale) < wh)
+{
+    draw_set_color(c_black);
+    ossafe_fill_rectangle(0, 0, ww - 1, wh - 1);
+}
 draw_set_color(c_white);
 if (global.screen_border_active && global.screen_border_id > 0 && global.screen_border_alpha > 0 && wh > 0 && (ww / wh) >= 1.5)
 {
@@ -58,9 +94,17 @@
     {
         _ba = 0.9 * (_bt / _fade_lim);
     }
+    var _bkey = "[F6]";
+    if (variable_global_exists("using_gamepad") && global.using_gamepad == 1 && variable_global_exists("gp_active_id") && global.gp_active_id >= 0 && variable_global_exists("gp_pause_btn") && global.gp_pause_btn >= 0)
+    {
+        _bkey = "[" + scr_gpname(global.gp_pause_btn) + "]";
+    }
+    scr_setfont(fnt_small);
+    var _bkw = string_width(_bkey);
+    var _blw = string_width("AYARLAR");
     var _bx = xx + (5 * _busc);
     var _by = yy + (4 * _busc);
-    var _bw = 74 * _busc;
+    var _bw = (_bkw + _blw + 13) * _busc;
     var _bh = 13 * _busc;
     draw_set_alpha(_ba * 0.78);
     draw_set_color(c_black);
@@ -68,13 +112,12 @@
     draw_set_alpha(_ba);
     draw_set_color(c_yellow);
     draw_rectangle(_bx, _by, _bx + _bw, _by + _bh, true);
-    scr_setfont(fnt_small);
     draw_set_halign(fa_left);
     draw_set_valign(fa_top);
     draw_set_color(c_yellow);
-    draw_text_transformed(_bx + (4 * _busc), _by + (2 * _busc), "[F6]", _busc, _busc, 0);
+    draw_text_transformed(_bx + (4 * _busc), _by + (2 * _busc), _bkey, _busc, _busc, 0);
     draw_set_color(c_white);
-    draw_text_transformed(_bx + (27 * _busc), _by + (2 * _busc), "AYARLAR", _busc, _busc, 0);
+    draw_text_transformed(_bx + ((_bkw + 8) * _busc), _by + (2 * _busc), "AYARLAR", _busc, _busc, 0);
     draw_set_alpha(1);
     draw_set_color(c_white);
 }
@@ -95,7 +138,7 @@
     var _cc;
     _cc[_cn] = 65535;
     _cn++;
-    _cl[_cn] = "Sürüm v1.5  |  60 FPS + SaveMod";
+    _cl[_cn] = "Sürüm v3.1.3  |  60 FPS + SaveMod + Co-op";
     _cc[_cn] = 16776960;
     _cn++;
     _cl[_cn] = "";
@@ -116,6 +159,33 @@
     _cl[_cn] = "";
     _cc[_cn] = 16777215;
     _cn++;
+    _cl[_cn] = "- KODLAMA YARDIMI -";
+    _cc[_cn] = 65535;
+    _cn++;
+    _cl[_cn] = "Mercimekcik";
+    _cc[_cn] = 16777215;
+    _cn++;
+    _cl[_cn] = "Kodlamada Yardımcı";
+    _cc[_cn] = 12632256;
+    _cn++;
+    _cl[_cn] = "";
+    _cc[_cn] = 16777215;
+    _cn++;
+    _cl[_cn] = "- PLAYTESTERS -";
+    _cc[_cn] = 65535;
+    _cn++;
+    _cl[_cn] = "Neon";
+    _cc[_cn] = 16777215;
+    _cn++;
+    _cl[_cn] = "Combine Elit";
+    _cc[_cn] = 16777215;
+    _cn++;
+    _cl[_cn] = "Bug Bulma & Test Yardımı";
+    _cc[_cn] = 12632256;
+    _cn++;
+    _cl[_cn] = "";
+    _cc[_cn] = 16777215;
+    _cn++;
     _cl[_cn] = "- 60 FPS MODU -";
     _cc[_cn] = 65535;
     _cn++;
@@ -218,7 +288,20 @@
     ossafe_fill_rectangle(xx, yy + (214 * _usc), xx + _gw, yy + _gh);
     scr_setfont(fnt_small);
     draw_set_color(c_gray);
-    draw_text_transformed(xx + (160 * _usc), yy + (222 * _usc), variable_global_exists("key_up") ? (scr_keyname(global.key_up) + "/" + scr_keyname(global.key_down) + ": KAYDIR  " + scr_keyname(global.key_confirm) + ": DURAKLAT  " + scr_keyname(global.key_cancel) + "/ESC: GEC") : "YUKARI/ASAGI: KAYDIR  Z: DURAKLAT  X/ESC: GEC", _usc, _usc, 0);
+    var _cr_ft = "YUKARI/ASAGI: KAYDIR  Z: DURAKLAT  X/ESC: GEC";
+    if (variable_global_exists("using_gamepad") && global.using_gamepad == 1)
+    {
+        var _cgc = (variable_global_exists("gp_active_id") && global.gp_active_id >= 0 && variable_global_exists("gp_btn0")) ? scr_gpname(global.gp_btn0) : ("TUS " + string(global.button0));
+        var _cgx = (variable_global_exists("gp_active_id") && global.gp_active_id >= 0 && variable_global_exists("gp_btn1")) ? scr_gpname(global.gp_btn1) : ("TUS " + string(global.button1));
+        _cr_ft = "YUKARI/ASAGI: KAYDIR  " + _cgc + ": DURAKLAT  " + _cgx + ": GEC";
+    }
+    else if (variable_global_exists("key_up"))
+    {
+        _cr_ft = scr_keyname(global.key_up) + "/" + scr_keyname(global.key_down) + ": KAYDIR  " + scr_keyname(global.key_confirm) + ": DURAKLAT  " + scr_keyname(global.key_cancel) + "/ESC: GEC";
+    }
+    var _cr_fw = string_width(_cr_ft);
+    var _cr_fsc = (_cr_fw > 308) ? ((308 / _cr_fw) * _usc) : _usc;
+    draw_text_transformed(xx + (160 * _usc), yy + (222 * _usc), _cr_ft, _cr_fsc, _usc, 0);
     draw_set_halign(fa_left);
     draw_set_valign(fa_top);
     draw_set_color(c_white);
@@ -269,11 +352,13 @@
     var _cw = 152 * _asc;
     var _ch = 30 * _asc;
     var _pad = 5 * _asc;
-    var _tx = _aww - _cw - _pad;
-    var _cx = (_aww + (6 * _asc)) - (((_aww + (6 * _asc)) - _tx) * _prog);
+    var _mp_hud_on = variable_global_exists("mp_state") && global.mp_state == 3 && room != room_battle && room != room_floweybattle && room != room_floweyx && room != room_savesettings && room != room_intromenu && room != room_settings;
+    var _tx = _mp_hud_on ? _pad : (_aww - _cw - _pad);
+    var _cx = _mp_hud_on ? ((-_cw - (6 * _asc)) + ((_tx + _cw + (6 * _asc)) * _prog)) : ((_aww + (6 * _asc)) - (((_aww + (6 * _asc)) - _tx) * _prog));
     var _cy = _pad;
     var _rk = global.ach_rank[_aid];
     var _is_fire = _rk == 4;
+    var _is_coop_a = _aid >= 26 && _aid <= 37;
     var _flk = 0.5 + (0.5 * sin(current_time / 65));
     var _rcol = make_color_rgb(205, 127, 50);
     var _rtxt = "BRONZ";
@@ -289,8 +374,8 @@
     }
     else if (_rk == 3)
     {
-        _rcol = make_color_rgb(115, 245, 255);
-        _rtxt = "PLATİN";
+        _rcol = _is_coop_a ? merge_color(make_color_rgb(255, 185, 65), make_color_rgb(115, 245, 255), _flk) : make_color_rgb(115, 245, 255);
+        _rtxt = _is_coop_a ? "CO-OP PLATİN" : "PLATİN";
     }
     else if (_is_fire)
     {
@@ -342,7 +427,7 @@
     var _maxw = 116;
     scr_setfont(fnt_maintext);
     draw_set_color(_rcol);
-    var _hdr = _is_fire ? "GİZLİ BAŞARIM AÇILDI!" : ("BAŞARIM AÇILDI (" + _rtxt + ")");
+    var _hdr = _is_fire ? "GİZLİ BAŞARIM AÇILDI!" : (_is_coop_a ? ("CO-OP BAŞARIM (" + _rtxt + ")") : ("BAŞARIM AÇILDI (" + _rtxt + ")"));
     var _hsc = min(0.46, _maxw / max(1, string_width(_hdr))) * _asc;
     draw_text_transformed(_tx0, _cy + (3 * _asc), _hdr, _hsc, _hsc, 0);
     draw_set_color(_is_fire ? make_color_rgb(255, 225, 160) : c_white);
@@ -358,3 +443,681 @@
     draw_set_halign(fa_left);
     draw_set_valign(fa_top);
 }
+var _mp_usc = (sw * global.window_scale) / 320;
+var _mp_gw = sw * global.window_scale;
+var _mp_gh = sh * global.window_scale;
+if (variable_global_exists("mp_state") && global.mp_state == 3)
+{
+    var _in_any_btl = room == room_battle || room == room_floweybattle || room == room_floweyx;
+    if (_in_any_btl && global.mp_peer_cnt > 0)
+    {
+        var _bsc = _mp_gw / 640;
+        var _im_dead_d = variable_global_exists("mp_btl_dead") && global.mp_btl_dead == 1;
+        var _show_psoul = 0;
+        if (room == room_battle)
+        {
+            var _bc_won = instance_exists(obj_battlecontroller) && obj_battlecontroller.won == 1;
+            var _h_vis = (instance_exists(obj_heart) && obj_heart.x > 0 && obj_heart.y > 0) || (instance_exists(obj_heart_sansbattle) && obj_heart_sansbattle.x > 0 && obj_heart_sansbattle.y > 0);
+            if (!_bc_won && variable_global_exists("mnfight") && global.mnfight == 2 && (_h_vis || _im_dead_d))
+            {
+                _show_psoul = 1;
+            }
+        }
+        else if (room == room_floweybattle)
+        {
+            if (instance_exists(obj_fakeheart) && obj_fakeheart.x > 0 && obj_fakeheart.y > 0)
+            {
+                _show_psoul = 1;
+            }
+        }
+        else if (room == room_floweyx)
+        {
+            if (instance_exists(obj_vsflowey_heart) && obj_vsflowey_heart.x > 0 && obj_vsflowey_heart.y > 0)
+            {
+                _show_psoul = 1;
+            }
+        }
+        if (_show_psoul == 1)
+        {
+            scr_setfont(fnt_small);
+            draw_set_halign(fa_center);
+            draw_set_valign(fa_top);
+            for (var _bi = 0; _bi < global.mp_peer_cnt; _bi += 1)
+            {
+                if (global.mp_p_btl[_bi] == 1 && global.mp_p_hp[_bi] > 0 && global.mp_p_x[_bi] > 0 && global.mp_p_y[_bi] > 0)
+                {
+                    var _bss = scr_mp_soul_sprite(global.mp_p_soul[_bi]);
+                    var _dpx = global.mp_p_x[_bi];
+                    var _dpy = global.mp_p_y[_bi];
+                    if (instance_exists(obj_lborder) && instance_exists(obj_rborder) && instance_exists(obj_uborder) && instance_exists(obj_dborder))
+                    {
+                        _dpx = clamp(_dpx, obj_lborder.x + 6, max(obj_lborder.x + 8, obj_rborder.x - 18));
+                        _dpy = clamp(_dpy, obj_uborder.y + 6, max(obj_uborder.y + 8, obj_dborder.y - 18));
+                    }
+                    var _bx = xx + (_dpx * _bsc);
+                    var _by = yy + (_dpy * _bsc);
+                    var _salp = 0.88;
+                    if (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1 && variable_global_exists("mp_bot_inv") && array_length_1d(global.mp_bot_inv) > _bi && global.mp_bot_inv[_bi] > 0)
+                    {
+                        _salp = ((floor(current_time / 60) % 2) == 0) ? 0.3 : 0.9;
+                    }
+                    if (sprite_exists(_bss))
+                    {
+                        draw_sprite_ext(_bss, 0, _bx, _by, _bsc, _bsc, 0, c_white, _salp);
+                    }
+                    var _bn = global.mp_p_name[_bi];
+                    if (string_length(_bn) > 9)
+                    {
+                        _bn = string_copy(_bn, 1, 9);
+                    }
+                    draw_set_alpha(_salp);
+                    draw_set_color(c_black);
+                    draw_text_transformed(_bx + (8 * _bsc) + _bsc, _by + (17 * _bsc) + _bsc, _bn, _mp_usc * 0.56, _mp_usc * 0.56, 0);
+                    draw_set_color(make_color_rgb(255, 195, 110));
+                    draw_text_transformed(_bx + (8 * _bsc), _by + (17 * _bsc), _bn, _mp_usc * 0.56, _mp_usc * 0.56, 0);
+                }
+            }
+            draw_set_alpha(1);
+            draw_set_halign(fa_left);
+        }
+        var _p_tot = min(6, 1 + global.mp_peer_cnt);
+        var _bc_won2 = room == room_battle && instance_exists(obj_battlecontroller) && obj_battlecontroller.won == 1;
+        var _dock_box = room == room_battle && !_bc_won2 && instance_exists(obj_uborder) && instance_exists(obj_lborder) && instance_exists(obj_rborder) && variable_global_exists("mnfight") && global.mnfight == 0 && (obj_rborder.x - obj_lborder.x) >= 340;
+        var _card_w = (_p_tot <= 2) ? 210 : ((_p_tot == 3) ? 174 : ((_p_tot == 4) ? 138 : ((_p_tot == 5) ? 112 : 94)));
+        var _card_h = _dock_box ? 28 : 26;
+        var _gap = (_p_tot <= 2) ? (_dock_box ? 34 : 20) : ((_p_tot >= 5) ? 4 : 8);
+        var _tot_w = (_p_tot * _card_w) + ((_p_tot - 1) * _gap);
+        var _start_x = 320 - (_tot_w * 0.5);
+        var _cy1 = 6;
+        var _cy2 = 32;
+        var _top_bub = 0;
+        if (room == room_battle && !_dock_box)
+        {
+            if (instance_exists(OBJ_WRITER))
+            {
+                with (OBJ_WRITER)
+                {
+                    if (y < 96)
+                    {
+                        _top_bub = 1;
+                    }
+                }
+            }
+            if (!_top_bub && (instance_exists(OBJ_BLCON) || instance_exists(obj_blconsm) || instance_exists(obj_blconwdflowey) || instance_exists(obj_blconwideslave)))
+            {
+                _top_bub = 1;
+            }
+        }
+        if (_dock_box)
+        {
+            _start_x = ((obj_lborder.x + obj_rborder.x) * 0.5) - (_tot_w * 0.5);
+            _cy2 = obj_uborder.y;
+            _cy1 = _cy2 - _card_h;
+        }
+        else if (_top_bub == 1)
+        {
+            _cy1 = 354;
+            _cy2 = 380;
+        }
+        var _act_turn_ci = -1;
+        if (room == room_battle && !_bc_won2 && variable_global_exists("mnfight") && global.mnfight == 0)
+        {
+            if (variable_global_exists("myfight") && global.myfight == 5)
+            {
+                var _bsel = (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1 && variable_global_exists("mp_dr_bot_sel")) ? clamp(global.mp_dr_bot_sel, 0, max(0, _p_tot - 2)) : 0;
+                _act_turn_ci = 1 + _bsel;
+            }
+            else if (variable_global_exists("myfight") && global.myfight == 0 && !_im_dead_d)
+            {
+                _act_turn_ci = 0;
+            }
+        }
+        for (var _ci = 0; _ci < _p_tot; _ci += 1)
+        {
+            var _cnm = "";
+            var _chp = 20;
+            var _cmhp = 20;
+            var _csl = 0;
+            var _cdead = 0;
+            if (_ci == 0)
+            {
+                _cnm = variable_global_exists("charname") ? string_upper(string(global.charname)) : "FRISK";
+                _chp = _im_dead_d ? 0 : (variable_global_exists("hp") ? max(0, floor(global.hp)) : 20);
+                _cmhp = variable_global_exists("maxhp") ? max(1, floor(global.maxhp)) : 20;
+                _csl = variable_global_exists("soul_active_id") ? global.soul_active_id : 0;
+                _cdead = _im_dead_d ? 1 : 0;
+            }
+            else
+            {
+                var _pi = _ci - 1;
+                _cnm = string_upper(string(global.mp_p_name[_pi]));
+                _chp = max(0, floor(global.mp_p_hp[_pi]));
+                _cmhp = max(1, floor(global.mp_p_mhp[_pi]));
+                _csl = global.mp_p_soul[_pi];
+                _cdead = (_chp <= 0) ? 1 : 0;
+            }
+            if (string_length(_cnm) > 7)
+            {
+                _cnm = string_copy(_cnm, 1, 7);
+            }
+            var _is_cur_t = _act_turn_ci == _ci && _cdead == 0;
+            var _pcol = _cdead ? make_color_rgb(130, 45, 45) : scr_mp_soul_color(_csl);
+            var _bcol = _is_cur_t ? merge_color(_pcol, c_yellow, 0.45 + (0.35 * sin(current_time / 120))) : _pcol;
+            var _cx1 = xx + ((_start_x + (_ci * (_card_w + _gap))) * _bsc);
+            var _cx2 = _cx1 + (_card_w * _bsc);
+            var _lift = (_is_cur_t && _dock_box) ? (3 * _bsc) : 0;
+            var _sy1 = (yy + (_cy1 * _bsc)) - _lift;
+            var _sy2 = yy + (_cy2 * _bsc);
+            var _bw = max(1, round((_is_cur_t ? 2.5 : 2) * _bsc));
+            draw_set_alpha(0.92);
+            draw_set_color(_cdead ? make_color_rgb(24, 6, 6) : c_black);
+            ossafe_fill_rectangle(_cx1, _sy1, _cx2, _sy2);
+            draw_set_alpha(1);
+            draw_set_color(_bcol);
+            ossafe_fill_rectangle(_cx1, _sy1, _cx2, _sy1 + _bw);
+            ossafe_fill_rectangle(_cx1, _sy1, _cx1 + _bw, _sy2);
+            ossafe_fill_rectangle(_cx2 - _bw, _sy1, _cx2, _sy2);
+            if (!_dock_box)
+            {
+                ossafe_fill_rectangle(_cx1, _sy2 - _bw, _cx2, _sy2);
+            }
+            if (_is_cur_t)
+            {
+                scr_setfont(fnt_small);
+                draw_set_halign(fa_center);
+                draw_set_valign(fa_top);
+                draw_set_color(c_yellow);
+                draw_text_transformed((_cx1 + _cx2) * 0.5, _sy1 - (11 * _bsc), "SIRA", 1.05 * _bsc, 1.05 * _bsc, 0);
+                draw_set_halign(fa_left);
+            }
+            var _cspr = scr_mp_soul_sprite(_csl);
+            if (sprite_exists(_cspr))
+            {
+                draw_sprite_ext(_cspr, 0, _cx1 + (7 * _bsc), _sy1 + (7 * _bsc), 0.72 * _bsc, 0.72 * _bsc, 0, _cdead ? c_gray : c_white, _cdead ? 0.5 : 1);
+            }
+            scr_setfont(fnt_small);
+            draw_set_valign(fa_top);
+            draw_set_halign(fa_left);
+            draw_set_color(_cdead ? make_color_rgb(210, 90, 90) : (_is_cur_t ? c_yellow : c_white));
+            if (_p_tot >= 5 && string_length(_cnm) > 5)
+            {
+                _cnm = string_copy(_cnm, 1, 5);
+            }
+            var _nsc = ((_p_tot <= 2) ? 1.25 : ((_p_tot >= 5) ? 0.85 : 1.05)) * _bsc;
+            draw_text_transformed(_cx1 + (((_p_tot >= 5) ? 19 : 22) * _bsc), _sy1 + (((_p_tot >= 5) ? 4 : 8) * _bsc), _cnm, _nsc, _nsc, 0);
+            var _hbar_w = (_p_tot <= 2) ? 54 : ((_p_tot == 3) ? 40 : ((_p_tot == 4) ? 28 : 34));
+            var _hbar_x1 = (_p_tot >= 5) ? (_cx1 + (19 * _bsc)) : (_cx2 - ((_hbar_w + ((_p_tot >= 4) ? 42 : 54)) * _bsc));
+            var _hbar_y1 = _sy1 + (((_p_tot >= 5) ? 16 : 9) * _bsc);
+            var _hbar_y2 = _sy1 + (((_p_tot >= 5) ? 23 : 19) * _bsc);
+            var _hfrac = clamp(_chp / _cmhp, 0, 1);
+            draw_set_color(_cdead ? make_color_rgb(70, 15, 15) : c_red);
+            ossafe_fill_rectangle(_hbar_x1, _hbar_y1, _hbar_x1 + (_hbar_w * _bsc), _hbar_y2);
+            draw_set_color(c_yellow);
+            if (_hfrac > 0)
+            {
+                ossafe_fill_rectangle(_hbar_x1, _hbar_y1, _hbar_x1 + (_hbar_w * _hfrac * _bsc), _hbar_y2);
+            }
+            draw_set_halign(fa_right);
+            draw_set_color(_cdead ? make_color_rgb(255, 95, 95) : c_white);
+            var _hsc = ((_p_tot <= 2) ? 1.2 : ((_p_tot >= 5) ? 0.82 : 1)) * _bsc;
+            draw_text_transformed(_cx2 - (4 * _bsc), _sy1 + (((_p_tot >= 5) ? 15 : 8) * _bsc), _cdead ? "OLU" : (string(_chp) + "/" + string(_cmhp)), _hsc, _hsc, 0);
+            draw_set_halign(fa_left);
+        }
+        if (_im_dead_d && room == room_battle)
+        {
+            var _rlft = variable_global_exists("mp_btl_revive_left") ? global.mp_btl_revive_left : 0;
+            var _sp_txt = "IZLEYICI MODU (OLDUN) - ARKADASIN DEVAM EDIYOR" + ((_rlft > 0) ? "  [1 CANLANDIRMA HAKKI]" : "");
+            var _sx1 = xx + (60 * _bsc);
+            var _sx2 = xx + (580 * _bsc);
+            var _sy_b1 = yy + (454 * _bsc);
+            var _sy_b2 = yy + (476 * _bsc);
+            draw_set_alpha(0.88);
+            draw_set_color(make_color_rgb(45, 8, 8));
+            ossafe_fill_rectangle(_sx1, _sy_b1, _sx2, _sy_b2);
+            draw_set_alpha(1);
+            draw_set_color(make_color_rgb(255, 95, 95));
+            draw_rectangle(_sx1, _sy_b1, _sx2, _sy_b2, true);
+            scr_setfont(fnt_small);
+            draw_set_halign(fa_center);
+            draw_set_valign(fa_top);
+            draw_set_color(c_white);
+            draw_text_transformed(xx + (320 * _bsc), _sy_b1 + (5 * _bsc), _sp_txt, 1.05 * _bsc, 1.05 * _bsc, 0);
+            draw_set_halign(fa_left);
+        }
+        if (room == room_battle && instance_exists(obj_lborder) && instance_exists(obj_uborder))
+        {
+            if (variable_global_exists("mnfight") && global.mnfight == 0 && variable_global_exists("myfight") && global.myfight == 0 && variable_global_exists("bmenuno") && global.bmenuno == 12)
+            {
+                var _px0 = xx + ((obj_lborder.x + 22) * _bsc);
+                var _py0 = yy + ((obj_uborder.y + 14) * _bsc);
+                var _hamt_p = scr_mp_item_heal(global.mp_btl_heal_id);
+                var _gear_p = scr_mp_item_gear(global.mp_btl_heal_id);
+                var _rev_ok = variable_global_exists("mp_btl_revive_left") && global.mp_btl_revive_left > 0;
+                scr_setfont(fnt_maintext);
+                draw_set_halign(fa_left);
+                draw_set_valign(fa_top);
+                draw_set_color(c_yellow);
+                var _hdr_p = "* Kimi iyilestirmek istiyorsun? (+" + string(_hamt_p) + " HP)";
+                if (_gear_p > 0)
+                {
+                    _hdr_p = "* Bu silahi kim kusansin? (+" + string(_gear_p) + " SLD)";
+                }
+                else if (_gear_p < 0)
+                {
+                    _hdr_p = "* Bu zirhi kim kusansin? (+" + string(abs(_gear_p)) + " SVN)";
+                }
+                draw_text_transformed(_px0, _py0, _hdr_p, 1.32 * _bsc, 1.32 * _bsc, 0);
+                var _htot = min(6, 1 + global.mp_peer_cnt);
+                var _hrh_d = (_htot <= 4) ? 18 : ((_htot == 5) ? 15 : 13);
+                for (var _hi3 = 0; _hi3 < _htot; _hi3 += 1)
+                {
+                    var _hy3 = yy + ((obj_uborder.y + 34 + (_hi3 * _hrh_d)) * _bsc);
+                    var _hlbl = "";
+                    var _hcol = (global.mp_btl_heal_sel == _hi3) ? 65535 : 16777215;
+                    if (_hi3 == 0)
+                    {
+                        var _ynm = variable_global_exists("charname") ? string(global.charname) : "FRISK";
+                        if (_gear_p != 0)
+                        {
+                            _hlbl = "KENDIN KUSAN (" + _ynm + ")";
+                        }
+                        else
+                        {
+                            _hlbl = "KENDINE (" + _ynm + " - " + string(floor(global.hp)) + "/" + string(floor(global.maxhp)) + " HP)";
+                        }
+                    }
+                    else
+                    {
+                        var _p3 = _hi3 - 1;
+                        if (_gear_p != 0)
+                        {
+                            var _binfo = "";
+                            if (variable_global_exists("mp_bot_active") && global.mp_bot_active == 1)
+                            {
+                                var _bw3 = (variable_global_exists("mp_bot_wstr") && array_length_1d(global.mp_bot_wstr) > _p3) ? global.mp_bot_wstr[_p3] : 0;
+                                var _bd3 = (variable_global_exists("mp_bot_adef") && array_length_1d(global.mp_bot_adef) > _p3) ? global.mp_bot_adef[_p3] : 0;
+                                _binfo = " [+" + string(_bw3) + " SLD / +" + string(_bd3) + " SVN]";
+                            }
+                            _hlbl = "ARKADASINA VER: " + global.mp_p_name[_p3] + _binfo;
+                        }
+                        else if (global.mp_p_hp[_p3] <= 0)
+                        {
+                            if (_rev_ok)
+                            {
+                                _hlbl = "CANLANDIR (1 HAK): " + global.mp_p_name[_p3] + " (OLU -> %50 HP)";
+                                _hcol = (global.mp_btl_heal_sel == _hi3) ? 65280 : make_color_rgb(120, 240, 120);
+                            }
+                            else
+                            {
+                                _hlbl = global.mp_p_name[_p3] + " (OLU - Canlandirma hakki bitti)";
+                                _hcol = make_color_rgb(180, 75, 75);
+                            }
+                        }
+                        else
+                        {
+                            _hlbl = "ARKADASINA (" + global.mp_p_name[_p3] + " - " + string(floor(global.mp_p_hp[_p3])) + "/" + string(floor(global.mp_p_mhp[_p3])) + " HP)";
+                        }
+                    }
+                    draw_set_color(_hcol);
+                    var _hlsc = ((_htot <= 4) ? 1.18 : ((_htot == 5) ? 1.02 : 0.9)) * _bsc;
+                    draw_text_transformed(xx + ((obj_lborder.x + 54) * _bsc), _hy3, _hlbl, _hlsc, _hlsc, 0);
+                }
+                scr_setfont(fnt_small);
+                draw_set_color(c_gray);
+                var _ftr_p = (_gear_p != 0) ? "ONAY: Kusan/Ver   IPTAL: Geri" : ("ONAY: Kullan   IPTAL: Geri   Canlandirma Hakki: " + string(_rev_ok ? 1 : 0) + "/1");
+                draw_text_transformed(_px0, yy + ((obj_uborder.y + 114) * _bsc), _ftr_p, 1.12 * _bsc, 1.12 * _bsc, 0);
+            }
+            else if (variable_global_exists("myfight") && global.myfight == 5)
+            {
+                var _tnm = (global.mp_peer_cnt > 0) ? global.mp_p_name[0] : "Arkadasin";
+                var _tdots = string_repeat(".", 1 + (floor(current_time / 300) % 3));
+                scr_setfont(fnt_maintext);
+                draw_set_halign(fa_left);
+                draw_set_valign(fa_top);
+                draw_set_color(c_yellow);
+                draw_text_transformed(xx + ((obj_lborder.x + 26) * _bsc), yy + ((obj_uborder.y + 26) * _bsc), "* " + _tnm + " hamlesini seciyor" + _tdots, 1.5 * _bsc, 1.5 * _bsc, 0);
+                if (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0)
+                {
+                    scr_setfont(fnt_small);
+                    draw_set_color(c_gray);
+                    draw_text_transformed(xx + ((obj_lborder.x + 26) * _bsc), yy + ((obj_uborder.y + 106) * _bsc), "[ESC]: Sirayi atla", 1.15 * _bsc, 1.15 * _bsc, 0);
+                }
+            }
+        }
+    }
+    if (!_in_any_btl && global.gamein == 1 && room != room_introstory && room != room_introimage && room != room_start && room != room_savesettings && room != room_intromenu && room != room_settings && (!variable_global_exists("pc_active") || global.pc_active == 0))
+    {
+        var _hrows = max(1, global.mp_peer_cnt);
+        var _hx1 = xx + (251 * _mp_usc);
+        var _hx2 = xx + (317 * _mp_usc);
+        var _hud_top_dlg = instance_exists(obj_dialoguer) && obj_dialoguer.side == 0;
+        var _hud_h_u = 14 + (_hrows * 6.5);
+        var _hy1 = _hud_top_dlg ? (yy + ((234 - _hud_h_u - ((global.mp_is_host == 1) ? 13 : 0)) * _mp_usc)) : (yy + (3 * _mp_usc));
+        var _hy2 = _hy1 + (_hud_h_u * _mp_usc);
+        draw_set_alpha(0.52);
+        draw_set_color(make_color_rgb(20, 10, 4));
+        ossafe_fill_rectangle(_hx1, _hy1, _hx2, _hy2);
+        draw_set_alpha(0.82);
+        draw_set_color(make_color_rgb(225, 130, 40));
+        draw_rectangle(_hx1, _hy1, _hx2, _hy2, true);
+        scr_setfont(fnt_small);
+        draw_set_halign(fa_left);
+        draw_set_valign(fa_top);
+        draw_set_color(make_color_rgb(255, 180, 70));
+        var _lmax_hud = variable_global_exists("mp_lobby_max") ? clamp(global.mp_lobby_max, 2, 6) : 6;
+        draw_text_transformed(_hx1 + (3 * _mp_usc), _hy1 + (1.5 * _mp_usc), "CO-OP " + string(global.mp_member_cnt) + "/" + string(_lmax_hud), _mp_usc * 0.56, _mp_usc * 0.56, 0);
+        if (global.mp_peer_cnt == 0)
+        {
+            draw_set_color(c_gray);
+            draw_text_transformed(_hx1 + (3 * _mp_usc), _hy1 + (8 * _mp_usc), "Bekleniyor...", _mp_usc * 0.52, _mp_usc * 0.52, 0);
+        }
+        else
+        {
+            var _my_rm = room;
+            for (var _hi = 0; _hi < global.mp_peer_cnt; _hi += 1)
+            {
+                var _ry = _hy1 + ((8 + (_hi * 6.5)) * _mp_usc);
+                var _dcol = 8421504;
+                if (global.mp_p_btl[_hi] == 1)
+                {
+                    _dcol = 65535;
+                }
+                else if (global.mp_p_room[_hi] == _my_rm)
+                {
+                    _dcol = 65280;
+                }
+                draw_set_color(_dcol);
+                ossafe_fill_rectangle(_hx1 + (3 * _mp_usc), _ry + (1.5 * _mp_usc), _hx1 + (5.2 * _mp_usc), _ry + (3.7 * _mp_usc));
+                var _hn = global.mp_p_name[_hi];
+                if (string_length(_hn) > 6)
+                {
+                    _hn = string_copy(_hn, 1, 6);
+                }
+                draw_set_color(c_white);
+                draw_text_transformed(_hx1 + (7 * _mp_usc), _ry, _hn, _mp_usc * 0.52, _mp_usc * 0.52, 0);
+                draw_set_halign(fa_right);
+                draw_set_color(make_color_rgb(255, 220, 140));
+                draw_text_transformed(_hx2 - (2.5 * _mp_usc), _ry, string(global.mp_p_hp[_hi]) + "/" + string(global.mp_p_mhp[_hi]), _mp_usc * 0.5, _mp_usc * 0.5, 0);
+                draw_set_halign(fa_left);
+            }
+        }
+        draw_set_color(c_ltgray);
+        draw_text_transformed(_hx1 + (3 * _mp_usc), _hy2 - (5.5 * _mp_usc), "[T]SOH [F7]ISN [F5]SKN", _mp_usc * 0.38, _mp_usc * 0.44, 0);
+        if (global.mp_is_host == 1)
+        {
+            var _hbx1 = _hx1;
+            var _hbx2 = _hx2;
+            var _hby1 = _hy2 + (2 * _mp_usc);
+            var _hby2 = _hy2 + (12 * _mp_usc);
+            draw_set_alpha(0.88);
+            draw_set_color(make_color_rgb(44, 20, 4));
+            ossafe_fill_rectangle(_hbx1, _hby1, _hbx2, _hby2);
+            draw_set_alpha(1);
+            draw_set_color(make_color_rgb(255, 175, 55));
+            draw_rectangle(_hbx1, _hby1, _hbx2, _hby2, true);
+            draw_set_halign(fa_center);
+            draw_set_color(c_yellow);
+            draw_text_transformed((_hbx1 + _hbx2) * 0.5, _hby1 + (2.2 * _mp_usc), "[F10] HOST PANEL", _mp_usc * 0.48, _mp_usc * 0.5, 0);
+            draw_set_halign(fa_left);
+            if (mouse_check_button_pressed(mb_left) && global.gamein == 1 && global.interact == 0 && global.mp_chat_open == 0 && global.mp_btl_sync_state == 0 && (!variable_global_exists("mp_host_menu") || global.mp_host_menu == 0))
+            {
+                var _hm_mx = window_mouse_get_x();
+                var _hm_my = window_mouse_get_y();
+                if (_hm_mx >= _hbx1 && _hm_mx <= _hbx2 && _hm_my >= _hby1 && _hm_my <= _hby2)
+                {
+                    global.mp_host_menu = 1;
+                    global.mp_host_sel = 0;
+                    global.interact = 1;
+                    snd_play(snd_select);
+                }
+            }
+        }
+        if (variable_global_exists("mp_dlg_locked_me") && global.mp_dlg_locked_me == 1)
+        {
+            var _dlx1 = xx + (40 * _mp_usc);
+            var _dlx2 = xx + (244 * _mp_usc);
+            var _dly1 = yy + (4 * _mp_usc);
+            var _dly2 = yy + (19 * _mp_usc);
+            draw_set_alpha(0.88);
+            draw_set_color(make_color_rgb(16, 22, 38));
+            ossafe_fill_rectangle(_dlx1, _dly1, _dlx2, _dly2);
+            draw_set_alpha(1);
+            draw_set_color(c_aqua);
+            draw_rectangle(_dlx1, _dly1, _dlx2, _dly2, true);
+            scr_setfont(fnt_maintext);
+            draw_set_halign(fa_center);
+            draw_set_color(c_yellow);
+            draw_text_transformed((_dlx1 + _dlx2) * 0.5, _dly1 + (2.5 * _mp_usc), "ARKADAŞIN METNİ OKUYOR... (BEKLENİYOR)", _mp_usc * 0.45, _mp_usc * 0.48, 0);
+            draw_set_halign(fa_left);
+        }
+        if (variable_global_exists("mp_boss_wait_t") && global.mp_boss_wait_t > 0 && variable_global_exists("mp_boss_wait_room") && global.mp_boss_wait_room > 0 && room != global.mp_boss_wait_room)
+        {
+            var _bwx1 = xx + (18 * _mp_usc);
+            var _bwx2 = xx + (246 * _mp_usc);
+            var _bwy1 = yy + (4 * _mp_usc);
+            var _bwy2 = yy + (20 * _mp_usc);
+            draw_set_alpha(0.92);
+            draw_set_color(make_color_rgb(55, 16, 4));
+            ossafe_fill_rectangle(_bwx1, _bwy1, _bwx2, _bwy2);
+            draw_set_alpha(1);
+            draw_set_color(make_color_rgb(255, 190, 60));
+            draw_rectangle(_bwx1, _bwy1, _bwx2, _bwy2, true);
+            scr_setfont(fnt_maintext);
+            draw_set_halign(fa_center);
+            draw_set_color(c_yellow);
+            draw_text_transformed((_bwx1 + _bwx2) * 0.5, _bwy1 + (3 * _mp_usc), "BÜYÜK BOSS! HERKES GEREKLİ - [F7]: BOSS ODASINA GİT", _mp_usc * 0.44, _mp_usc * 0.48, 0);
+            draw_set_halign(fa_left);
+        }
+        draw_set_alpha(1);
+    }
+    if (variable_global_exists("mp_host_menu") && global.mp_host_menu == 1)
+    {
+        var _hpx1 = xx + (34 * _mp_usc);
+        var _hpx2 = xx + (286 * _mp_usc);
+        var _hpy1 = yy + (24 * _mp_usc);
+        var _hpy2 = yy + (214 * _mp_usc);
+        draw_set_alpha(0.94);
+        draw_set_color(make_color_rgb(20, 10, 4));
+        ossafe_fill_rectangle(_hpx1, _hpy1, _hpx2, _hpy2);
+        draw_set_alpha(1);
+        draw_set_color(make_color_rgb(255, 165, 55));
+        draw_rectangle(_hpx1, _hpy1, _hpx2, _hpy2, true);
+        draw_rectangle(_hpx1 + (2 * _mp_usc), _hpy1 + (2 * _mp_usc), _hpx2 - (2 * _mp_usc), _hpy2 - (2 * _mp_usc), true);
+        scr_setfont(fnt_maintext);
+        draw_set_halign(fa_center);
+        draw_set_valign(fa_top);
+        draw_set_color(make_color_rgb(255, 185, 70));
+        draw_text_transformed(xx + (160 * _mp_usc), _hpy1 + (6 * _mp_usc), "HOST YÖNETİM PANELİ", 0.85 * _mp_usc, 0.85 * _mp_usc, 0);
+        draw_set_halign(fa_left);
+        var _hvis = (variable_global_exists("mp_lobby_type") && global.mp_lobby_type == 2) ? "HERKESE AÇIK" : ((variable_global_exists("mp_lobby_type") && global.mp_lobby_type == 1) ? "ARKADAŞLAR" : "ÖZEL");
+        var _hlck = (variable_global_exists("mp_lobby_locked") && global.mp_lobby_locked == 1) ? "KİLİTLİ" : "AÇIK";
+        var _hdec = "RASTGELE";
+        if (variable_global_exists("mp_decider_mode") && global.mp_decider_mode == 1)
+        {
+            _hdec = "SADECE HOST";
+        }
+        else if (variable_global_exists("mp_decider_mode") && global.mp_decider_mode == 2 && variable_global_exists("mp_decider_name") && global.mp_decider_name != "")
+        {
+            _hdec = global.mp_decider_name;
+        }
+        var _hopts;
+        _hopts[0] = "Herkesi Yanıma Çek (Işınla)";
+        _hopts[1] = "Tüm Takımı İyileştir (Tam Can)";
+        _hopts[2] = "Lobi Kilidi: " + _hlck;
+        _hopts[3] = "Lobi Türü: " + _hvis;
+        _hopts[4] = "Karar Yetkisi: " + _hdec;
+        var _htot_r = 5 + global.mp_peer_cnt;
+        for (var _hpj = 0; _hpj < global.mp_peer_cnt; _hpj += 1)
+        {
+            _hopts[5 + _hpj] = "AT (KICK): " + global.mp_p_name[_hpj] + " (" + string(floor(global.mp_p_hp[_hpj])) + "/" + string(floor(global.mp_p_mhp[_hpj])) + ")";
+        }
+        var _hrstep = (_htot_r <= 7) ? 18 : 14;
+        for (var _hri2 = 0; _hri2 < _htot_r; _hri2 += 1)
+        {
+            var _hry = _hpy1 + ((26 + (_hri2 * _hrstep)) * _mp_usc);
+            var _hsel2 = global.mp_host_sel == _hri2;
+            if (_hsel2)
+            {
+                draw_sprite_ext(spr_heartsmall, 0, _hpx1 + (8 * _mp_usc), _hry + (3 * _mp_usc), _mp_usc, _mp_usc, 0, c_white, 1);
+            }
+            var _hrc = _hsel2 ? 65535 : ((_hri2 >= 5) ? make_color_rgb(255, 130, 110) : ((_hri2 == 4) ? 16776960 : 16777215));
+            draw_set_color(_hrc);
+            var _hrsc = min((_htot_r <= 7) ? 0.65 : 0.56, 224 / max(1, string_width(_hopts[_hri2]))) * _mp_usc;
+            draw_text_transformed(_hpx1 + (20 * _mp_usc), _hry, _hopts[_hri2], _hrsc, _hrsc, 0);
+        }
+        scr_setfont(fnt_small);
+        draw_set_halign(fa_center);
+        draw_set_color(c_gray);
+        draw_text_transformed(xx + (160 * _mp_usc), _hpy2 - (12 * _mp_usc), "Z: UYGULA   H: HOST DEVRET   F10/X: KAPAT", 0.72 * _mp_usc, 0.72 * _mp_usc, 0);
+        draw_set_halign(fa_left);
+        draw_set_color(c_white);
+    }
+    if (variable_global_exists("mp_btl_sync_state") && (global.mp_btl_sync_state == 1 || global.mp_btl_sync_state == 4))
+    {
+        var _wx1 = xx + (54 * _mp_usc);
+        var _wx2 = xx + (266 * _mp_usc);
+        var _wy1 = yy + (88 * _mp_usc);
+        var _wy2 = yy + (152 * _mp_usc);
+        draw_set_alpha(0.92);
+        draw_set_color(c_black);
+        ossafe_fill_rectangle(_wx1, _wy1, _wx2, _wy2);
+        draw_set_alpha(1);
+        draw_set_color(make_color_rgb(255, 165, 55));
+        draw_rectangle(_wx1, _wy1, _wx2, _wy2, true);
+        draw_set_halign(fa_center);
+        draw_set_valign(fa_top);
+        var _dots = string_repeat(".", 1 + (floor(global.mp_btl_sync_t / max(1, 12 * global.fps_scale)) % 3));
+        scr_setfont(fnt_maintext);
+        if (global.mp_btl_sync_state == 1)
+        {
+            var _wb_boss = variable_global_exists("mp_btl_is_boss") && global.mp_btl_is_boss == 1;
+            var _wb_rdy = 1 + (variable_global_exists("mp_btl_ready_cnt") ? global.mp_btl_ready_cnt : 0);
+            var _wb_ned = 1 + (variable_global_exists("mp_btl_need_cnt") ? max(1, global.mp_btl_need_cnt) : 1);
+            draw_set_color(_wb_boss ? make_color_rgb(255, 165, 55) : c_yellow);
+            draw_text_transformed(xx + (160 * _mp_usc), _wy1 + (8 * _mp_usc), _wb_boss ? "BÜYÜK BOSS SAVAŞI!" : "SAVAŞ BAŞLIYOR!", _mp_usc * 0.82, _mp_usc * 0.82, 0);
+            draw_set_color(c_white);
+            var _wb_sub = _wb_boss ? ("TÜM OYUNCULAR GEREKLİ (" + string(_wb_rdy) + "/" + string(_wb_ned) + ")" + _dots) : ("DİĞER OYUNCU BEKLENİYOR (" + string(_wb_rdy) + "/" + string(_wb_ned) + ")" + _dots);
+            draw_text_transformed(xx + (160 * _mp_usc), _wy1 + (28 * _mp_usc), _wb_sub, _mp_usc * 0.52, _mp_usc * 0.52, 0);
+            draw_set_color(c_gray);
+            var _skp = _wb_boss ? ((global.mp_is_host == 1) ? "[Z]: Herkesi Çağır   [ESC]: Zorla" : "Herkesin odaya gelmesi bekleniyor...") : ((variable_global_exists("using_gamepad") && global.using_gamepad == 1) ? "[B/DAİRE]: Tek başla" : "[ESC/İPTAL]: Tek başla");
+            draw_text_transformed(xx + (160 * _mp_usc), _wy1 + (45 * _mp_usc), _skp, _mp_usc * 0.46, _mp_usc * 0.48, 0);
+        }
+        else
+        {
+            draw_set_color(make_color_rgb(255, 175, 65));
+            draw_text_transformed(xx + (160 * _mp_usc), _wy1 + (8 * _mp_usc), "ARKADAŞIN SAVAŞA GİRDİ!", _mp_usc * 0.78, _mp_usc * 0.78, 0);
+            draw_set_color(c_white);
+            draw_text_transformed(xx + (160 * _mp_usc), _wy1 + (30 * _mp_usc), "AYNI SAVAŞA KATILINIYOR" + _dots, _mp_usc * 0.56, _mp_usc * 0.56, 0);
+        }
+        draw_set_halign(fa_left);
+    }
+    else if (variable_global_exists("mp_btl_sync_state") && global.mp_btl_sync_state == 5)
+    {
+        var _bx1 = xx + (26 * _mp_usc);
+        var _bx2 = xx + (294 * _mp_usc);
+        var _by1 = yy + (5 * _mp_usc);
+        var _by2 = yy + (21 * _mp_usc);
+        draw_set_alpha(0.9);
+        draw_set_color(c_black);
+        ossafe_fill_rectangle(_bx1, _by1, _bx2, _by2);
+        draw_set_alpha(1);
+        draw_set_color(make_color_rgb(255, 175, 65));
+        draw_rectangle(_bx1, _by1, _bx2, _by2, true);
+        scr_setfont(fnt_maintext);
+        draw_set_halign(fa_center);
+        draw_set_valign(fa_top);
+        draw_set_color(c_yellow);
+        draw_text_transformed(xx + (160 * _mp_usc), _by1 + (3 * _mp_usc), "ARKADAŞIN SAVAŞTA BEKLİYOR - SON METNİ ONAYLA!", _mp_usc * 0.48, _mp_usc * 0.48, 0);
+        draw_set_halign(fa_left);
+    }
+    if (global.mp_peer_cnt > 0 && instance_exists(obj_choicer))
+    {
+        var _c_mine = variable_global_exists("mp_active_choice_mine") && global.mp_active_choice_mine == 1;
+        var _c_peer = (global.mp_peer_cnt > 0) ? global.mp_p_name[0] : "Arkadasin";
+        var _cb_txt = _c_mine ? "KARAR SENDE! (Seçimini yap)" : ("KARAR " + string_upper(_c_peer) + "'DA! Bekleniyor...");
+        var _cb1 = xx + (42 * _mp_usc);
+        var _cb2 = xx + (278 * _mp_usc);
+        var _cy_b1 = yy + (4 * _mp_usc);
+        var _cy_b2 = yy + (19 * _mp_usc);
+        draw_set_alpha(0.9);
+        draw_set_color(c_black);
+        ossafe_fill_rectangle(_cb1, _cy_b1, _cb2, _cy_b2);
+        draw_set_alpha(1);
+        draw_set_color(_c_mine ? c_lime : make_color_rgb(255, 175, 65));
+        draw_rectangle(_cb1, _cy_b1, _cb2, _cy_b2, true);
+        scr_setfont(fnt_maintext);
+        draw_set_halign(fa_center);
+        draw_set_valign(fa_top);
+        draw_set_color(_c_mine ? c_yellow : c_white);
+        draw_text_transformed(xx + (160 * _mp_usc), _cy_b1 + (2 * _mp_usc), _cb_txt, 0.52 * _mp_usc, 0.52 * _mp_usc, 0);
+        draw_set_halign(fa_left);
+    }
+    if (global.mp_peer_cnt > 0 && instance_exists(obj_anybt))
+    {
+        var _fd = variable_global_exists("mp_final_decider") ? global.mp_final_decider : 0;
+        var _fb_d = variable_global_exists("mp_bot_active") && global.mp_bot_active == 1;
+        var _f_mine = _fb_d ? (_fd == 0) : ((global.mp_is_host == 1 && _fd == 0) || (global.mp_is_host == 0 && _fd == 1));
+        var _f_peer = (global.mp_peer_cnt > 0) ? global.mp_p_name[0] : "Arkadasin";
+        var _fb_txt = _f_mine ? "SON KARAR RASTGELE SEÇİLDİ: SEN!" : ("SON KARAR RASTGELE SEÇİLDİ: " + string_upper(_f_peer) + "!");
+        var _fb1 = xx + (28 * _mp_usc);
+        var _fb2 = xx + (292 * _mp_usc);
+        var _fy_b1 = yy + (36 * _mp_usc);
+        var _fy_b2 = yy + (53 * _mp_usc);
+        draw_set_alpha(0.92);
+        draw_set_color(c_black);
+        ossafe_fill_rectangle(_fb1, _fy_b1, _fb2, _fy_b2);
+        draw_set_alpha(1);
+        draw_set_color(_f_mine ? c_yellow : make_color_rgb(255, 165, 55));
+        draw_rectangle(_fb1, _fy_b1, _fb2, _fy_b2, true);
+        scr_setfont(fnt_maintext);
+        draw_set_halign(fa_center);
+        draw_set_valign(fa_top);
+        draw_set_color(_f_mine ? c_lime : c_yellow);
+        draw_text_transformed(xx + (160 * _mp_usc), _fy_b1 + (3 * _mp_usc), _fb_txt, 0.54 * _mp_usc, 0.54 * _mp_usc, 0);
+        draw_set_halign(fa_left);
+    }
+    if (variable_global_exists("mp_chat_open") && global.mp_chat_open == 1)
+    {
+        var _cx1 = xx + (8 * _mp_usc);
+        var _cx2 = xx + (312 * _mp_usc);
+        var _cy1 = yy + (210 * _mp_usc);
+        var _cy2 = yy + (235 * _mp_usc);
+        draw_set_alpha(0.88);
+        draw_set_color(c_black);
+        ossafe_fill_rectangle(_cx1, _cy1, _cx2, _cy2);
+        draw_set_alpha(1);
+        draw_set_color(make_color_rgb(255, 165, 55));
+        draw_rectangle(_cx1, _cy1, _cx2, _cy2, true);
+        scr_setfont(fnt_maintext);
+        draw_set_halign(fa_left);
+        draw_set_color(c_white);
+        var _ct = "SOHBET: " + global.mp_chat_str + "_";
+        var _ctw = max(1, string_width(_ct));
+        var _ctsc = min(0.58, 294 / _ctw) * _mp_usc;
+        draw_text_transformed(_cx1 + (4 * _mp_usc), _cy1 + (2 * _mp_usc), _ct, _ctsc, 0.58 * _mp_usc, 0);
+        draw_set_color(c_gray);
+        draw_text_transformed(_cx1 + (4 * _mp_usc), _cy1 + (14 * _mp_usc), "[ENTER] Gönder   [ESC] İptal", 0.48 * _mp_usc, 0.48 * _mp_usc, 0);
+    }
+}
+if (variable_global_exists("mp_toast_t") && global.mp_toast_t > 0 && variable_global_exists("mp_toast") && global.mp_toast != "")
+{
+    var _ty1 = yy + ((room == room_battle) ? (6 * _mp_usc) : (((variable_global_exists("mp_chat_open") && global.mp_chat_open == 1) ? 192 : 216) * _mp_usc));
+    var _ty2 = _ty1 + (15 * _mp_usc);
+    draw_set_alpha(0.88);
+    draw_set_color(make_color_rgb(24, 12, 5));
+    ossafe_fill_rectangle(xx + (24 * _mp_usc), _ty1, xx + (296 * _mp_usc), _ty2);
+    draw_set_alpha(1);
+    draw_set_color(make_color_rgb(255, 165, 55));
+    draw_rectangle(xx + (24 * _mp_usc), _ty1, xx + (296 * _mp_usc), _ty2, true);
+    scr_setfont(fnt_maintext);
+    draw_set_halign(fa_center);
+    draw_set_color(c_lime);
+    var _tst_w = max(1, string_width(global.mp_toast));
+    var _tst_sc = min(0.54, 264 / _tst_w) * _mp_usc;
+    draw_text_transformed(xx + (160 * _mp_usc), _ty1 + (2 * _mp_usc), global.mp_toast, _tst_sc, 0.54 * _mp_usc, 0);
+    draw_set_halign(fa_left);
+}
+draw_set_alpha(1);
+draw_set_color(c_white);
+draw_set_halign(fa_left);
+draw_set_valign(fa_top);
```

### ~ `gml_Object_obj_time_Step_1` (changed)
```diff
--- vanilla/gml_Object_obj_time_Step_1
+++ modded/gml_Object_obj_time_Step_1
@@ -78,7 +78,7 @@
         {
             snd_play(snd_mysterygo);
         }
-        else if (global.ach_hud_id == 24 && audio_exists(snd_sparkle1))
+        else if ((global.ach_hud_id == 24 || global.ach_hud_id == 37) && audio_exists(snd_sparkle1))
         {
             snd_play(snd_sparkle1);
         }
@@ -98,7 +98,7 @@
     }
 }
 global.ach_chk_t += (1 / _afs);
-if (global.ach_chk_t >= 12)
+if (global.ach_chk_t >= 30)
 {
     global.ach_chk_t = 0;
     if (room > room_intromenu && room != room_settings && room != room_savesettings && room != room_intromenu && room != room_introstory && room != room_introimage && (!variable_global_exists("purge_active") || global.purge_active == 0))
@@ -207,10 +207,34 @@
         {
             trophy_unlock("end_pacifist");
         }
-        if (file_exists("system_information_962") || file_exists("system_information_963"))
+        if (global.ach_got[23] == 0 && (file_exists("system_information_962") || file_exists("system_information_963")))
         {
             trophy_unlock("end_genocide");
         }
+        if (variable_global_exists("mp_state") && global.mp_state == 3 && variable_global_exists("mp_peer_cnt") && global.mp_peer_cnt >= 1)
+        {
+            trophy_unlock("coop_start");
+            if (variable_global_exists("mp_member_cnt") && global.mp_member_cnt >= 4)
+            {
+                trophy_unlock("coop_squad");
+            }
+            if (room == room_ruinsexit)
+            {
+                trophy_unlock("coop_ruins");
+            }
+            if (room == room_tundra1 || room == room_tundra2)
+            {
+                trophy_unlock("coop_tundra");
+            }
+            if (room == room_water1)
+            {
+                trophy_unlock("coop_water");
+            }
+            if (room == room_fire5 || room == room_fire_core_premett)
+            {
+                trophy_unlock("coop_core");
+            }
+        }
     }
 }
 if (!variable_global_exists("btl_hint_t"))
@@ -394,40 +418,25 @@
             var _rsh = (variable_global_exists("opt_last_sh") && global.opt_last_sh >= 240) ? global.opt_last_sh : 480;
             application_surface_enable(true);
             application_surface_draw_enable(false);
-            display_reset(0, 0);
+            display_reset(0, 1);
             surface_resize(application_surface, _rsw, _rsh);
         }
         texture_set_interpolation(false);
     }
 }
-if (keyboard_check_pressed(vk_f8) && window_get_width() > 0 && window_get_height() > 0)
+if (keyboard_check_pressed(vk_f11) && window_get_width() > 0 && window_get_height() > 0)
 {
     var _fsw = (variable_global_exists("opt_last_sw") && global.opt_last_sw >= 320) ? global.opt_last_sw : 640;
     var _fsh = (variable_global_exists("opt_last_sh") && global.opt_last_sh >= 240) ? global.opt_last_sh : 480;
-    display_reset(0, 0);
+    display_reset(0, 1);
     application_surface_enable(true);
     application_surface_draw_enable(false);
     surface_resize(application_surface, _fsw, _fsh);
     texture_set_interpolation(false);
-}
-if (!variable_global_exists("battle_settings_return"))
-{
-    global.battle_settings_return = 0;
-    global.btl_prev_ow_room = 0;
-}
-if (room == room_battle && global.battle_settings_return == 2)
-{
-    room_persistent = false;
-    room_set_persistent(room_battle, 0);
-    global.battle_settings_return = 0;
-}
-else if (room == room_battle && keyboard_check_pressed(vk_f6) && global.battle_settings_return == 0)
-{
-    global.gamein = 1;
-    global.battle_settings_return = 1;
-    global.btl_prev_ow_room = variable_global_exists("currentroom") ? global.currentroom : 0;
-    room_persistent = true;
-    room_goto(room_settings);
+    if (variable_global_exists("fps_scale") && global.fps_scale > 0)
+    {
+        room_speed = 30 * global.fps_scale;
+    }
 }
 if (!variable_global_exists("fasttext"))
 {
@@ -462,39 +471,167 @@
     global.rm_l = 0;
     global.rm_r = 0;
 }
-if (room != room_settings)
+if (!variable_global_exists("gp_active_id"))
 {
-    global.ut_typing = 0;
-    global.ut_rebinding = 0;
+    global.gp_active_id = -1;
+    global.gp_connected = 0;
+    global.gp_scan_t = 0;
+    global.gp_pause_btn = 32778;
 }
-if (global.godmode && variable_global_exists("hp") && variable_global_exists("maxhp") && global.hp > 0 && global.hp < global.maxhp)
+if (global.gp_active_id >= 0 && !gamepad_is_connected(global.gp_active_id))
 {
-    global.hp = global.maxhp;
+    global.gp_active_id = -1;
+    global.gp_scan_t = 0;
 }
-if (global.ut_typing == 0 && global.ut_rebinding == 0)
+if (global.gp_active_id < 0)
 {
-    var _gp0 = global.opt_gp_cache;
-    if (j_ch == 0)
+    if (global.gp_scan_t <= 0)
     {
-        if (global.opt_gp_timer <= 0)
+        global.gp_scan_t = 60;
+        for (var _gj = 0; _gj < 12; _gj++)
         {
-            global.opt_gp_timer = 30;
-            global.opt_gp_cache = -1;
-            for (var _gj = 0; _gj < 4; _gj++)
+            if (gamepad_is_connected(_gj))
             {
-                if (gamepad_is_connected(_gj))
-                {
-                    global.opt_gp_cache = _gj;
-                    break;
-                }
+                global.gp_active_id = _gj;
+                gamepad_set_axis_deadzone(_gj, max(0.05, global.analog_sense));
+                break;
             }
-            _gp0 = global.opt_gp_cache;
         }
-        else
+    }
+    else
+    {
+        global.gp_scan_t -= 1;
+    }
+}
+global.opt_gp_cache = global.gp_active_id;
+global.gp_connected = global.gp_active_id >= 0 || j_ch > 0;
+if (!variable_global_exists("using_gamepad"))
+{
+    global.using_gamepad = 0;
+    global.gp_prev_conn = 0;
+}
+if (global.gp_connected == 0)
+{
+    global.using_gamepad = 0;
+}
+else
+{
+    if (global.gp_prev_conn == 0)
+    {
+        global.using_gamepad = 1;
+    }
+    var _gp_act = 0;
+    var _stick_th = max(0.38, global.analog_sense + 0.12);
+    if (global.gp_active_id >= 0)
+    {
+        var _gi = global.gp_active_id;
+        if (gamepad_button_check_pressed(_gi, gp_face1) || gamepad_button_check_pressed(_gi, gp_face2) || gamepad_button_check_pressed(_gi, gp_face3) || gamepad_button_check_pressed(_gi, gp_face4) || gamepad_button_check_pressed(_gi, gp_shoulderl) || gamepad_button_check_pressed(_gi, gp_shoulderr) || gamepad_button_check_pressed(_gi, gp_shoulderlb) || gamepad_button_check_pressed(_gi, gp_shoulderrb) || gamepad_button_check_pressed(_gi, gp_select) || gamepad_button_check_pressed(_gi, gp_start) || gamepad_button_check_pressed(_gi, gp_stickl) || gamepad_button_check_pressed(_gi, gp_stickr) || gamepad_button_check(_gi, gp_padu) || gamepad_button_check(_gi, gp_padd) || gamepad_button_check(_gi, gp_padl) || gamepad_button_check(_gi, gp_padr) || gamepad_button_check(_gi, global.gp_btn2) || abs(gamepad_axis_value(_gi, gp_axislh)) > _stick_th || abs(gamepad_axis_value(_gi, gp_axislv)) > _stick_th || abs(gamepad_axis_value(_gi, gp_axisrh)) > _stick_th || abs(gamepad_axis_value(_gi, gp_axisrv)) > _stick_th)
         {
-            global.opt_gp_timer -= 1;
+            _gp_act = 1;
         }
     }
+    else if (j_ch > 0)
+    {
+        for (var _jb = 1; _jb <= 16; _jb += 1)
+        {
+            if (joystick_check_button(j_ch, _jb))
+            {
+                _gp_act = 1;
+                break;
+            }
+        }
+        if (!_gp_act)
+        {
+            var _jpov = joystick_pov(j_ch);
+            if (abs(joystick_xpos(j_ch)) > _stick_th || abs(joystick_ypos(j_ch)) > _stick_th || (_jpov >= 0 && _jpov <= 360))
+            {
+                _gp_act = 1;
+            }
+        }
+    }
+    var _kb_act = 0;
+    if (!_gp_act && keyboard_check_pressed(vk_anykey))
+    {
+        var _lk = keyboard_lastkey;
+        var _synth_fs = (variable_global_exists("fs_hz") && global.fs_hz && (_lk == global.key_confirm || _lk == 90)) || (variable_global_exists("fs_hx") && global.fs_hx && (_lk == global.key_cancel || _lk == 88));
+        var _synth_hs = h_skip && (_lk == 90 || _lk == 88);
+        var _synth_dir = (global.rm_u && _lk == 38) || (global.rm_d && _lk == 40) || (global.rm_l && _lk == 37) || (global.rm_r && _lk == 39) || (j_fu && _lk == 38) || (j_fd && _lk == 40) || (j_fl && _lk == 37) || (j_fr && _lk == 39);
+        if (_lk != 0 && !_synth_dir && !_synth_fs && !_synth_hs)
+        {
+            _kb_act = 1;
+        }
+    }
+    if (_gp_act)
+    {
+        global.using_gamepad = 1;
+    }
+    else if (_kb_act)
+    {
+        global.using_gamepad = 0;
+    }
+}
+global.gp_prev_conn = global.gp_connected;
+var _gpb = 32778;
+if (global.gp_btn0 == _gpb || global.gp_btn1 == _gpb || global.gp_btn2 == _gpb)
+{
+    _gpb = 32777;
+    if (global.gp_btn0 == _gpb || global.gp_btn1 == _gpb || global.gp_btn2 == _gpb)
+    {
+        _gpb = -1;
+    }
+}
+global.gp_pause_btn = _gpb;
+if (!variable_global_exists("battle_settings_return"))
+{
+    global.battle_settings_return = 0;
+    global.btl_prev_ow_room = 0;
+}
+if (room == room_battle && global.battle_settings_return == 2)
+{
+    room_persistent = false;
+    room_set_persistent(room_battle, 0);
+    global.battle_settings_return = 0;
+}
+else if (room == room_battle && (keyboard_check_pressed(vk_f6) || (global.gp_active_id >= 0 && global.gp_pause_btn >= 0 && gamepad_button_check_pressed(global.gp_active_id, global.gp_pause_btn))) && global.battle_settings_return == 0)
+{
+    global.gamein = 1;
+    global.battle_settings_return = 1;
+    global.btl_prev_ow_room = variable_global_exists("currentroom") ? global.currentroom : 0;
+    room_persistent = true;
+    room_goto(room_settings);
+}
+if (variable_global_exists("skin_return_room") && global.skin_return_room > 0 && room == global.skin_return_room)
+{
+    room_persistent = false;
+    room_set_persistent(room, 0);
+    global.skin_return_room = 0;
+}
+else if (global.gamein == 1 && global.interact == 0 && instance_exists(obj_mainchara) && room != room_battle && room != room_floweybattle && room != room_floweyx && room != room_intromenu && room != room_settings && room != room_savesettings && global.ut_typing == 0 && global.ut_rebinding == 0 && (!variable_global_exists("mp_chat_open") || global.mp_chat_open == 0) && (!variable_global_exists("mp_host_menu") || global.mp_host_menu == 0) && (!variable_global_exists("mp_btl_sync_state") || global.mp_btl_sync_state == 0) && keyboard_check_pressed(vk_f5))
+{
+    global.skin_return_room = room;
+    global.menu_room_id = room;
+    room_persistent = true;
+    global.need0[room] = 1;
+    global.open_skin_studio = 3;
+    snd_play(snd_select);
+    room_goto(room_settings);
+}
+if (room != room_settings && room != room_savesettings && (!variable_global_exists("mp_chat_open") || global.mp_chat_open == 0))
+{
+    global.ut_typing = 0;
+    global.ut_rebinding = 0;
+}
+if (variable_global_exists("mp_dll_ready") && global.mp_dll_ready == 1)
+{
+    scr_mp_step();
+}
+if (global.godmode && variable_global_exists("hp") && variable_global_exists("maxhp") && global.hp > 0 && global.hp < global.maxhp)
+{
+    global.hp = global.maxhp;
+}
+if (global.ut_typing == 0 && global.ut_rebinding == 0)
+{
+    var _gp0 = global.gp_active_id;
     var _vu = global.key_up != 38 && keyboard_check(global.key_up);
     var _vd = global.key_down != 40 && keyboard_check(global.key_down);
     var _vl = global.key_left != 37 && keyboard_check(global.key_left);
@@ -522,6 +659,14 @@
         {
             _vr = 1;
         }
+        j_fu = 0;
+        j_fd = 0;
+        j_fl = 0;
+        j_fr = 0;
+        j_fu_p = 0;
+        j_fd_p = 0;
+        j_fl_p = 0;
+        j_fr_p = 0;
     }
     if (_vu && !global.rm_u)
     {
@@ -636,18 +781,14 @@
 var _fs_in_bmenu = room == room_battle && variable_global_exists("mnfight") && variable_global_exists("myfight") && global.mnfight == 0 && global.myfight == 0;
 var _fs_ctrl_ok = global.key_up != 17 && global.key_down != 17 && global.key_left != 17 && global.key_right != 17 && global.key_confirm != 17 && global.key_cancel != 17;
 var _fs_menu_held = keyboard_check(global.key_menu) || (_fs_ctrl_ok && 0);
-if (variable_global_exists("gp_btn2"))
+if (global.gp_active_id >= 0)
 {
-    for (var _fgi = 0; _fgi < 4; _fgi++)
+    if (gamepad_button_check(global.gp_active_id, global.gp_btn2))
     {
-        if (gamepad_is_connected(_fgi) && gamepad_button_check(_fgi, global.gp_btn2))
-        {
-            _fs_menu_held = 1;
-            break;
-        }
+        _fs_menu_held = 1;
     }
 }
-if (j_ch > 0 && joystick_check_button(j_ch, global.button2))
+else if (j_ch > 0 && joystick_check_button(j_ch, global.button2))
 {
     _fs_menu_held = 1;
 }
@@ -766,25 +907,17 @@
     global.tickphase = 0;
     global.tick30 = 1;
     room_speed = 30 * global.fps_scale;
-    if (variable_global_exists("mus_base_vol"))
-    {
-        var _mk0 = ds_map_find_first(global.mus_base_vol);
-        var _msz0 = ds_map_size(global.mus_base_vol);
-        for (var _mi0 = 0; _mi0 < _msz0; _mi0++)
-        {
-            if (audio_exists(_mk0))
-            {
-                audio_sound_gain(_mk0, ds_map_find_value(global.mus_base_vol, _mk0) * global.music_vol, 0);
-            }
-            _mk0 = ds_map_find_next(global.mus_base_vol, _mk0);
-        }
-    }
+    scr_audio_apply_vol();
     var sb_i = ini_read_real("General", "sb", -1);
     var b0_i = ini_read_real("joypad1", "b0", -1);
     var b1_i = ini_read_real("joypad1", "b1", -1);
     var b2_i = ini_read_real("joypad1", "b2", -1);
     var as_i = ini_read_real("joypad1", "as", -1);
     var jd_i = ini_read_real("joypad1", "jd", -1);
+    var _boot_sk_dir = ini_read_string("CustomSkin", "dir", "");
+    var _boot_sk_name = ini_read_string("CustomSkin", "name", "");
+    var _boot_soul_id = floor(ini_read_real("CustomSoul", "id", 0));
+    var _boot_soul_png = ini_read_string("CustomSoul", "png", "");
     for (i = 0; i < 8; i++)
     {
         global.dock_item[i] = ini_read_string("Dock", "Dock_item" + string(i), "");
@@ -799,10 +932,7 @@
         global.saview = "list";
         ini_write_string("General", "view", "list");
     }
-    if (string_length(lang) > 0)
-    {
-        global.language = lang;
-    }
+    global.language = "en";
     global.drawer = drawer;
     if (sb_i >= 0)
     {
@@ -829,6 +959,16 @@
         global.joy_dir = jd_i;
     }
     ossafe_ini_close();
+    if (_boot_sk_dir != "")
+    {
+        scr_skin_apply(_boot_sk_dir, _boot_sk_name);
+    }
+    if (_boot_soul_id != 0 || _boot_soul_png != "")
+    {
+        scr_soul_apply(_boot_soul_id, _boot_soul_png);
+    }
+    global.skin_boot_loaded = 1;
+    scr_mp_init();
     scr_enable_screen_border(global.screen_border_id > 0);
     if (global.screen_border_id > 0 && !window_get_fullscreen() && window_get_width() < 960)
     {
@@ -843,6 +983,7 @@
         }
         global.joy_dir = 0;
     }
+    scr_mp_restore_sp_slot();
     ossafe_ini_open("undertale.ini");
     fskip = ini_read_real("FFFFF", "E", -1);
     ftime = ini_read_real("FFFFF", "F", -1);
@@ -887,7 +1028,7 @@
 {
     time += (1 / global.fps_scale);
 }
-if (global.osflavor <= 2)
+if (global.osflavor <= 2 && global.gp_active_id < 0)
 {
     if (jt == 0)
     {
@@ -903,7 +1044,7 @@
             }
         }
     }
-    if (jt == 4)
+    else if (jt == 30)
     {
         if (j_ch != 1)
         {
@@ -918,13 +1059,13 @@
         }
     }
     jt += 1;
-    if (jt >= 8)
+    if (jt >= 60)
     {
         jt = 0;
     }
 }
 control_update();
-if (j_ch > 0)
+if (j_ch > 0 && global.gp_active_id < 0)
 {
     j_fr_p = j_fr;
     j_fl_p = j_fl;
@@ -1158,19 +1299,19 @@
 {
     if (try_up)
     {
-        up = keyboard_check_direct(vk_up);
+        up = keyboard_check_direct(vk_up) || global.rm_u || j_fu;
     }
     if (try_down)
     {
-        down = keyboard_check_direct(vk_down);
+        down = keyboard_check_direct(vk_down) || global.rm_d || j_fd;
     }
     if (try_left)
     {
-        left = keyboard_check_direct(vk_left);
+        left = keyboard_check_direct(vk_left) || global.rm_l || j_fl;
     }
     if (try_right)
     {
-        right = keyboard_check_direct(vk_right);
+        right = keyboard_check_direct(vk_right) || global.rm_r || j_fr;
     }
 }
 else
@@ -1241,19 +1382,20 @@
         }
     }
 }
-if (global.debug == 1)
+if (global.debug == 1 && (!variable_global_exists("ut_typing") || global.ut_typing == 0) && keyboard_check(vk_control))
 {
     if (keyboard_check_pressed(ord("F")))
     {
         room_speed = 200;
     }
-}
-if (global.debug == 1)
-{
     if (keyboard_check_pressed(ord("W")))
     {
         room_speed = 10;
     }
+}
+if (global.debug == 0 && (room_speed == 200 || room_speed == 10))
+{
+    room_speed = 30 * global.fps_scale;
 }
 if (keyboard_check_pressed(vk_f1))
 {
```

### ~ `gml_Object_obj_titleimage_Draw_0` (changed)
```diff
--- vanilla/gml_Object_obj_titleimage_Draw_0
+++ modded/gml_Object_obj_titleimage_Draw_0
@@ -14,7 +14,17 @@
     }
     else
     {
-        draw_text(120, 180, scr_gettext("title_press_button_pc"));
+        var _tprompt = scr_gettext("title_press_button_pc");
+        if (variable_global_exists("using_gamepad") && global.using_gamepad == 1)
+        {
+            var _tgp = (variable_global_exists("gp_active_id") && global.gp_active_id >= 0 && variable_global_exists("gp_btn0")) ? scr_gpname(global.gp_btn0) : ("TUŞ " + string(global.button0));
+            _tprompt = "[" + _tgp + " TUŞUNA BASIN]";
+        }
+        else if (variable_global_exists("key_confirm") && global.key_confirm != 90)
+        {
+            _tprompt = "[" + scr_keyname(global.key_confirm) + " TUŞUNA BASIN]";
+        }
+        scr_drawtext_centered(160, 180, _tprompt);
     }
 }
 if (global.osflavor >= 4)
```

### ~ `gml_Object_obj_torhandhold1_Create_0` (changed)
```diff
--- vanilla/gml_Object_obj_torhandhold1_Create_0
+++ modded/gml_Object_obj_torhandhold1_Create_0
@@ -1,10 +1,29 @@
 scr_depth(0, 0, 0, 0, 0);
 global.plot = 7.5;
 image_speed = 0;
-dsprite = spr_toriel_handhold_d;
-usprite = spr_toriel_handhold_u;
-lsprite = spr_toriel_l;
-rsprite = spr_toriel_handhold_r;
+var _hfr_th = scr_has_frisk_skin();
+var _cskin = _hfr_th != 1;
+cskin_mode = _cskin;
+if (_hfr_th == 0)
+{
+    dsprite = spr_toriel_d;
+    usprite = spr_toriel_u;
+    lsprite = spr_toriel_l;
+    rsprite = spr_toriel_r;
+    sprite_index = spr_toriel_r;
+    x += 12;
+}
+else
+{
+    dsprite = spr_toriel_handhold_d;
+    usprite = spr_toriel_handhold_u;
+    lsprite = spr_toriel_l;
+    rsprite = spr_toriel_handhold_r;
+    if (_hfr_th == 2)
+    {
+        x += 12;
+    }
+}
 dtsprite = spr_toriel_dt;
 utsprite = spr_toriel_ut;
 ltsprite = spr_toriel_lt;
@@ -12,14 +31,35 @@
 myinteract = 0;
 facing = 0;
 direction = 0;
-obj_mainchara.visible = false;
-obj_mainchara.y = y + 28;
+cskin_sx = x;
+cskin_sy = y;
+cskin_mc_sx = obj_mainchara.x;
+cskin_mc_sy = obj_mainchara.y;
+if (_cskin)
+{
+    obj_mainchara.visible = true;
+    global.facing = 1;
+    obj_mainchara.sprite_index = obj_mainchara.rsprite;
+    obj_mainchara.image_speed = 0.15 / global.fps_scale;
+}
+else
+{
+    obj_mainchara.visible = false;
+    obj_mainchara.y = y + 28;
+}
 path_start(path_torielwalk5_2, 1 / global.fps_scale, path_action_stop, 0);
 global.phasing = 1;
 obj_spiketile2.solid = 0;
-with (obj_mainchara)
+if (!_cskin)
 {
-    path_start(path_torielwalk5_2, 1 / global.fps_scale, path_action_stop, 0);
+    with (obj_mainchara)
+    {
+        path_start(path_torielwalk5_2, 1 / global.fps_scale, path_action_stop, 0);
+    }
+}
+if (variable_global_exists("mp_state") && global.mp_state == 3 && (!variable_global_exists("mp_bot_active") || global.mp_bot_active == 0) && variable_global_exists("mp_fn_send_event") && global.mp_fn_send_event >= 0)
+{
+    external_call(global.mp_fn_send_event, "CS_TORHAND|" + string(room));
 }
 global.interact = 6;
 conversation = 0;
```

### ~ `gml_Object_obj_torhandhold1_Step_2` (changed)
```diff
--- vanilla/gml_Object_obj_torhandhold1_Step_2
+++ modded/gml_Object_obj_torhandhold1_Step_2
@@ -1,14 +1,55 @@
+if (conversation == 0 && path_position < 1 && variable_instance_exists(id, "cskin_mode") && cskin_mode == 1)
+{
+    var _plen = max(1, path_get_length(path_torielwalk5_2));
+    var _lag_u = 18 / _plen;
+    var _p0x = path_get_x(path_torielwalk5_2, 0);
+    var _p0y = path_get_y(path_torielwalk5_2, 0);
+    var _nx = obj_mainchara.x;
+    var _ny = obj_mainchara.y;
+    if (path_position <= _lag_u)
+    {
+        var _t0 = clamp(path_position / max(0.0001, _lag_u), 0, 1);
+        _nx = lerp(cskin_mc_sx, cskin_sx + 6, _t0);
+        _ny = lerp(cskin_mc_sy, cskin_sy + 22, _t0);
+    }
+    else
+    {
+        var _lp = clamp(path_position - _lag_u, 0, 1);
+        _nx = cskin_sx + (path_get_x(path_torielwalk5_2, _lp) - _p0x) + 6;
+        _ny = cskin_sy + (path_get_y(path_torielwalk5_2, _lp) - _p0y) + 22;
+    }
+    var _mdx = _nx - obj_mainchara.x;
+    var _mdy = _ny - obj_mainchara.y;
+    obj_mainchara.x = _nx;
+    obj_mainchara.y = _ny;
+    obj_mainchara.visible = true;
+    obj_mainchara.image_speed = 0.15 / global.fps_scale;
+    if (abs(_mdx) > 0.05 || abs(_mdy) > 0.05)
+    {
+        if (abs(_mdx) >= abs(_mdy))
+        {
+            global.facing = (_mdx >= 0) ? 1 : 3;
+        }
+        else
+        {
+            global.facing = (_mdy >= 0) ? 0 : 2;
+        }
+    }
+}
 if (path_position == 1 && conversation == 0)
 {
     with (obj_mainchara)
     {
         path_end();
+        image_speed = 0;
+        image_index = 0;
     }
     path_end();
     global.phasing = 0;
     obj_spiketile2.solid = 1;
     obj_mainchara.visible = true;
-    tor = instance_create(x + 12, y, obj_toroverworld4);
+    var _tox = (variable_instance_exists(id, "cskin_mode") && cskin_mode == 1) ? x : (x + 12);
+    tor = instance_create(_tox, y, obj_toroverworld4);
     alarm[0] = 2 * global.fps_scale;
     with (tor)
     {
@@ -25,7 +66,7 @@
 {
     with (tor)
     {
-        path_start(path_walkright, 3, path_action_stop, 0);
+        path_start(path_walkright, 3 / global.fps_scale, path_action_stop, 0);
     }
     global.interact = 0;
     instance_destroy();
```

### ~ `gml_Object_obj_torieltrigger10_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_torieltrigger10_Step_0
+++ modded/gml_Object_obj_torieltrigger10_Step_0
@@ -1,5 +1,5 @@
 dingus += (1 / global.fps_scale);
-if (global.plot == 22 && dingus == 2)
+if (global.plot == 22 && dingus >= 2 && conversation == 0 && !instance_exists(obj_toroverworld3))
 {
     instance_create(370, 90, obj_toroverworld3);
 }
```

### ~ `gml_Object_obj_torieltrigger11_Step_0` (changed)
```diff
--- vanilla/gml_Object_obj_torieltrigger11_Step_0
+++ modded/gml_Object_obj_torieltrigger11_Step_0
@@ -1,5 +1,5 @@
 dingus += (1 / global.fps_scale);
-if (global.plot == 23 && dingus == 2)
+if (global.plot == 23 && dingus >= 2 && conversation == 0 && !instance_exists(obj_toroverworld3))
 {
     instance_create(140, 90, obj_toroverworld3);
     obj_toroverworld3.facing = 2;
```

### ~ `gml_Object_obj_torieltrigger12_Alarm_2` (changed)
```diff
--- vanilla/gml_Object_obj_torieltrigger12_Alarm_2
+++ modded/gml_Object_obj_torieltrigger12_Alarm_2
@@ -1,3 +1,8 @@
+if (instance_exists(obj_battler))
+{
+    alarm[2] = 4;
+    exit;
+}
 global.border = 0;
 with (obj_pbflame)
 {
```

### ~ `gml_Object_obj_torieltrigger12_Alarm_3` (changed)
(+7/-4 lines; full diff omitted)

### ~ `gml_Object_obj_torieltrigger12_Collision_1576` (changed)
(+1/-1 lines; full diff omitted)

### ~ `gml_Object_obj_torieltrigger12_Step_0` (changed)
(+25/-7 lines; full diff omitted)

### ~ `gml_Object_obj_torieltrigger7_Alarm_2` (changed)
(+5/-2 lines; full diff omitted)

### ~ `gml_Object_obj_torieltrigger7_Step_0` (changed)
(+51/-12 lines; full diff omitted)

### ~ `gml_Object_obj_torieltrigger8_Step_0` (changed)
(+15/-3 lines; full diff omitted)

### - `gml_Object_obj_torinteractable4_Create_0` (removed)

### + `gml_Object_obj_transheart_Draw_0` (added)
(+10/-0 lines; full diff omitted)

### ~ `gml_Object_obj_undyneencounter4_Step_0` (changed)
(+1/-1 lines; full diff omitted)

### ~ `gml_Object_obj_vsflowey_heartdefeated_Alarm_2` (changed)
(+3/-10 lines; full diff omitted)

### ~ `gml_Object_obj_vsflowey_heartdefeated_Alarm_6` (changed)
(+6/-11 lines; full diff omitted)

### ~ `gml_Object_obj_vsflowey_heartdefeated_Step_2` (changed)
(+11/-1 lines; full diff omitted)

### ~ `gml_Object_obj_wallswitchcut1_Step_0` (changed)
(+4/-0 lines; full diff omitted)

### ~ `gml_Script_caster_free` (changed)
(+8/-0 lines; full diff omitted)

### ~ `gml_Script_caster_get_volume` (changed)
(+4/-0 lines; full diff omitted)

### ~ `gml_Script_caster_loop` (changed)
(+27/-2 lines; full diff omitted)

### ~ `gml_Script_caster_play` (changed)
(+27/-2 lines; full diff omitted)

### ~ `gml_Script_caster_play_l` (changed)
(+27/-1 lines; full diff omitted)

### ~ `gml_Script_caster_set_volume` (changed)
(+22/-2 lines; full diff omitted)

### ~ `gml_Script_control_update` (changed)
(+29/-31 lines; full diff omitted)

### ~ `gml_Script_ossafe_game_end` (changed)
(+28/-3 lines; full diff omitted)

### + `gml_Script_scr_audio_apply_vol` (added)
(+51/-0 lines; full diff omitted)

### + `gml_Script_scr_audio_is_sfx` (added)
(+20/-0 lines; full diff omitted)

### ~ `gml_Script_scr_gettext` (changed)
(+56/-6 lines; full diff omitted)

### ~ `gml_Script_scr_gpname` (changed)
(+8/-8 lines; full diff omitted)

### + `gml_Script_scr_has_frisk_skin` (added)
(+28/-0 lines; full diff omitted)

### ~ `gml_Script_scr_load` (changed)
(+21/-0 lines; full diff omitted)

### + `gml_Script_scr_mp_bot_ow_update` (added)
(+269/-0 lines; full diff omitted)

### + `gml_Script_scr_mp_draw_peers` (added)
(+252/-0 lines; full diff omitted)

### + `gml_Script_scr_mp_init` (added)
(+273/-0 lines; full diff omitted)

### + `gml_Script_scr_mp_is_major_boss` (added)
(+7/-0 lines; full diff omitted)

### + `gml_Script_scr_mp_item_gear` (added)
(+42/-0 lines; full diff omitted)

### + `gml_Script_scr_mp_item_heal` (added)
(+78/-0 lines; full diff omitted)

### + `gml_Script_scr_mp_plural_tr` (added)
(+595/-0 lines; full diff omitted)

### + `gml_Script_scr_mp_restore_sp_slot` (added)
(+209/-0 lines; full diff omitted)

### + `gml_Script_scr_mp_soul_color` (added)
(+43/-0 lines; full diff omitted)

### + `gml_Script_scr_mp_soul_sprite` (added)
(+47/-0 lines; full diff omitted)

### + `gml_Script_scr_mp_step` (added)
(+2910/-0 lines; full diff omitted)

### ~ `gml_Script_scr_msgup` (changed)
(+1/-1 lines; full diff omitted)

### ~ `gml_Script_scr_namingscreen` (changed)
(+385/-37 lines; full diff omitted)

### ~ `gml_Script_scr_replace_buttons_pc` (changed)
(+21/-2 lines; full diff omitted)

### ~ `gml_Script_scr_save` (changed)
(+15/-1 lines; full diff omitted)

### + `gml_Script_scr_skin_apply` (added)
(+177/-0 lines; full diff omitted)

### + `gml_Script_scr_skin_extract_xdelta` (added)
(+43/-0 lines; full diff omitted)

### + `gml_Script_scr_skin_init` (added)
(+209/-0 lines; full diff omitted)

### + `gml_Script_scr_soul_apply` (added)
(+113/-0 lines; full diff omitted)

### ~ `gml_Script_snd_play` (changed)
(+4/-0 lines; full diff omitted)

### ~ `gml_Script_textdata_en` (changed)
(+14830/-14830 lines; full diff omitted)

### ~ `gml_Script_trophy_init` (changed)
(+83/-1 lines; full diff omitted)

### ~ `gml_Script_trophy_unlock` (changed)
(+30/-0 lines; full diff omitted)

## object

### ~ `obj_convenientlamp` (changed)
- Events[8].count: 0 → 1
- Events[8][0].Actions.count: ∅ → 1
- Events[8][0].Actions[0].ActionName: ∅ → gml_Object_obj_convenientlamp_Draw_0
- Events[8][0].Actions[0].ArgumentCount: ∅ → 0
- Events[8][0].Actions[0].CodeId: ∅ → <gml_Object_obj_convenientlamp_Draw_0>
- Events[8][0].Actions[0].ExeType: ∅ → 0
- Events[8][0].Actions[0].ID: ∅ → 0
- Events[8][0].Actions[0].IsNot: ∅ → false
- Events[8][0].Actions[0].IsQuestion: ∅ → false
- Events[8][0].Actions[0].Kind: ∅ → 0
- Events[8][0].Actions[0].LibID: ∅ → 0
- Events[8][0].Actions[0].Relative: ∅ → false
- Events[8][0].Actions[0].UnknownAlwaysZero: ∅ → 0
- Events[8][0].Actions[0].UseApplyTo: ∅ → false
- Events[8][0].Actions[0].UseRelative: ∅ → false
- Events[8][0].Actions[0].Who: ∅ → 0
- Events[8][0].EventSubtype: ∅ → 0
- Events[8][0].EventSubtypeDraw: ∅ → Draw
- Events[8][0].EventSubtypeGesture: ∅ → Tap
- Events[8][0].EventSubtypeKey: ∅ → vk_nokey
- Events[8][0].EventSubtypeMouse: ∅ → LeftButton
- Events[8][0].EventSubtypeOther: ∅ → OutsideRoom
- Events[8][0].EventSubtypeStep: ∅ → Step

### ~ `obj_darksans1` (changed)
- Events[8].count: 0 → 1
- Events[8][0].Actions.count: ∅ → 1
- Events[8][0].Actions[0].ActionName: ∅ → gml_Object_obj_darksans1_Draw_0
- Events[8][0].Actions[0].ArgumentCount: ∅ → 0
- Events[8][0].Actions[0].CodeId: ∅ → <gml_Object_obj_darksans1_Draw_0>
- Events[8][0].Actions[0].ExeType: ∅ → 0
- Events[8][0].Actions[0].ID: ∅ → 0
- Events[8][0].Actions[0].IsNot: ∅ → false
- Events[8][0].Actions[0].IsQuestion: ∅ → false
- Events[8][0].Actions[0].Kind: ∅ → 0
- Events[8][0].Actions[0].LibID: ∅ → 0
- Events[8][0].Actions[0].Relative: ∅ → false
- Events[8][0].Actions[0].UnknownAlwaysZero: ∅ → 0
- Events[8][0].Actions[0].UseApplyTo: ∅ → false
- Events[8][0].Actions[0].UseRelative: ∅ → false
- Events[8][0].Actions[0].Who: ∅ → 0
- Events[8][0].EventSubtype: ∅ → 0
- Events[8][0].EventSubtypeDraw: ∅ → Draw
- Events[8][0].EventSubtypeGesture: ∅ → Tap
- Events[8][0].EventSubtypeKey: ∅ → vk_nokey
- Events[8][0].EventSubtypeMouse: ∅ → LeftButton
- Events[8][0].EventSubtypeOther: ∅ → OutsideRoom
- Events[8][0].EventSubtypeStep: ∅ → Step

### ~ `obj_heart` (changed)
- Events[8].count: 0 → 1
- Events[8][0].Actions.count: ∅ → 1
- Events[8][0].Actions[0].ActionName: ∅ → gml_Object_obj_heart_Draw_0
- Events[8][0].Actions[0].ArgumentCount: ∅ → 0
- Events[8][0].Actions[0].CodeId: ∅ → <gml_Object_obj_heart_Draw_0>
- Events[8][0].Actions[0].ExeType: ∅ → 0
- Events[8][0].Actions[0].ID: ∅ → 0
- Events[8][0].Actions[0].IsNot: ∅ → false
- Events[8][0].Actions[0].IsQuestion: ∅ → false
- Events[8][0].Actions[0].Kind: ∅ → 0
- Events[8][0].Actions[0].LibID: ∅ → 0
- Events[8][0].Actions[0].Relative: ∅ → false
- Events[8][0].Actions[0].UnknownAlwaysZero: ∅ → 0
- Events[8][0].Actions[0].UseApplyTo: ∅ → false
- Events[8][0].Actions[0].UseRelative: ∅ → false
- Events[8][0].Actions[0].Who: ∅ → 0
- Events[8][0].EventSubtype: ∅ → 0
- Events[8][0].EventSubtypeDraw: ∅ → Draw
- Events[8][0].EventSubtypeGesture: ∅ → Tap
- Events[8][0].EventSubtypeKey: ∅ → vk_nokey
- Events[8][0].EventSubtypeMouse: ∅ → LeftButton
- Events[8][0].EventSubtypeOther: ∅ → OutsideRoom
- Events[8][0].EventSubtypeStep: ∅ → Step

### ~ `obj_heart_sansbattle` (changed)
- Events[8].count: 0 → 1
- Events[8][0].Actions.count: ∅ → 1
- Events[8][0].Actions[0].ActionName: ∅ → gml_Object_obj_heart_sansbattle_Draw_0
- Events[8][0].Actions[0].ArgumentCount: ∅ → 0
- Events[8][0].Actions[0].CodeId: ∅ → <gml_Object_obj_heart_sansbattle_Draw_0>
- Events[8][0].Actions[0].ExeType: ∅ → 0
- Events[8][0].Actions[0].ID: ∅ → 0
- Events[8][0].Actions[0].IsNot: ∅ → false
- Events[8][0].Actions[0].IsQuestion: ∅ → false
- Events[8][0].Actions[0].Kind: ∅ → 0
- Events[8][0].Actions[0].LibID: ∅ → 0
- Events[8][0].Actions[0].Relative: ∅ → false
- Events[8][0].Actions[0].UnknownAlwaysZero: ∅ → 0
- Events[8][0].Actions[0].UseApplyTo: ∅ → false
- Events[8][0].Actions[0].UseRelative: ∅ → false
- Events[8][0].Actions[0].Who: ∅ → 0
- Events[8][0].EventSubtype: ∅ → 0
- Events[8][0].EventSubtypeDraw: ∅ → Draw
- Events[8][0].EventSubtypeGesture: ∅ → Tap
- Events[8][0].EventSubtypeKey: ∅ → vk_nokey
- Events[8][0].EventSubtypeMouse: ∅ → LeftButton
- Events[8][0].EventSubtypeOther: ∅ → OutsideRoom
- Events[8][0].EventSubtypeStep: ∅ → Step

### ~ `obj_mainchara_actor` (changed)
- Events[8].count: 0 → 1
- Events[8][0].Actions.count: ∅ → 1
- Events[8][0].Actions[0].ActionName: ∅ → gml_Object_obj_mainchara_actor_Draw_0
- Events[8][0].Actions[0].ArgumentCount: ∅ → 0
- Events[8][0].Actions[0].CodeId: ∅ → <gml_Object_obj_mainchara_actor_Draw_0>
- Events[8][0].Actions[0].ExeType: ∅ → 0
- Events[8][0].Actions[0].ID: ∅ → 0
- Events[8][0].Actions[0].IsNot: ∅ → false
- Events[8][0].Actions[0].IsQuestion: ∅ → false
- Events[8][0].Actions[0].Kind: ∅ → 0
- Events[8][0].Actions[0].LibID: ∅ → 0
- Events[8][0].Actions[0].Relative: ∅ → false
- Events[8][0].Actions[0].UnknownAlwaysZero: ∅ → 0
- Events[8][0].Actions[0].UseApplyTo: ∅ → false
- Events[8][0].Actions[0].UseRelative: ∅ → false
- Events[8][0].Actions[0].Who: ∅ → 0
- Events[8][0].EventSubtype: ∅ → 0
- Events[8][0].EventSubtypeDraw: ∅ → Draw
- Events[8][0].EventSubtypeGesture: ∅ → Tap
- Events[8][0].EventSubtypeKey: ∅ → vk_nokey
- Events[8][0].EventSubtypeMouse: ∅ → LeftButton
- Events[8][0].EventSubtypeOther: ∅ → OutsideRoom
- Events[8][0].EventSubtypeStep: ∅ → Step

### ~ `obj_mainchara_fake` (changed)
- Events[8].count: 0 → 1
- Events[8][0].Actions.count: ∅ → 1
- Events[8][0].Actions[0].ActionName: ∅ → gml_Object_obj_mainchara_fake_Draw_0
- Events[8][0].Actions[0].ArgumentCount: ∅ → 0
- Events[8][0].Actions[0].CodeId: ∅ → <gml_Object_obj_mainchara_fake_Draw_0>
- Events[8][0].Actions[0].ExeType: ∅ → 0
- Events[8][0].Actions[0].ID: ∅ → 0
- Events[8][0].Actions[0].IsNot: ∅ → false
- Events[8][0].Actions[0].IsQuestion: ∅ → false
- Events[8][0].Actions[0].Kind: ∅ → 0
- Events[8][0].Actions[0].LibID: ∅ → 0
- Events[8][0].Actions[0].Relative: ∅ → false
- Events[8][0].Actions[0].UnknownAlwaysZero: ∅ → 0
- Events[8][0].Actions[0].UseApplyTo: ∅ → false
- Events[8][0].Actions[0].UseRelative: ∅ → false
- Events[8][0].Actions[0].Who: ∅ → 0
- Events[8][0].EventSubtype: ∅ → 0
- Events[8][0].EventSubtypeDraw: ∅ → Draw
- Events[8][0].EventSubtypeGesture: ∅ → Tap
- Events[8][0].EventSubtypeKey: ∅ → vk_nokey
- Events[8][0].EventSubtypeMouse: ∅ → LeftButton
- Events[8][0].EventSubtypeOther: ∅ → OutsideRoom
- Events[8][0].EventSubtypeStep: ∅ → Step

### ~ `obj_spiketile1` (changed)
- Events[3].count: 0 → 1
- Events[3][0].Actions.count: ∅ → 1
- Events[3][0].Actions[0].ActionName: ∅ → gml_Object_obj_spiketile1_Step_0
- Events[3][0].Actions[0].ArgumentCount: ∅ → 0
- Events[3][0].Actions[0].CodeId: ∅ → <gml_Object_obj_spiketile1_Step_0>
- Events[3][0].Actions[0].ExeType: ∅ → 0
- Events[3][0].Actions[0].ID: ∅ → 0
- Events[3][0].Actions[0].IsNot: ∅ → false
- Events[3][0].Actions[0].IsQuestion: ∅ → false
- Events[3][0].Actions[0].Kind: ∅ → 0
- Events[3][0].Actions[0].LibID: ∅ → 0
- Events[3][0].Actions[0].Relative: ∅ → false
- Events[3][0].Actions[0].UnknownAlwaysZero: ∅ → 0
- Events[3][0].Actions[0].UseApplyTo: ∅ → false
- Events[3][0].Actions[0].UseRelative: ∅ → false
- Events[3][0].Actions[0].Who: ∅ → 0
- Events[3][0].EventSubtype: ∅ → 0
- Events[3][0].EventSubtypeDraw: ∅ → Draw
- Events[3][0].EventSubtypeGesture: ∅ → Tap
- Events[3][0].EventSubtypeKey: ∅ → vk_nokey
- Events[3][0].EventSubtypeMouse: ∅ → LeftButton
- Events[3][0].EventSubtypeOther: ∅ → OutsideRoom
- Events[3][0].EventSubtypeStep: ∅ → Step

### ~ `obj_spiketile2` (changed)
- Events[3].count: 0 → 1
- Events[3][0].Actions.count: ∅ → 1
- Events[3][0].Actions[0].ActionName: ∅ → gml_Object_obj_spiketile2_Step_0
- Events[3][0].Actions[0].ArgumentCount: ∅ → 0
- Events[3][0].Actions[0].CodeId: ∅ → <gml_Object_obj_spiketile2_Step_0>
- Events[3][0].Actions[0].ExeType: ∅ → 0
- Events[3][0].Actions[0].ID: ∅ → 0
- Events[3][0].Actions[0].IsNot: ∅ → false
- Events[3][0].Actions[0].IsQuestion: ∅ → false
- Events[3][0].Actions[0].Kind: ∅ → 0
- Events[3][0].Actions[0].LibID: ∅ → 0
- Events[3][0].Actions[0].Relative: ∅ → false
- Events[3][0].Actions[0].UnknownAlwaysZero: ∅ → 0
- Events[3][0].Actions[0].UseApplyTo: ∅ → false
- Events[3][0].Actions[0].UseRelative: ∅ → false
- Events[3][0].Actions[0].Who: ∅ → 0
- Events[3][0].EventSubtype: ∅ → 0
- Events[3][0].EventSubtypeDraw: ∅ → Draw
- Events[3][0].EventSubtypeGesture: ∅ → Tap
- Events[3][0].EventSubtypeKey: ∅ → vk_nokey
- Events[3][0].EventSubtypeMouse: ∅ → LeftButton
- Events[3][0].EventSubtypeOther: ∅ → OutsideRoom
- Events[3][0].EventSubtypeStep: ∅ → Step

### ~ `obj_target` (changed)
- Events[8].count: 0 → 1
- Events[8][0].Actions.count: ∅ → 1
- Events[8][0].Actions[0].ActionName: ∅ → gml_Object_obj_target_Draw_0
- Events[8][0].Actions[0].ArgumentCount: ∅ → 0
- Events[8][0].Actions[0].CodeId: ∅ → <gml_Object_obj_target_Draw_0>
- Events[8][0].Actions[0].ExeType: ∅ → 0
- Events[8][0].Actions[0].ID: ∅ → 0
- Events[8][0].Actions[0].IsNot: ∅ → false
- Events[8][0].Actions[0].IsQuestion: ∅ → false
- Events[8][0].Actions[0].Kind: ∅ → 0
- Events[8][0].Actions[0].LibID: ∅ → 0
- Events[8][0].Actions[0].Relative: ∅ → false
- Events[8][0].Actions[0].UnknownAlwaysZero: ∅ → 0
- Events[8][0].Actions[0].UseApplyTo: ∅ → false
- Events[8][0].Actions[0].UseRelative: ∅ → false
- Events[8][0].Actions[0].Who: ∅ → 0
- Events[8][0].EventSubtype: ∅ → 0
- Events[8][0].EventSubtypeDraw: ∅ → Draw
- Events[8][0].EventSubtypeGesture: ∅ → Tap
- Events[8][0].EventSubtypeKey: ∅ → vk_nokey
- Events[8][0].EventSubtypeMouse: ∅ → LeftButton
- Events[8][0].EventSubtypeOther: ∅ → OutsideRoom
- Events[8][0].EventSubtypeStep: ∅ → Step

### ~ `obj_transheart` (changed)
- Events[8].count: 0 → 1
- Events[8][0].Actions.count: ∅ → 1
- Events[8][0].Actions[0].ActionName: ∅ → gml_Object_obj_transheart_Draw_0
- Events[8][0].Actions[0].ArgumentCount: ∅ → 0
- Events[8][0].Actions[0].CodeId: ∅ → <gml_Object_obj_transheart_Draw_0>
- Events[8][0].Actions[0].ExeType: ∅ → 0
- Events[8][0].Actions[0].ID: ∅ → 0
- Events[8][0].Actions[0].IsNot: ∅ → false
- Events[8][0].Actions[0].IsQuestion: ∅ → false
- Events[8][0].Actions[0].Kind: ∅ → 0
- Events[8][0].Actions[0].LibID: ∅ → 0
- Events[8][0].Actions[0].Relative: ∅ → false
- Events[8][0].Actions[0].UnknownAlwaysZero: ∅ → 0
- Events[8][0].Actions[0].UseApplyTo: ∅ → false
- Events[8][0].Actions[0].UseRelative: ∅ → false
- Events[8][0].Actions[0].Who: ∅ → 0
- Events[8][0].EventSubtype: ∅ → 0
- Events[8][0].EventSubtypeDraw: ∅ → Draw
- Events[8][0].EventSubtypeGesture: ∅ → Tap
- Events[8][0].EventSubtypeKey: ∅ → vk_nokey
- Events[8][0].EventSubtypeMouse: ∅ → LeftButton
- Events[8][0].EventSubtypeOther: ∅ → OutsideRoom
- Events[8][0].EventSubtypeStep: ∅ → Step

## script

### + `scr_audio_apply_vol` (added)

### + `scr_audio_is_sfx` (added)

### + `scr_has_frisk_skin` (added)

### + `scr_mp_bot_ow_update` (added)

### + `scr_mp_draw_peers` (added)

### + `scr_mp_init` (added)

### + `scr_mp_is_major_boss` (added)

### + `scr_mp_item_gear` (added)

### + `scr_mp_item_heal` (added)

### + `scr_mp_plural_tr` (added)

### + `scr_mp_restore_sp_slot` (added)

### + `scr_mp_soul_color` (added)

### + `scr_mp_soul_sprite` (added)

### + `scr_mp_step` (added)

### + `scr_skin_apply` (added)

### + `scr_skin_extract_xdelta` (added)

### + `scr_skin_init` (added)

### + `scr_soul_apply` (added)

## sprite

### + `spr_soul_blue` (added)

### + `spr_soul_cyan` (added)

### + `spr_soul_dark` (added)

### + `spr_soul_green` (added)

### + `spr_soul_hybrid` (added)

### + `spr_soul_monster` (added)

### + `spr_soul_orange` (added)

### + `spr_soul_purple` (added)

### + `spr_soul_rainbow` (added)

### + `spr_soul_yellow` (added)

## string

### ~ `(string table)` (changed)
- 3215 new distinct strings, 0 no longer present
- + gp_active_id
- + gp_connected
- + gp_scan_t
- + gp_pause_btn
- + gamepad_set_axis_deadzone
- + gamepad_button_check_pressed
- + _gpb
- + A/ÇARPI
- + B/DAİRE
- + X/KARE
- + Y/ÜÇGEN
- + LB/L1
- + RB/R1
- + LT/L2
- + RT/R2
- + _gp_on
- + _gp_id
- + _gb0
- + _gb1
- + _gb2
- +  TUŞUNA BASIN]
- + _tprompt
- + _tgp
- + _bkey
- + _bkw
- + _blw
- + TUS 
- + YUKARI/ASAGI: KAYDIR  
- + : GEC
- + _cr_ft

## texture_page

### + `#100` (added)

### + `#101` (added)

### + `#102` (added)

### + `#103` (added)

### + `#104` (added)

### + `#105` (added)

### + `#106` (added)

### + `#107` (added)

### + `#108` (added)

### + `#109` (added)

### + `#110` (added)

### + `#111` (added)

### + `#112` (added)

### + `#113` (added)

### + `#114` (added)

### + `#95` (added)

### + `#96` (added)

### + `#97` (added)

### + `#98` (added)

### + `#99` (added)

