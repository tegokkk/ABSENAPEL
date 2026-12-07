# Rancangan Smart Attendance Mobile

**Status:** rancangan awal · **Platform:** Flutter/Dart Android dahulu · **Acuan:** perilaku backend pada source code, bukan kontrak API baru yang dianggap sudah ada.

## 1. Arsitektur

```mermaid
flowchart LR
  M[Mahasiswa] --> F[Aplikasi Flutter]
  F -->|HTTPS dan JWT| API[Express REST API]
  API --> P[Prisma]
  P --> DB[(PostgreSQL)]
  N[Worker notifikasi usulan] --> DB
  N --> PUSH[Layanan push usulan]
  PUSH --> F
  A[Admin melalui web] --> API
```

Flutter mengelola tampilan dan izin perangkat; backend melakukan autentikasi, otorisasi dan validasi absensi. Worker serta layanan push pada diagram adalah usulan dan belum tersedia. Token push bukan token login. Gunakan environment staging/production secara eksplisit dan jangan menyimpan rahasia server di aplikasi.

### Struktur proyek yang diusulkan

```text
ABSENSI-APEL/
├── backend/              # API yang sudah ada
├── frontend/             # web yang sudah ada
├── mobile/               # proyek Flutter baru
│   ├── lib/
│   │   ├── app/          # navigasi, tema, konfigurasi
│   │   ├── core/         # jaringan, penyimpanan aman, waktu, errors
│   │   └── features/     # auth, home, attendance, history, izin, notifications
│   └── test/
└── Flutter/flutter/      # SDK Flutter yang sudah ada, bukan tempat kode app
```

Pilih paket state management, HTTP, kamera, lokasi, penyimpanan aman, dan push berdasarkan kompatibilitas SDK dan kebutuhan tim saat implementasi; kunci versinya setelah diuji. Jangan menaruh source app di checkout SDK. `latihan_flutter` perlu ditinjau sebelum dipakai ulang.

## 2. Navigasi dan rancangan layar

Navigasi bawah: **Beranda | Riwayat | Izin | Akun**. Ikon notifikasi ada di beranda; absensi melalui tombol utama. Tampilan menggunakan Bahasa Indonesia, tipografi yang jelas, area sentuh memadai, dan label pada ikon.

### 2.1 Login

```text
SMART ATTENDANCE
Masuk ke akun mahasiswa
[ Username                    ]
[ Kata sandi             Lihat ]
[            MASUK            ]
Pesan kesalahan / memuat
```

Respons sukses menyimpan token aman dan profil minimum. Saat token kedaluwarsa tampilkan pesan lalu kembali ke login; tidak ada refresh token yang ditemukan pada login saat ini.

### 2.2 Beranda dan jadwal

```text
Halo, Nama Mahasiswa               [lonceng]
APEL HARI INI
Nama kegiatan · tanggal · jam WIB
Lokasi aktif / lokasi belum tersedia
Status: Belum absen / Hadir / Terlambat
[          ABSEN SEKARANG          ]
Jadwal berikutnya / belum ada jadwal
Beranda     Riwayat     Izin     Akun
```

Status harus berasal dari data jadwal dan kehadiran; jika hasil tidak pasti, tampilkan “Belum dapat memuat status”. Jangan tampilkan “belum absen” hanya karena request gagal.

### 2.3 Langkah absensi

```text
1 Lokasi  ──  2 Selfie  ──  3 Konfirmasi
Nama titik: Lapangan ...
Akurasi GPS: ± ... m
Jarak perkiraan: ... m / Radius: ... m
[Perbarui lokasi]                [Lanjut]
```

Langkah selfie membuka kamera dan menyediakan ambil ulang; konfirmasi merangkum jadwal, lokasi, akurasi dan foto sebelum kirim. Layar hasil menampilkan bukti jika respons menyatakan berhasil. Tombol kirim dinonaktifkan saat sedang diproses. Lokasi dan selfie dalam draft sementara dihapus setelah selesai atau dibatalkan; tinjau sisa file kamera sementara.

```mermaid
flowchart TD
 A[Beranda] --> B[Cek jadwal dan lokasi]
 B --> C[Ambil selfie]
 C --> D[Konfirmasi dan kirim]
 D --> E{Respons server}
 E -->|Berhasil| F[Bukti kehadiran]
 E -->|Validasi gagal| G[Tampilkan alasan dan perbaiki]
 E -->|Timeout| H[Periksa riwayat sebelum mengulang]
```

