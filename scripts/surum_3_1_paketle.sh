#!/usr/bin/env bash
set -euo pipefail
cd /home/hatred/ut_port

MOD_SURUM="v3.1"
PATCH_SRC="/home/hatred/ut_port/undertale_turkce_plus_v3.1.xdelta"
OUT_DIR="/home/hatred/ut_port/UNDERTALE_TURKCE_PLUS_v3.1"
ZIP_OUT="/home/hatred/ut_port/UNDERTALE_TURKCE_PLUS_v3.1.zip"
DLL_SRC="/home/hatred/ut_port/skin_araclari/ut_xdelta_skin.dll"
MP_DLL_SRC="/home/hatred/ut_port/skin_araclari/ut_steam_mp.dll"
XD_EXE_SRC="/home/hatred/ut_port/UNDERTALE_TURKCE_PLUS_v1.5/dosyalar/xdelta3.exe"
GUIDE_SRC="/home/hatred/.steam/debian-installation/steamapps/common/Undertale/skins/NASIL_KULLANILIR.txt"

# 1) xdelta3 uret ve birebir MD5 dogrula
xdelta3 -e -9 -f -s /home/hatred/ut_port/temiz_v108.win /home/hatred/ut_port/v108_savecontrol_60fps_tr.win "$PATCH_SRC"
TMP_TEST="$(mktemp /tmp/_ut_v30_test.XXXXXX.win)"
trap 'rm -f "$TMP_TEST"' EXIT
xdelta3 -d -f -s /home/hatred/ut_port/temiz_v108.win "$PATCH_SRC" "$TMP_TEST"
H1=$(md5sum /home/hatred/ut_port/v108_savecontrol_60fps_tr.win | awk '{print $1}')
H2=$(md5sum "$TMP_TEST" | awk '{print $1}')
if [ "$H1" != "$H2" ]; then
    echo "HATA: xdelta MD5 dogrulamasi basarisiz ($H1 != $H2)!"
    exit 1
fi
echo "OK: xdelta3 dogrulandi (MD5: $H1)"

# 2) Dagitim klasorunu olustur
rm -rf "$OUT_DIR" "$ZIP_OUT"
mkdir -p "$OUT_DIR/dosyalar"
cp -av "$PATCH_SRC" "$OUT_DIR/dosyalar/undertale_turkce_plus_v3.1.xdelta"
cp -av "$DLL_SRC" "$OUT_DIR/dosyalar/ut_xdelta_skin.dll"
cp -av "$MP_DLL_SRC" "$OUT_DIR/dosyalar/ut_steam_mp.dll"
cp -av "$XD_EXE_SRC" "$OUT_DIR/dosyalar/xdelta3.exe"
cp -av "$GUIDE_SRC" "$OUT_DIR/dosyalar/NASIL_KULLANILIR.txt"

# 3) KUR_WINDOWS.bat
cat << 'BAT_EOF' > "$OUT_DIR/KUR_WINDOWS.bat"
@echo off
setlocal EnableExtensions
chcp 65001 >nul 2>&1
title UNDERTALE: TURKCE PLUS v3.1 - Kurulum (Windows)

set "BASE_DIR=%~dp0"
set "PATCH_FILE=%BASE_DIR%dosyalar\undertale_turkce_plus_v3.1.xdelta"
set "DLL_FILE=%BASE_DIR%dosyalar\ut_xdelta_skin.dll"
set "MP_DLL_FILE=%BASE_DIR%dosyalar\ut_steam_mp.dll"
set "GUIDE_FILE=%BASE_DIR%dosyalar\NASIL_KULLANILIR.txt"
set "XD_EXE=%BASE_DIR%dosyalar\xdelta3.exe"

echo ========================================================
echo      UNDERTALE: TURKCE PLUS v3.1 - KURULUM ARACI
echo ========================================================
echo.

if exist "%PATCH_FILE%" goto HAVE_PATCH
echo [HATA] Yama dosyasi bulunamadi:
echo "%PATCH_FILE%"
echo Lutfen ZIP arsivinin tamamini bir klasore cikartip tekrar dene.
echo.
pause
exit /b 1

:HAVE_PATCH
if exist "%XD_EXE%" goto HAVE_XD
if exist "%BASE_DIR%xdelta3.exe" set "XD_EXE=%BASE_DIR%xdelta3.exe"
if exist "%XD_EXE%" goto HAVE_XD
where xdelta3.exe >nul 2>&1
if not errorlevel 1 set "XD_EXE=xdelta3.exe"
if "%XD_EXE%"=="xdelta3.exe" goto HAVE_XD

