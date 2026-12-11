# Panduan Pemasangan di Server

Untuk **pengelola hosting** (dosen atau pihak yang menyiapkan server) Web SMPN 5 Kota Kupang.
Aplikasi Laravel 13 dengan MySQL. Tidak memakai npm/Vite, cron, queue worker, maupun pengiriman
email.

Dokumen ini berisi: apa yang Anda terima, kebutuhan server, langkah pemasangan, pemeriksaan
setelah online, dan perawatan. Perkiraan waktu 30–60 menit bila server sudah siap.

## 1. Yang diterima dari mahasiswa

**Cukup tautan repo:** `https://github.com/alfanRamadan/smp5KP` (publik, bisa di-clone tanpa akun
GitHub). Tidak ada berkas lain yang perlu dikirim: kode, foto dan dokumen publik, serta data awal
konten sudah ada di repo.

## 2. Kebutuhan server

| Kebutuhan | Nilai |
|---|---|
| PHP | 8.4.1 atau lebih baru (**bukan 8.3**) |
| Ekstensi PHP | `pdo_mysql`, `mbstring`, `openssl`, `zip`, `fileinfo`, `dom`, `xml`, `ctype`, `tokenizer`, `curl` |
| Composer | Versi 2 |
| Database | MySQL 8 (atau MariaDB 10.4+) |
| Document root | Diarahkan ke folder **`public/`**, bukan folder proyek |
| HTTPS | Disarankan, dan hampir semua penyedia menyediakan SSL gratis |
| Ruang disk | 1 GB sudah cukup |
| Akses | SSH sangat disarankan; tanpa SSH lihat bagian 4 |

Pengaturan `php.ini`:

```ini
upload_max_filesize = 12M
post_max_size = 110M
max_file_uploads = 20
```

Ekstensi `zip` wajib karena aplikasi membuat surat peminjaman berformat Word.

## 3. Pemasangan

### 3.1 Ambil kode

```bash
git clone https://github.com/alfanRamadan/smp5KP.git web-smpn5
cd web-smpn5
```

### 3.2 Pasang pustaka dan kunci aplikasi

```bash
composer install --no-dev --optimize-autoloader
cp .env.example .env
php artisan key:generate
```

Jangan menjalankan `git add` atau `git commit` di server. Repo bersifat publik dan `.env` berisi
kata sandi.

### 3.3 Isi `.env`

```dotenv
APP_ENV=production
APP_DEBUG=false
APP_URL=https://alamat-domain-anda

DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=nama_database
DB_USERNAME=nama_pengguna
DB_PASSWORD=kata_sandi
```

`APP_DEBUG` wajib `false` agar pesan error tidak membocorkan konfigurasi. `APP_URL` harus memakai
`https` bila SSL sudah aktif.

### 3.4 Isi database

Buat database kosong (`utf8mb4`), isi `ADMIN_EMAIL=smpnegeri5kupang.80@gmail.com` dan
`ADMIN_PASSWORD` (kata sandi sementara yang kuat) di `.env`, lalu:

```bash
php artisan migrate --force
php artisan db:seed --force
```

Hasilnya: akun Operator dan konten publik (profil, guru tanpa NIP, berita, prestasi, slide, dokumen,
pengumuman, SPMB, kegiatan). Login memakai username `operator`, kemudian kosongkan `ADMIN_PASSWORD`.
`db:seed` hanya mengisi tabel yang masih kosong.

> **Jangan** menjalankan `migrate:fresh` atau `db:wipe` pada web yang sudah berjalan. Data di server
> akan terhapus.

### 3.5 Tampilkan foto

```bash
php artisan storage:link
```

Foto dan dokumen publik sudah ikut `git clone` di `storage/app/public`.

### 3.6 Hak akses dan optimasi

```bash
chmod -R 775 storage bootstrap/cache
chown -R www-data:www-data storage bootstrap/cache
php artisan optimize
```

Nama pengguna server web bisa berbeda (`www-data`, `apache`, `nginx`). Jalankan
`php artisan optimize` lagi setiap kali `.env` diubah.

### 3.7 Aktifkan HTTPS

