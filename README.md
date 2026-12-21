# UNDERTALE: TÜRKÇE PLUS v3.0

[![Release](https://img.shields.io/github/v/release/HatredTR/-undertale-turkce-plus?label=S%C3%BCr%C3%BCm&color=brightgreen)](https://github.com/HatredTR/-undertale-turkce-plus/releases/latest)
[![Platform](https://img.shields.io/badge/Platform-Windows%20%7C%20Linux%20(Proton)-blue)](#kurulum)
[![License: MIT](https://img.shields.io/badge/Lisans-MIT-yellow.svg)](LICENSE)

**UNDERTALE Steam v1.08** için geliştirilmiş; **Tam Türkçe Çeviri**, **60 FPS**, **6 Kişilik Steam Co-op + Çevrimiçi Lobi Tarayıcısı**, **Host Yönetim Paneli**, **2 Sekmeli Skin & Ruh Stüdyosu**, **37 Başarım (Normal + Co-op)**, **Kontrolcü Desteği**, **Oyun İçi Hata/Öneri Bildirimi** ve **Tam Otomatik Güncelleyici** içeren açık kaynaklı topluluk modudur.

> **Önemli Yasal Not:** Bu depo Undertale'a ait hiçbir telifli oyun dosyasını (`data.win`, ses, müzik, orijinal sprite) **içermez**. Mod yalnızca orijinal Steam v1.08 kurulumuna uygulanan `.xdelta` yaması ve açık kaynaklı C/Python yardımcı eklentileri olarak dağıtılır.

---

## Öne Çıkan Özellikler (v3.0)

### Steam Co-op & Çevrimiçi Lobiler (6 Kişiye Kadar)
- **Steam P2P Co-op:** Port açma veya harici sunucu gerekmez; Steam arkadaşlarınla veya herkese açık lobilerle oyna.
- **Lobi Ayarları & Çevrimiçi Tarayıcı (`CEVRIMICI`):** 2–6 oyuncu limiti, *Herkese Açık / Arkadaşlar / Özel* görünürlük ve lobi adı seçimi.
- **Host Yönetim Paneli:** Lobide **`HOST PANEL`**, oyun içinde **`[F10]`** ile:
  - Oyuncu Atma (Kick) & Host Yetkisini Devretme (`[H]`)
  - Lobi Kilitleme/Açma & Lobi Türünü Canlı Değiştirme
  - Herkesi Yanına Çekme (Işınla) & Tüm Takımı İyileştirme (Tam Can)
- **Deltarune Tarzı Savaş Sistemi:** Sıralı hamle seçimi + eş zamanlı Co-op kombo saldırıları (`x1.25 / x1.40 / x1.60`), takım içi eşya/silah/zırh/iyileştirme paylaşımı (`VER`) ve düşen arkadaşını 1 kez canlandırma.
- **İzole MP Kayıt Slotları:** Turuncu temalı `MP_Slot1..3+` kayıtları tekli oyun kayıtlarından tamamen ayrıdır.

### 2 Sekmeli Skin & Ruh Stüdyosu (`SKİNLER | RUHLAR`)
- **Ana Menüden (`SKİN / RUH`)**, **Çok Oyunculu ekranından** ve **Ayarlardan** tek tıkla açılır (`[TAB]` / `[C]` veya fare tıklamasıyla sekmeler arası geçiş).
- **Oyun İçi `.xdelta` Skin İçe Aktarıcı (`ut_xdelta_skin.dll`):** Terminal veya Python gerektirmeden harici `.xdelta` skin modlarını otomatik PNG skine çevirip uygular.
- **Özel Ruhlar:** Ters Beyaz Canavar Ruhu, 6 İnsan Ruhu, Gökkuşağı (Asriel), Gölge/Nefret, Çift Ruh ve `skins/souls/` klasöründen özel PNG kalpler (mekanik savaş ruh renkleri korunur).
- Co-op'ta arkadaşların senin özel skinini ve ruhunu canlı görür!

### Başarımlar, Kontrolcü, Ses & Performans
- **37 Başarım (`NORMAL | CO-OP`):** 25 Normal başarım + *"1 Tanesi Yetmedi mi?"* ile başlayan 12 Co-op başarımı ve bağımsız Co-op Platin başarımı (*"Tek Başına Oynayamayanlar"*).
- **Dinamik Kontrolcü & Klavye Geçişi:** Gamepad bağlandığında/dokunulduğunda tüm metinler ve ipuçları anında kontrolcü tuşlarına, klavyeye geçince atanan klavye tuşlarına döner.
- **60 FPS + Optimizasyonlar:** Papyrus/Sans/savaş 60 FPS uyumu, ayrı Müzik/SFX ses motoru, azaltılmış boşta tarama yükü.
- **Oyun İçi Hata & Öneri Bildirimi:** Ana Menü (`Hata / Öneri`) ve Ayarlar → Hakkında'dan tek tıkla e-posta kopyalama veya ekran görüntüsü/kayıt dosyası ekleyerek doğrudan geliştiriciye rapor/öneri gönderme.
- **Tam Otomatik Güncelleyici:** Açılışta GitHub Releases'ı sessizce kontrol eder; yeni sürüm çıktığında tek tıkla indirir, `data.win.yedek` üzerinden yamalar ve oyunu güncellenmiş sürümle yeniden başlatır.

---

## Kurulum

> **Gereksinim:** Orijinal **Undertale Steam v1.08** (Windows sürümü; Linux / Steam Deck kullanıcıları Steam → Undertale → Özellikler → Uyumluluk kısmından **Proton** açmalıdır).

1. **[Releases](https://github.com/HatredTR/-undertale-turkce-plus/releases/latest)** sayfasından en son **`UNDERTALE_TURKCE_PLUS_v3.0.zip`** dosyasını indir ve bir klasöre çıkart.
2. **Windows:** `KUR_WINDOWS.bat` dosyasına çift tıkla.
   **Linux / Steam Deck (Proton):** Terminalde `bash KUR_LINUX.sh` çalıştır.
3. Kurulum orijinal `data.win` dosyanı otomatik `data.win.yedek` olarak yedekler, yamayı uygular ve DLL eklentilerini kurar.
4. Modu kaldırmak için `KALDIR_WINDOWS.bat` veya `bash KALDIR_LINUX.sh` çalıştırabilirsin.

---

## Kısayollar

| Tuş | Görev |
| --- | --- |
| `[F6]` / Kontrolcü `[START]` | Savaş sırasında Ayarlar menüsünü açar |
| `[F10]` | Co-op Host Yönetim Paneli (sadece Host) |
| `[T]` | Co-op haritada / ara sahnede sohbet yazar |
| `[F7]` | Co-op arkadaşının yanına ışınlanır |
| `[F8]` | Alt+Tab sonrası ekran takılırsa grafiği yeniler |
| `[TAB]` / `[C]` | Skin & Ruh Stüdyosunda sekmeler arası geçiş |
| `[U]` | Ana Menüde yeni güncelleme varsa Güncelleyiciyi açar |

---

## Proje Yapısı (Açık Kaynak)

```text
src/
  ut_steam_mp.c        # Steamworks Co-op köprüsü, Lobi Tarayıcı, Host Panel,
                       # Dosyalı Hata/Öneri Gönderici & GitHub Otomatik Güncelleyici
  ut_xdelta_skin.c     # 32-bit dahili VCDIFF/LZMA xdelta3 motoru & PNG skin çıkarıcı
scripts/
  surum_3_0_paketle.sh # Windows & Linux xdelta3 dağıtım ZIP paketleme betiği
tools/
  xdelta_skin_cikar.py # İsteğe bağlı harici Python xdelta skin dönüştürücü
docs/
  NASIL_KULLANILIR.txt # Özel Skin & Ruh hazırlama rehberi
```

### DLL'leri Kaynaktan Derleme (32-bit Windows / Zig CC)
```bash
# ut_steam_mp.dll
zig cc -target x86-windows-gnu -shared -O2 -Wall src/ut_steam_mp.c -o ut_steam_mp.dll -lkernel32 -luser32

# ut_xdelta_skin.dll (xdelta3 + liblzma + stb_image ile)
zig cc -target x86-windows-gnu -shared -O2 src/ut_xdelta_skin.c xdelta3.obj liblzma.a -o ut_xdelta_skin.dll -lkernel32 -luser32
```

---

## Emeği Geçenler (Credits)

- **Mod Derleme, Özel Menüler & Geliştirme:** Hatred_TR ([YouTube @HatredTr](https://www.youtube.com/@HatredTr))
- **Kodlama Yardımı:** Mercimekcik
- **Playtesters (Bug Bulma & Test Ekibi):** Neon, Combine Elit
- **60 FPS Modu:** BaqGML & BadArtAdventure
- **Kayıt Sistemi Temeli (SaveMod):** Hupik (`@Hupik`)
- **Türkçe Çeviri:** Bora Yüksel & Şenay Bozkurt
- **Orijinal Oyun:** Toby Fox & Temmie Chang

## İletişim
- **YouTube:** https://www.youtube.com/@HatredTr
- **E-posta:** `4hesap677@gmail.com` (veya oyun içi **Hata / Öneri** ekranı)