echo [BILGI] xdelta3.exe bulunamadi, otomatik indiriliyor...
if not exist "%BASE_DIR%dosyalar" mkdir "%BASE_DIR%dosyalar"
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri 'https://github.com/jmacd/xdelta-gpl/releases/download/v3.1.0/xdelta3-3.1.0-x86_64.exe.zip' -OutFile ($env:TEMP + '\xd3_ut.zip'); Expand-Archive -Force ($env:TEMP + '\xd3_ut.zip') ($env:TEMP + '\xd3_ut'); $exe = Get-ChildItem ($env:TEMP + '\xd3_ut') -Filter '*.exe' -Recurse | Select-Object -First 1; Copy-Item $exe.FullName ($env:BASE_DIR + 'dosyalar\xdelta3.exe') -Force; Remove-Item ($env:TEMP + '\xd3_ut.zip'),($env:TEMP + '\xd3_ut') -Recurse -Force } catch { exit 1 }"
if errorlevel 1 goto XD_FAIL
set "XD_EXE=%BASE_DIR%dosyalar\xdelta3.exe"
if not exist "%XD_EXE%" goto XD_FAIL
echo [OK] xdelta3.exe indirildi.
echo.
goto HAVE_XD

:XD_FAIL
echo [HATA] xdelta3.exe indirilemedi. Internet baglantini kontrol et.
echo.
pause
exit /b 1

:HAVE_XD
set "GAME_DIR="
if exist "%BASE_DIR%data.win" set "GAME_DIR=%BASE_DIR:~0,-1%"
if defined GAME_DIR goto DO_PATCH

set "STEAM_ROOT="
for /f "tokens=2*" %%A in ('reg query "HKCU\Software\Valve\Steam" /v SteamPath 2^>nul') do set "STEAM_ROOT=%%B"
if defined STEAM_ROOT set "STEAM_ROOT=%STEAM_ROOT:/=\%"
if defined STEAM_ROOT if exist "%STEAM_ROOT%\steamapps\common\Undertale\data.win" set "GAME_DIR=%STEAM_ROOT%\steamapps\common\Undertale"
if defined GAME_DIR goto DO_PATCH

for %%D in (C D E F G H I J K) do call :CHECK_DRIVE %%D
if defined GAME_DIR goto DO_PATCH
goto CHECK_DIR

:CHECK_DRIVE
if defined GAME_DIR goto :eof
if not defined GAME_DIR if exist "%1:\Program Files (x86)\Steam\steamapps\common\Undertale\data.win" set "GAME_DIR=%1:\Program Files (x86)\Steam\steamapps\common\Undertale"
if not defined GAME_DIR if exist "%1:\Program Files\Steam\steamapps\common\Undertale\data.win" set "GAME_DIR=%1:\Program Files\Steam\steamapps\common\Undertale"
if not defined GAME_DIR if exist "%1:\Steam\steamapps\common\Undertale\data.win" set "GAME_DIR=%1:\Steam\steamapps\common\Undertale"
if not defined GAME_DIR if exist "%1:\SteamLibrary\steamapps\common\Undertale\data.win" set "GAME_DIR=%1:\SteamLibrary\steamapps\common\Undertale"
if not defined GAME_DIR if exist "%1:\Games\SteamLibrary\steamapps\common\Undertale\data.win" set "GAME_DIR=%1:\Games\SteamLibrary\steamapps\common\Undertale"
if not defined GAME_DIR if exist "%1:\Oyunlar\SteamLibrary\steamapps\common\Undertale\data.win" set "GAME_DIR=%1:\Oyunlar\SteamLibrary\steamapps\common\Undertale"
goto :eof

:CHECK_DIR
if defined GAME_DIR goto DO_PATCH
echo Undertale klasoru otomatik bulunamadi.
echo Lutfen Undertale klasorunu (veya data.win dosyasini) bu pencereye
echo surukleyip birak ve ENTER tusuna bas:
echo.
set "USER_IN="
set /p "USER_IN=> "
if not defined USER_IN goto CHECK_DIR
set "USER_IN=%USER_IN:"=%"
if "%USER_IN:~-1%"=="\" set "USER_IN=%USER_IN:~0,-1%"
if /i "%USER_IN:~-8%"=="data.win" call :STRIP_FILE "%USER_IN%"
if exist "%USER_IN%\data.win" set "GAME_DIR=%USER_IN%"
if defined GAME_DIR goto DO_PATCH
echo.
echo [HATA] Bu konumda data.win bulunamadi: "%USER_IN%"
echo.
goto CHECK_DIR

:STRIP_FILE
set "USER_IN=%~dp1"
if "%USER_IN:~-1%"=="\" set "USER_IN=%USER_IN:~0,-1%"
goto :eof

:DO_PATCH
echo [OK] Oyun klasoru: "%GAME_DIR%"
echo.

