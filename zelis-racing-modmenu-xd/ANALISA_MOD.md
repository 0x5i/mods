# ZelisRacing 4.0 — Mod Menu xD v5

File hasil: `ZelisRacing4_0-ModMenu-xD-v5.apk`
- Ukuran: 169.228.352 byte
- SHA-256: `cda1808c1be5b7e862eee05f92aed1c0c69b99a5444146ed1d24372cb56b70c6`
- Package sama: `com.example.zelisracing`, versionCode 40, versionName 1.0.0, minSdk 24, targetSdk 36
- Ditandatangani kunci yang sama dengan v4 (`zelis-mod-v4.keystore`, sertifikat SHA-256 `258c8581...458cbb`, apksigner v2+v3 valid) — **bisa install menimpa v4** tanpa uninstall. Dari v3 ke bawah tetap harus uninstall dulu (kunci berbeda sejak v4), cloud backup/restore dalam game dulu bila progres penting.

## UI v5: karbon hitam + merah/oranye, 6 tab (tanpa ungu)

Tema UI mod dirombak total: panel/toast/tab/toggle/slider/title karbon hitam, aksen merah/oranye balap, teks putih, toggle [ON] hijau. Tidak ada warna ungu di blok mod (grep + cek Color decompile APK final: bersih).

Tab jelas di atas panel, tab aktif merah, ketuk pindah tanpa scroll, grid 2 kolom, tombol besar:
- **Performa**: Tenaga+slider pengali, Grip+slider pengali grip (x1,0-x2,5), Ringan+slider bobot (x0,50-x1,00), Shift Kilat, Limiter +800, Aero, Pengereman+slider kekuatan (100-500), Top Speed, Final Drive, Nitro+slider kW (65-200).
- **Balapan**: CPU Diperlambat+slider torsi, CPU Start Telat, Launch Anti-Wheelspin, Start Sempurna, Auto Shift, Suhu Ban, Cuaca Cerah, Slow Motion+slider, Streak Tidak Putus, Kalah Hadiah Penuh, Tanpa Kerusakan, **FPS Meter Overlay** (baru), **HUD Kecepatan/RPM Besar** (baru).
- **Career**: Uang Tak Terbatas, Hadiah Career+slider pengali hadiah **x2/x5/x10** (berlaku hadiah career, bonus balapan biasa, dan XP), Hadiah & XP Biasa, Buka Kota/Lawan, Belanja Gratis, Jual Harga Penuh, Consumable Tak Habis, **Auto Repair Setelah Balapan** (baru), **Auto Isi Nitro Setelah Balapan** (baru).
- **Garasi**: starter, tambah uang, buka mobil, upgrade maks, isi/perbaiki, velg, XP, swap, streak maks, perbaiki semua, isi semua.
- **Aksi**: **Preset Mode Santai/Balap/Maksimal** (baru, kombinasi toggle persis, sisanya OFF), **Simpan/Muat Profil Toggle** (baru, tersimpan di `user://modmenu_xd.cfg` bagian `[profile]` beserta slider), Matikan Semua Fitur, Reset Posisi Tombol xD.
- **Info**: versi v5, status kunci+alasan, jumlah aktif, saldo career/utama, mobil career aktif, pengali hadiah, log terakhir, Reset Posisi, Matikan Semua.

Perilaku v4 dipertahankan: FAB xD drag (ketuk singkat buka panel, tahan-geser >14px pindah), posisi tersimpan di cfg + clamp safe area, panel clamp mengikuti FAB, multitouch per-jari, status KUNCI+alasan, toast, tanpa scroll, layer 129, self-heal, log.

Fitur baru: preset; profil tersimpan; slider grip/bobot/nitro kW/pengereman/pengali hadiah; auto repair+auto nitro sekali per balapan offline saat transisi `finished` di `mod_race_tick` (mobil career aktif); FPS meter (`Engine.get_frames_per_second`); HUD km/jam+RPM+gigi dari player `v`/`rpm`/`gear`. Semua default OFF.

Batas tetap: offline/career saja; online/duel/pink slips/gauntlet/mexico wager/pasar online/leaderboard terkunci, submit leaderboard diblokir saat fitur balap aktif; DLC/berbayar tidak dibuka; uang career dalam batas game. Tidak ada jaminan lolos deteksi; mod untuk online berisiko ban.

## Verifikasi

- Harness Godot 4.5 headless, script asli + overlay penelan sentuhan: **131 assert PASS, 0 FAIL** — assert v4 (drag FAB, multitouch, clamp, persistensi, tiap fitur mengubah nilai lalu restore) plus 6 tab pindah via sentuh, tombol Performa di viewport, panel karbon border merah, preset Santai/Balap/Maksimal menyalakan kombinasi persis, profil simpan -> matikan semua -> muat memulihkan toggle+slider, slider grip/bobot/pengereman/nitro/hadiah x10 mengubah nilai game & restore saat OFF, auto repair/nitro hanya setelah finish dan sekali per balapan (jalan lagi balapan berikutnya), FPS/HUD tampil dan sembunyi saat OFF.
- Batas harness: scene penuh tidak dimuat (aset tidak ada), rasa drag/sentuh HP asli belum terbukti.
- Bytecode GDRE 4.5.0; hanya `game.gdc` berubah, main/menu/career identik v4. Repack dari APK v4, sparsepck size+MD5 `game.gdc` diperbarui (173.621 byte), zipalign lolos, zip utuh 4.093 file, badging sama, apksigner v2+v3 true sertifikat sama v4.
- APK final diekstrak + decompile ulang: blok v5, 6 tab, preset/profil/FPS/HUD/auto terkonfirmasi, tidak ada ungu; MD5 `.gdc` cocok hasil compile.
- BELUM dites di HP asli.

## Tes untuk Putri (jawab persis per nomor)

1. Install v5 menimpa v4 (tanpa uninstall). FAB xD merah muncul?
2. Ketuk FAB — panel karbon merah/oranye, 6 tab Performa|Balapan|Career|Garasi|Aksi|Info, tanpa ungu?
3. Ketuk tiap tab — pindah halaman, tab aktif merah, semua tombol muat tanpa scroll?
4. Aksi: Preset Mode Balap — toggle Performa menyala kombinasi, lalu Matikan Semua — semua OFF?
5. Aksi: atur beberapa toggle, Simpan Profil, Matikan Semua, Muat Profil — toggle kembali seperti tersimpan?
6. Balapan: FPS Meter + HUD Besar ON, balapan vs CPU offline — FPS pojok kanan atas, kecepatan/RPM/gigi besar di bawah?
7. Career: Auto Repair + Auto Isi Nitro ON, selesaikan balapan offline — toast auto muncul, mobil career 100% dan nitro penuh?
8. Performa: slider grip/bobot/pengereman/nitro digeser — nilai berubah dan terasa di balapan?
9. Tahan-geser FAB ke posisi lain, tutup-buka game — posisi tetap?
Bila gagal, sebutkan nomornya dan teks status/toast persisnya.
