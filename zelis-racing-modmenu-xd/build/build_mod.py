#!/usr/bin/env python3
"""Build Zelis Racing ModMenu xD v5 dari APK asli ZelisRacing4_0.apk.

Alur: ekstrak 4 script .gdc + assets.sparsepck dari APK asli, decompile
dengan GDRE Tools (bytecode 4.5.0), terapkan patch hook + blok mod
(source/mod_v5_block.gd), rekompilasi bytecode, perbarui size+MD5 di
sparsepck, repack APK (buang signature lama), zipalign, lalu sign bila
keystore diberikan.

Contoh lokal:
  python3 build_mod.py --apk ZelisRacing4_0.apk --gdre ./gdre_tools.x86_64 \
      --mod-block ../source/mod_v5_block.gd --out ZelisRacing4_0-ModMenu-xD-v5.apk \
      --keystore mod.keystore --ks-pass "$KS_PASS" --key-alias zelisxd \
      --key-pass "$KS_PASS"
"""
import argparse
import hashlib
import os
import shutil
import struct
import subprocess
import sys
import zipfile

SCRIPTS = ["game", "main", "menu", "career"]

# Patch hook: (anchor persis di source hasil decompile, teks pengganti).
# Setiap anchor wajib muncul tepat satu kali; bila tidak, build gagal
# dengan pesan jelas (APK asli berubah / versi beda).
PATCHES = {
    "game": [
        ("func _pass_in_scroll(c: Node) -> void :\n",
         "func _pass_in_scroll(c: Node) -> void :\n"
         "\tif c != null and c.has_meta(\"mod_ui\"):\n\t\treturn\n"),
        ("\tsync_time.call_deferred()\n",
         "\tsync_time.call_deferred()\n\tmod_init.call_deferred()\n"),
        ("func wear_engine(uid: String) -> bool:\n",
         "func wear_engine(uid: String) -> bool:\n"
         "\tif mod_damage_active():\n\t\treturn false\n"),
        ("func limiter_wear(uid: String, dt: float, mult: float) -> void :\n",
         "func limiter_wear(uid: String, dt: float, mult: float) -> void :\n"
         "\tif mod_damage_active():\n\t\treturn\n"),
        ("func sand_damage(uid: String, pts: float) -> Dictionary:\n",
         "func sand_damage(uid: String, pts: float) -> Dictionary:\n"
         "\tif mod_damage_active():\n\t\treturn {\"blew\": false}\n"),
        ("func wear_gearbox(uid: String) -> bool:\n",
         "func wear_gearbox(uid: String) -> bool:\n"
         "\tif mod_damage_active():\n\t\treturn false\n"),
        ("func sell_value(uid: String) -> int:\n",
         "func sell_value(uid: String) -> int:\n"
         "\tif mod_active(\"sell_full\") and is_career_car(uid) and not is_shell(uid):\n"
         "\t\treturn int(Cars.price(Cars.base_id(uid)))\n"),
        ("func _pay(amount: int) -> void :\n",
         "func _pay(amount: int) -> void :\n"
         "\tif garage_career and mod_active(\"free_shop\"):\n\t\treturn\n"),
        ("func use_meth(id: String) -> void :\n",
         "func use_meth(id: String) -> void :\n"
         "\tif mod_nitro_ctx_active() or mod_active(\"consumable\"):\n\t\treturn\n"),
        ("func use_nos(id: String) -> void :\n",
         "func use_nos(id: String) -> void :\n"
         "\tif mod_nitro_ctx_active() or mod_active(\"consumable\"):\n\t\treturn\n"),
        ("func wear_tyres(id: String) -> void :\n",
         "func wear_tyres(id: String) -> void :\n"
         "\tif mod_damage_active():\n\t\treturn\n"),
    ],
    "main": [
        ("\tgaunt = not Game.gauntlet.is_empty() and Game.career_race.is_empty()"
         " and not free and not online and not mex and not pink\n",
         "\tgaunt = not Game.gauntlet.is_empty() and Game.career_race.is_empty()"
         " and not free and not online and not mex and not pink\n"
         "\tGame.mod_set_race_ctx(not online and not pink and not gaunt and not mex)\n"),
        ("\tplayer = Car.new(player_spec)\n",
         "\tplayer = Car.new(player_spec)\n"
         "\tif Game.mod_race_ctx:\n\t\tGame.mod_apply_race(player, player_spec)\n"),
        ("\tcpu = Car.new(cpu_spec)\n",
         "\tcpu = Car.new(cpu_spec)\n"
         "\tif Game.mod_race_ctx:\n\t\tGame.mod_apply_cpu(cpu)\n"),
        ("\tplayer.wet = rain_k + _sand_k(player_spec)\n",
         "\tif Game.mod_race_ctx:\n"
         "\t\tvar _mw: Array = Game.mod_weather(raining, rain_k)\n"
         "\t\training = bool(_mw[0])\n"
         "\t\train_k = float(_mw[1])\n"
         "\t\tif post_mat != null:\n"
         "\t\t\tpost_mat.set_shader_parameter(\"rain\", rain_k)\n"
         "\t\tif cpu != null:\n"
         "\t\t\tvar _mc: Array = Game.mod_cpu_late(cpu_delay, cpu_shift_rpm, cpu.LIMIT)\n"
         "\t\t\tcpu_delay = float(_mc[0])\n"
         "\t\t\tcpu_shift_rpm = float(_mc[1])\n"
         "\t\tGame.mod_race_tick(player)\n"
         "\tplayer.wet = rain_k + _sand_k(player_spec)\n"),
        ("\t\tif not OFFROAD.has(Game.level):\n",
         "\t\tif not OFFROAD.has(Game.level) and not Game.mod_any_race_active():\n"),
        ("\t\t\t\tGame.add_career_money(race_payout)\n",
         "\t\t\t\tGame.add_career_money(race_payout)\n"
         "\t\t\t\trace_payout += Game.mod_reward_bonus(race_payout)\n"),
        ("\t\t\t\tGame.add_money(race_payout)\n",
         "\t\t\t\tGame.add_money(race_payout)\n"
         "\t\t\t\trace_payout += Game.mod_normal_reward_bonus(race_payout)\n"),
        ("\t\t\tCareer.set_streak(0)\n"
         "\t\t\trace_payout = Career.consolation_pay(int(Game.career_race.get(\"pay\", Career.STREET_PAY_MIN)))\n",
         "\t\t\tCareer.set_streak(Game.mod_streak_after_loss(Career.streak()))\n"
         "\t\t\trace_payout = Game.mod_lose_payout(Career.consolation_pay(int(Game.career_race.get(\"pay\", Career.STREET_PAY_MIN))), int(Game.career_race.get(\"pay\", Career.STREET_PAY_MIN)))\n"),
        ("\t\tGame.add_xp((Game.XP_WIN if won else Game.XP_LOSS) + (Game.XP_SERIES_BONUS if series_won else 0))\n",
         "\t\t\trace_payout += Game.mod_reward_bonus(race_payout)\n"
         "\t\tGame.add_xp(Game.mod_xp_amount((Game.XP_WIN if won else Game.XP_LOSS) + (Game.XP_SERIES_BONUS if series_won else 0)))\n"),
    ],
    "menu": [
        ("\t\tvar cell_x: = rx0 + rw - 118.0\n\t\tif active:\n",
         "\t\tvar cell_x: = rx0 + rw - 118.0\n\t\tif open and not done:\n"),
    ],
    "career": [
        ("func is_city_unlocked(cid: String) -> bool:\n",
         "func is_city_unlocked(cid: String) -> bool:\n"
         "\tif Game.mod_active(\"career_unlock\"):\n\t\treturn CITIES.has(cid)\n"),
        ("\treturn idx == 0 or is_beaten(cid, idx - 1)\n",
         "\treturn Game.mod_active(\"career_unlock\") or idx == 0 or is_beaten(cid, idx - 1)\n"),
    ],
}