set "PATCHED=0"
if exist "%GAME_DIR%\data.win.yedek" (
    echo [1/3] Mevcut yedek deneniyor ^(data.win.yedek^)...
    echo [2/3] UNDERTALE: TURKCE PLUS v3.1 yamasi uygulaniyor...
    "%XD_EXE%" -d -f -s "%GAME_DIR%\data.win.yedek" "%PATCH_FILE%" "%GAME_DIR%\data.win.tmp" >nul 2>&1
    if not errorlevel 1 set "PATCHED=1"
)

if "%PATCHED%"=="1" goto PATCH_OK

if exist "%GAME_DIR%\data.win.yedek" echo [BILGI] Mevcut data.win.yedek uyumsuz, guncel data.win uzerinden deneniyor...
if not exist "%GAME_DIR%\data.win.yedek" echo [1/3] Orijinal data.win uzerinden yama deneniyor...
echo [2/3] UNDERTALE: TURKCE PLUS v3.1 yamasi uygulaniyor...
"%XD_EXE%" -d -f -s "%GAME_DIR%\data.win" "%PATCH_FILE%" "%GAME_DIR%\data.win.tmp"
if not errorlevel 1 (
    copy /y "%GAME_DIR%\data.win" "%GAME_DIR%\data.win.yedek" >nul
    goto PATCH_OK
)

if exist "%GAME_DIR%\data.win.tmp" del /f /q "%GAME_DIR%\data.win.tmp"
if exist "%GAME_DIR%\data.win.yedek" del /f /q "%GAME_DIR%\data.win.yedek"
echo.
echo [HATA] Yama uygulanamadi! ^(Bozuk yedek temizlendi^)
echo Sebep: data.win dosyan temiz Steam v1.08 surumu degil ^(eski mod/yama kalmis olabilir^).
echo Cozum: Steam'de Undertale'a sag tikla -^> Ozellikler -^> Yuklu Dosyalar
echo        -^> "Oyun dosyalarinin butunlugunu dogrula" yap, sonra KUR_WINDOWS.bat'i tekrar calistir.
echo.
pause
exit /b 1

:PATCH_OK
move /y "%GAME_DIR%\data.win.tmp" "%GAME_DIR%\data.win" >nul

echo [3/3] Ozel Skin / XDelta ve Steam Co-op eklentileri kuruluyor...
if exist "%DLL_FILE%" copy /y "%DLL_FILE%" "%GAME_DIR%\ut_xdelta_skin.dll" >nul
if exist "%MP_DLL_FILE%" copy /y "%MP_DLL_FILE%" "%GAME_DIR%\ut_steam_mp.dll" >nul
echo 391540>"%GAME_DIR%\steam_appid.txt"
if not exist "%GAME_DIR%\skins" mkdir "%GAME_DIR%\skins"
if not exist "%GAME_DIR%\skins\souls" mkdir "%GAME_DIR%\skins\souls"
if not exist "%GAME_DIR%\skins\base" mkdir "%GAME_DIR%\skins\base"
if exist "%GUIDE_FILE%" copy /y "%GUIDE_FILE%" "%GAME_DIR%\skins\NASIL_KULLANILIR.txt" >nul

echo.
echo ========================================================
echo   KURULUM BASARIYLA TAMAMLANDI! (v3.1)
echo   Artik Undertale'i Steam'den baslatabilirsin.
echo.
echo   Ipuclari:
echo   - Ana Menu / Co-op -^> SKIN / RUH: 2 sekmeli Skin & Ruh Studyosu!
echo   - Co-op Host Paneli: Lobide HOST PANEL, oyun icinde [F10]!
echo   - Savas icinde [F6] ^(Kontrolcu: [START]^) ile Ayarlari acabilirsin.
echo   - Ekran takilirsa [F8] ile yenileyebilirsin.
echo   - Modu kaldirmak icin KALDIR_WINDOWS.bat calistir.
echo ========================================================
echo.
pause
exit /b 0
BAT_EOF

# 4) KALDIR_WINDOWS.bat
cat << 'BAT_EOF' > "$OUT_DIR/KALDIR_WINDOWS.bat"
@echo off
setlocal EnableExtensions
chcp 65001 >nul 2>&1
title UNDERTALE: TURKCE PLUS v3.1 - Kaldir (Windows)

set "BASE_DIR=%~dp0"
set "GAME_DIR="

if exist "%BASE_DIR%data.win.yedek" set "GAME_DIR=%BASE_DIR:~0,-1%"
if defined GAME_DIR goto DO_UNINSTALL

