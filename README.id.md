<div align="right">

[English](README.md) · **Bahasa Indonesia**

</div>

# Jahitin: pesanan, ukuran, dan upah penjahit dalam satu aplikasi

[![Flutter](https://img.shields.io/badge/Flutter-02569B?style=flat-square&logo=flutter&logoColor=white)](#tech-stack)
[![SQLite](https://img.shields.io/badge/SQLite-003B57?style=flat-square&logo=sqlite&logoColor=white)](#tech-stack)
[![Go](https://img.shields.io/badge/Go-00ADD8?style=flat-square&logo=go&logoColor=white)](#tech-stack)
[![WhatsApp](https://img.shields.io/badge/WhatsApp-25D366?style=flat-square&logo=whatsapp&logoColor=white)](#tech-stack)

Jahitin mengelola satu usaha jahit atau konveksi: ukuran badan pelanggan, pesanan per model, tahap produksi, jadwal fitting, stok kain dan aksesori, upah per potong, serta uang muka dan pelunasan. Pemilik mencatat pelanggan dan ukurannya, membuat pesanan dari model yang dipilih, dan menerima uang muka. Sistem membuat tugas per tahap (potong, jahit, finishing), mencadangkan kain dan aksesori, menjadwalkan fitting, lalu menghitung upah penjahit dari tugas yang selesai. Pelunasan dicatat saat pengambilan.

**Bentuk produk:** aplikasi Android untuk pemilik dan penjahit yang bekerja offline, dengan layanan sinkronisasi (PocketBase) di server milik usaha itu sendiri.

## Daftar isi

- [Latar belakang](#latar-belakang)
- [Peran dan hak akses](#peran-dan-hak-akses)
- [Fitur](#fitur)
- [Manfaat](#manfaat)
- [Referensi desain](#referensi-desain)
- [Arsitektur](#arsitektur)
- [Tech stack](#tech-stack)
- [Model data](#model-data)
- [Alur utama](#alur-utama)
- [Keamanan dan keandalan](#keamanan-dan-keandalan)
- [Pengujian](#pengujian)
- [Fase pengembangan](#fase-pengembangan)
- [Penyesuaian](#penyesuaian)
- [Status](#status)
- [Memulai](#memulai)
- [Penulis](#penulis)

## Latar belakang

Ukuran badan pelanggan ditulis di buku atau obrolan dan hilang saat pelanggan kembali. Pesanan tercecer, tahap produksi hanya diketahui dengan bertanya, fitting bentrok, kain habis tanpa disadari, upah penjahit dihitung manual dan sering diperdebatkan, dan uang muka bercampur dengan uang harian.

Penjahit bekerja berpindah-pindah dan sering tanpa komputer, tetapi hampir semuanya punya ponsel Android. Ukuran yang tersimpan membuat pelanggan lama mudah dilayani lagi, dan upah per potong yang tercatat mengurangi perselisihan.

## Peran dan hak akses

Satu pemesan per instalasi, bukan multi-tenant: satu usaha jahit memiliki satu instalasi. Peran adalah kontrol akses di dalam satu usaha itu, ditegakkan di server lewat aturan akses PocketBase. Menyembunyikan layar di aplikasi bukan kontrol akses.

| Peran | Siapa | Boleh | Tidak boleh |
| --- | --- | --- | --- |
| **Pemilik** | Pemilik usaha | Semuanya: model dan harga, tarif upah, tahap, kain dan stok, aturan uang muka dan pembatalan, penjahit, kasbon, periode upah, laporan, cadangan, pengaturan | Mengubah atau menghapus log audit, atau mengubah periode upah yang sudah dibayar (koreksi berupa penyesuaian baru) |
| **Kasir / admin** | Staf konter atau kantor | Mendaftarkan pelanggan dan ukuran, membuat dan mengubah pesanan, menerima uang muka dan pelunasan, menjadwalkan fitting, mengirim pesan ke pelanggan, melihat status pesanan dan stok, melihat laporan tanpa data upah | Mengubah harga, tarif upah, atau aturan, melihat upah dan kasbon penjahit, membatalkan pesanan setelah dipotong tanpa pemilik |
| **Penjahit** | Pemotong, penjahit, atau finishing | Melihat dan memperbarui hanya tugasnya sendiri, menandai tahap selesai, mencatat pemakaian kain sebenarnya saat memotong, melihat ukuran dan catatan di lembar kerjanya, melihat ringkasan dan slip upah sendiri | Melihat tugas atau upah penjahit lain, melihat nomor telepon atau pembayaran pelanggan, mengubah pesanan, melewati atau membuka kembali tahap |

Aksi sensitif (ganti model setelah dipotong, pembatalan setelah dipotong, penimpaan harga, penyesuaian upah, koreksi stok di atas nilai tertentu) memerlukan pemilik dan ditulis ke log audit: siapa, apa, mengapa, dan kapan.

## Fitur

**Pelanggan dan ukuran**
- Profil ukuran bernama (misalnya "kemeja", "kebaya") dengan tanggal pengukuran dan nilai dalam sentimeter, dengan sketsa yang menunjukkan ukuran mana yang dimaksud, sehingga penjahit dan kasir memaknai hal yang sama.
- Riwayat versi ukuran: ukuran lama tidak ditimpa, sehingga pesanan lama tetap merujuk ukuran pada saat dibuat, dan pelanggan yang berat badannya berubah mendapat versi baru.
- Ukuran dapat disalin ke pesanan baru dan disesuaikan hanya untuk pesanan itu, dengan perubahan ditampilkan di samping profil.
- Catatan khusus (bahu miring, lengan kiri lebih panjang) tampil di lembar kerja penjahit dan terbawa ke pesanan baru pelanggan yang sama.
- Kontak pelanggan opsional di luar nama dan nomor telepon, dan nomor telepon hanya dipakai untuk mengirim pesan tentang pesanannya sendiri.

**Pesanan dan model**
- Satu pesanan boleh memuat beberapa barang, masing-masing dari satu model di galeri atau permintaan khusus dengan foto acuan.
- Harga dasar per model ditambah ekstra (bordir, furing, ukuran besar, kilat) dan diskon, dengan total dan uang muka minimum ditampilkan sebelum konfirmasi.
- Pesanan seragam massal: satu model, tabel ukuran per orang (nama, ukuran, jumlah), jumlah per ukuran, dan satu daftar tahap per kelompok ukuran; tambahan terlambat setelah dipotong ditolak atau menjadi pesanan baru.
- Ganti model setelah tahap potong ditolak atau dikenai biaya menurut aturan pilihan pemilik.
- Tanggal selesai yang dijanjikan dihitung dari lama tiap tahap dan beban kerja saat ini, yang dapat digeser pemilik; mengubahnya mencatat alasan, dan pelanggan diberi tahu.

**Tahap produksi**
- Tahap tetap: potong, jahit, finishing, siap diambil; tiap tahap ditugaskan ke satu penjahit, dan satu pesanan dapat punya penjahit berbeda per tahap.
- Penjahit membuka tugas (atau memindai kode pesanan) dan mengetuk selesai; waktunya dicatat. Dua perangkat tidak dapat menyelesaikan tugas yang sama dua kali.
- Tahap tidak dapat dilewati; mengembalikan tahap (revisi) memerlukan alasan dan muncul di riwayat.
- Tenggat per pesanan dengan peringatan saat beban penjahit melebihi kapasitas harian, dan daftar terlambat untuk pemilik.
- Cacat yang ditemukan saat finishing dapat mengembalikan barang ke tahap jahit tanpa menghilangkan upah yang sudah didapat pada pengerjaan pertama, dan pengerjaan ulang mengikuti aturan upah pemilik.

**Jadwal fitting**
- Slot fitting per hari dengan durasi tetap dan batas per slot; sistem mencegah pemesanan ganda.
- Pengingat ke pelanggan lewat WhatsApp; pelanggan dapat mengubah waktu hingga batas tertentu; ketidakhadiran dicatat dan slot dapat dipakai lagi.
- Hasil fitting (pas, perbaiki) menjadi tugas revisi yang menambah tahap tanpa mengubah upah yang sudah dibayar, dan dapat menjadwalkan fitting kedua.

**Stok kain dan aksesori**
- Stok kain dalam meter per gulungan atau potongan, dengan batas minimum dan pemasok; aksesori (resleting, kancing, benang) dalam unit.
- Pemakaian per barang dihitung dari standar per model dan ukuran, lalu dikoreksi dengan pemakaian sebenarnya yang dicatat penjahit saat memotong, sehingga standar membaik seiring waktu.
- Kain dicadangkan saat pesanan dikonfirmasi; bila kurang, pesanan ditandai menunggu bahan dan kekurangannya masuk daftar pembelian. Dua pesanan tidak dapat mencadangkan meter terakhir yang sama.
- Kain bawaan pelanggan dicatat terpisah, dengan panjang terukur dan kondisinya, dan tidak masuk stok usaha.
- Sisa kain di atas panjang tertentu dapat disimpan sebagai stok, bukan dihapus.

**Upah penjahit**
- Tarif per potong per jenis barang dan per tahap, dengan tarif khusus per penjahit, dan tarif yang berlaku untuk pesanan massal.
- Upah dihitung dari tugas yang selesai pada periode itu; tugas yang dikembalikan karena cacat dapat dipotong menurut aturan pemilik, dengan alasan di slip.
- Ringkasan mingguan atau dua mingguan, kasbon penjahit dipotong dari pembayaran, dan slip yang dapat dibagikan (gambar atau teks) yang dapat diperiksa penjahit.
- Tugas selesai dikunci setelah periode dibayar; koreksi dicatat sebagai penyesuaian di periode berikutnya, dengan alasan.
- Penjahit hanya melihat upahnya sendiri, tugas demi tugas, sehingga perselisihan dapat diselesaikan dari daftar, bukan dari ingatan.

**Pembayaran dan galeri**
- Persentase uang muka minimum, pelunasan saat pengambilan, dan pembayaran tunai atau transfer yang dicatat manual atau lewat adaptor; pesanan yang diambil dengan sisa tagihan ditandai.
- Pembatalan setelah dipotong: uang muka tidak dikembalikan penuh, menurut kebijakan pemilik, dan hitungan pengembalian ditampilkan sebelum konfirmasi.
- Galeri model dengan foto, harga dasar, dan kebutuhan kain; model dapat disembunyikan tanpa menghapus riwayat.
- Laporan: pendapatan, pesanan terlambat, pemakaian dan sisa kain, upah per penjahit, uang muka yang ditahan, dan piutang pelanggan.

**Administrasi**
- Peran dan penjahit dapat ditambah atau dinonaktifkan; penjahit yang dinonaktifkan tetap punya riwayat tetapi tidak dapat masuk.
- Ekspor pelanggan, pesanan, dan upah ke CSV, serta cadangan harian dengan pemulihan yang terdokumentasi.
- Log audit yang hanya ditambah, dapat disaring menurut pengguna, aksi, dan tanggal.

## Manfaat

**Untuk pemilik:** ukuran tidak hilang, tahap dan beban kerja terlihat, kain terkendali, dan upah dihitung dengan adil serta dapat dijelaskan.

**Untuk penjahit:** lembar kerja yang jelas, catatan upah yang dapat diperiksa, dan lebih sedikit perdebatan saat gajian.

**Untuk pelanggan:** pesanan dikenali tanpa mengukur ulang, jadwal fitting jelas, dan perkiraan selesai dapat dipercaya.

## Referensi desain

Mengikuti `../../refrensi-design/web/landing-gauchere-fashion.png`. Isi gambar: latar putih polos dengan foto hitam-putih, judul merek raksasa dengan huruf tebal rapat, menu teks huruf kapital kecil (COLLECTIONS, ABOUT, SEARCH, CART), bagian "NEW ARRIVALS" dengan tautan "SEE ALL" berpanah, dan kolase foto bersudut tajam tanpa bayangan. Dipakai untuk Jahitin: galeri model mengambil tata letak kolase foto dan judul tebal bergaya editorial, palet hitam-putih dengan satu warna aksen untuk status tahap, dan tautan teks dengan panah untuk aksi. Layar kerja penjahit lebih padat dan lebih besar demi keterbacaan dan tidak meniru tipografi tampilan.

## Arsitektur

```mermaid
flowchart LR
    A["Aplikasi Flutter<br/>pemilik, kasir, penjahit"] --> B["SQLite lokal"] -- "sinkron" --> C["PocketBase (Go)"]
    C --> D[("SQLite")]
    C --> E["Penyimpanan berkas"]
    C -. "adaptor" .-> F["WhatsApp, pembayaran"]
```

## Tech stack

Pengguna memakai ponsel Android kelas menengah di bengkel dengan sinyal tidak stabil, dan datanya kecil. Usahanya kecil, jadi server harus murah dan mudah dipulihkan.

| Lapisan | Teknologi | Alasan |
| --- | --- | --- |
| Aplikasi | Flutter (Android) dengan SQLite lokal | Mencatat tahap dan ukuran tanpa sinyal, lalu sinkron saat terhubung. |
| Backend | PocketBase (Go, SQLite) | Satu biner berisi autentikasi, API, aturan akses, dan penyimpanan berkas; ringan di VPS kecil dan mudah dicadangkan. |
| Database | SQLite bawaan PocketBase, satu per pemesan | Cukup untuk satu usaha; bukan multi-tenant. |
| Sinkronisasi | Antrean perubahan lokal dengan penyelesaian konflik per tahap | Dua perangkat tidak menimpa tugas yang sama. |
| Berkas | Penyimpanan berkas PocketBase | Foto model dan foto acuan pesanan. |
| Integrasi | WhatsApp dan pembayaran lewat adaptor | Dapat dimatikan lewat konfigurasi. |
| Mutu | flutter analyze dan flutter test | Satu perintah, dijalankan di CI. |

## Model data

User, Customer, MeasurementProfile, MeasurementVersion, Model, Order, OrderItem, BulkSizeRow, Stage, Task, Tailor, WageRate, WagePeriod, WageAdjustment, Advance, FittingSlot, Fabric, Accessory, StockMovement, Reservation, Payment, SyncOperation, AuditLog.

## Alur utama

- **Pesanan:** `menunggu uang muka`, `terkonfirmasi`, `dipotong`, `dijahit`, `finishing selesai`, `fitting` (bila ada), `siap diambil`, `lunas dan diambil`. Cabang: `revisi` dari fitting kembali ke jahit, `menunggu bahan`, `dibatalkan` (kebijakan uang muka) dan `terlambat` (peringatan).
- **Tugas:** `ditugaskan`, `berjalan`, `selesai`; menyelesaikan tugas membuat catatan upah dan koreksi pemakaian stok, dan setiap perubahan status masuk log audit.
- **Sinkronisasi:** perubahan diantrekan di perangkat dengan id unik, dikirim saat terhubung dan diakui; duplikat diabaikan, dan dua perangkat yang mengubah tugas sama diselesaikan dengan aturan tahap (penyelesaian pertama menang, yang lain ditandai untuk ditinjau).
- **Periode upah:** `terbuka`, `dihitung`, `dibayar` lalu terkunci; koreksi berikutnya masuk ke periode selanjutnya sebagai penyesuaian.
- **Fitting:** `terjadwal`, `selesai` dengan hasil, atau `tidak hadir`; hasil "perbaiki" membuat tugas revisi.
- **Cadangan kain:** kain `dicadangkan` saat konfirmasi, `terpakai` saat potong dengan pemakaian sebenarnya, dan `dilepas` saat pembatalan.

## Keamanan dan keandalan

- Hak akses per peran diperiksa di server; penjahit hanya melihat tugas dan upahnya sendiri.
- Data ukuran dan kontak dibatasi pada peran yang membutuhkannya.
- Uang disimpan sebagai rupiah bilangan bulat, tidak pernah floating point.
- Log audit hanya ditambah; periode upah yang sudah dibayar dan pembayaran tercatat dikoreksi hanya dengan entri baru.
- Cadangan harian berkas SQLite ke penyimpanan terenkripsi, dengan tes pemulihan.
- Aplikasi aman bila terputus di tengah sinkronisasi: perubahan dikirim ulang secara idempoten, dan tugas tidak pernah hilang saat aplikasi ditutup.
- Ponsel yang hilang atau diganti kehilangan akses saat pemilik menonaktifkan penggunanya.

## Pengujian

- Tes unit untuk perhitungan upah (tarif, potongan, kasbon, penyesuaian), pemakaian kain, dan uang muka.
- Tes konflik sinkronisasi dengan dua perangkat pada tugas yang sama, dan unggahan ganda.
- Tes offline: berjam-jam bekerja tanpa sinyal, lalu sinkron.
- Tes konkurensi untuk mencadangkan kain terakhir.
- Alur pesanan sampai lunas termasuk revisi fitting dan pembatalan setelah dipotong.
- Tes hak akses untuk setiap peran terhadap setiap koleksi dan aturan.
- Pemulihan dari cadangan.

## Fase pengembangan

1. Pelanggan, ukuran, galeri model, dan pesanan dengan uang muka.
2. Tahap produksi, tugas penjahit, dan stok kain.
3. Jadwal fitting, upah per potong, kasbon, dan slip.
4. Pesanan seragam massal, laporan, dan pengingat otomatis.

## Penyesuaian

Nama usaha, logo, dan warna; daftar model dan harga; tahap; tarif upah; persentase uang muka; aturan ganti model dan pembatalan; slot fitting dan batas waktunya; waktu pengingat; serta templat pesan, semuanya lewat konfigurasi.

## Status

Kerangka proyek terpasang: aplikasi Flutter Android (`app/`) dengan tes awal yang lulus dan CI, serta folder `pocketbase/` yang disiapkan untuk migrasi dan hook. Fitur belum diimplementasikan.

Belum terverifikasi: aplikasi belum dibangun menjadi APK atau dijalankan di ponsel maupun emulator, dan PocketBase belum terpasang atau dikonfigurasi di repositori ini, sehingga belum ada koleksi, aturan akses, atau sinkronisasi yang dicoba.

## Memulai

### Prasyarat

- Flutter 3.44+ (Dart 3.12+)
- PocketBase dibutuhkan nanti, bukan untuk kerangka (unduh biner dari halaman rilis proyeknya)

### 1. Aplikasi

```bash
cd app
flutter pub get
flutter run                  # butuh emulator atau perangkat Android
```

### 2. Server (nanti)

```bash
cd pocketbase
./pocketbase serve           # setelah menaruh biner PocketBase di folder ini (belum diuji)
```

### Tes

```bash
cd app && flutter analyze && flutter test
```

### Penerapan

Jalankan PocketBase di VPS usaha di belakang reverse proxy dan bangun rilis Android dengan `flutter build apk`. Kontainerisasi dibuat manual di VPS dan bukan bagian repositori ini.

## Penulis

**Rizky Eka Haryadi**  
[GitHub](https://github.com/Rizky28eka) · [LinkedIn](https://www.linkedin.com/in/rizky28eka/) · [Portfolio](https://heyeka.io)
