<div align="center">

# ❤️ UNDERTALE: TÜRKÇE PLUS v3.1.4

**UNDERTALE (Steam v1.08) için Tam Türkçe Çeviri, 60 FPS, 6 Kişilik Steam Co-op, Skin & Ruh Stüdyosu, 37 Başarım ve Otomatik Güncelleyici içeren Açık Kaynaklı Topluluk Modu**

[![Son Sürüm](https://img.shields.io/github/v/release/HatredTR/-undertale-turkce-plus?label=Son%20S%C3%BCr%C3%BCm&color=ff8c00&style=for-the-badge)](https://github.com/HatredTR/-undertale-turkce-plus/releases/latest)
[![İndirmeler](https://img.shields.io/github/downloads/HatredTR/-undertale-turkce-plus/total?label=%C4%B0ndirme&color=2ea44f&style=for-the-badge)](https://github.com/HatredTR/-undertale-turkce-plus/releases)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Linux%20(Proton)-0078D6?style=for-the-badge)](#kurulum)
[![Lisans: MIT](https://img.shields.io/badge/Lisans-MIT-yellow?style=for-the-badge)](LICENSE)

[**⬇️ v3.1.4 İndir (Releases)**](https://github.com/HatredTR/-undertale-turkce-plus/releases/latest) · [**📖 Kurulum**](#kurulum) · [**🤝 Steam Co-op**](#steam-co-op--%C3%A7evrimi%C3%A7i-lobiler-6-ki%C5%9Fiye-kadar) · [**🎨 Skin & Ruh Stüdyosu**](#2-sekmeli-skin--ruh-st%C3%BCdyosu) · [**🔄 Otomatik Güncelleyici**](#otomatik-g%C3%BCncelleyici) · [**💻 Açık Kaynak Kodlar**](#proje-yap%C4%B1s%C4%B1-a%C3%A7%C4%B1k-kaynak)

</div>

---

> **⚖️ Önemli Yasal Not:** Bu depo Undertale'a ait hiçbir telifli oyun dosyasını (`data.win`, ses, müzik, orijinal sprite veya metin veritabanı) **içermez**. Mod yalnızca yasal **Undertale Steam v1.08** kurulumuna uygulanan `.xdelta` yaması ve tamamen açık kaynaklı C / GML / Python eklentileri olarak dağıtılır.

---

## 📸 Ekran Görüntüleri

<div align="center">

### Ana Menü
![Ana Menü](docs/screenshots/ana_menu.png)

</div>

### 🤝 Steam Co-op, Lobi, Savaş & Host Paneli
| Çok Oyunculu Lobi (Turuncu Tema) | Co-op Boss Savaşı & Özel Ruhlar |
| :---: | :---: |
| ![Çok Oyunculu Lobi](docs/screenshots/coop_lobi.png) | ![Co-op Savaş](docs/screenshots/coop_savas.png) |

| Oyun İçi Host Yönetim Paneli (`[F10]`) | Büyük Boss Co-op (Tüm Oyuncular Gerekli) |
| :---: | :---: |
| ![Host Panel](docs/screenshots/host_panel.png) | ![Büyük Boss Co-op](docs/screenshots/buyuk_boss_coop.png) |

### 🎨 Skin & Ruh Stüdyosu (`[F5]`)
| Skinler & Dahili `.xdelta` Seçici | 11 Özel Ruh (Canavar Ruhu & İnsan Ruhları) |
| :---: | :---: |
| ![Skin Stüdyosu](docs/screenshots/skin_ruh_studyosu.png) | ![Ruh Stüdyosu](docs/screenshots/ruh_studyosu.png) |

### 🏆 Başarımlar, Ayarlar, Hata/Öneri & Güncelleyici
| 37 Başarım (`NORMAL \| CO-OP`) | Gelişmiş Türkçe Ayarlar Menüsü |
| :---: | :---: |
| ![Co-op Başarımlar](docs/screenshots/basarimlar_coop.png) | ![Ayarlar Menüsü](docs/screenshots/ayarlar_menusu.png) |

| Oyun İçi Hata & Öneri Bildirimi | Hakkında & Otomatik Güncelleyici |
| :---: | :---: |
| ![Hata ve Öneri Bildirimi](docs/screenshots/hata_oneri.png) | ![Otomatik Güncelleyici](docs/screenshots/hakkimizda_guncelleyici.png) |

### 🙌 Emeği Geçenler (Credits)
| Geliştirme & Kodlama Yardımı | Playtesters Ekibi |
| :---: | :---: |
| ![Credits Ekip](docs/screenshots/credits_ekip.png) | ![Credits Playtesters](docs/screenshots/credits_playtesters.png) |

---

## ✨ Öne Çıkan Özellikler (v3.0)

### 🤝 Steam Co-op & Çevrimiçi Lobiler (6 Kişiye Kadar)
- **Steam P2P Çok Oyunculu:** Port açma, Hamachi veya harici sunucu gerekmez — Steam arkadaşlarınla davet/katıl üzerinden veya herkese açık lobilerle oyna.
- **Lobi Oluşturma & Çevrimiçi Lobi Tarayıcısı (`CEVRIMICI`):** 2–6 oyuncu limiti, *Herkese Açık / Arkadaşlar / Özel* görünürlük ve özel lobi adı.
- **Oyun İçi & Lobi Host Yönetim Paneli (`[F10]` veya tıklanabilir HUD kutusu):**
  - **Karar Yetkisi:** Diyalog ve final kararlarını *Rastgele*, *Sadece Host* veya *Seçili Oyuncu* olarak belirleme.
  - **Oyuncu Yönetimi:** Oyuncu Atma (Kick), Host Yetkisi Devretme (`[H]`), Lobi Kilitleme/Açma, Lobi Türünü Canlı Değiştirme.
  - **Takım Araçları:** Herkesi Yanına Çekme (Işınla) ve Tüm Takımı İyileştirme (Tam Can).
- **Oda Bazlı Savaş + Büyük Boss Kuralı:**
  - Normal düşmanlarda sadece aynı odadaki oyuncular savaşa girer; başka odadaki arkadaşlar o odaya geldiğinde otomatik olarak savaşa katılır.
  - **Büyük Boss'larda** (*Toriel, Papyrus, Undyne / Undying, Muffet, Mettaton, Asgore, Sans, Asriel, Omega Flowey*) lobideki **tüm oyuncular gerekli** olur (`[F7]` ile boss odasına ışınlan veya Host `[Z]` ile herkesi çağır).
- **Deltarune Tarzı Savaş & Takım Paylaşımı:** Sıralı hamle seçimi + eş zamanlı Co-op kombo saldırıları (`x1.25 / x1.40 / x1.60`), takım içi silah/zırh/iyileştirme eşyası verme (`VER`), düşen arkadaşını 1 kez canlandırma ve konuşma balonlarını kapatmayan akıllı savaş HUD'u.
- **Co-op Ara Sahneleri & Çoğul Türkçe Diyaloglar:**
  - Co-op sırasında NPC diyalogları otomatik çoğul Türkçe'ye uyarlanır (*sen → sizler, bir gence → gençlere, insan → insanlar* — tamlamaları bozmadan!).
  - **Dinamik Frisk Kuralı:** Takımda en az 1 oyuncu Frisk skini takıyorsa diyaloglar *"Frisk ve diğerleri"* der ve Asriel/Toriel sarılma + el tutma sahneleri o Frisk oyuncusuyla oynanır; kimse Frisk takmıyorsa *"sizler"* denir ve herkes kendi skiniyle görünür.
  - **Sans Grillby's & MTT Resort Yemekleri:** Takım arkadaşları birlikte yemeğe ışınlanır, bar taburelerine/masaya oturur ve Grillby herkese yemek servis eder.
- **İzole MP Kayıt Slotları:** Turuncu temalı `MP_Slot` kayıtları tekli oyun kayıtlarından tamamen ayrıdır.

### 🎨 2 Sekmeli Skin & Ruh Stüdyosu (`SKİNLER | RUHLAR`)
- **Her Yerden Erişim:** Ana Menüden (`SKİN / RUH`), Çok Oyunculu lobisinden, Ayarlardan veya **oyun ortasında `[F5]` tuşuyla** anında skin/ruh değiştirip kaldığın odaya dön!
- **Dahili `.xdelta` Skin Çıkarıcı (`ut_xdelta_skin.dll`):** Terminal veya Python gerekmeden harici `.xdelta` skin modlarını oyun içinden seçip otomatik PNG skine çevirir.
- **Özel Ruhlar:** Ters Beyaz Canavar Ruhu, 6 İnsan Ruhu, Gökkuşağı (Asriel), Gölge/Nefret, Çift Ruh ve `skins/souls/` klasöründen özel PNG kalpler.
- Co-op'ta değiştirdiğin skin ve ruh anında tüm takım arkadaşlarına senkronize edilir.

### 🏆 37 Başarım, Kontrolcü, Ses & Performans
- **37 Başarım (`NORMAL | CO-OP`):** 25 Normal başarım + *"1 Tanesi Yetmedi mi?"* ile başlayan 12 Co-op başarımı ve bağımsız Co-op Platin (*"Tek Başına Oynayamayanlar"*).
- **Dinamik Kontrolcü & Klavye Geçişi:** Gamepad dokunulduğunda tüm arayüz ve ipuçları anında kontrolcü tuşlarına, klavyeye geçildiğinde atanan klavye tuşlarına döner.
- **60 FPS + Hazır Boss Kayıtları + Performans Optimizasyonları:** Ayrı Müzik/SFX ses motoru, düzeltilmiş Toriel & tüm Boss hazır kayıtları, azaltılmış boşta CPU yükü.
- **Oyun İçi Hata & Öneri Bildirimi:** Tek tıkla e-posta kopyalama veya 3 dosyaya kadar ekran görüntüsü/kayıt dosyası ekleyip doğrudan geliştiriciye rapor/öneri gönderme.

---

## 🔄 Otomatik Güncelleyici

Mod **doğrudan bu GitHub deposunun Releases sayfasına** bağlıdır (`https://api.github.com/repos/HatredTR/-undertale-turkce-plus/releases/latest`):

1. Oyun her açıldığında arka planda yeni sürümü sessizce kontrol eder.
2. Yeni sürüm yayınlandığında Ana Menüde yanıp sönen **`[U] GÜNCELLEME VAR!`** bildirimi belirir (Ayarlar → Hakkında → **Güncellemeleri Kontrol Et** yolundan da açılabilir).
3. **Otomatik Güncelle** butonuna bastığında en yeni `.xdelta` yaması ile `.dll` dosyaları indirilir, orijinal `data.win.yedek` üzerinden güvenle yamanır ve oyun güncellenmiş sürümle yeniden başlatılır.

---

## ⬇️ Kurulum

> **Gereksinim:** Orijinal **Undertale Steam v1.08** (Windows sürümü). Linux / Steam Deck kullanıcıları Steam → Undertale → Özellikler → Uyumluluk bölümünden **Proton** etkinleştirmelidir.

1. **[Releases](https://github.com/HatredTR/-undertale-turkce-plus/releases/latest)** sayfasından **`UNDERTALE_TURKCE_PLUS_v3.1.1.zip`** dosyasını indir ve bir klasöre çıkart.
2. **Windows:** `KUR_WINDOWS.bat` dosyasına çift tıkla.
   **Linux / Steam Deck (Proton):** Terminalde `bash KUR_LINUX.sh` çalıştır.
3. Kurulum orijinal `data.win` dosyanı otomatik olarak `data.win.yedek` şeklinde yedekler, yamayı uygular ve DLL eklentilerini kopyalar.
4. İstediğin zaman `KALDIR_WINDOWS.bat` veya `bash KALDIR_LINUX.sh` ile oyunu tamamen orijinal hâline döndürebilirsin.

---

## ⌨️ Kısayollar

| Tuş | Görev |
| --- | --- |
| `[F4]` | Tam Ekran Aç / Kapat |
| `[F5]` | Oyun içi anlık **Skin & Ruh Stüdyosu** (kaldığın odaya geri döner) |
| `[F6]` / Gamepad `[START]` | Savaş sırasında Ayarlar menüsünü açar |
| `[F7]` | Co-op arkadaşının veya bekleyen Büyük Boss odasının yanına ışınlanır |
| `[F8]` | Alt+Tab sonrası ekran takılırsa grafiği yeniler |
| `[F10]` | Co-op **Host Yönetim Paneli** (tıklanabilir HUD butonuyla da açılır) |
| `[T]` | Co-op haritada / ara sahnede sohbet yazar |
| `[TAB]` / `[C]` | Skin & Ruh Stüdyosunda sekmeler arası geçiş |
| `[U]` | Ana Menüde yeni güncelleme varsa Otomatik Güncelleyiciyi açar |

---

## 💻 Proje Yapısı (Açık Kaynak)

```text
├── src/
│   ├── ut_steam_mp.c               # 32-bit Steamworks Co-op köprüsü, Çevrimiçi Lobi Tarayıcı,
│   │                               # Host Panel, Dosyalı Hata/Öneri Gönderici & GitHub Auto-Updater
│   ├── ut_xdelta_skin.c            # 32-bit dahili VCDIFF/LZMA xdelta3 motoru & PNG skin çıkarıcı
│   └── gml/                        # Mod için sıfırdan yazılmış açık kaynaklı GML betikleri:
│       ├── gml_Script_scr_mp_init.gml          # Co-op değişkenleri & DLL bağlama
│       ├── gml_Script_scr_mp_step.gml          # P2P senkronizasyon, Host Panel, Oda/Boss savaş akışı
│       ├── gml_Script_scr_mp_plural_tr.gml     # Türkçe Co-op çoğullaştırma & Dinamik Frisk motoru
│       ├── gml_Script_scr_mp_is_major_boss.gml # Büyük Boss listesi (tüm oyuncu gereksinimi)
│       ├── gml_Script_scr_has_frisk_skin.gml   # Takımda Frisk skini kontrolü
│       ├── gml_Script_scr_mp_bot_ow_update.gml # TestBot yapay zeka & takip sistemi
│       ├── gml_Script_scr_mp_draw_peers.gml    # Co-op oyuncu çizim yardımcısı
│       ├── gml_Script_scr_mp_item_heal.gml     # Eşya iyileştirme tablosu
│       ├── gml_Script_scr_mp_item_gear.gml     # Silah/zırh paylaşım tablosu
│       ├── gml_Script_scr_mp_soul_color.gml    # Özel ruh renkleri
│       ├── gml_Script_scr_mp_soul_sprite.gml   # Özel ruh sprite eşleyici
│       ├── gml_Script_scr_mp_restore_sp_slot.gml # Tekli oyun kayıt koruyucu
│       ├── gml_Script_scr_skin_init.gml        # Skin motoru başlatıcı
│       ├── gml_Script_scr_skin_apply.gml       # Canlı skin uygulama & Co-op yayını
│       ├── gml_Script_scr_skin_extract_xdelta.gml # Oyun içi xdelta skin çıkarıcı
│       ├── gml_Script_scr_soul_apply.gml       # Özel ruh uygulayıcı
│       ├── gml_Script_trophy_init.gml          # 37 Başarım (Normal + Co-op) tanımları
│       ├── gml_Script_trophy_unlock.gml        # Başarım açma & Platin mantığı
│       └── gml_Object_obj_mainchara_fake_Draw_0.gml # Overworld takım çizimi & Sans yemek oturma düzeni
├── scripts/
│   └── surum_3_0_paketle.sh        # Windows & Linux xdelta3 dağıtım ZIP paketleyici
├── tools/
│   └── xdelta_skin_cikar.py        # İsteğe bağlı harici Python xdelta skin dönüştürücü
├── docs/
│   ├── NASIL_KULLANILIR.txt        # Özel Skin & Ruh hazırlama rehberi
│   ├── MOD_DEGISIKLIKLERI.md       # Tüm 590+ mod değişiklik kaydı (UTMT özeti)
│   └── screenshots/                # Mod ekran görüntüleri
├── CHANGELOG.md                    # Sürüm değişiklik günlüğü
├── CONTRIBUTING.md                 # Katkı sağlama & derleme rehberi
└── LICENSE                         # MIT Lisansı
```

### DLL'leri Kaynaktan Derleme (32-bit Windows / Zig CC)
```bash
# ut_steam_mp.dll
zig cc -target x86-windows-gnu -shared -O2 -Wall src/ut_steam_mp.c -o ut_steam_mp.dll -lkernel32 -luser32

# ut_xdelta_skin.dll (xdelta3 + liblzma + stb_image ile)
zig cc -target x86-windows-gnu -shared -O2 src/ut_xdelta_skin.c xdelta3.obj liblzma.a -o ut_xdelta_skin.dll -lkernel32 -luser32
```

---

## 🙌 Emeği Geçenler (Credits)

- **Mod Derleme, Özel Menüler & Geliştirme:** Hatred_TR ([YouTube @HatredTr](https://www.youtube.com/@HatredTr))
- **Kodlama Yardımı:** Mercimekcik
- **Playtesters (Bug Bulma & Test Ekibi):** Neon, Combine Elit
- **60 FPS Modu:** BaqGML & BadArtAdventure
- **Kayıt Sistemi Temeli (SaveMod):** Hupik (`@Hupik`)
- **Türkçe Çeviri:** Bora Yüksel & Şenay Bozkurt
- **Orijinal Oyun:** Toby Fox & Temmie Chang

## 📬 İletişim & Destek
- **YouTube:** https://www.youtube.com/@HatredTr
- **Sorun / Öneri:** [GitHub Issues](https://github.com/HatredTR/-undertale-turkce-plus/issues) veya oyun içi **Hata / Öneri** ekranı (`4hesap677@gmail.com`)