set "STEAM_ROOT="
for /f "tokens=2*" %%A in ('reg query "HKCU\Software\Valve\Steam" /v SteamPath 2^>nul') do set "STEAM_ROOT=%%B"
if defined STEAM_ROOT set "STEAM_ROOT=%STEAM_ROOT:/=\%"
if defined STEAM_ROOT if exist "%STEAM_ROOT%\steamapps\common\Undertale\data.win.yedek" set "GAME_DIR=%STEAM_ROOT%\steamapps\common\Undertale"
if defined GAME_DIR goto DO_UNINSTALL

for %%D in (C D E F G H I J K) do call :CHECK_UDRIVE %%D
if defined GAME_DIR goto DO_UNINSTALL
goto ASK_U

:CHECK_UDRIVE
if defined GAME_DIR goto :eof
if not defined GAME_DIR if exist "%1:\Program Files (x86)\Steam\steamapps\common\Undertale\data.win.yedek" set "GAME_DIR=%1:\Program Files (x86)\Steam\steamapps\common\Undertale"
if not defined GAME_DIR if exist "%1:\Program Files\Steam\steamapps\common\Undertale\data.win.yedek" set "GAME_DIR=%1:\Program Files\Steam\steamapps\common\Undertale"
if not defined GAME_DIR if exist "%1:\Steam\steamapps\common\Undertale\data.win.yedek" set "GAME_DIR=%1:\Steam\steamapps\common\Undertale"
if not defined GAME_DIR if exist "%1:\SteamLibrary\steamapps\common\Undertale\data.win.yedek" set "GAME_DIR=%1:\SteamLibrary\steamapps\common\Undertale"
goto :eof

:ASK_U
if defined GAME_DIR goto DO_UNINSTALL
echo Yedek dosyasi otomatik bulunamadi.
echo Undertale klasorunu buraya surukleyip ENTER bas:
echo.
set "USER_IN="
set /p "USER_IN=> "
if not defined USER_IN goto ASK_U
set "USER_IN=%USER_IN:"=%"
if "%USER_IN:~-1%"=="\" set "USER_IN=%USER_IN:~0,-1%"
if exist "%USER_IN%\data.win.yedek" set "GAME_DIR=%USER_IN%"
if defined GAME_DIR goto DO_UNINSTALL
echo [HATA] Bu klasorde data.win.yedek yok: "%USER_IN%"
echo.
pause
exit /b 1

:DO_UNINSTALL
move /y "%GAME_DIR%\data.win.yedek" "%GAME_DIR%\data.win" >nul
if exist "%GAME_DIR%\ut_xdelta_skin.dll" del /f /q "%GAME_DIR%\ut_xdelta_skin.dll"
if exist "%GAME_DIR%\ut_steam_mp.dll" del /f /q "%GAME_DIR%\ut_steam_mp.dll"
if exist "%GAME_DIR%\steam_appid.txt" del /f /q "%GAME_DIR%\steam_appid.txt"
echo.
echo [OK] Orijinal Undertale data.win geri yuklendi!
echo ^(skins klasorundeki kendi skinlerin korunmustur.^)
echo.
pause
exit /b 0
BAT_EOF

# 5) KUR_LINUX.sh
cat << 'LINUX_EOF' > "$OUT_DIR/KUR_LINUX.sh"
#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
PATCH_FILE="$BASE_DIR/dosyalar/undertale_turkce_plus_v3.1.xdelta"
DLL_FILE="$BASE_DIR/dosyalar/ut_xdelta_skin.dll"
MP_DLL_FILE="$BASE_DIR/dosyalar/ut_steam_mp.dll"
GUIDE_FILE="$BASE_DIR/dosyalar/NASIL_KULLANILIR.txt"

pause_exit() {
    echo ""
    read -r -p "Kapatmak icin ENTER tusuna bas..." _ || true
    exit "${1:-0}"
}

echo "========================================================"
echo "     UNDERTALE: TURKCE PLUS v3.1 - KURULUM (LINUX)"
echo "========================================================"
echo ""

if [ ! -f "$PATCH_FILE" ]; then
    echo "[HATA] Yama dosyasi bulunamadi: $PATCH_FILE"
    echo "Arsivin tamamini klasore cikartip tekrar dene."
    pause_exit 1
fi

if ! command -v xdelta3 >/dev/null 2>&1; then
    echo "[BILGI] xdelta3 kurulu degil. Otomatik yukleniyor (sifren istenebilir)..."
    if command -v apt-get >/dev/null 2>&1; then
        sudo apt-get update && sudo apt-get install -y xdelta3
    elif command -v pacman >/dev/null 2>&1; then
        sudo pacman -Sy --noconfirm xdelta3
    elif command -v dnf >/dev/null 2>&1; then
        sudo dnf install -y xdelta3
    elif command -v zypper >/dev/null 2>&1; then
        sudo zypper install -y xdelta3
    elif command -v apk >/dev/null 2>&1; then
        sudo apk add xdelta3
    elif command -v xbps-install >/dev/null 2>&1; then
        sudo xbps-install -Sy xdelta3
    else
        echo "[HATA] Paket yoneticisi taninamadi. Lutfen 'xdelta3' paketini kurup tekrar dene."
        pause_exit 1
    fi
