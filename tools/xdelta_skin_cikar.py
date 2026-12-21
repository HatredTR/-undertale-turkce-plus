#!/usr/bin/env python3
"""
UNDERTALE: TURKCE PLUS - XDELTA -> PNG Skin Cikarici
Herhangi bir uyumlu Undertale .xdelta skin modundan karakter/kalp sprite'larini
otomatik ayiklayip skins/<ModAdi>/ klasorune PNG seridi + skin.ini olarak kaydeder.
"""
import io
import os
import re
import shutil
import struct
import subprocess
import sys
import tempfile

try:
    from PIL import Image
except ImportError:
    print("[HATA] Python Pillow (PIL) kurulu degil.")
    print("Kurmak icin: pip install pillow   (veya Linux: sudo apt install python3-pil)")
    sys.exit(1)

TRACKED_SPRITES = [
    "spr_maincharad", "spr_maincharau", "spr_maincharar", "spr_maincharal",
    "spr_maincharad_umbrella", "spr_maincharau_umbrella", "spr_maincharar_umbrella", "spr_maincharal_umbrella",
    "spr_maincharad_water", "spr_maincharau_water", "spr_maincharar_water", "spr_maincharal_water",
    "spr_maincharad_shadow", "spr_maincharau_shadow", "spr_maincharar_shadow", "spr_maincharal_shadow",
    "spr_maincharad_b", "spr_maincharau_b", "spr_maincharar_b", "spr_maincharal_b",
    "spr_f_maincharad", "spr_f_maincharau", "spr_f_maincharar", "spr_f_maincharal",
    "spr_heart",
]


def parse_iff_chunks(buf):
    chunks = {}
    pos = 8
    n = len(buf)
    while pos + 8 <= n:
        name = buf[pos:pos + 4].decode("ascii", "replace")
        size = struct.unpack_from("<I", buf, pos + 4)[0]
        chunks[name] = (pos + 8, size)
        pos += 8 + size
    return chunks


def read_cstr(buf, ptr):
    end = buf.find(b"\x00", ptr)
    if end == -1:
        return ""
    return buf[ptr:end].decode("utf-8", "replace")


def parse_data_win(path):
    buf = open(path, "rb").read()
    chunks = parse_iff_chunks(buf)

    # Parse TXTR
    txtr_off, _ = chunks["TXTR"]
    txtr_cnt = struct.unpack_from("<I", buf, txtr_off)[0]
    txtr_ptrs = [struct.unpack_from("<I", buf, txtr_off + 4 + 4 * i)[0] for i in range(txtr_cnt)]
    txtr_blobs = []
    png_sig = b"\x89PNG\r\n\x1a\n"
    iend_sig = b"IEND\xaeB`\x82"
    for p in txtr_ptrs:
        _, blob_off = struct.unpack_from("<II", buf, p)
        if buf[blob_off:blob_off + 8] == png_sig:
            end_i = buf.find(iend_sig, blob_off)
            if end_i != -1:
                txtr_blobs.append(buf[blob_off:end_i + 8])
            else:
                txtr_blobs.append(None)
        else:
            txtr_blobs.append(None)

    # Parse TPAG
    tpag_off, _ = chunks["TPAG"]
    tpag_cnt = struct.unpack_from("<I", buf, tpag_off)[0]
    tpags = {}
    for i in range(tpag_cnt):
        p = struct.unpack_from("<I", buf, tpag_off + 4 + 4 * i)[0]
        # sx, sy, sw, sh, tx, ty, tw, th, bw, bh, sheet_id
        tpags[p] = struct.unpack_from("<11H", buf, p)

    # Parse SPRT
    sprt_off, _ = chunks["SPRT"]
    sprt_cnt = struct.unpack_from("<I", buf, sprt_off)[0]
    sprites = {}
    for i in range(sprt_cnt):
        p = struct.unpack_from("<I", buf, sprt_off + 4 + 4 * i)[0]
        hdr = struct.unpack_from("<15I", buf, p)
        name = read_cstr(buf, hdr[0])
        w, h = hdr[1], hdr[2]
        tcnt = hdr[14]
        tptrs = [struct.unpack_from("<I", buf, p + 60 + 4 * k)[0] for k in range(tcnt)]
        frames = [tpags[tp] for tp in tptrs if tp in tpags]
        sprites[name] = (w, h, frames)

    return txtr_blobs, sprites


def render_sprite_strip(txtr_images, w, h, frames):
    if not frames or w <= 0 or h <= 0:
        return None
    strip = Image.new("RGBA", (w * len(frames), h), (0, 0, 0, 0))
    for idx, (sx, sy, sw, sh, tx, ty, tw, th, bw, bh, sid) in enumerate(frames):
        if sid >= len(txtr_images) or txtr_images[sid] is None:
            return None
        sheet = txtr_images[sid]
        if sx + sw > sheet.width or sy + sh > sheet.height or sw == 0 or sh == 0:
            continue
        crop = sheet.crop((sx, sy, sx + sw, sy + sh))
        if (tw, th) != (sw, sh) and tw > 0 and th > 0:
            crop = crop.resize((tw, th), Image.NEAREST)
        strip.paste(crop, (idx * w + tx, ty), crop)
    return strip


