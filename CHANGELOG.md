# Değişiklik Günlüğü (Changelog)

## v3.2.1 (2026-12-31 — Ara Sahne Kilidi, Oda Bazlı Karar + Ruh Simgesi & Kişiye Özel Kutu/Telefon)
- **Ara Sahnede Hareket & Menü Açma Hatası Düzeltildi (`scr_mp_step`, `obj_pofftrigger`, `obj_dogpoff`, `obj_innevent1`):**
  - `[T]` sohbeti kapatırken veya `DLG_LOCK` / `CS_GO` / `CS_END` temizlenirken diyalog kutusu olmayan ara sahnelerde (Büyük Köpek kardan çıkarken `obj_pofftrigger`, Snowdin Han uyku sahnesi `obj_innevent1` vb.) `global.interact`'ın erken `0` yapılması tamamen giderildi (`mp_chat_froze_int` ve `_cs_obj_active` koruması).
  - `obj_pofftrigger` ve `obj_innevent1` ara sahne boyunca hareketi ve `EŞYA/DURUM/TLFN/AYAR` menüsünü güvenle kilitler; `obj_dogpoff` 60 FPS havlama kare eşikleri düzeltildi.
  - **Snowdin Han 2. Kat (`room_tundra_inn_2f`) Uyku Matları:** Takım arkadaşları ve botlar yatağın üstünde üst üste binmek yerine yan yana uyku matlarında `zZz` animasyonuyla dinlenir.
- **Oda Bazlı Co-op Karar Sistemi & Karar Verenin Ruhu (`obj_choicer`, `obj_anybt`, `obj_time_Draw_77`):**
  - Diyalog seçimleri artık **yalnızca o anda aynı odada bulunan oyuncular** arasından belirlenir; odada tek başınaysan bekleme bandı çıkmaz ve kararı doğrudan sen verirsin.
  - Kararı alan oyuncunun **aktif ruh simgesi** (`scr_mp_soul_sprite`) hem seçim imlecinde (`obj_choicer_Draw_0`) hem de üstteki karar bandında (`KARAR SENDE` / `KARAR <İSİM>'DA` ve son karar bandı) canlı gösterilir; üst karar bandı sağ üst Co-op paneliyle çakışmayacak şekilde hizalandı.
  - `CHOICE_PICK` senkronu oda kontrolüyle güçlendirildi.
- **Kişiye Özel Boyutsal Kutu (Kutu A/B) & Telefon Ayrımı (`scr_mp_step`, `obj_itemswapper`, `obj_overworldcontroller`, `obj_base_writer`):**
  - Boyutsal Kutu A (`global.flag[300..311]`), Kutu B (`global.flag[312..325]`) ve şemsiye (`global.flag[85]`) bayrakları `W_FLAG` gönderim/alım döngülerinden tamamen çıkarıldı — herkesin kendi özel kutusu ve telefonu birbirinden bağımsızdır.
  - Kutu ve telefon menüleri artık `CS_GO`, `DLG_LOCK` veya `DLG_TXT` tetiklemez; Co-op'ta kutu başlıklarında oyuncunun kendi adı (`KUTU A (<İSİM>)` / `KUTU B (<İSİM>)`) görünür ve kutu açıkken sağ üst Co-op HUD'u gizlenir.

