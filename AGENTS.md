# AGENTS.md: Jahitin

Ikuti aturan di `../../AGENTS.md`. Berkas ini hanya memuat yang khusus untuk produk ini dan tidak boleh bertentangan dengan aturan root.

## Model

Satu pemesan per instalasi, bukan multi-tenant. Penyesuaian oleh pemesan lewat konfigurasi (nama, logo, warna, isi).

## Aturan khusus produk

Belum ada. Tambahkan hanya setelah lingkup produk ditetapkan pemilik; jangan mengarang lingkup atau fitur.

## Struktur kode

- `app/`: aplikasi Flutter Android.
- `pocketbase/`: tempat migrasi dan hook PocketBase; biner dan data tidak masuk repositori.

Aturan akses per peran ditegakkan di server (aturan koleksi PocketBase), bukan hanya di aplikasi.

## Pertanyaan terbuka

(Kosong. Tulis di sini bila ada keputusan produk atau keamanan yang tidak bisa dipastikan.)