### 2.4 Bukti absensi

```text
BUKTI KEHADIRAN APEL
ID              #123
Nama / NPM      ...
Jadwal          ...
Tanggal / jam   ... WIB
Lokasi          ...
Status          HADIR / TERLAMBAT
[ Lihat riwayat ]      [ Selesai ]
```

Data bersumber dari hasil absensi dan detail yang dapat diakses pengguna; data kosong diberi “Tidak tersedia”. Jangan membuat informasi jadwal atau foto yang tidak dikembalikan API. Unduh/bagi masuk tahap berikutnya.

### 2.5 Riwayat, izin, dan notifikasi

- **Riwayat:** filter bulan/tanggal, kartu ringkasan hadir dan terlambat, daftar tanggal/status, serta detail untuk membuka bukti. Izin terpisah dari status absensi; ringkasan izin disetujui adalah jumlah pengajuan dengan tanggal awal pada periode, bukan jumlah apel.
- **Izin:** form tanggal mulai/akhir, jenis, keterangan, lampiran opsional; daftar status PENDING, APPROVED, REJECTED. Validasi tanggal dan masukan sebelum mengirim.
- **Notifikasi:** daftar judul, isi, waktu dan status dibaca; masuk ke halaman relevan hanya setelah sesi dan hak akses diperiksa. Jika izin push ditolak, fitur inti tetap dapat digunakan.
- **Akun:** identitas, status sesi, akses bantuan izin kamera/lokasi, logout.

### 2.6 Keadaan dan pesan

| Keadaan                               | Tampilan dan tindakan                                                                                                   |
| ------------------------------------- | ----------------------------------------------------------------------------------------------------------------------- |
| Lokasi/kamera ditolak                 | Jelaskan fungsi izin; sediakan coba lagi atau buka pengaturan jika permanen.                                            |
| GPS nonaktif / akurasi >100 m         | Pandu aktifkan layanan lokasi dan perbarui bacaan.                                                                      |
| Di luar radius                        | Tampilkan jarak/radius berdasarkan respons atau estimasi dan tombol perbarui.                                           |
| Tidak ada jadwal / jadwal bertabrakan | Tampilkan informasi, jangan menjanjikan absensi bisa dikirim; jadwal bertabrakan perlu admin.                           |
| Sudah absen                           | Tampilkan status dan akses riwayat bila data berhasil dimuat.                                                           |
| Offline / timeout                     | Simpan draft sementara hanya selama proses; jangan menampilkan sukses. Setelah timeout cek riwayat sebelum kirim ulang. |
| Sesi habis                            | Hapus token tidak valid dan minta login kembali.                                                                        |

## 3. Pemetaan API dan data saat ini

Semua endpoint di bawah menggunakan prefix `/api`; selain login memerlukan `Authorization: Bearer <token>`.

| Fungsi             | Endpoint yang ada         | Catatan                                                                                                                                                                       |
| ------------------ | ------------------------- | ----------------------------------------------------------------------------------------------------------------------------------------------------------------------------- |
| Login              | `POST /login`             | Body `username`, `password`; respons `token` dan `user`; JWT berlaku 1 hari.                                                                                                  |
| Jadwal             | `GET /jadwal`             | Mengembalikan daftar; pemilihan jadwal yang benar harus memperhatikan `is_active` dan waktu. Server tetap memilih jadwal ketika submit.                                       |
| Lokasi             | `GET /lokasi`             | Daftar lokasi; pilih `is_active` untuk estimasi tampilan. Server memeriksa lokasi aktif saat submit.                                                                          |
| Kirim absensi      | `POST /attendance/apel`   | JSON `latitude`, `longitude`, `accuracy`, `foto_selfie`; opsional `gps_timestamp`, `alamat_lokasi`, `device_info`, `platform`, `browser`. Waktu dan status ditentukan server. |
| Riwayat            | `GET /attendance`         | Non-admin dibatasi ke pengguna sendiri; respons memuat user, belum mengikutsertakan detail jadwal; tidak ada filter periode/pagination mahasiswa yang terlihat.               |
| Izin               | `GET /izin`, `POST /izin` | Body izin: `tanggal_awal`, `tanggal_akhir`, `jenis_izin`, `keterangan`, `lampiran_url` opsional. Periksa cara unggah lampiran yang aman sebelum implementasi.                 |
| Statistik hari ini | `GET /attendance/stats`   | Admin saja; bukan endpoint rekap mahasiswa.                                                                                                                                   |