fi

if ! command -v xdelta3 >/dev/null 2>&1; then
    echo "[HATA] xdelta3 kurulumu tamamlanamadi."
    pause_exit 1
fi
echo "[OK] xdelta3 hazir."

GAME_DIR=""
CANDIDATES=(
    "$BASE_DIR"
    "$HOME/.steam/debian-installation/steamapps/common/Undertale"
    "$HOME/.local/share/Steam/steamapps/common/Undertale"
    "$HOME/.steam/steam/steamapps/common/Undertale"
    "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/common/Undertale"
)

for vdf in \
    "$HOME/.steam/debian-installation/steamapps/libraryfolders.vdf" \
    "$HOME/.local/share/Steam/steamapps/libraryfolders.vdf" \
    "$HOME/.steam/steam/steamapps/libraryfolders.vdf" \
    "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/libraryfolders.vdf"
do
    if [ -f "$vdf" ]; then
        while IFS= read -r libpath; do
            [ -n "$libpath" ] && CANDIDATES+=("$libpath/steamapps/common/Undertale")
        done < <(grep -oE '"path"[[:space:]]+"[^"]+"' "$vdf" 2>/dev/null | cut -d'"' -f4 || true)
    fi
done

for d in "${CANDIDATES[@]}"; do
    if [ -f "$d/data.win" ]; then
        GAME_DIR="$d"
        break
    fi
done

while [ -z "$GAME_DIR" ]; do
    echo ""
    echo "Undertale (data.win) otomatik bulunamadi."
    echo "NOT: Linux'ta Steam -> Undertale -> Ozellikler -> Uyumluluk -> PROTON acik olmalidir!"
    echo "Undertale klasorunun yolunu yapistir veya terminale surukleyip ENTER bas:"
    read -r -p "> " USER_IN
    USER_IN="${USER_IN%\' }"
    USER_IN="${USER_IN#\'}"
    USER_IN="${USER_IN%\'}"
    USER_IN="${USER_IN#\"}"
    USER_IN="${USER_IN%\"}"
    USER_IN="${USER_IN#file://}"
    USER_IN="${USER_IN%/}"
    if [[ "$USER_IN" == */data.win ]]; then
        USER_IN="$(dirname "$USER_IN")"
    fi
    if [ -f "$USER_IN/data.win" ]; then
        GAME_DIR="$USER_IN"
    elif [ -f "$USER_IN/assets/game.unx" ] || [ -f "$USER_IN/game.unx" ]; then
        echo ""
        echo "[UYARI] Bu konumda Undertale'in yerel Linux surumu (game.unx) var."
        echo "Bu mod Steam Windows v1.08 (PROTON) surumu icindir."
        echo "Steam -> Undertale -> Ozellikler -> Uyumluluk -> Proton secip guncelledikten sonra tekrar calistir."
        pause_exit 1
    else
        echo "[HATA] Bu konumda data.win bulunamadi: $USER_IN"
    fi
done

echo "[OK] Oyun klasoru: $GAME_DIR"
echo ""

PATCHED=0
if [ -f "$GAME_DIR/data.win.yedek" ]; then
    echo "[1/3] Mevcut yedek deneniyor (data.win.yedek)..."
    echo "[2/3] UNDERTALE: TURKCE PLUS v3.1 yamasi uygulaniyor..."
    if xdelta3 -d -f -s "$GAME_DIR/data.win.yedek" "$PATCH_FILE" "$GAME_DIR/data.win.tmp" 2>/dev/null; then
        PATCHED=1
    else
        echo "[BILGI] Mevcut data.win.yedek uyumsuz, guncel data.win uzerinden deneniyor..."
    fi
else
    echo "[1/3] Orijinal data.win uzerinden yama hazirlaniyor..."
    echo "[2/3] UNDERTALE: TURKCE PLUS v3.1 yamasi uygulaniyor..."
fi

if [ "$PATCHED" -eq 0 ]; then
    if xdelta3 -d -f -s "$GAME_DIR/data.win" "$PATCH_FILE" "$GAME_DIR/data.win.tmp"; then
        cp -f "$GAME_DIR/data.win" "$GAME_DIR/data.win.yedek"
        PATCHED=1
    fi
fi

