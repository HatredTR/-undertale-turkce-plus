# Katkı Sağlama Rehberi (Contributing)

**UNDERTALE: TÜRKÇE PLUS** açık kaynaklı bir topluluk projesidir! Hata bildirimleri, çeviri düzeltmeleri, yeni özellik önerileri ve Pull Request'ler her zaman açıktır.

## Kurallar
1. **Telifli Dosya Yüklemeyin:** Orijinal Undertale'a ait `data.win`, `.ogg`/`.wav` ses dosyaları veya orijinal sprite sheet'ler depoya eklenmemelidir.
2. **GML Değişiklikleri:** Tüm yeni mod betikleri `src/gml/` klasöründe tutulur ve `data.win` üzerindeki değişiklikler [UndertaleModTool](https://github.com/UnderminersTeam/UndertaleModTool) ile uygulanır.
3. **C Eklentileri (32-bit Windows DLL):**
   - `src/ut_steam_mp.c` ve `src/ut_xdelta_skin.c` dosyaları Undertale'ın 32-bit Windows GameMaker motoru için `x86-windows-gnu` hedefiyle derlenir:
     ```bash
     zig cc -target x86-windows-gnu -shared -O2 -Wall src/ut_steam_mp.c -o ut_steam_mp.dll -lkernel32 -luser32
     ```

## Yeni Sürüm Yayınlama (Otomatik Güncelleyici Uyumlu)
Oyun içi **Otomatik Güncelleyici**, GitHub Releases üzerindeki en son etiketi (`releases/latest`) okur. Yeni bir sürüm (`v3.1`, `v3.2` vb.) yayınlarken Release içine mutlaka şu dosyaları ekleyin:
1. `undertale_turkce_plus_vX.Y.xdelta` (orijinal Steam v1.08 `data.win` → yeni `data.win` xdelta3 yaması)
2. `ut_steam_mp.dll`
3. `ut_xdelta_skin.dll`
4. `UNDERTALE_TURKCE_PLUS_vX.Y.zip` (sıfırdan kurulum yapacak oyuncular için tam paket)

Etiket adının `v3.1` biçiminde (önceki sürümden büyük semver) olması yeterlidir — oyundaki tüm kullanıcılar açılışta otomatik güncelleme bildirimini anında alır!
