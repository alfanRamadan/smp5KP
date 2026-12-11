# Web Profil dan Layanan SMPN 5 Kota Kupang

Sistem informasi berbasis web untuk profil sekolah, publikasi, dan layanan administrasi
SMP Negeri 5 Kota Kupang. Dibuat sebagai proyek Kerja Praktek, Program Studi Ilmu Komputer,
Universitas Nusa Cendana (2026).

Dokumen ini untuk **pengembang** yang ingin menjalankan atau membaca kodenya. Panduan pemasangan
di server, yang ditujukan kepada pengelola hosting, ada di [DEPLOY.md](DEPLOY.md).

> **Repositori ini hanya berisi kode.** Data sekolah (isi database dan berkas unggahan) tidak
> disertakan karena memuat data pribadi pemohon. Instalasi baru dimulai dari database kosong.

## Daftar isi

- [Fitur](#fitur)
- [Teknologi](#teknologi)
- [Persyaratan](#persyaratan)
- [Menjalankan di komputer lokal](#menjalankan-di-komputer-lokal)
- [Pengujian](#pengujian)
- [Pemasangan di server](#pemasangan-di-server)
- [Susunan folder](#susunan-folder)
- [Keamanan dan data pribadi](#keamanan-dan-data-pribadi)
- [Batasan](#batasan)
- [Lisensi dan kredit](#lisensi-dan-kredit)

## Fitur

**Halaman publik** (pengunjung tidak perlu login)

- Profil sekolah, guru dan staf, fasilitas dan galeri, berita, prestasi, pengumuman, informasi
  SPMB, serta dokumen dan tautan.
- Empat layanan daring. Setiap pengajuan mendapat kode unik untuk Cek Status.

| Layanan | Keterangan |
|---|---|
| Kunjungan Tamu | Pengajuan kunjungan, surat resmi opsional |
| Kegiatan Sekolah | Pendaftaran dengan kuota |
| Lomba | Pendaftaran tunggal atau tim, hasil juara dicatat panitia |
| Peminjaman Sarana dan Barang | Cek stok dan bentrok jadwal, surat peminjaman berformat Word |

**Panel admin** (`/admin`)

- Pengelolaan seluruh konten dan verifikasi pengajuan.
- Akses per role: Operator, Berita, Galeri, SPMB, Akademik, Kunjungan, Kegiatan, Lomba,
  Reservasi. Satu akun boleh memiliki beberapa role; role Operator hanya dimiliki satu akun.
- Kelola Akun (hanya Operator), log aktivitas, grafik layanan, dan riwayat peminjaman yang dapat
  diunduh sebagai spreadsheet.

## Teknologi

- PHP 8.4.1 atau lebih baru, Laravel 13
- MySQL 8 (database pengembangan: MySQL 8.4); MariaDB 10.4+ dapat dicoba
- Blade, CSS, dan JavaScript biasa (`public/assets`), tanpa npm atau Vite
- PHPUnit untuk pengujian otomatis

## Persyaratan

| Kebutuhan | Keterangan |
|---|---|
| PHP | 8.4.1 atau lebih baru |
| Ekstensi PHP | `pdo_mysql`, `mbstring`, `openssl`, `zip`, `fileinfo`, `dom`, `xml`, `ctype`, `tokenizer`, `curl`; `pdo_sqlite` untuk pengujian |
| Composer | Versi 2 |
| Database | MySQL 8 atau MariaDB 10.4+ |
| Git | Untuk mengunduh repositori |

Node.js dan npm **tidak diperlukan**. Aplikasi juga tidak memakai cron, queue worker, atau
pengiriman email.

## Menjalankan di komputer lokal

Contoh di Windows dengan Laragon dan PowerShell.

```powershell
git clone https://github.com/alfanRamadan/smp5KP.git web-smpn5
cd web-smpn5
composer install
Copy-Item .env.example .env
php artisan key:generate
```

Buat database kosong bernama `smpn5_db`, lalu sesuaikan isi `.env`:

```dotenv
APP_ENV=local
APP_DEBUG=true
ADMIN_PASSWORD=isi_kata_sandi_awal
```

Sesuaikan juga `DB_USERNAME` dan `DB_PASSWORD` bila berbeda. Kemudian:

```powershell
php artisan migrate
php artisan db:seed
php artisan storage:link
php artisan serve
```

Buka `http://localhost:8000`. Login admin memakai username `operator` dan kata sandi dari
`ADMIN_PASSWORD`. Setelah berhasil masuk, kosongkan lagi nilai `ADMIN_PASSWORD` di `.env`.

`db:seed` juga mengisi konten publik (profil, guru tanpa NIP, berita, prestasi, slide, dan lainnya),
sehingga web langsung tampil berisi. Akun lain, NIP guru, dan data pengajuan tidak ikut.

## Pengujian

```powershell
php artisan test
```

Pengujian memakai database SQLite sementara di memori (ekstensi `pdo_sqlite`), sehingga data
asli tidak tersentuh.

## Pemasangan di server

Langkah lengkap untuk pengelola hosting ada di [DEPLOY.md](DEPLOY.md). Semua yang diperlukan sudah
ada di repositori ini; database diisi dengan `php artisan migrate` lalu `php artisan db:seed`.
Setelah web berjalan, database di server menjadi sumber data dan `git pull` hanya memperbarui kode.

Untuk Coolify, tersedia [Dockerfile](Dockerfile) berbasis **PHP 8.4.28 + Apache**.
Pengaturan environment, database, dan volume dijelaskan di
[panduan Coolify](DEPLOY.md#9-deployment-di-coolify-dockerfile).

## Susunan folder

| Folder | Isi |
|---|---|
| `app/` | Controller, model, validasi (Form Request), dan kelas pendukung |
| `database/` | Migrasi dan seeder |
| `resources/views/` | Tampilan Blade (publik dan admin) |
| `resources/templates/` | Template surat peminjaman |
| `public/assets/` | CSS, JavaScript, dan gambar bawaan |
| `routes/web.php` | Daftar alamat halaman beserta pembatasan akses |
| `tests/` | Pengujian otomatis |

Folder `docs/` (laporan dan catatan pengembangan) dan `tools/` (skrip bantu di komputer
pengembang) tidak disertakan di repositori ini.

## Keamanan dan data pribadi

- Registrasi publik tidak ada. Akun dibuat oleh Operator.
- Kode unik acak, formulir publik dibatasi (*throttle*) dan memakai *honeypot*.
- Unggahan dibatasi PDF, JPG, atau PNG dan disimpan di penyimpanan privat bila memuat data
  pribadi.
- Data pemohon hanya dapat dilihat pengelola yang berwenang, mengacu pada UU PDP No. 27 Tahun
  2022.
- Berkas `.env`, ekspor database, dan isi `storage/` tidak boleh dimasukkan ke repositori.

## Batasan

- Tidak ada notifikasi otomatis (email atau WhatsApp). Pengingat jatuh tempo dikirim manual oleh
  pengelola.
- Persetujuan pengajuan tetap dilakukan oleh admin.
- SPMB hanya publikasi informasi dan tautan ke portal resmi Dinas, bukan pendaftaran.

## Lisensi dan kredit

Dibuat untuk keperluan Kerja Praktek di Program Studi Ilmu Komputer, Universitas Nusa Cendana,
bekerja sama dengan SMP Negeri 5 Kota Kupang.

Repositori publik ini dimaksudkan sebagai dokumentasi dan bahan penilaian akademik. Belum ada
lisensi penggunaan ulang; untuk keperluan di luar itu, silakan hubungi pemilik repositori. Saran
dan laporan masalah dapat dikirim lewat menu **Issues**.
