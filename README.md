# TWOGETHER — Starter project

## Struktur
- `index.html`: kerangka halaman.
- `css/style.css`: tampilan responsif sky-blue/white dan Liquid Glass.
- `js/config.js`: konfigurasi Supabase publik.
- `js/app.js`: interaksi aplikasi, autentikasi dasar, navigasi, dan fitur demo lokal.
- `database/schema.sql`: skema database dan RLS dasar.
- `manifest.json` + `service-worker.js`: fondasi PWA.
- `assets/icons/`: ikon PWA.

## Menjalankan di Android
1. Ekstrak ZIP.
2. Buka folder `TWOGETHER_FULL` di Acode atau TrebEdit.
3. Buka `index.html`, lalu jalankan Preview.
4. Untuk login online, buat proyek Supabase dan isi `SUPABASE_URL` serta `SUPABASE_ANON_KEY` di `js/config.js`.

## Supabase
1. Buat proyek di Supabase.
2. Buka SQL Editor, jalankan isi `database/schema.sql`.
3. Buat bucket Storage bernama `couple-media` dengan akses **private**.
4. Aktifkan provider Email di Authentication. Untuk Google OAuth, konfigurasi Google provider dan redirect URL di Supabase.
5. Tambahkan URL website pada Authentication > URL Configuration.

## Penting
Ini adalah fondasi proyek lengkap yang dapat dikembangkan. Login email/password dan Google OAuth sudah disiapkan pada frontend, tetapi sistem undangan pasangan, persetujuan anggota, sinkronisasi dua perangkat, unggah media ke Supabase Storage, dan kebijakan Storage belum dihubungkan ke UI. Fitur demo seperti kenangan/surat/tanggal saat ini tersimpan lokal pada perangkat/browser dan tidak otomatis tersinkron.
Jangan pernah menaruh `service_role` key atau secret Google OAuth di frontend. Hanya gunakan anon/publishable key.
