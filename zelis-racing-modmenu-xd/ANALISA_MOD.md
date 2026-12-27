# ZelisRacing 4.0 — Mod Menu xD v7

File hasil: `ZelisRacing4_0-ModMenu-xD-v7.apk`
- Ukuran: 169.240.640 byte
- SHA-256: `32e98b7e0e8b9731b394d06279a5346164d75608847b090b5e5a3f0ed7beaddc`
- Package sama: `com.example.zelisracing`, versionCode 40, versionName 1.0.0, minSdk 24, targetSdk 36
- Ditandatangani kunci yang sama dengan v4/v5/v6 (sertifikat SHA-256 `258c8581...458cbb`, apksigner v2+v3 valid) — **bisa install menimpa v6** tanpa uninstall. Dari v3 ke bawah tetap harus uninstall dulu (kunci berbeda sejak v4), cloud backup/restore dalam game dulu bila progres penting.

## Baru di v7 (semua jalur terbukti di script decompile, default OFF, terkunci offline)

- **Performa**: Lintasan Kering Total (`wet=0`), Respons Gas Instan (`thr_pos=1` saat gas), Idle Balap Tinggi + slider tambahan idle 0–1500 RPM (`IDLE`), Burnout Bonus Maksimal (`bo_temp=1`), Anti Pasir & Lumpur (`sand_dmg/sand_imp=0`, `wet=0`). Semua restore ke nilai asli saat OFF.
- **Balapan**: Lampu Shift RPM (tulisan SHIFT saat RPM mendekati limiter), statistik sesi diperluas: persen menang, ET terakhir, rata-rata ET.
- **Career**: Klaim Bonus Mingguan (+5.000.000 uang career, +10.000 XP, sekali per 7 hari), Reset Statistik Sesi.
- **Garasi**: Buka Semua Exhaust, Buka Trailer/Pod/Throttle/Trumpet, Ban Drag Semua Mobil Career, Servis Penuh Semua Mobil (perbaiki + isi nitro/methanol).
- **Aksi**: Preset Mode Hujan dan Mode Street (total 7 preset).
- Panel premium v6 dirapatkan (toggle/slider/tab lebih ringkas) supaya tab Performa yang bertambah tetap muat tanpa scroll di 1280x720.

Fitur v6 dipertahankan: boost turbo + slider, rasio gigi rapat + slider, tekanan ban drag, suspensi kaku, kopling kilat, HUD Pro, statistik sesi, bonus harian, latihan reaksi start, upgrade/cat massal career, preset Drag/Hemat, profil 1/2/3, ekspor/impor profil. Fitur v5 ke bawah juga utuh: 6 tab karbon merah/oranye tanpa ungu, FAB xD drag posisi tersimpan, multitouch per jari, status KUNCI + alasan, toast, layer 129, self-heal, log.

Batas tetap: offline/career saja; online/duel/pink slips/gauntlet/mexico wager/pasar online/leaderboard terkunci, submit leaderboard diblokir saat fitur balap aktif; DLC/berbayar tidak dibuka; uang career dalam batas game. Tidak ada jaminan lolos deteksi; mod untuk online berisiko ban. Yang tidak dibuat karena jalurnya tidak terbukti: jumlah lawan CPU, kamera tambahan, waktu lintasan.

## Verifikasi

- Harness Godot 4.5 headless, script asli + overlay penelan sentuhan: **188 assert PASS, 0 FAIL** (162 assert v6 dipertahankan + 26 baru: fitur performa v7 mengubah nilai lalu restore, lampu shift tampil/sembunyi, preset Hujan/Street, bonus mingguan sekali seminggu, reset statistik, exhaust/extras/ban drag/servis massal, ET terakhir/rata-rata, semua tombol 6 tab di viewport 1280x720).
- Bytecode GDRE 4.5.0; hanya `game.gdc` berubah dari v6 (188.130 byte, MD5 `211936b50984d59a7a83b03ea7c67a47`), sparsepck size+MD5 diperbarui, zipalign lolos, zip utuh 4.093 file, badging sama, apksigner v2+v3 true sertifikat sama v4/v5/v6.
- APK final diekstrak + decompile ulang: blok v7, fitur baru, dan preset terkonfirmasi; MD5 `.gdc` cocok hasil compile.
- BELUM dites di HP asli.

## Tes untuk Putri (jawab persis per nomor)

1. Install v7 menimpa v6 (tanpa uninstall). Panel judul v7, 6 tab, semua tombol muat tanpa scroll?
2. Performa: toggle baru Lintasan Kering/Respons Gas/Idle Balap/Burnout/Anti Pasir ON/OFF, slider idle digeser?
3. Balapan offline lintasan hujan/pasir dengan Lintasan Kering + Anti Pasir ON — grip terasa kering?
4. Balapan: Lampu Shift ON — tulisan SHIFT muncul dekat limiter?
5. Selesai balapan offline, tab Info — statistik persen menang/ET terakhir/rata-rata tampil?
6. Career: Bonus Mingguan cair sekali, klaim kedua ditolak? Reset Statistik mengosongkan?
7. Garasi: Exhaust/Trailer-Pod/Ban Drag/Servis Semua berjalan dengan toast hasil?
8. Aksi: Preset Mode Hujan dan Mode Street menyalakan kombinasi?
9. Tahan-geser FAB, tutup-buka game — posisi tetap? Multitouch sambil tahan GAS tetap merespons?
10. Mode online/duel — status KUNCI + alasan, fitur tidak bisa diaktifkan?
Bila gagal, sebutkan nomornya dan teks status/toast persisnya.
