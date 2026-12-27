# Zelis Racing ModMenu xD v7

Mod menu untuk Zelis Racing 4.0 (Godot), khusus mode **offline** (balapan vs CPU, career, free drive). Mode online, duel, pasar online, leaderboard, dan taruhan tetap terkunci. Mobil berbayar/DLC tidak dibuka.

UI v7: panel karbon premium sudut membulat + bayangan, tema karbon hitam + merah/oranye balap + putih (tanpa ungu), tombol xD bisa di-drag dan posisinya tersimpan, panel 6 tab.

## Fitur per tab

- **Performa** — tenaga + slider, grip + slider pengali, mobil ringan + slider bobot, shift kilat, limiter RPM, aero, pengereman + slider, top speed, final drive, nitro + slider kW, boost turbo + slider, rasio gigi rapat + slider, tekanan ban drag, suspensi kaku, kopling kilat, lintasan kering total, respons gas instan, idle balap + slider, burnout bonus maksimal, anti pasir & lumpur.
- **Balapan** — CPU diperlambat + slider torsi, CPU start telat, launch anti-wheelspin, start sempurna, auto shift sempurna, suhu ban ideal, cuaca cerah, slow motion + slider, streak tidak putus, kalah hadiah penuh, tanpa kerusakan, FPS meter, HUD kecepatan/RPM besar, HUD Pro boost/jarak CPU, statistik balapan sesi, lampu shift RPM.
- **Career** — uang career tak terbatas (dalam batas game), hadiah + slider pengali x2/x5/x10, XP balapan biasa, buka semua kota/lawan, belanja career gratis, jual mobil harga penuh, consumable tak habis, auto repair, auto nitro, klaim bonus harian & mingguan, latihan reaksi start, reset statistik sesi.
- **Garasi** — ambil starter, tambah uang career, buka semua mobil career, upgrade maks, isi nitro/methanol & perbaiki, buka semua velg, tambah XP, swap mesin terbaik gratis, streak maks, perbaiki semua mobil, isi semua nitro/methanol, upgrade maks & cat gratis semua mobil career, buka semua exhaust, buka trailer/pod/throttle/trumpet, ban drag semua mobil career, servis penuh semua mobil.
- **Aksi** — preset Mode Santai / Balap / Maksimal / Drag / Hemat / Hujan / Street, simpan & muat profil toggle + 3 slot profil, ekspor/impor profil ke file, matikan semua fitur, reset posisi tombol xD.
- **Info** — versi, status offline/terkunci, jumlah fitur aktif, saldo career, mobil aktif, log terakhir, reset posisi, matikan semua.

Semua fitur default OFF.

## Cara install

1. APK v7 (`ZelisRacing4_0-ModMenu-xD-v7.apk`, 169.240.640 byte, SHA-256 `32e98b7e0e8b9731b394d06279a5346164d75608847b090b5e5a3f0ed7beaddc`) tidak disertakan di repo ini karena melebihi batas ukuran file GitHub; APK dibagikan terpisah.
2. Dari v4/v5/v6: install langsung menimpa, tanpa uninstall.
3. Dari versi asli atau v3 ke bawah: signature berbeda, jadi backup cloud progres dari dalam game dulu, uninstall versi lama, lalu install v7. Save lokal bisa hilang tanpa backup.

## Isi repo

- `source/mod_v7_block.gd` — source blok mod menu v7 saja (versi lama: `mod_v5_block.gd`, `mod_v6_block.gd`) (bukan aset/script asli game).
- `ANALISA_MOD.md` — catatan analisa, verifikasi, dan checklist tes.

Verifikasi: harness Godot headless 188 assert lolos, APK final didecompile ulang. Belum dites di HP asli. Tidak ada jaminan lolos deteksi server; jangan pakai mod untuk online.

## Build APK lewat GitHub Actions

Workflow `.github/workflows/build-zelis-modmenu.yml` membangun APK mod v7 dari APK asli: decompile 4 script game dengan GDRE Tools 2.7.4, terapkan `source/mod_v7_block.gd` lewat `build/build_mod.py`, rekompilasi bytecode, perbarui checksum `assets.sparsepck`, repack, zipalign, dan sign.

Cara menjalankan:

1. Buka tab **Actions** di repo ini, pilih workflow **Build Zelis Racing ModMenu xD v7**, klik **Run workflow**.
2. Input `apk_url` secara default berisi link Google Drive APK asli; ganti bila link berubah. Link Drive harus bisa diakses publik ("siapa saja yang memiliki link").
3. Alternatif tanpa Drive: upload APK asli sekali sebagai asset release bernama persis `ZelisRacing4_0.apk` (halaman Releases, file sampai 2 GB), lalu kosongkan input `apk_url` saat Run workflow.
4. Input `release_tag` opsional: isi mis. `v7.0.0` bila APK hasil mau dilampirkan ke release; kosongkan bila cukup artifact.
5. Setelah run hijau, unduh APK dari bagian **Artifacts** di halaman run (`ZelisRacing4_0-ModMenu-xD-v7.apk`), atau dari release bila tag diisi.

Signing: secara default workflow membuat keystore sementara, sehingga APK hasil **tidak bisa install menimpa** instalasi mod sebelumnya (signature beda) — backup cloud progres dari dalam game dulu, uninstall versi lama, lalu install hasil build. Agar signature konsisten antar-build, tambahkan secrets repo (Settings → Secrets and variables → Actions): `KEYSTORE_BASE64` (isi file keystore dalam base64), `KEYSTORE_PASSWORD`, `KEY_ALIAS`, dan `KEY_PASSWORD`. Jangan commit keystore atau password ke repo.

Build lokal dengan script yang sama:

```bash
python3 build/build_mod.py --apk ZelisRacing4_0.apk --gdre ./gdre_tools.x86_64 \
  --mod-block source/mod_v7_block.gd --out ZelisRacing4_0-ModMenu-xD-v7.apk \
  --keystore mod.keystore --ks-pass "$KS_PASS" --key-alias zelisxd --key-pass "$KS_PASS"
```
