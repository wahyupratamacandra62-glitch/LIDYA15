# LIDYA 15

Dashboard React + Tailwind, mobile-first, dengan Supabase Auth/Database scaffolding dan mode demo.

## Jalankan lokal
1. Install Node.js 20+.
2. `npm install`
3. `npm run dev`
4. Buka alamat lokal dari Vite.

Tanpa environment Supabase, aplikasi berjalan dalam mode demo. Tombol "Masuk" memakai akun demo dan tidak meminta password. Mode demo bukan autentikasi produksi.

## Hubungkan Supabase
1. Buat project Supabase.
2. Jalankan `supabase-schema.sql` di SQL Editor.
3. Salin `.env.example` menjadi `.env.local`.
4. Isi `VITE_SUPABASE_URL` dan `VITE_SUPABASE_ANON_KEY`.
5. Aktifkan Email/Password di Supabase Auth.
6. Buat akun admin melalui proses signup biasa, lalu promosikan secara manual lewat SQL dengan UUID akun yang sudah diverifikasi.

Jangan pernah menaruh `service_role` key di frontend. Gunakan anon key saja; semua akses data wajib dibatasi RLS. Untuk produksi, pindahkan perubahan saldo, persetujuan pencairan, dan perubahan harga ke Edge Functions/server-side dengan validasi dan audit log. Jangan mempercayai role dari localStorage atau state browser.

## Batas keamanan produk
Form Stor hanya untuk pekerjaan digital yang sah. Jangan meminta, menerima, atau menyimpan password Gmail, OTP, kode pemulihan, cookie sesi, atau data untuk mengambil alih akun. Hindari fitur checker yang memeriksa kredensial pihak ketiga.