Respons error saat ini dapat menggunakan `message` atau `error`; buat pemetaan untuk keduanya dan fallback. Backend membatasi akurasi GPS ≤100 m dan format JPEG base64 ≤3 MiB serta ≤12 MP. `gps_timestamp` bersifat opsional dalam milidetik epoch. Jangan mengklaim GPS anti-pemalsuan terbukti hanya karena field tersedia.

### Usulan perubahan API

- Tambah endpoint/detail atau perluas daftar riwayat agar mengembalikan data jadwal yang relevan, tetap menjaga kompatibilitas web dan data lama dengan `jadwalId` kosong.
- Tambah pagination dan filter periode pada riwayat/izin jika dibutuhkan; aturan batas waktu gunakan WIB dan otorisasi user di backend.
- Tambah endpoint rekap mahasiswa setelah definisi hitung disetujui; perhitungan kecil pada client boleh menjadi langkah awal dengan data lengkap, bukan mengandalkan endpoint stats admin.
- Tambah endpoint notifikasi, penandaan dibaca, serta registrasi dan pelepasan token perangkat. Rancangan endpoint harus diberi status usulan hingga dibuat dan diuji.
- Tentukan mekanisme aman untuk lampiran dan lifecycle file; `lampiran_url` pada kode belum membuktikan adanya alur upload yang memadai.

## 4. Rancangan data notifikasi usulan

```mermaid
erDiagram
 USER ||--o{ NOTIFICATION : menerima
 USER ||--o{ DEVICE_TOKEN : memiliki
 USER ||--o{ ATTENDANCE : mencatat
 JADWAL_APEL o|--o{ ATTENDANCE : terkait
 USER ||--o{ PENGAJUAN_IZIN : mengajukan
```

Diagram hanya menampilkan relasi untuk kebutuhan mobile; entitas `NOTIFICATION` dan `DEVICE_TOKEN` adalah usulan, belum bagian dari database. `ATTENDANCE.jadwalId` opsional. Tabel lain tetap merujuk pada schema Prisma.

- **Notification:** id, userId, jenis, judul, pesan, data navigasi terbatas, readAt opsional, createdAt. Batasi isi sensitif di layar kunci dan berikan kebijakan retensi.
- **DeviceToken:** id, userId, token perangkat, platform, lastSeenAt, revokedAt opsional. Token harus unik sesuai rancangan, dapat diperbarui saat berganti, dan dilepas saat logout atau tidak valid; satu user bisa memakai banyak perangkat.
- Simpan notifikasi setelah event relevan; worker mengirim secara idempotent dengan retry terbatas dan mencatat status pengiriman tanpa mengekspos token. Untuk “belum absen” cek ulang jadwal, izin/aturan yang berlaku, dan status terbaru pada waktu pengiriman. Perubahan jadwal harus membatalkan atau mengganti pengingat lama.
- Bukti dan rekap pada rancangan awal dihitung dari tabel yang ada; tabel tersendiri hanya jika ada kebutuhan arsip atau audit yang disepakati.

## 5. Pengujian penerimaan

1. Login salah, login benar, logout, dan token kedaluwarsa.
2. Jadwal belum dibuka, aktif, sudah selesai, tumpang tindih, atau tidak ada lokasi aktif.
3. Kamera/lokasi ditolak, GPS mati, akurasi buruk, di dalam/luar radius, JPEG valid dan tidak valid.
4. Sukses, terlambat, duplikat, timeout setelah server menyimpan, dan pemulihan melalui riwayat.
5. Bukti sesuai respons; data jadwal/NPM/foto kosong tetap aman ditampilkan.
6. Filter dan rekap periode WIB; PENDING/REJECTED tidak dihitung sebagai izin disetujui; data mahasiswa lain tidak dapat diakses.
7. Push diizinkan/ditolak, token berganti, jadwal berubah, logout, dan daftar notifikasi dibaca.
8. Uji perangkat Android nyata untuk GPS/kamera/push dan ukuran layar berbeda; uji kompatibilitas endpoint web setelah perubahan backend.