## v3.2.0 (2026-12-31 — Undertale Connect Co-op Mimarisi & Evrensel Kayma/Dünya Yenilemesi)
- **Kalıcı Gerçek Co-op Oyuncu Nesnesi (`obj_mp_peer` — Undertale Connect Mimarisi):**
  - Co-op arkadaşları ve Test Botları artık yalnızca karakter çiziminin içinde değil, kendi derinliğine (`depth = 50000 - (y * 10 + 300)`) ve çarpışma kutusuna sahip gerçek `obj_mp_peer` nesneleri olarak çalışır.
  - Tüm NPC'ler, sütunlar, ağaçlar, lambalar, masalar ve diğer oyuncularla doğal Y-derinlik sıralaması çalışır.
  - Arkadaşlar bulmaca karolarının (`obj_iceevent*`, `obj_xoxo`, `obj_snowfloor`, `obj_floorswitch1`, `obj_rollsnow`) veya duvarların üstündeyken yarı saydam (`0.55` alfa) görünerek bulmacayı kapatmaz.
  - Durum paketine 6 yeni görsel bayrak (`inwater`, `typing`, `sliding`, `hidden`, `kitchen`, `half_alpha`) DLL uyumluluğu bozulmadan eklendi; savaşta `[!]` (`spr_exc`), sohbet yazarken `[...]` göstergesi görünür.
- **Evrensel Kayma / Buz / Bant / Buhar / Düşme Düzeltmesi (Oyunun Tamamı):**
  - **Snowdin Buz Odaları (`room_tundra6`, `room_tundra8`, `room_tundra_iceentrance`, `room_tundra_placeholder`):** Oda bazlı hatalı buz algılaması kaldırılıp **karo bazlı (`collision_rectangle`)** algılamaya geçildi — botlar yalnızca gerçek buz karosunun üstündeyken kayma pozuyla kayar, kuru karda normal yürür. Buzda duvara çarpınca kilitlenme önlendi.
  - **Snowdin Kar Temizleme (`room_tundra_snowpuzz`, `obj_snowfloor`):** Takım arkadaşları ve botlar da kar parçacıklarını temizler.
  - **Hotland Yürüyen Bantlar (`obj_conveyor_parent`, `obj_sideconveyorl`, `obj_alphysconveyor`):** Botlar yürüyen bantlarda bacak animasyonu yapmadan akıcı biçimde kayar ve geride kalmaz.
  - **Hotland Buhar Zıplama Karoları (`obj_bounceright*`), Şelale Sal/Kuş/Kaya Kayması (`obj_boardride_a`, `obj_carrybird`, `obj_waterpushrockgen`) & İglo (`obj_teleigloo`):** Tüm kayma/uçma/düşme animasyonları ve Co-op gizleme kuralları eksiksiz eklendi.
