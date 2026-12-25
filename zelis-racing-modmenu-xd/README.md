# Zelis Racing ModMenu xD v5

Mod menu untuk Zelis Racing 4.0 (Godot), khusus mode **offline** (balapan vs CPU, career, free drive). Mode online, duel, pasar online, leaderboard, dan taruhan tetap terkunci. Mobil berbayar/DLC tidak dibuka.

UI v5: tema karbon hitam + merah/oranye balap + putih (tanpa ungu), tombol xD bisa di-drag dan posisinya tersimpan, panel 6 tab.

## Fitur per tab

- **Performa** — tenaga + slider, grip + slider pengali, mobil ringan + slider bobot, shift kilat, limiter RPM, aero, pengereman + slider, top speed, final drive, nitro + slider kW.
- **Balapan** — CPU diperlambat + slider torsi, CPU start telat, launch anti-wheelspin, start sempurna, auto shift sempurna, suhu ban ideal, cuaca cerah, slow motion + slider, streak tidak putus, kalah hadiah penuh, tanpa kerusakan, FPS meter, HUD kecepatan/RPM besar.
- **Career** — uang career tak terbatas (dalam batas game), hadiah + slider pengali x2/x5/x10, XP balapan biasa, buka semua kota/lawan, belanja career gratis, jual mobil harga penuh, consumable tak habis, auto repair, auto nitro.
- **Garasi** — ambil starter, tambah uang career, buka semua mobil career, upgrade maks, isi nitro/methanol & perbaiki, buka semua velg, tambah XP, swap mesin terbaik gratis, streak maks, perbaiki semua mobil, isi semua nitro/methanol.
- **Aksi** — preset Mode Santai / Mode Balap / Mode Maksimal, simpan & muat profil toggle, matikan semua fitur, reset posisi tombol xD.
- **Info** — versi, status offline/terkunci, jumlah fitur aktif, saldo career, mobil aktif, log terakhir, reset posisi, matikan semua.

Semua fitur default OFF.

## Cara install

1. APK v5 (`ZelisRacing4_0-ModMenu-xD-v5.apk`, 169.228.352 byte, SHA-256 `cda1808c1be5b7e862eee05f92aed1c0c69b99a5444146ed1d24372cb56b70c6`) tidak disertakan di repo ini karena melebihi batas ukuran file GitHub; APK dibagikan terpisah.
2. Dari v4: install langsung menimpa, tanpa uninstall.
3. Dari versi asli atau v3 ke bawah: signature berbeda, jadi backup cloud progres dari dalam game dulu, uninstall versi lama, lalu install v5. Save lokal bisa hilang tanpa backup.

## Isi repo

- `source/mod_v5_block.gd` — source blok mod menu v5 saja (bukan aset/script asli game).
- `ANALISA_MOD.md` — catatan analisa, verifikasi, dan checklist tes.

Verifikasi: harness Godot headless 131 assert lolos, APK final didecompile ulang. Belum dites di HP asli. Tidak ada jaminan lolos deteksi server; jangan pakai mod untuk online.