Pasang sertifikat SSL lewat panel hosting (biasanya Let's Encrypt gratis), aktifkan pengalihan
HTTP ke HTTPS, lalu sesuaikan `APP_URL` dan jalankan `php artisan optimize`.

## 4. Bila tidak ada SSH (cPanel atau File Manager)

1. Di komputer Anda, clone repo lalu jalankan `composer install --no-dev --optimize-autoloader`.
2. Karena `artisan` tidak bisa dijalankan di server, siapkan database di komputer Anda: ikuti 3.2
   sampai 3.4 dengan database MySQL lokal, lalu ekspor database itu menjadi berkas `.sql`.
3. Buat `APP_KEY` untuk server dengan `php artisan key:generate --show`, salin nilainya.
4. Zip folder proyek **tanpa** `.env`, lalu unggah dan ekstrak di luar `public_html`.
5. Arahkan document root domain ke folder `public` proyek (menu **Domains**).
6. Buat `.env` lewat File Manager dan tempel `APP_KEY` tadi.
7. Impor berkas `.sql` lewat phpMyAdmin. Bila server memakai MariaDB dan muncul
   `Unknown collation: utf8mb4_0900_ai_ci`, ganti teks itu di berkas `.sql` menjadi
   `utf8mb4_unicode_ci`.
8. Buat pintasan `public/storage`:
   - Lewat **Cron Jobs** sekali jalan:
     `ln -s /home/akun/web-smpn5/storage/app/public /home/akun/web-smpn5/public/storage`
   - Bila symlink dilarang, ubah `config/filesystems.php` pada disk `public` menjadi
     `'root' => public_path('storage'),` lalu salin isi `storage/app/public` ke `public/storage`.

Hosting gratis seperti **InfinityFree** membatasi berkas 10 MB dan tidak mendukung symlink,
sehingga langkah di atas perlu penyesuaian: unggah berkas lewat FTP tanpa ZIP.

## 5. Pemeriksaan setelah online

- [ ] Beranda tampil lengkap dengan foto.
- [ ] Login Operator berhasil, lalu kata sandi diganti.
- [ ] Konten tampil: berita, guru, prestasi.
- [ ] Ajukan satu peminjaman: dapat kode, surat Word terunduh, Cek Status bekerja.
- [ ] Unggah satu foto berita dan tampil di halaman publik.
- [ ] `https://alamat-domain/.env` menghasilkan 404 atau 403 (akses ditolak).
- [ ] Situs dapat dibuka dari ponsel.
- [ ] Hapus pengajuan percobaan yang dibuat saat pemeriksaan.

## 6. Memperbarui kode

```bash
cd web-smpn5
git pull origin main
composer install --no-dev --optimize-autoloader
php artisan migrate --force
php artisan optimize
```

`git pull` hanya memperbarui kode. Database dan berkas unggahan di server tidak tersentuh.
Jangan meng-commit `.env` atau berkas lain di server.

## 7. Masalah yang sering muncul

| Gejala | Penyebab dan solusi |
|---|---|
| Foto tidak tampil | `storage:link` belum dijalankan, foto tidak tersalin, atau `APP_URL` salah |
| Tampilan tanpa warna | `APP_URL` belum `https`, atau document root bukan `public/`. Bila hanya diakses melalui proxy Coolify/Cloudflare, isi `TRUSTED_PROXIES=*`, lalu bangun ulang cache konfigurasi |
| Error 500 | Lihat `storage/logs/laravel.log`; biasanya hak akses `storage` atau isi `.env` |
| 404 pada semua halaman selain beranda | `mod_rewrite` belum aktif. Pada Nginx tambahkan `try_files $uri $uri/ /index.php?$query_string;` |
| Surat atau spreadsheet gagal diunduh | Ekstensi `zip` belum aktif |
| Unggah berkas gagal | Batas `php.ini` pada bagian 2 belum diterapkan |
| Halaman 419 saat mengirim formulir | `APP_URL`/domain tidak cocok, atau folder `storage` tidak bisa ditulis |
| Aplikasi menolak jalan, menyebut PHP 8.4.1 | Versi PHP server masih 8.3; ganti versi PHP domain ke 8.4 atau lebih baru |

## 8. Keamanan dan serah terima

Setelah web berjalan:

1. Hapus berkas `.sql` atau ZIP yang dibuat saat pemasangan.
2. Ganti kata sandi semua akun lewat menu **Kelola Akun**, termasuk Operator.
3. Pastikan `.env` tidak dapat diakses lewat browser dan tidak masuk repositori.
4. Catat jadwal pencadangan database dari penyedia hosting, atau buat sendiri.
5. Catat masa aktif hosting dan domain, serta siapa yang memperpanjang.
6. Berikan ke mahasiswa/sekolah: alamat web, kontak bila bermasalah, dan cara pencadangan.

## 9. Deployment di Coolify (Dockerfile)

### 9.1 Hasil analisis dan isi image

Proyek memakai Laravel 13, Blade dan aset statis; tidak membutuhkan Node.js, npm, queue worker,
atau scheduler. Walaupun `composer.json` menyebut PHP `^8.3`, dependensi Symfony di `composer.lock`
membutuhkan minimal **8.4.1**. Dockerfile mengunci PHP ke **8.4.28** melalui image
`php:8.4.28-apache-bookworm`, memasang `pdo_mysql`, `mbstring`, `zip`, dan OPcache.
Ekstensi standar lain yang diperlukan tersedia pada base image PHP.

Composer hanya dipakai di tahap build untuk memasang dependensi produksi sesuai lockfile.
Apache melayani `/var/www/html/public` pada port internal **34110**, dengan `mod_rewrite` aktif.
Port ini dipilih secara acak sekali dan tetap sama pada setiap deployment.
Batas unggahan mengikuti bagian 2. `.env`, dependensi lokal, database lokal, dan data privat
di `storage` dikecualikan dari build context. Aset publik bawaan tetap disertakan.

### 9.2 Siapkan database dan aplikasi

1. Buat resource **MySQL 8.4** di Coolify, lalu jalankan sampai siap menerima koneksi.
   Gunakan database `utf8mb4` dan kredensial yang disediakan resource tersebut.
2. Tambahkan aplikasi dari repositori Git ini, pilih **Dockerfile** sebagai Build Pack/Build strategy.
3. Atur **Base Directory** ke `/`, **Dockerfile Location** ke `/Dockerfile`, dan **Ports Exposes**
   ke `34110`. Gunakan build target akhir/default (`production`), tanpa custom start command.
4. Atur domain HTTPS aplikasi. Proxy Coolify meneruskan permintaan ke HTTP port 34110 di container.
   Tidak perlu memetakan port container langsung ke port publik server.
5. Pastikan aplikasi dan database berada dalam jaringan Docker yang sama. Ambil hostname database
   dari **Internal URL** resource MySQL; jangan gunakan `localhost` atau `127.0.0.1` untuk `DB_HOST`.

Alur ini mengikuti [panduan Dockerfile Coolify](https://coolify.io/docs/applications/builds/dockerfile).

### 9.3 Environment Variables

Masukkan variabel berikut sebagai **runtime environment variables** di Coolify.
Nilai bertanda `ganti_...` harus diganti. Rahasia tidak perlu tersedia saat build.

```dotenv
APP_NAME="SMPN 5 Kupang"
APP_ENV=production
APP_DEBUG=false
APP_KEY=base64:ganti_dengan_kunci_aplikasi
APP_URL=https://ganti_domain_anda
APP_LOCALE=id
APP_FALLBACK_LOCALE=en
APP_MAINTENANCE_DRIVER=file
TRUSTED_PROXIES=*

LOG_CHANNEL=stderr
LOG_LEVEL=error

DB_CONNECTION=mysql
DB_HOST=ganti_hostname_internal_mysql
DB_PORT=3306
DB_DATABASE=smpn5_db
DB_USERNAME=ganti_pengguna_database
DB_PASSWORD=ganti_kata_sandi_database

SESSION_DRIVER=database
SESSION_LIFETIME=120
SESSION_SECURE_COOKIE=true
CACHE_STORE=database
QUEUE_CONNECTION=sync
FILESYSTEM_DISK=local
MAIL_MAILER=log

ADMIN_EMAIL=smpnegeri5kupang.80@gmail.com
ADMIN_PASSWORD=ganti_kata_sandi_awal_operator
RUN_MIGRATIONS=true

FITUR_KARYA_LOMBA=false
FITUR_KALENDER_RESERVASI=false
```

Buat `APP_KEY` sekali di komputer lokal dengan PHP, lalu salin seluruh hasilnya ke Coolify:

```bash
php -r "echo 'base64:'.base64_encode(random_bytes(32)).PHP_EOL;"
```

Pertahankan `APP_KEY` yang sama pada setiap redeploy. Jika memindahkan instalasi lama,
gunakan kunci lama. Startup akan berhenti jika `APP_KEY` belum diisi.

`TRUSTED_PROXIES=*` mengaktifkan pengenalan HTTPS dan IP pengunjung dari forwarded headers.
Gunakan nilai ini ketika akses aplikasi hanya melewati proxy Coolify; jika ada akses langsung
ke container, isi daftar IP/CIDR proxy yang dipercaya, dipisahkan koma.

`RUN_MIGRATIONS=true` menjalankan `php artisan migrate --force` sebelum Apache dimulai;
database harus sudah siap. Kegagalan migrasi menghentikan startup dan tercatat di log.
Nilai default image adalah `false` untuk pengelola yang menjalankan migrasi terpisah.
Gunakan satu instance aplikasi untuk alur migrasi saat startup ini.

### 9.4 Persistent Storage dan health check

**Sebelum deployment pertama**, tambahkan named volume di menu Persistent Storage aplikasi:

| Nama volume (contoh) | Destination Path |
|---|---|
| `smpn5-storage` | `/var/www/html/storage` |

Volume ini menyimpan unggahan publik dan privat, serta data runtime Laravel. Database mempunyai
volume tersendiri pada resource MySQL. Jangan mount seluruh `/var/www/html` atau `bootstrap/cache`,
karena kode dan cache konfigurasi berasal dari image/deployment yang baru.

Image sudah memiliki symlink `public/storage`. Entrypoint membuat direktori runtime,
mengatur pemilik ke `www-data`, dan menyalin aset publik bawaan sekali per volume tanpa menimpa berkas yang sudah ada.
Penanda `storage/.public-assets-initialized` mencegah aset yang telah dihapus melalui admin
muncul lagi setelah restart. Aset baru yang ditambahkan ke repo setelah inisialisasi volume
perlu disalin secara terpisah bila ingin dimasukkan ke instalasi yang sudah berjalan.

Saat memindahkan instalasi lama, pulihkan database dan isi `storage` lama ke volume tersebut
sebelum menjalankan aplikasi. Sertakan berkas privat juga.

Atur health check Coolify ke **HTTP**, port **34110**, path **`/up`**, status **200**,
dengan start period minimal **60 detik** (sesuaikan jika migrasi membutuhkan waktu lebih lama).
Dockerfile juga menyediakan health check untuk endpoint yang sama. `/up` memeriksa bootstrap
aplikasi; pemeriksaan halaman dan koneksi database tetap mengikuti bagian 5.

Penyimpanan mengikuti [panduan Persistent Storage Coolify](https://coolify.io/docs/applications/configuration/persistent-storage).
Jadwalkan backup database dan volume unggahan secara terpisah.

### 9.5 Deploy, isi data awal, dan perbarui

1. Klik **Deploy**. Startup menjalankan migrasi jika diaktifkan, lalu membangun cache konfigurasi,
   route, dan Blade menggunakan environment runtime. Tidak ada koneksi database saat build image.
2. Setelah container berjalan, buka **Terminal** aplikasi di Coolify, lalu jalankan sekali:

   ```bash
   su -s /bin/sh www-data -c 'php artisan db:seed --force'
   ```

3. Login sebagai `operator`, ganti kata sandi melalui panel admin, kemudian kosongkan/hapus
   `ADMIN_PASSWORD` dari Environment Variables dan **redeploy** agar cache konfigurasi diperbarui.
   Seeder sengaja dijalankan manual, tidak pada setiap restart.
4. Jalankan pemeriksaan pada bagian 5, termasuk unggahan dan unduhan surat Word/spreadsheet.
5. Untuk pembaruan berikutnya, push perubahan lalu redeploy. Jangan jalankan `git pull` di dalam
   container. Volume dan database tetap digunakan, sementara image berisi kode baru.

Log Apache dan Laravel tersedia di log aplikasi Coolify melalui stdout/stderr.
Jika mengubah environment, lakukan redeploy agar cache runtime dibangun ulang.

Untuk memeriksa build di komputer yang memiliki Docker:

```bash
docker build --target production -t smpn5-coolify .
```
