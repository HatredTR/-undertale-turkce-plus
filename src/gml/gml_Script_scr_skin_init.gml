if (variable_global_exists("skin_orig_saved") && global.skin_orig_saved == 1)
{
    exit;
}
global.skin_orig_saved = 1;
if (!variable_global_exists("skin_active_name"))
{
    global.skin_active_name = "";
}
if (!variable_global_exists("skin_active_dir"))
{
    global.skin_active_dir = "";
}
global.skin_cnt = 25;
global.skin_spr_id[0] = 1131;
global.skin_spr_name[0] = "spr_maincharad";
global.skin_spr_alias[0] = "down";
global.skin_spr_frames[0] = 4;
global.skin_spr_type[0] = 0;
global.skin_spr_id[1] = 1132;
global.skin_spr_name[1] = "spr_maincharau";
global.skin_spr_alias[1] = "up";
global.skin_spr_frames[1] = 4;
global.skin_spr_type[1] = 0;
global.skin_spr_id[2] = 1133;
global.skin_spr_name[2] = "spr_maincharar";
global.skin_spr_alias[2] = "right";
global.skin_spr_frames[2] = 2;
global.skin_spr_type[2] = 0;
global.skin_spr_id[3] = 1134;
global.skin_spr_name[3] = "spr_maincharal";
global.skin_spr_alias[3] = "left";
global.skin_spr_frames[3] = 2;
global.skin_spr_type[3] = 0;
global.skin_spr_id[4] = 1104;
global.skin_spr_name[4] = "spr_maincharad_umbrella";
global.skin_spr_alias[4] = "";
global.skin_spr_frames[4] = 4;
global.skin_spr_type[4] = 1;
global.skin_spr_id[5] = 1105;
global.skin_spr_name[5] = "spr_maincharau_umbrella";
global.skin_spr_alias[5] = "";
global.skin_spr_frames[5] = 4;
global.skin_spr_type[5] = 1;
global.skin_spr_id[6] = 1106;
global.skin_spr_name[6] = "spr_maincharar_umbrella";
global.skin_spr_alias[6] = "";
global.skin_spr_frames[6] = 2;
global.skin_spr_type[6] = 1;
global.skin_spr_id[7] = 1107;
global.skin_spr_name[7] = "spr_maincharal_umbrella";
global.skin_spr_alias[7] = "";
global.skin_spr_frames[7] = 2;
global.skin_spr_type[7] = 1;
global.skin_spr_id[8] = 1125;
global.skin_spr_name[8] = "spr_maincharad_water";
global.skin_spr_alias[8] = "";
global.skin_spr_frames[8] = 4;
global.skin_spr_type[8] = 0;
global.skin_spr_id[9] = 1124;
global.skin_spr_name[9] = "spr_maincharau_water";
global.skin_spr_alias[9] = "";
global.skin_spr_frames[9] = 4;
global.skin_spr_type[9] = 0;
global.skin_spr_id[10] = 1123;
global.skin_spr_name[10] = "spr_maincharar_water";
global.skin_spr_alias[10] = "";
global.skin_spr_frames[10] = 2;
global.skin_spr_type[10] = 0;
global.skin_spr_id[11] = 1122;
global.skin_spr_name[11] = "spr_maincharal_water";
global.skin_spr_alias[11] = "";
global.skin_spr_frames[11] = 2;
global.skin_spr_type[11] = 0;
global.skin_spr_id[12] = 1119;
global.skin_spr_name[12] = "spr_maincharad_shadow";
global.skin_spr_alias[12] = "";
global.skin_spr_frames[12] = 4;
global.skin_spr_type[12] = 0;
global.skin_spr_id[13] = 1118;
global.skin_spr_name[13] = "spr_maincharau_shadow";
global.skin_spr_alias[13] = "";
global.skin_spr_frames[13] = 4;
global.skin_spr_type[13] = 0;
global.skin_spr_id[14] = 1116;
global.skin_spr_name[14] = "spr_maincharar_shadow";
global.skin_spr_alias[14] = "";
global.skin_spr_frames[14] = 2;
global.skin_spr_type[14] = 0;
global.skin_spr_id[15] = 1117;
global.skin_spr_name[15] = "spr_maincharal_shadow";
global.skin_spr_alias[15] = "";
global.skin_spr_frames[15] = 2;
global.skin_spr_type[15] = 0;
global.skin_spr_id[16] = 1127;
global.skin_spr_name[16] = "spr_maincharad_b";
global.skin_spr_alias[16] = "";
global.skin_spr_frames[16] = 4;
global.skin_spr_type[16] = 0;
global.skin_spr_id[17] = 1128;
global.skin_spr_name[17] = "spr_maincharau_b";
global.skin_spr_alias[17] = "";
global.skin_spr_frames[17] = 4;
global.skin_spr_type[17] = 0;
global.skin_spr_id[18] = 1129;
global.skin_spr_name[18] = "spr_maincharar_b";
global.skin_spr_alias[18] = "";
global.skin_spr_frames[18] = 2;
global.skin_spr_type[18] = 0;
global.skin_spr_id[19] = 1130;
global.skin_spr_name[19] = "spr_maincharal_b";
global.skin_spr_alias[19] = "";
global.skin_spr_frames[19] = 2;
global.skin_spr_type[19] = 0;
global.skin_spr_id[20] = 2375;
global.skin_spr_name[20] = "spr_f_maincharad";
global.skin_spr_alias[20] = "";
global.skin_spr_frames[20] = 4;
global.skin_spr_type[20] = 2;
global.skin_spr_id[21] = 2376;
global.skin_spr_name[21] = "spr_f_maincharau";
global.skin_spr_alias[21] = "";
global.skin_spr_frames[21] = 4;
global.skin_spr_type[21] = 2;
global.skin_spr_id[22] = 2374;
global.skin_spr_name[22] = "spr_f_maincharar";
global.skin_spr_alias[22] = "";
global.skin_spr_frames[22] = 2;
global.skin_spr_type[22] = 2;
global.skin_spr_id[23] = 2373;
global.skin_spr_name[23] = "spr_f_maincharal";
global.skin_spr_alias[23] = "";
global.skin_spr_frames[23] = 2;
global.skin_spr_type[23] = 2;
global.skin_spr_id[24] = 46;
global.skin_spr_name[24] = "spr_heart";
global.skin_spr_alias[24] = "heart";
global.skin_spr_frames[24] = 2;
global.skin_spr_type[24] = 3;
for (var _k = 0; _k < global.skin_cnt; _k += 1)
{
    global.skin_orig[_k] = sprite_duplicate(global.skin_spr_id[_k]);
}
var _sdir = game_save_id + "skins";
if (!directory_exists(_sdir))
{
    directory_create(_sdir);
}
var _sep = "\";
if (string_pos("/", game_save_id) > 0 && string_pos("\", game_save_id) == 0)
{
    _sep = "/";
}
var _souldir = _sdir + _sep + "souls";
if (!directory_exists(_souldir))
{
    directory_create(_souldir);
}
var _rtxt = _sdir + _sep + "NASIL_KULLANILIR.txt";
if (!file_exists(_rtxt))
{
    var _f = file_text_open_write(_rtxt);
    if (_f >= 0)
    {
        file_text_write_string(_f, "UNDERTALE TURKCE PLUS - OZEL SKIN SISTEMI");
        file_text_writeln(_f);
        file_text_write_string(_f, "==========================================");
        file_text_writeln(_f);
        file_text_write_string(_f, "1) Bu klasorun icine (veya oyun klasorundeki skins/ icine) yeni bir alt klasor acin (orn: SansSkin).");
        file_text_writeln(_f);
        file_text_write_string(_f, "2) Alt klasorun icine yatay sprite strip PNG dosyalarini koyun:");
        file_text_writeln(_f);
        file_text_write_string(_f, "   - spr_maincharad.png  (veya down.png)  : 4 kare yatay (orjinal: 80x30, kare basi 20x30)");
        file_text_writeln(_f);
        file_text_write_string(_f, "   - spr_maincharau.png  (veya up.png)    : 4 kare yatay (orjinal: 80x30)");
        file_text_writeln(_f);
        file_text_write_string(_f, "   - spr_maincharar.png  (veya right.png) : 2 kare yatay (orjinal: 40x30)");
        file_text_writeln(_f);
        file_text_write_string(_f, "   - spr_maincharal.png  (veya left.png)  : 2 kare yatay (orjinal: 40x30)");
        file_text_writeln(_f);
        file_text_write_string(_f, "   - spr_heart.png       (veya heart.png) : 2 kare yatay (orjinal: 32x16, kare basi 16x16)");
        file_text_writeln(_f);
        file_text_write_string(_f, "   Opsiyonel: spr_maincharad/u/r/l_umbrella.png, _water.png, _shadow.png, _b.png, spr_f_maincharad/u/r/l.png");
        file_text_writeln(_f);
        file_text_write_string(_f, "3) Opsiyonel skin.ini:");
        file_text_writeln(_f);
        file_text_write_string(_f, "   [skin]");
        file_text_writeln(_f);
        file_text_write_string(_f, "   name=Skin Adi");
        file_text_writeln(_f);
        file_text_write_string(_f, "   author=Yapimci");
        file_text_writeln(_f);
        file_text_write_string(_f, "   frames_d=4 / frames_u=4 / frames_r=2 / frames_l=2 / frames_heart=2");
        file_text_writeln(_f);
        file_text_write_string(_f, "   xorig_off=0 / yorig_off=0");
        file_text_writeln(_f);
        file_text_write_string(_f, "4) .xdelta skin modunuz varsa (orn: Kris/Chara .xdelta):");
        file_text_writeln(_f);
        file_text_write_string(_f, "   Oyunda AYARLAR -> SKINLER -> XDELTA DOSYASI SEC secenegine tiklayin");
        file_text_writeln(_f);
        file_text_write_string(_f, "   (veya .xdelta dosyasini skins/ klasorune atip [XD] satirina onay verin)!");
        file_text_writeln(_f);
        file_text_write_string(_f, "   Farkli surum (v1.001 / v1.05 vb.) .xdelta icin baz data.win dosyasini skins/base/ klasorune koyabilirsiniz.");
        file_text_writeln(_f);
        file_text_write_string(_f, "5) Oyunda AYARLAR -> SKINLER menusunden skininizi secin (LISTEYI YENILE ile guncelleyebilirsiniz)!");
        file_text_close(_f);
    }
}