def images_equal(im1, im2):
    if im1 is None or im2 is None:
        return False
    return im1.size == im2.size and im1.tobytes() == im2.tobytes()


def find_vanilla_win(skins_dir):
    game_dir = os.path.dirname(os.path.abspath(skins_dir))
    candidates = [
        os.path.join(game_dir, "data.win.yedek"),
        os.path.join(game_dir, "temiz_v108.win"),
        os.path.join(os.path.expanduser("~"), "ut_port", "temiz_v108.win"),
        os.path.join(game_dir, "data.win.bak"),
    ]
    for c in candidates:
        if os.path.isfile(c):
            return c
    return None


def find_xdelta_bin(skins_dir):
    game_dir = os.path.dirname(os.path.abspath(skins_dir))
    for name in ("xdelta3", "xdelta3.exe"):
        found = shutil.which(name)
        if found:
            return found
    for d in (skins_dir, game_dir, os.path.join(game_dir, "dosyalar")):
        for name in ("xdelta3.exe", "xdelta3"):
            p = os.path.join(d, name)
            if os.path.isfile(p):
                return p
    return None


def detect_custom_walk_set(vanilla_sprites, mod_sprites):
    """
    Bazi skin modlari (orn. Kris in Undertale) spr_maincharad yerine
    spr_krisd_dark / spr_krisl_dark / spr_krisr_dark / spr_krisu_dark gibi
    yeni 4 yonlu yuruyus sprite'lari ekler. Bunlari otomatik yakalar.
    """
    new_names = [n for n in mod_sprites.keys() if n not in vanilla_sprites]
    # Group by pattern spr_<base><d|u|l|r><suffix>
    groups = {}
    for n in new_names:
        m = re.match(r"^(spr_[a-z0-9_]*?)([dulr])(_[a-z0-9_]+)?$", n, re.IGNORECASE)
        if m:
            key = (m.group(1).lower(), (m.group(3) or "").lower())
            dch = m.group(2).lower()
            groups.setdefault(key, {})[dch] = n
    best = None
    for key, dirs in groups.items():
        if all(c in dirs for c in ("d", "u", "l", "r")):
            # Prefer human-sized sprites (12..64 px)
            w, h, fr = mod_sprites[dirs["d"]]
            if 10 <= w <= 80 and 16 <= h <= 96 and len(fr) >= 1:
                best = dirs
                break
    return best