def run(cmd):
    print("+", " ".join(cmd), flush=True)
    subprocess.run(cmd, check=True)


def patch_script(name, text, mod_block):
    for anchor, replacement in PATCHES[name]:
        count = text.count(anchor)
        if count != 1:
            sys.exit(f"PATCH GAGAL {name}.gd: anchor muncul {count}x "
                     f"(harus 1x): {anchor[:80]!r}")
        text = text.replace(anchor, replacement)
    if name == "game":
        if "MOD MENU xD v5" in text:
            sys.exit("game.gd sudah mengandung blok mod; APK sumber bukan APK asli?")
        text = text.rstrip("\n") + "\n\n" + mod_block
        if not text.endswith("\n"):
            text += "\n"
    return text


def update_sparsepck(data, replacements):
    """Perbarui size+MD5 entri .gdc yang diganti di assets.sparsepck.

    Format: header 104 byte, u32 jumlah file, lalu entri berurutan:
    u32 panjang path, path (pad nol), u64 offset, u64 size, MD5 16 byte,
    u32 flags.
    """
    count = struct.unpack_from("<I", data, 104)[0]
    out = bytearray(data)
    off = 108
    seen = set()
    for _ in range(count):
        plen = struct.unpack_from("<I", data, off)[0]
        off += 4
        path = data[off:off + plen].rstrip(b"\0").decode()
        off += plen
        size_pos = off + 8
        md5_pos = off + 16
        off += 16 + 16 + 4
        if path in replacements:
            blob = replacements[path]
            struct.pack_into("<Q", out, size_pos, len(blob))
            out[md5_pos:md5_pos + 16] = hashlib.md5(blob).digest()
            seen.add(path)
    missing = set(replacements) - seen
    if missing:
        sys.exit(f"sparsepck tidak punya entri: {sorted(missing)}")
    return bytes(out)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--apk", required=True, help="APK asli ZelisRacing4_0.apk")
    ap.add_argument("--gdre", required=True, help="binary gdre_tools.x86_64")
    ap.add_argument("--mod-block", required=True, help="source/mod_v5_block.gd")
    ap.add_argument("--out", required=True, help="APK hasil mod")
    ap.add_argument("--workdir", default="build-work")
    ap.add_argument("--zipalign", default="zipalign")
    ap.add_argument("--apksigner", default="apksigner")
    ap.add_argument("--keystore", default="")
    ap.add_argument("--ks-pass", default="")
    ap.add_argument("--key-alias", default="zelisxd")
    ap.add_argument("--key-pass", default="")
    args = ap.parse_args()

    work = os.path.abspath(args.workdir)
    for sub in ("orig", "src", "compiled"):
        os.makedirs(os.path.join(work, sub), exist_ok=True)
    mod_block = open(args.mod_block, encoding="utf-8").read()

    # 1. Ekstrak script + sparsepck dari APK asli
    with zipfile.ZipFile(args.apk) as z:
        names = set(z.namelist())
        for name in SCRIPTS:
            entry = f"assets/{name}.gdc"
            if entry not in names:
                sys.exit(f"{entry} tidak ada di APK sumber")
            open(os.path.join(work, "orig", f"{name}.gdc"), "wb").write(z.read(entry))
        sparse = z.read("assets/assets.sparsepck")

    # 2. Decompile + patch + rekompilasi
    gdre = os.path.abspath(args.gdre)
    for name in SCRIPTS:
        run([gdre, "--headless",
             f"--decompile={os.path.join(work, 'orig', name + '.gdc')}",
             "--bytecode=4.5.0",
             f"--output={os.path.join(work, 'src')}"])
        src_path = os.path.join(work, "src", f"{name}.gd")
        text = open(src_path, encoding="utf-8").read()
        open(src_path, "w", encoding="utf-8").write(
            patch_script(name, text, mod_block))
        run([gdre, "--headless", f"--compile={src_path}",
             "--bytecode=4.5.0",
             f"--output={os.path.join(work, 'compiled')}"])
        if not os.path.exists(os.path.join(work, "compiled", f"{name}.gdc")):
            sys.exit(f"compile {name}.gd tidak menghasilkan {name}.gdc")

    replacements = {}
    for name in SCRIPTS:
        replacements[f"{name}.gdc"] = open(
            os.path.join(work, "compiled", f"{name}.gdc"), "rb").read()
    new_sparse = update_sparsepck(sparse, replacements)

    # 3. Repack: salin semua entri, ganti 4 .gdc + sparsepck,
    #    buang signature lama META-INF.
    unsigned = os.path.join(work, "unsigned.apk")
    skip_suffixes = (".SF", ".RSA", ".DSA", ".EC", ".MF")
    with zipfile.ZipFile(args.apk) as zin, \
            zipfile.ZipFile(unsigned, "w") as zout:
        for info in zin.infolist():
            if info.filename.startswith("META-INF/") and \
                    info.filename.upper().endswith(skip_suffixes):
                continue
            if info.filename == "assets/assets.sparsepck":
                data = new_sparse
            elif info.filename.startswith("assets/") and \
                    info.filename[7:] in replacements:
                data = replacements[info.filename[7:]]
            else:
                data = zin.read(info.filename)
            new_info = zipfile.ZipInfo(info.filename, info.date_time)
            new_info.compress_type = info.compress_type
            new_info.external_attr = info.external_attr
            zout.writestr(new_info, data)

    # 4. Zipalign + sign
    aligned = os.path.join(work, "aligned.apk")
    run([args.zipalign, "-f", "-p", "4", unsigned, aligned])
    if args.keystore:
        run([args.apksigner, "sign", "--ks", args.keystore,
             "--ks-pass", f"pass:{args.ks_pass}",
             "--key-pass", f"pass:{args.key_pass or args.ks_pass}",
             "--ks-key-alias", args.key_alias,
             "--v1-signing-enabled", "true",
             "--v2-signing-enabled", "true",
             "--v3-signing-enabled", "true",
             "--out", args.out, aligned])
        run([args.apksigner, "verify", "--verbose", args.out])
    else:
        shutil.copyfile(aligned, args.out)
        print("PERINGATAN: tanpa keystore, APK hasil BELUM ditandatangani.")
    print("SELESAI:", args.out, os.path.getsize(args.out), "byte",
          "SHA-256", hashlib.sha256(open(args.out, "rb").read()).hexdigest())


if __name__ == "__main__":
    main()