if [ "$PATCHED" -eq 0 ]; then
    rm -f "$GAME_DIR/data.win.tmp" "$GAME_DIR/data.win.yedek"
    CUR_MD5="$(md5sum "$GAME_DIR/data.win" 2>/dev/null | awk '{print $1}' || echo bilinmiyor)"
    echo ""
    echo "[HATA] Yama uygulanamadi! (Bozuk data.win.yedek otomatik temizlendi)"
    echo "Mevcut data.win MD5 : $CUR_MD5"
    echo "Beklenen v1.08 MD5  : 5903fc5cb042a728d4ad8ee9e949c6eb"
    echo "Sebep: data.win dosyan temiz Steam Windows v1.08 surumu degil (eski mod kalmis olabilir)."
    echo "Cozum: Steam'de Undertale -> Ozellikler -> Uyumluluk -> Proton secili olsun,"
    echo "       ardindan Yuklu Dosyalar -> 'Oyun dosyalarinin butunlugunu dogrula' yapip"
    echo "       ./KUR_LINUX.sh dosyasini tekrar calistir."
    pause_exit 1
fi

mv -f "$GAME_DIR/data.win.tmp" "$GAME_DIR/data.win"

echo "[3/3] Ozel Skin / XDelta ve Steam Co-op eklentileri kuruluyor..."
if [ -f "$DLL_FILE" ]; then
    cp -f "$DLL_FILE" "$GAME_DIR/ut_xdelta_skin.dll"
    chmod +x "$GAME_DIR/ut_xdelta_skin.dll"
fi
if [ -f "$MP_DLL_FILE" ]; then
    cp -f "$MP_DLL_FILE" "$GAME_DIR/ut_steam_mp.dll"
    chmod +x "$GAME_DIR/ut_steam_mp.dll"
fi
printf "391540\n" > "$GAME_DIR/steam_appid.txt"
mkdir -p "$GAME_DIR/skins/souls" "$GAME_DIR/skins/base"
if [ -f "$GUIDE_FILE" ]; then
    cp -f "$GUIDE_FILE" "$GAME_DIR/skins/NASIL_KULLANILIR.txt"
fi

echo ""
echo "========================================================"
echo "  KURULUM BASARIYLA TAMAMLANDI! (v3.1)"
echo "  Artik Undertale'i Steam (Proton) uzerinden acabilirsin."
echo ""
echo "  Ipuclari:"
echo "  - Ana Menu / Co-op -> SKIN / RUH: 2 sekmeli Skin & Ruh Studyosu!"
echo "  - Co-op Host Paneli: Lobide HOST PANEL, oyun icinde [F10]!"
echo "  - Savas icinde [F6] (Kontrolcu: [START]) ile Ayarlari acabilirsin."
echo "  - Ekran takilirsa [F8] ile yenileyebilirsin."
echo "  - Modu kaldirmak icin bash KALDIR_LINUX.sh calistir."
echo "========================================================"
pause_exit 0
LINUX_EOF

# 6) KALDIR_LINUX.sh
cat << 'LINUX_EOF' > "$OUT_DIR/KALDIR_LINUX.sh"
#!/usr/bin/env bash
set -euo pipefail

BASE_DIR="$(cd "$(dirname "$0")" && pwd)"
GAME_DIR=""

for d in \
    "$BASE_DIR" \
    "$HOME/.steam/debian-installation/steamapps/common/Undertale" \
    "$HOME/.local/share/Steam/steamapps/common/Undertale" \
    "$HOME/.steam/steam/steamapps/common/Undertale" \
    "$HOME/.var/app/com.valvesoftware.Steam/.local/share/Steam/steamapps/common/Undertale"
do
    if [ -f "$d/data.win.yedek" ]; then
        GAME_DIR="$d"
        break
    fi
done

if [ -z "$GAME_DIR" ]; then
    echo "Yedek dosyasi otomatik bulunamadi. Undertale klasor yolunu gir:"
    read -r -p "> " USER_IN
    USER_IN="${USER_IN#\'}"
    USER_IN="${USER_IN%\'}"
    USER_IN="${USER_IN#\"}"
    USER_IN="${USER_IN%\"}"
    USER_IN="${USER_IN%/}"
    if [ -f "$USER_IN/data.win.yedek" ]; then
        GAME_DIR="$USER_IN"
    else
        echo "[HATA] Bu klasorde data.win.yedek bulunamadi."
        read -r -p "ENTER bas..." _ || true
        exit 1
    fi
fi

mv -f "$GAME_DIR/data.win.yedek" "$GAME_DIR/data.win"
rm -f "$GAME_DIR/ut_xdelta_skin.dll" "$GAME_DIR/ut_steam_mp.dll" "$GAME_DIR/steam_appid.txt"
echo "[OK] Orijinal data.win geri yuklendi! (skins klasorundeki kendi skinlerin korunmustur.)"
read -r -p "Kapatmak icin ENTER tusuna bas..." _ || true
LINUX_EOF

