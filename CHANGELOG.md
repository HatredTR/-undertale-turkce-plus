# Değişiklik Günlüğü (Changelog)

## v3.1 (2026-12-21)
- **Co-op Çökme Düzeltmesi (`_ep` Dizi Taşması):** `scr_mp_step` içinde `BATTLE_PREP` / `HOST_DECIDER` olay paketlerinin 4+ parametresinde oluşan `Variable Index [0,4] out of range` çökmesi giderildi (`_ep[0..7]` genişletildi).
- **Host Oyunu Başlatınca Tüm Lobinin Otomatik Katılması:** Aynı Co-op lobisindeyken Host bir kayıt slotuna veya oyuna girdiğinde (`HOST_GAME_START`), lobideki tüm takım arkadaşları hiçbir tuşa basmadan otomatik olarak Host'un odasına ve konumuna katılır.
- **Genel Co-op Metin Senkronizasyonu (`DLG_TXT` + `FLOWEY_CON`):** Flowey giriş savaşı dahil tüm boss diyalogları, ara sahneler ve aynı odadaki konuşmalarda bir oyuncu metni geçince takım arkadaşlarında da eş zamanlı ilerler (biri saldırıdayken diğeri metinde kalmaz).
- **Ana Menü Köşe Güncelleme Butonu (`Güncelleme [U]`):** Güncelleme ekranına Ana Menü sağ alt köşeden her zaman tek tıkla veya `[U]` tuşuyla erişim.
- **Otomatik Güncelleme Sonrası Ses Düzeltmesi:** `apply_update.bat` çalışma dizini oyun kök klasörüne (`cd /d "%~dp0.."`) sabitlenerek yeniden başlatma sonrası harici ses/müzik kaybı giderildi.
- **Özel Lobi Adı Yazma:** Lobi oluştururken hazır isimlerin yanı sıra `[Z]` ile klavyeden doğrudan istediğin özel lobi adını yazabilme.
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