- **Dünya Etkileşimleri & Özel Skin Koruması (Undertale Connect Uyumlu):**
  - **Aynalar (`obj_mirrorreflection`) & Şelale Su Birikintileri (`obj_puddle`):** Tüm Co-op arkadaşları ve botlar aynalarda (Toriel'in evi, Yeni Ev, Gerçek Laboratuvar) ve Şelale su birikintilerinde sıfır bellek sızıntısıyla yansır.
  - **Şelale Su Dalgaları (`obj_waterripple`, `inwater`), Uzun Çimenler (`obj_tallgrass`), Sihirli Cam (`obj_magicglass*`):** Takım arkadaşları suda yürürken alt 5px kırpılır ve su dalgası çıkarır, çimenleri hışırdatır, sihirli camı yakar. 60 FPS `snd_splash` ses spam'i düzeltildi.
  - **Özel Skin Koruması:** Şelale düşen kaya (`obj_waterpushrockgen`), Undyne mızrak sahnesi (`obj_undyne1`) ve Papyrus sis silueti (`obj_papyrus8`) artık aktif özel skini sıfırlamaz.
- **Kilitlenmesiz Cerrahi Co-op Ara Sahne & Diyalog Senkronu (`CS_GO`, `DLG_LOCK`, `[T]` Sohbet):**
  - Tabela, kayıt noktası, NPC incelemesi, menü, buz kayması, yürüyen bant, buhar karosu veya `[T]` sohbeti kapatma artık asla yanlış `CS_GO` ışınlaması veya donma tetiklemez.
  - `CS_GO` yalnızca aynı odadaki gerçek otomatik ara sahnelerde senkronize eder (başka odadaki/marketteki arkadaşı zorla çekmez, `[F7]` bildirimi gösterir).
  - `DLG_LOCK` yalnızca her iki oyuncu da aynı odada diyalog/ara sahnedeyken bekletir ve hem Host hem Misafir `[ESC]` ile anında çıkabilir.

## v3.1.5 (2026-12-22 — Market Yazı Tipi, Kar Şapkası/Buz Kayması Co-op, Çoğul Ekleri & Savaşta Sohbet)
- **Market Bozuk Yazı Düzeltmesi (`obj_shop1..5_Draw_0`, `obj_time_Draw_77`):** Co-op arayüzü `fnt_small` fontunu açık bırakıyordu; marketlerde `SERT ELD+VEN`, `TARCINLI C#REK` gibi bozuk harfler çıkıyordu. Her market çizimi artık `fnt_maintext` ile başlar, Co-op arayüzü sonunda fontu geri yükler.
- **Market Çevirileri (`textdata_en`):** `Slap 'em.`, `It has abs on it.`, `Invincible longer`, `Bullets NOT included.`, `ATTACK up when worn.`, `ON SALE`, `AT/DF` vb. kalan İngilizce satırlar Türkçeleştirildi (`SLD/SVN`).
- **Kar Şapkası (`obj_snowhat`) Co-op'ta:** Kafamıza kar yığılma sahnesi artık diğer oyuncularda ve botlarda da görünür; kar patlaması her oyuncuda oynar.
- **Buz Kayması (`obj_iceevent*`) Co-op'ta:** Kayarken `CS_GO` ile arkadaşların üstüne ışınlanma engellendi; botlar buzda hızlı kayar ve bacak animasyonu oynamaz.
- **Türkçe Çoğul Ekleri:** `koyabildin → koyabildiniz`, `yaparsan → yaparsanız`, `bulursun`, `kazancın` vb. geçmiş zaman / şart / kısa fiil ekleri eklendi (yalnızca Co-op).
- **Savaşta Sohbet:** `[T]` ile savaş sırasında da sohbet edilebilir; mesajlar oyuncuların HP kartlarının yanında baloncuk olarak görünür. Yazarken savaş tuşları tetiklenmez.

## v3.1.4 (2026-12-21 — Özel Silahlar Co-op & Bot Animasyon/Senkron Desteği)
- **Tüm Özel Silahlar İçin Gerçek Co-op & Bot Saldırı Animasyonları (`Sert Eldiven`, `Bale Ayakkabıları`, `Yırtık Defter`, `Yanmış Tava`, `Boş Silah`):**
  - Artık Co-op arkadaşın veya Test Botu özel bir silah kullandığında düz bıçak kesiği (`obj_slice`) yerine o silahın **gerçek saldırı efekti** oynatılır: Sert Eldiven (`14`) yumruk kombosu (`spr_regfist` + `spr_hyperfist`), Bale Ayakkabıları (`25`) tekme (`spr_hyperfoot`), Yırtık Defter (`45`), Yanmış Tava (`47`) ve Boş Silah (`49`).
  - Tüm özel silah efektleri saldıranın **özel ruh rengiyle** uyumlu renklendirilir (Klasik Kırmızı Ruh orijinal beyaz efektini korur).
- **Co-op Silah Senkronu, Hasar Dengesi & Son Darbe Ölüm Senkronu (`obj_targetchoicefist`, `obj_shoetargettest`, `scr_mp_step`):**
  - `obj_targetchoicefist` (Sert Eldiven) ve `obj_shoetargettest` (Bale Ayakkabıları / Yırtık Defter / Yanmış Tava / Boş Silah) artık Co-op takım hasar paylaşımına, `CO-OP KOMBO` sayacına, 60 FPS `damagetimer` ölçeklemesine ve 5-alanlı `BATTLE_ACT_ATK|<hedef>|<hasar>|<ruh>|<silah>` yayınına tam uyumludur.
  - `BATTLE_ACT_ATK` alıcısındaki ruh rengi ayrıştırma hatası düzeltildi; arkadaşın son darbeyle düşmanı indirdiğinde düşman senin ekranında da anında yenilgi animasyonuna girer.
- **Çoklu Çubuk Silahlarda Test Botları & Silah Hediye Takibi (`mp_bot_wid`):**
  - Bale Ayakkabıları / Defter / Tava / Boş Silah takılıyken Test Botlarının eş zamanlı saldırı çubukları (`obj_shoetargettest_Draw_0`) artık çalışır ve `VER` ile bota verilen silahın gerçek saldırı efekti oynatılır.

## v3.1.3 (2026-12-21 — Toriel, Sans/Lambalar, Yatak, Hasar Dengesi & Türkçe Çoğul)
- **Toriel & Tüm Büyük Boss Ön-Savaş Kilitlenmesi + Erken Alarm Düzeltmesi (`obj_battler_Alarm_3`, `scr_mp_step`, `obj_torieltrigger10/11/12`):**
  - Host ve arkadaş aynı anda bir boss'un `obj_battler` geçişine girdiğinde ikisinin de `BATTLE_PREP` bekleyerek karşılıklı `1/2` ekranında kilitlenmesi (`BATTLE_PREP` / `BATTLE_START` deadlock) tamamen giderildi — artık 17 ms içinde eş zamanlı savaşa girilir.
  - Co-op beklemesi sırasında `obj_battler_Alarm_3` odadaki kalıcı olmayan tüm post-savaş alarmlarını dondurarak Toriel'in savaş öncesi erken kaçış/bitiş diyaloğu açmasını (`obj_torieltrigger12_Alarm_2`) ve benzeri boss hatalarını tamamen önler.
  - `obj_torieltrigger10` / `11` bodrum tetikleyicileri 60 FPS ve Co-op `plot` senkronuna uyumlu hâle getirildi.
- **Sans Köprü Tokalaşması & Kişi Sayısına Göre Ekstra Lambalar (`obj_darksans1`, `obj_convenientlamp_Draw_0`, `obj_mainchara_actor_Draw_0`):**
  - Sans el sıkışma sahnesinde özel skin takılıyken klasik Frisk görünmesi düzeltildi (aktif skinin eliyle tokalaşır).
  - Köprüde arkadaşlar ve botlar Sans'ın gölgesinin üstüne binmek yerine oyuncunun yanında düzenli sıralanır; `obj_mainchara_actor_Draw_0` ile derinlik sıralaması korunur.
  - **"Tam Size Göre Şekillenmiş Lambalar":** Co-op'ta oyuncu/bot sayısına göre (2–6 kişi) yan yana ekstra lamba çizilir, herkes kendi lambasının arkasına saklanır ve saklanırken isim etiketleri gizlenir.
- **Toriel Yatak Odası Uyku Matları (`obj_asrielbed`, `scr_mp_bot_ow_update`, `scr_mp_draw_peers`):**
  - Oyuncu Toriel'in yatağına uzandığında botlar ve takım arkadaşları yatağın üstüne binmek yerine halının üzerinde kendi yastıklı uyku matlarında `zZz` animasyonuyla dinlenir.
- **Co-op & Bot Eş Zamanlı Saldırı Hasar Dengelemesi (`obj_targetchoice_Step_0`, `obj_targetchoiceshoe_Step_0`, `obj_target_Draw_0`, `obj_battlecontroller_Step_0`):**
  - 2–6 gerçek oyuncu veya 1–3 bot aynı anda saldırdığında her oyuncunun tek başına tam hasar + çarpan vurup bossları tek atması engellendi; toplam takım hasarı oyuncu sayısına göre adil biçimde paylaştırılır (2 kişi toplam `x1.25`, 3 kişi `x1.40`, 4+ kişi `x1.55`).
  - Oyuncu vurduğunda takım hasar göstergesinin düşmesi hatası düzeltildi; artık toplam birikimli takım kombo hasarı (`Takim: -XX HP`) gösterilir.
- **Türkçe Co-op Çoğul Motoru Yenilemesi (`scr_mp_plural_tr`, Yalnızca Co-op'ta Aktif):**
  - Çoğul ekleri **yalnızca Co-op modunda** çalışır (Tek Oyunculu modda hiçbir metin çoğullaştırılmaz).
  - Robotik `"sizler / sizlersiniz / sizlersiz"` yerine doğal Türkçe `"siz / sizi / size / sizin / sizsiniz / sizsiz"` zamirlerine geçildi (`Frisk` → `"sizler"` korundu).
  - Sans ↔ Papyrus özel konuşmalarında (`mp_no_plural`) ve `"kardeşim"` kelimesinde oluşan hatalı `"KARDEŞLERİM / SİZ HÂLÂ"` çoğulları kaldırıldı; `"insan avlamak / insan şeklinde"` gibi tamlamalar korundu.
  - Eksik 2. tekil iyelikler (`arkanı → arkanızı`, `ruhunu → ruhunuzu`, `elini → elinizi`), emirler (`dön → dönün`, `elimi sık → elimi sıkın`, `içinden geç → içinden geçin`) ve fiil ekleri (`-acağını → -acağınızı`, `-dığını → -dığınızı`, `-ırsın/-irsin/-arsın/-ersin`) eklendi.

## v3.1.2 (2026-12-21 — Falling Animations & F8 Speed Bug Fix)
- **`[F8]` Bot Savaşı Hızlanma Hatası Düzeltmesi (`obj_time_Step_1` & `scr_mp_step`):** Test botlarıyla savaş başlatmak için kullanılan `F8` tuşunun `obj_time_Step_1` içindeki eski yüzey sıfırlama kısayoluyla çakışarak `display_reset(0, 0)` (VSync kapatma) çağırıp karakteri ve botları 2x–3x hızlandırması tamamen giderildi. Alt-Tab odak yenileme ve manuel yüzey sıfırlama (`F11` olarak taşındı) artık VSync açık (`display_reset(0, true)`) ve `room_speed = 30 * global.fps_scale` korumalı çalışır.
- **Harabeler & Tüm Oyun Düşme Animasyonları 60 FPS Düzeltmesi:**
  - Harabeler renkli anahtar çukur odaları (`obj_redswitch_1`, `obj_blueswitch_1`, `obj_greenswitch_1`) 60 FPS'te 2 kat hızlı düşme/dönme alarmları ve `vspeed` değerleri `global.fps_scale` ile ölçeklendi.
  - Hotland yürüyen bant düşme ve tavan geçişleri (`obj_conveyorpuzzle1`, `obj_conveyorsnapper`), Şelale Undyne köprü düşüşü yerçekimi (`obj_undyneencounter4` çift bölünmüş `tgrav`) ve Şelale Feribot (`obj_purpledude`) animasyonları 60 FPS'e tam uyumlu hâle getirildi.
- **Co-op Çukur / Düşme Senkronizasyonu & Test Bot Görselleri (`FALL_HOLE`, `FALL_SOLVE`, `scr_mp_bot_ow_update`, `scr_mp_draw_peers`):**
  - Harabeler çatlak zemin (`room_ruins10` `obj_holedown`) ve renkli anahtar delikleri artık Co-op'ta tüm oyuncuların ekranında anlık senkronize açılır; 10 çatlakla bulmaca çözüldüğünde tüm takımda açılır.
  - Yerel tavan düşüş bayrakları (`flag[376]`, `flag[388]`) `W_FLAG` yayınından çıkarıldı ve `phasing == 1` düşüşleri sırasında `CS_GO` ara sahne ışınlamasının tetiklenip arkadaşları tavana çekmesi engellendi.
  - Test Botları düşme animasyonlarında takılmadan oyuncuyu takip edip döner, yarı saydamlık (`image_alpha`) ve Undyne köprüsü açısına (`image_angle`) uyum sağlar; `obj_holeup` tırmanışında oyuncu gizliyken duvarlardan havada süzülmez.
- **Özel Skin Yatma & Pencere Başlığı Düzeltmeleri:** True Pacifist uyanma sahnesinde (`obj_friendc_event_Draw_0`) özel skin takılıyken klasik Frisk yerine aktif skin kullanılır; oda değişiminde pencere başlığı (`obj_screen_Other_4`) güncel `v3.1.2` sürümünü gösterir.

## v3.1.1 (2026-12-21 — Co-op Bug Fix)
- **Host Başlamadan Giriş Engeli & Bekleme Paneli:** Co-op lobisinde Host olmayan oyuncular artık Host oyunu başlatmadan kayıt slotlarına veya Ana Menü'den `Devam et / Oyuna başla` seçeneğine girip tek başına başlatamaz; şık **`HOST BEKLENİYOR...`** ekranı gösterilir ve Host oyunu açtığında tüm lobi (oda, konum ve hikâye `plot` değeriyle birlikte) anında otomatik katılır.
- **Yanlış "Yeni Oyun / Bilgilendirme" Ekranı Düzeltmesi:** Co-op oturumu sonrası Ana Menü'ye dönüldüğünde boş `Default` klasörünün gerçek Singleplayer `file0` kaydını gölgelemesi ve root `file0` yedeklemeden `MP_Slot1`'e geçiş yapılması hataları giderildi (`scr_mp_restore_sp_slot`, `obj_intromenu_Create_0`, `obj_savemanager_Draw_0`).
- **Baştan Yenilenen Eş Zamanlı Co-op Ara Sahne Motoru (`CS_GO`):**
  - Ara sahne tetikleyicilerini yok eden eski `PLOT_SYNC` oda yenilemesi kaldırıldı ve ara sahne sırasında `W_PLOT` yayınlanması bekletildi.
  - Kapı geçişi sonrası anında başlayan oda-girişi ara sahneleri (`interact: 3 → 1`, ör. Kukla odası, Papyrus/Undyne/Mettaton girişleri) artık anında algılanıp tüm takımı eş zamanlı ara sahneye alır.
  - Işınlanma ve oda içi ara sahne senkronunda kamera (`view_xview` / `view_yview`) anında karaktere hizalanarak diyalog kutusunun ekran dışında/boş görünmesi hatası tamamen giderildi.
  - `DLG_TXT` artık son satır (`halt == 2` / `halt == 4`) kapanışlarını da 15 ms içinde senkronize ederek boss/Flowey savaş geçişindeki bekleme gecikmesini kaldırdı.
- **Host-Only Kaçış (`HOST_FLEE`) & Savaş Tekrar Çekme Düzeltmesi:** Savaşta yalnızca Host `KAÇ` kullanabilir; Host kaçtığında tüm takım aynı anda kaçış animasyonuna girer (`bmenuno = 4`, `talked = 90`) ve savaş içi geç katılım bileti (`mp_act_btl_room`) temizlendiği için savaştan kaçan oyuncuların tekrar savaşa geri çekilmesi engellendi.
- **Çift Yönlü Kol/Anahtar/Bulmaca & Diyalog Hareket Kilidi (`W_PLOT`, `W_FLAG`, `ROOM_SW`, `ROOM_SW2`, `DLG_LOCK`):** Host veya arkadaş fark etmeksizin çekilen kollar, anahtarlar ve açılan dikenler/kapılar tüm takımda canlı açılır; gereksiz yerel `flag[25]` paket spamı kaldırıldı.
- **Görsel Arayüz & Otomatik Güncelleyici İyileştirmeleri:** İntro hikâyesi/başlık ekranında Co-op HUD gizlendi; üst diyalog kutusu açıkken Co-op HUD otomatik sağ alta kayar; ilk açılış Bilgilendirme menüsünde `SKİN / RUH` ile `Güncelleme [U]` çakışması giderildi; `v3.1.1` sürüm etiketiyle tüm `v3.0` / `v3.1` oyuncularına otomatik güncelleme bildirimi gider.

## v3.1 (2026-12-21)
- **Co-op Çökme Düzeltmesi (`_ep` Dizi Taşması):** `scr_mp_step` içinde `BATTLE_PREP` / `HOST_DECIDER` olay paketlerinin 4+ parametresinde oluşan `Variable Index [0,4] out of range` çökmesi giderildi (`_ep[0..7]` genişletildi).
- **Host Oyunu Başlatınca Tüm Lobinin Otomatik Katılması:** Aynı Co-op lobisindeyken Host bir kayıt slotuna veya oyuna girdiğinde (`HOST_GAME_START`), lobideki tüm takım arkadaşları hiçbir tuşa basmadan otomatik olarak Host'un odasına ve konumuna katılır.
- **Genel Co-op Metin Senkronizasyonu (`DLG_TXT` + `FLOWEY_CON`):** Flowey giriş savaşı dahil tüm boss diyalogları, ara sahneler ve aynı odadaki konuşmalarda bir oyuncu metni geçince takım arkadaşlarında da eş zamanlı ilerler (biri saldırıdayken diğeri metinde kalmaz).
- **Ana Menü Köşe Güncelleme Butonu (`Güncelleme [U]`):** Güncelleme ekranına Ana Menü sağ alt köşeden her zaman tek tıkla veya `[U]` tuşuyla erişim.
- **Otomatik Güncelleme Sonrası Ses Düzeltmesi:** `apply_update.bat` çalışma dizini oyun kök klasörüne (`cd /d "%~dp0.."`) sabitlenerek yeniden başlatma sonrası harici ses/müzik kaybı giderildi.
- **Özel Lobi Adı Yazma:** Hazır lobi isimleri kaldırıldı; lobi oluştururken dinamik klavye/kontrolcü onay tuşuyla doğrudan istediğin özel lobi adını yazabilirsin.
- **Host-Only Kaçış (`HOST_FLEE`):** Savaşta `İNSAF → KAÇ` seçeneğini artık yalnızca Host kullanabilir; Host kaçtığında odadaki tüm takım arkadaşları aynı anda savaştan kaçar.
- **Çift Yönlü Dünya İlerlemesi, Kol/Anahtar & Bulmaca Senkronizasyonu (`W_PLOT`, `W_FLAG`, `ROOM_SW`, `ROOM_SW2`):** Hangi oyuncu olursa olsun (Host veya arkadaş) bir kol/anahtar çektiğinde, kapı/diken/lazer/köprü/kaya bulmacası açtığında veya hikâye ilerlediğinde tüm takımda gerçek zamanlı olarak açılır; sonradan katılanlara Host'un tüm ilerleme durumu otomatik aktarılır.
- **Aynı Odada Diyalog Hareket Kilidi (`DLG_LOCK`):** Aynı odadaki bir oyuncu NPC/tabela/ara sahne metnini okurken diğer oyuncular metin bitene kadar bekler (`ARKADAŞIN METNİ OKUYOR... (BEKLENİYOR)`); konuşmacı ayrılırsa ~2.5 saniye içinde otomatik açılır.
- **Hotfix / Yeniden Kur (v3.1):** Otomatik Güncelleyici aynı `v3.1` sürümünde yapılan hotfix'leri de tek tıkla indirebilmek için `HOTFİX / YENİDEN KUR (v3.1)` desteği eklendi.
- **Akıllı Kurulum Yedeği (`KUR_LINUX.sh` & `KUR_WINDOWS.bat`):** Eski/bozuk `data.win.yedek` varsa kurulum otomatik olarak temiz `data.win` üzerinden yama dener ve bozuk yedeği kendisi temizler.

## v3.0 (2026-12-21)
- **GitHub Releases Tam Otomatik Güncelleyici:** Açılışta sessiz sürüm kontrolü, Ana Menü güncelleme bildirimi (`[U]`), Ayarlar → Hakkında → Güncellemeleri Kontrol Et, canlı `%` indirme, dahili `ut_xdelta_skin.dll` yamalama ve otomatik yeniden başlatma.
- **6 Kişilik Steam Co-op & Çevrimiçi Lobi Tarayıcısı:** Lobi kurma ayarları (2–6 kişi, Herkese Açık/Arkadaşlar/Özel, lobi adı) + `CEVRIMICI` lobi listesi.
- **Host Yönetim Paneli & Karar Yetkisi:** Lobide `HOST PANEL`, oyun içinde tıklanabilir **`[F10] HOST PANEL`** kutusu; *Karar Yetkisi* (*Rastgele / Sadece Host / Seçili Oyuncu*), Atma/Kick, Host Devret (`[H]`), Lobi Kilitleme, Tür Değiştirme, Herkesi Yanına Çek, Takımı İyileştir.
- **Oda Bazlı Savaş + Büyük Boss Tüm Oyuncu Zorunluluğu:** Normal düşmanlarda sadece aynı odadaki oyuncular savaşa girer (diğerleri odaya gelince otomatik katılır); Büyük Boss'larda (*Toriel, Papyrus, Undyne, Muffet, Mettaton, Asgore, Sans, Asriel, Omega Flowey*) tüm oyuncular beklenir (`[F7]` ışınlan / Host `[Z]` ile herkesi çağır).
- **Deltarune Tarzı Co-op Savaş & Akıllı HUD:** Sıralı seçim + eş zamanlı kombo saldırıları (`x1.25–x1.60`), takım içi silah/zırh/iyileştirme paylaşımı (`VER`), 1 kez canlandırma ve üst konuşma balonlarını kapatmamak için otomatik alta kayan Co-op can barları.
- **Dinamik Frisk Kuralı & Co-op Ara Sahneleri:** Takımda en az 1 kişi Frisk skini takıyorsa diyaloglar *"Frisk ve diğerleri"* der ve Asriel/Toriel sarılma & el tutma sahneleri o oyuncuyla oynanır; yoksa *"sizler"* denir. Sans Grillby's & MTT Resort yemek sahneleri tam Co-op oturma düzeni ve ekstra tabaklarla uyumlu hâle getirildi.
- **Genişletilmiş Türkçe Co-op Çoğul Motoru:** `bir gence → gençlere`, `insan → insanlar` (tamlama korumalı), `çocuk → çocuklar`, `dostum → dostlarım` ve geniş fiil/isim desteği.
- **Oyun İçi `[F5]` Skin & Ruh Stüdyosu (`SKİNLER | RUHLAR`):** Ana Menü, Co-op, Ayarlar ve oyun içi `[F5]` kısayoluyla anında skin/ruh değiştirip kaldığın odaya dönme + canlı Co-op yayını.
- **12 Co-op Başarımı + Co-op Platin:** `NORMAL | CO-OP` sekmeli başarım ekranı (toplam 37 başarım).
- **Oyun İçi Hata & Öneri Bildirimi:** Sadece kopyalayan e-posta kartı + 3 dosyaya kadar ekli doğrudan rapor/öneri gönderimi.
- **Hazır Kayıtlar & 60 FPS Optimizasyonları:** Toriel Normal & Soykırım hazır kayıtları (`plot = 24`), `room_f_battle` düzeltmesi, dikenli köprü, 5–6P menü düzeni, kontrolcü/Steam boşta tarama optimizasyonları.
- **Credits Güncellemesi:** Mercimekcik (Kodlama Yardımı), Neon & Combine Elit (Playtesters).