# 7) BENI_OKU.txt
cat << 'TXT_EOF' > "$OUT_DIR/BENI_OKU.txt"
========================================================
            UNDERTALE: TÜRKÇE PLUS v3.1
========================================================
Gereksinim: Undertale Steam v1.08
(Windows sürümü; Linux / Steam Deck için PROTON GEREKLİDİR!)

--------------------------------------------------------
v3.1 YENİLİKLERİ & ÖNE ÇIKAN ÖZELLİKLER:
--------------------------------------------------------
- 6 Kişiye Kadar Steam Co-op & Çevrimiçi Lobi Tarayıcısı:
  * Lobi Oluşturma Ayarları: 2–6 oyuncu limiti, Herkese Açık / Arkadaşlar / Özel
    görünürlük ve lobi adı seçimi
  * Çevrimiçi (CEVRIMICI) Lobi Tarayıcısı ile herkese açık v3.1 odalarına tek tıkla katılma
  * Host Yönetim Paneli (Lobide "HOST PANEL", oyun içinde [F10]):
    - Oyuncu Atma (Kick), Host Yetkisini Devretme ([H])
    - Lobi Kilitleme / Açma, Lobi Türünü Canlı Değiştirme
    - Herkesi Yanına Çekme (Işınla) ve Tüm Takımı İyileştirme (Tam Can)
  * Deltarune Tarzı Sıralı Seçim + Eş Zamanlı Co-op Kombo Saldırısı (x1.25 / x1.40 / x1.60)
  * Takım İçi Eşya, Silah, Zırh ve İyileştirme Paylaşımı (Haritada VER, Savaşta hedef seçimi)
  * Co-op Başarım Sistemi: "1 Tanesi Yetmedi mi?" ile başlayan 12 Co-op başarımı +
    bağımsız Co-op Platin başarımı ("Tek Başına Oynayamayanlar"), NORMAL | CO-OP sekmeli ekran
  * Co-op Ara Sahne, Dikenli Köprü, Diyalog ve Savaş Senkronizasyonu + Test Botları
  * Turuncu Temalı izole MP Kayıt Slotları (MP_Slot1..3+, tekli oyundan ayrı)
- Yenilenmiş 2 Sekmeli Skin & Ruh Stüdyosu (SKİNLER | RUHLAR):
  * Artık doğrudan Ana Menüden ("SKİN / RUH"), Çok Oyunculu ekrandan ("Skin / Ruh")
    ve Ayarlardan açılabilir!
  * [TAB] / [C] veya fare tıklamasıyla Skinler ve Ruhlar arasında anında geçiş
  * Aktif Skin & Ruh özet çubuğu, vurgulu liste, 4 yönlü canlı yürüyüş & ruh önizlemesi
  * Oyun İçi Tek Tıkla .xdelta Skin İçe Aktarıcı (ut_xdelta_skin.dll)
  * Canavar Ruhu, 6 İnsan Ruhu, Gökkuşağı (Asriel), Gölge/Nefret, Çift Ruh ve özel PNG ruhlar
  * Özel skinler için yatak/uzanma (Toriel/Napstablook) uyumluluk düzeltmeleri
- Tam Türkçe Çeviri + 60 FPS Modu + Tam Ses/Susturma Motoru (Müzik & SFX ayrı kontrol)
- Gelişmiş Kontrolcü (Gamepad) Desteği & Anlık Klavye/Kontrolcü Geçişi
- Deltarune Tarzı 3+ Kayıt Slotu + Kayıt Editörü + Hazır Boss Kayıtları
- Görselli Başarım Sistemi (25 Normal + 12 Co-op = 37 Başarım)

--------------------------------------------------------
ÖNEMLİ - LINUX / STEAM DECK KULLANICILARI İÇİN:
--------------------------------------------------------
Bu mod yalnızca oyunun Windows (data.win) sürümüyle çalışır.
Yerel Linux sürümünde (game.unx) ÇALIŞMAZ, PROTON GEREKLİDİR.

Proton'u açmak için:
1. Steam'de Undertale'a sağ tıkla -> Özellikler -> Uyumluluk
2. "Belirli bir Steam Play uyumluluk aracının kullanımını zorla" seçeneğini işaretle.
3. Listeden Proton (örn. Proton Experimental veya Proton 9/10/11) seç.
4. Steam'in Windows dosyalarını (data.win) indirmesini bekle.
(Alt+Tab sonrası beyaz ekran yaşarsan Başlatma Seçeneklerine
 PROTON_USE_WINED3D=1 %command% ekleyebilirsin.)