def extract_xdelta(xdelta_path, vanilla_win, out_root, xdelta_bin):
    base_name = os.path.splitext(os.path.basename(xdelta_path))[0]
    parent_name = os.path.basename(os.path.dirname(os.path.abspath(xdelta_path)))
    if base_name.lower() in ("patch", "mod", "skin", "data") and parent_name.lower() != "skins":
        skin_folder_name = parent_name
    else:
        skin_folder_name = base_name
    skin_folder_name = re.sub(r"[^A-Za-z0-9_\- ]+", "_", skin_folder_name).strip() or "XDelta_Skin"

    print(f"\n[*] Isleniyor: {xdelta_path}")
    print(f"    Baz dosya: {vanilla_win}")
    print(f"    Hedef    : {os.path.join(out_root, skin_folder_name)}")

    with tempfile.TemporaryDirectory(prefix="ut_xdskin_") as td:
        patched_win = os.path.join(td, "patched.win")
        cmd = [xdelta_bin, "-d", "-f", "-s", vanilla_win, xdelta_path, patched_win]
        res = subprocess.run(cmd, capture_output=True, text=True)
        if res.returncode != 0:
            print("    [HATA] xdelta3 bu yamayi mevcut orijinal data.win ile acamadi!")
            if res.stderr.strip():
                print("    Detay:", res.stderr.strip().splitlines()[0])
            print("    Sebep: Bu .xdelta yamasi farkli bir Undertale surumu (orn. GOG / eski Steam / DRM-Free)")
            print("           icin uretilmis olabilir. Ayni surumun orijinal data.win dosyasini")
            print("           komut satirindan '--base <dosya>' ile verebilirsin.")
            return False

        v_blobs, v_sprs = parse_data_win(vanilla_win)
        m_blobs, m_sprs = parse_data_win(patched_win)

        v_imgs = [Image.open(io.BytesIO(b)).convert("RGBA") if b else None for b in v_blobs]
        m_imgs = [Image.open(io.BytesIO(b)).convert("RGBA") if b else None for b in m_blobs]

        out_dir = os.path.join(out_root, skin_folder_name)
        os.makedirs(out_dir, exist_ok=True)

        extracted = {}
        for sname in TRACKED_SPRITES:
            if sname not in m_sprs:
                continue
            mw, mh, mfr = m_sprs[sname]
            m_strip = render_sprite_strip(m_imgs, mw, mh, mfr)
            if m_strip is None:
                continue
            changed = True
            if sname in v_sprs:
                vw, vh, vfr = v_sprs[sname]
                v_strip = render_sprite_strip(v_imgs, vw, vh, vfr)
                if images_equal(v_strip, m_strip):
                    changed = False
            if changed:
                out_png = os.path.join(out_dir, f"{sname}.png")
                m_strip.save(out_png)
                extracted[sname] = len(mfr)

        # If main walk sprites weren't changed directly, look for newly added 4-dir walk sprites (e.g. spr_kris*_dark)
        if not any(k in extracted for k in ("spr_maincharad", "spr_maincharau", "spr_maincharal", "spr_maincharar")):
            alt = detect_custom_walk_set(v_sprs, m_sprs)
            if alt:
                print(f"    [BILGI] Ozel karakter sprite seti bulundu: {alt}")
                map_dir = {"d": "spr_maincharad", "u": "spr_maincharau", "r": "spr_maincharar", "l": "spr_maincharal"}
                for dch, target_name in map_dir.items():
                    mw, mh, mfr = m_sprs[alt[dch]]
                    m_strip = render_sprite_strip(m_imgs, mw, mh, mfr)
                    if m_strip is not None:
                        m_strip.save(os.path.join(out_dir, f"{target_name}.png"))
                        extracted[target_name] = len(mfr)

        if not extracted:
            print("    [UYARI] Bu .xdelta icinde degismis Frisk/Kalp/karakter sprite'i bulunamadi.")
            return False

        ini_lines = [
            "[skin]",
            f"name={skin_folder_name}",
            "author=XDelta Mod",
        ]
        for key, sname in [
            ("frames_d", "spr_maincharad"),
            ("frames_u", "spr_maincharau"),
            ("frames_r", "spr_maincharar"),
            ("frames_l", "spr_maincharal"),
            ("frames_heart", "spr_heart"),
        ]:
            if sname in extracted:
                ini_lines.append(f"{key}={extracted[sname]}")
        with open(os.path.join(out_dir, "skin.ini"), "w", encoding="utf-8") as f:
            f.write("\n".join(ini_lines) + "\n")

        print(f"    [OK] {len(extracted)} sprite cikarildi: {', '.join(sorted(extracted.keys()))}")
        print(f"    Oyunda Ayarlar -> SKINLER -> LISTEYI YENILE diyerek kullanabilirsin!")
        return True


def main():
    script_dir = os.path.dirname(os.path.abspath(__file__))
    args = sys.argv[1:]
    vanilla_override = None
    targets = []
    i = 0
    while i < len(args):
        if args[i] == "--base" and i + 1 < len(args):
            vanilla_override = args[i + 1]
            i += 2
        else:
            targets.append(args[i])
            i += 1

    xdelta_bin = find_xdelta_bin(script_dir)
    if not xdelta_bin:
        print("[HATA] xdelta3 bulunamadi! Linux: sudo apt install xdelta3 | Windows: xdelta3.exe gerekli.")
        sys.exit(1)

    vanilla_win = vanilla_override or find_vanilla_win(script_dir)
    if not vanilla_win or not os.path.isfile(vanilla_win):
        print("[HATA] Orijinal Undertale data.win (data.win.yedek / temiz_v108.win) bulunamadi!")
        print("Kullanim: python3 xdelta_skin_cikar.py --base /yol/orijinal_data.win mod.xdelta")
        sys.exit(1)

    if not targets:
        # Auto-scan skins/ and direct subfolders for *.xdelta
        for fn in sorted(os.listdir(script_dir)):
            full = os.path.join(script_dir, fn)
            if os.path.isfile(full) and fn.lower().endswith(".xdelta"):
                targets.append(full)
            elif os.path.isdir(full):
                for sub in sorted(os.listdir(full)):
                    sfull = os.path.join(full, sub)
                    if os.path.isfile(sfull) and sub.lower().endswith(".xdelta"):
                        targets.append(sfull)

    if not targets:
        print("Cikarilacak .xdelta dosyasi bulunamadi.")
        print(f"Bir .xdelta dosyasini '{script_dir}' klasorune at veya bu aracin ustune surukle.")
        sys.exit(0)

    ok_cnt = 0
    for t in targets:
        if extract_xdelta(t, vanilla_win, script_dir, xdelta_bin):
            ok_cnt += 1
    print(f"\nTamamlandi: {ok_cnt}/{len(targets)} xdelta skin basariyla donusturuldu.")


if __name__ == "__main__":
    main()