--------------------------------------------------------
KURULUM (WINDOWS):
--------------------------------------------------------
1. Bu ZIP dosyasının tamamını bir klasöre çıkart.
2. KUR_WINDOWS.bat dosyasına çift tıkla.
3. Kurulum Undertale'ı otomatik bulur, orijinal dosyayı yedekler,
   v3.1 yamasını uygular ve eklenti DLL'lerini (ut_xdelta_skin.dll, ut_steam_mp.dll) kurar.
   (Kaldırmak için KALDIR_WINDOWS.bat çalıştırabilirsin.)

--------------------------------------------------------
KURULUM (LINUX / STEAM DECK - PROTON GEREKLİ):
--------------------------------------------------------
1. Yukarıdaki adımlardan Steam'de Proton'u aktif et.
2. Bu klasörde terminali açıp şu komutu çalıştır:
   bash KUR_LINUX.sh
3. xdelta3 kurulu değilse otomatik kurar, orijinal dosyayı yedekler,
   v3.1 yamasını uygular ve eklenti DLL'lerini kurar.
   (Kaldırmak için: bash KALDIR_LINUX.sh)

--------------------------------------------------------
KISAYOLLAR:
--------------------------------------------------------
- [F6] / Kontrolcü [START] : Savaş sırasında Ayarlar menüsünü açar.
- [F10]                    : Co-op Host Yönetim Panelini açar (sadece Host).
- [T]                      : Çok Oyunculu (Co-op) haritada/ara sahnede sohbet yazar.
- [F7]                     : Çok Oyunculu (Co-op) arkadaşının yanına ışınlanır.
- [F8]                     : Alt+Tab sonrası ekran takılırsa grafiği yeniler.
- [TAB] / [C]              : Skin & Ruh Stüdyosunda sekmeler arası hızlı geçiş yapar.

--------------------------------------------------------
İLETİŞİM & HATA BİLDİRİMİ:
--------------------------------------------------------
- YouTube : https://www.youtube.com/@HatredTr
- E-posta : 4hesap677@gmail.com

--------------------------------------------------------
EMEĞİ GEÇENLER:
--------------------------------------------------------
- Mod Derleme, Özel Menüler & Geliştirme : Hatred_TR
- Kodlama Yardımı                        : Mercimekcik
- Playtesters (Bug Bulma & Test Yardımı) : Neon, Combine Elit
- 60 FPS Modu                            : BaqGML & BadArtAdventure
- Kayıt Sistemi Temeli (SaveMod)         : Hupik (@Hupik)
- Türkçe Çeviri                          : Bora Yüksel & Şenay Bozkurt
- Orijinal Oyun                          : Toby Fox & Temmie Chang
TXT_EOF

# CRLF (Windows) ve calistirma izinleri (Linux)
sed -i 's/\r$//; s/$/\r/' "$OUT_DIR/KUR_WINDOWS.bat" "$OUT_DIR/KALDIR_WINDOWS.bat" "$OUT_DIR/BENI_OKU.txt" "$OUT_DIR/dosyalar/NASIL_KULLANILIR.txt"
chmod +x "$OUT_DIR/KUR_LINUX.sh" "$OUT_DIR/KALDIR_LINUX.sh" "$OUT_DIR/dosyalar/ut_xdelta_skin.dll" "$OUT_DIR/dosyalar/ut_steam_mp.dll"

# 8) ZIP arsivi olustur ve dogrula
python3 - << 'PYEOF'
import os, zipfile

root = "/home/hatred/ut_port/UNDERTALE_TURKCE_PLUS_v3.1"
zip_out = "/home/hatred/ut_port/UNDERTALE_TURKCE_PLUS_v3.1.zip"

with zipfile.ZipFile(zip_out, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    for dirpath, _, filenames in os.walk(root):
        for fn in sorted(filenames):
            full = os.path.join(dirpath, fn)
            rel = os.path.relpath(full, os.path.dirname(root))
            info = zipfile.ZipInfo(rel)
            info.compress_type = zipfile.ZIP_DEFLATED
            info.external_attr = (0o100755 if (fn.endswith(".sh") or fn.endswith(".dll")) else 0o100644) << 16
            with open(full, "rb") as f:
                z.writestr(info, f.read())

with zipfile.ZipFile(zip_out, "r") as z:
    bad = z.testzip()
    assert bad is None, f"Bozuk ZIP girdisi: {bad}"
    print("=== ZIP ICERIGI (DOGRULANDI) ===")
    for i in z.infolist():
        print(f"  {i.file_size:10d} B  {i.filename}")
PYEOF

ls -lh "$ZIP_OUT" "$PATCH_SRC"
