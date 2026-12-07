<p align="center">
  <img src="./docs/banner.png" alt="SMART ATTENDANCE — Sistem Absensi Apel Mahasiswa Digital" width="100%" />
</p>

<h1 align="center">SMART ATTENDANCE</h1>

<p align="center">
  <strong>Sistem Absensi Apel Mahasiswa Terpadu Berbasis Web Dashboard &amp; Aplikasi Mobile Flutter.</strong><br />
  Validasi radius GPS real-time, swafoto langsung dengan bingkai biometrik, bukti kehadiran digital bergaya tiket, pengajuan izin, serta rekap laporan PDF &amp; Excel.
</p>

<p align="center">
  <a href="./docs/API.md"><strong>Referensi API</strong></a> &nbsp;·&nbsp;
  <a href="./docs/DATABASE.md">Skema Database</a> &nbsp;·&nbsp;
  <a href="./docs/DEPLOYMENT.md">Panduan Deployment</a> &nbsp;·&nbsp;
  <a href="./docs/MAINTENANCE.md">Maintenance</a> &nbsp;·&nbsp;
  <a href="./mobile/01_PRD_Smart_Attendance_Mobile.md">PRD Mobile</a>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Node.js-20%2B-339933?style=flat-square&logo=node.js&logoColor=white" alt="Node.js 20+" />
  <img src="https://img.shields.io/badge/React-19-61DAFB?style=flat-square&logo=react&logoColor=20232A" alt="React 19" />
  <img src="https://img.shields.io/badge/Vite-8-646CFF?style=flat-square&logo=vite&logoColor=white" alt="Vite 8" />
  <img src="https://img.shields.io/badge/TailwindCSS-4-38B2AC?style=flat-square&logo=tailwind-css&logoColor=white" alt="TailwindCSS 4" />
  <img src="https://img.shields.io/badge/Flutter-3.47-02569B?style=flat-square&logo=flutter&logoColor=white" alt="Flutter 3.47" />
  <img src="https://img.shields.io/badge/Express-5-000000?style=flat-square&logo=express&logoColor=white" alt="Express 5" />
  <img src="https://img.shields.io/badge/Prisma-5-2D3748?style=flat-square&logo=prisma&logoColor=white" alt="Prisma 5" />
  <img src="https://img.shields.io/badge/Supabase-PostgreSQL-3ECF8E?style=flat-square&logo=supabase&logoColor=white" alt="Supabase PostgreSQL" />
</p>

---

## Daftar Isi

1. [Ringkasan Proyek](#ringkasan-proyek)
2. [Fitur Utama](#fitur-utama)
3. [Arsitektur & Alur Sistem](#arsitektur--alur-sistem)
4. [Struktur Repositori](#struktur-repositori)
5. [Skema Database & Referensi API](#skema-database--referensi-api)
6. [Instalasi & Menjalankan Lokal](#instalasi--menjalankan-lokal)
7. [Variabel Lingkungan](#variabel-lingkungan)
8. [Akun Development & Seeding](#akun-development--seeding)
9. [Keamanan & Validasi Anti-Fake GPS](#keamanan--validasi-anti-fake-gps)
10. [Daftar Perintah](#daftar-perintah)
11. [Troubleshooting Operasional](#troubleshooting-operasional)
12. [Lisensi & Kontributor](#lisensi--kontributor)

---

## Ringkasan Proyek

**SMART ATTENDANCE** adalah platform presensi apel digital untuk mahasiswa (studi kasus **Manajemen Informatika — Politeknik Negeri Lampung**) yang dirancang untuk menggantikan pencatatan manual dengan proses presensi yang tertib, akurat, dan sulit dimanipulasi.

Ekosistem aplikasi terdiri dari tiga komponen utama yang terhubung ke satu REST API & database:

- **Aplikasi Mobile Mahasiswa (`mobile/`)**: Dibangun dengan **Flutter** untuk pengalaman presensi harian di Android — menampilkan jadwal apel aktif, pengecekan radius GPS real-time, swafoto kamera depan terpandu, slip bukti kehadiran digital (*ticket/invoice*), riwayat & ketepatan waktu bulanan, pengajuan izin, serta manajemen profil mahasiswa.
- **Web Dashboard & Panel Admin (`frontend/`)**: Dibangun dengan **React 19 + Vite 8 + Tailwind CSS 4**, digunakan oleh **TIMDIS / Admin** untuk memantau kehadiran real-time, mengatur titik koordinat & radius lokasi apel, mengelola jadwal, menyetujui/menolak pengajuan izin, dan mengekspor rekap ke **PDF / Excel**.
- **REST API & Database (`backend/`)**: Dibangun dengan **Express 5 + Prisma ORM 5** di atas **PostgreSQL (Supabase)** dengan autentikasi **JWT** dan proteksi validasi lokasi serta metadata perangkat.

---

## Fitur Utama

<table width="100%">
  <thead>
    <tr>
      <th align="left" width="26%">Modul</th>
      <th align="left" width="74%">Kemampuan Utama</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><strong>Autentikasi &amp; Role Guard</strong></td>
      <td>Login berbasis JWT (<code>POST /api/login</code>) untuk mahasiswa dan admin. Aplikasi mobile khusus peran <code>MAHASISWA</code>, sedangkan akun <code>ADMIN</code> / <code>TIMDIS</code> diarahkan ke Web Dashboard.</td>
    </tr>
    <tr>
      <td><strong>Presensi Terpandu (3 Langkah)</strong></td>
      <td>Alur bertahap <strong>Lokasi GPS &rarr; Swafoto Kamera Depan &rarr; Konfirmasi &amp; Kirim</strong> dengan indikator jarak terhadap radius toleransi (<code>Haversine</code>), batas akurasi GPS &le; 100 m, serta pencegahan <em>double-submit</em>.</td>
    </tr>
    <tr>
      <td><strong>Bukti Kehadiran Digital</strong></td>
      <td>Slip presensi bergaya tiket resmi lengkap dengan nomor referensi, barcode deterministik, identitas mahasiswa, waktu masuk <strong>WIB</strong>, titik apel, koordinat pengambilan, dan salin rincian ke clipboard.</td>
    </tr>
    <tr>
      <td><strong>Riwayat &amp; Rekap Bulanan</strong></td>
      <td>Filter periode bulan/tahun dalam zona waktu <strong>WIB</strong>, kartu ringkasan <em>Hadir</em>, <em>Terlambat</em>, dan <em>Izin Disetujui</em>, serta bar persentase ketepatan waktu.</td>
    </tr>
    <tr>
      <td><strong>Pengajuan &amp; Validasi Izin</strong></td>
      <td>Mahasiswa mengajukan izin (<code>SAKIT</code>, <code>IZIN</code>, <code>DISPENSASI</code>) beserta rentang tanggal dan lampiran foto; Admin memproses persetujuan (<code>APPROVED</code> / <code>REJECTED</code>) dari panel admin web.</td>
    </tr>
    <tr>
      <td><strong>Profil Mahasiswa Mandiri</strong></td>
      <td>Kartu identitas digital mahasiswa dengan fitur ubah <strong>Email</strong>, <strong>Nomor HP</strong>, <strong>Alamat Domisili</strong>, dan unggah <strong>Foto Profil</strong> langsung dari galeri atau kamera melalui <code>GET/PUT /api/profile</code>.</td>
    </tr>
    <tr>
      <td><strong>Panel Admin &amp; Ekspor Laporan</strong></td>
      <td>Manajemen jadwal apel, titik lokasi &amp; peta interaktif (<code>Leaflet</code>), master data jurusan/prodi/kelas, monitoring selfie mahasiswa, dan ekspor laporan ke <strong>Excel (.xlsx)</strong> serta <strong>PDF</strong>.</td>
    </tr>
    <tr>
      <td><strong>Health &amp; Readiness Check</strong></td>
      <td>Endpoint <code>/api/health</code> untuk memantau status server API dan konektivitas database PostgreSQL Supabase.</td>
    </tr>
  </tbody>
</table>

---

## Arsitektur & Alur Sistem

### Alur Presensi Mahasiswa (Mobile & Web)

```mermaid
flowchart TD
    A["1. Login Akun Mahasiswa (JWT)"] --> B["2. Beranda (Cek Jadwal Aktif & Lokasi)"]
    B --> C["3. Langkah 1: Validasi Lokasi & Akurasi GPS (<= 100m)"]
    C --> D{"Dalam Radius?"}
    D -- Belum / Perbarui --> C
    D -- Ya --> E["4. Langkah 2: Swafoto Kamera Depan"]
    E -- Ambil Ulang --> E
    E -- Gunakan Foto --> F["5. Langkah 3: Konfirmasi & Kirim ke Server"]
    F --> G["6. Bukti Kehadiran Digital (HADIR / TERLAMBAT)"]
```

### Arsitektur Sistem Terpadu

```mermaid
flowchart LR
    subgraph Clients ["Client Layer"]
        Mobile["Mobile App (Flutter Android)"]
        Web["Web Dashboard (React 19 + Vite 8)"]
    end

    subgraph Backend ["Backend API Layer (backend/)"]
        Express["Express 5 REST API (/api/*)"]
        JWT["JWT Auth & Role Middleware"]
        Prisma["Prisma ORM 5"]
    end

    subgraph Data ["Data Layer"]
        Supabase[("Supabase PostgreSQL")]
        LocalUploads[("Storage / Base64 Selfies")]
    end

    Mobile -->|HTTPS / ADB Reverse :5000| Express
    Web -->|Axios REST :5000| Express
    Express --> JWT --> Prisma --> Supabase
    Express --> LocalUploads
```

---

## Struktur Repositori

```text
ABSENSI-APEL/
├── backend/                            # REST API Express 5 + Prisma ORM + Skrip Seeding
│   ├── prisma/
│   │   └── schema.prisma               # Model User, Attendance, JadwalApel, LokasiAbsen, PengajuanIzin, Master Data
│   ├── scripts/
│   │   ├── seed.js                     # Seeding admin TIMDIS, mahasiswa MI, lokasi default, dan master data
│   │   ├── check-admin.js              # Utilitas pemeriksaan akun admin
│   │   └── reset-admin.js              # Reset password akun admin tanpa menghapus data lain
│   ├── src/
│   │   ├── middlewares/                # Autentikasi JWT & otorisasi role ADMIN / MAHASISWA
│   │   ├── routes/                     # Modular routes (auth, users/profile, attendance, izin, jadwal, lokasi, master, settings)
│   │   ├── utils/                      # Helper Prisma client, konfigurasi JWT, dan kalkulasi jarak/waktu
│   │   └── app.js                      # Inisialisasi Express app, CORS, body limit, dan routing
│   ├── tests/                          # Automated API & unit tests (node --test)
│   ├── package.json
│   └── server.js                       # Entry point server port 5000
│
├── frontend/                           # Web Dashboard Mahasiswa & Panel Admin (React 19 + Vite 8)
│   ├── src/
│   │   ├── components/
│   │   │   ├── admin/                  # TabAbsensi, TabIzin, TabJadwal, TabMasterData, TabSettings, TabUsers
│   │   │   ├── attendance/             # AttendanceLocation, SelfieCamera, AttendanceHistory
│   │   │   └── ui/                     # Primitives (Button, Card, Badge, Modal, Table, Input, Select, Toast)
│   │   ├── hooks/                      # Custom hooks (useCurrentLocation, useDebounce, useUiFeedback)
│   │   ├── pages/                      # Login, UserDashboard, AdminDashboard
│   │   ├── reports/                    # Generator laporan ExcelJS & jsPDF
│   │   ├── services/                   # Klien API Axios per modul
│   │   └── utils/                      # Utilitas format tanggal/jam WIB
│   └── package.json
│
├── mobile/                             # Aplikasi Mobile Android (Flutter 3.47)
│   ├── lib/
│   │   ├── app/                        # Konfigurasi base URL & tema visual (theme.dart)
│   │   ├── core/                       # ApiClient HTTP, SecureStorage, DateUtilsWib, Exceptions
│   │   ├── models/                     # UserModel, AttendanceModel, JadwalModel, LokasiModel, IzinModel
│   │   ├── providers/                  # State management Provider (Auth, Home, Attendance, History, Izin, Notification)
│   │   ├── screens/                    # Splash, Login, MainNav, Home, AttendanceFlow/Receipt, History, Izin, Profile/EditProfile
│   │   └── widgets/                    # StatusBadge, EmptyStateWidget, TicketContainer, BarcodeStrip, PulseDot, UserAvatar
│   ├── test/                           # Unit & smoke test Flutter (widget_test.dart)
│   ├── 01_PRD_Smart_Attendance_Mobile.md
│   ├── 02_DESIGN_Smart_Attendance_Mobile.md
│   └── pubspec.yaml
│
├── docs/                               # Dokumentasi teknis (API.md, DATABASE.md, DEPLOYMENT.md, MAINTENANCE.md, banner.png)
├── netlify/                            # Konfigurasi fungsi serverless Netlify
├── package.json                        # Root scripts (install:all, dev, build:frontend)
└── README.md
```

---

## Skema Database & Referensi API

### Ringkasan Tabel Database (Supabase PostgreSQL)

<table width="100%">
  <thead>
    <tr>
      <th align="left" width="22%">Model Prisma</th>
      <th align="left" width="28%">Relasi Utama</th>
      <th align="left" width="50%">Fungsi</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td><code>User</code></td>
      <td>1 &rarr; N <code>Attendance</code>, <code>PengajuanIzin</code>, <code>ActivityLog</code></td>
      <td>Menyimpan akun mahasiswa/admin, NPM, kelas, email, nomor HP, alamat, dan foto profil.</td>
    </tr>
    <tr>
      <td><code>Attendance</code></td>
      <td>N &rarr; 1 <code>User</code>, <code>JadwalApel</code></td>
      <td>Mencatat presensi apel (status <code>HADIR</code>/<code>TERLAMBAT</code>), foto selfie, koordinat, akurasi GPS, dan jarak titik.</td>
    </tr>
    <tr>
      <td><code>JadwalApel</code></td>
      <td>1 &rarr; N <code>Attendance</code></td>
      <td>Menyimpan daftar kegiatan apel, waktu mulai, batas terlambat, waktu selesai, dan status aktif.</td>
    </tr>
    <tr>
      <td><code>LokasiAbsen</code></td>
      <td>&mdash;</td>
      <td>Menyimpan titik koordinat lapangan apel, radius toleransi (meter), serta status lokasi aktif/default.</td>
    </tr>
    <tr>
      <td><code>PengajuanIzin</code></td>
      <td>N &rarr; 1 <code>User</code></td>
      <td>Mencatat pengajuan izin/sakit/dispensasi, rentang tanggal, lampiran, dan status persetujuan.</td>
    </tr>
    <tr>
      <td><code>Jurusan</code> / <code>ProgramStudi</code> / <code>Kelas</code></td>
      <td>Hirarki Akademik 1 &rarr; N</td>
      <td>Master data akademik untuk pengelompokan kelas mahasiswa dan filter rekap admin.</td>
    </tr>
    <tr>
      <td><code>Settings</code> &amp; <code>ActivityLog</code></td>
      <td>N &rarr; 1 <code>User</code> (opsional)</td>
      <td>Pengaturan global sistem (seperti batas terlambat) dan jejak audit aktivitas.</td>
    </tr>
  </tbody>
</table>

<details>
<summary><strong>Referensi Endpoint API Utama (Base URL: <code>http://localhost:5000/api</code>)</strong></summary>

<br />

| Modul | Method | Endpoint | Akses | Deskripsi |
| --- | --- | --- | --- | --- |
| **Auth** | `POST` | `/api/login` | Publik | Login mahasiswa/admin dan mengembalikan JWT token + profil user. |
| **Profile** | `GET` / `PUT` | `/api/profile` | Auth | Melihat dan memperbarui `email`, `no_hp`, `alamat`, dan `profile_picture` milik sendiri. |
| **Attendance** | `GET` | `/api/attendance` | Auth | Daftar riwayat absensi (mahasiswa: milik sendiri; admin: semua data + filter). |
| **Attendance** | `POST` | `/api/attendance/apel` | Mahasiswa | Mengirim presensi apel (GPS, akurasi, selfie JPEG base64, metadata perangkat). |
| **Attendance** | `GET` | `/api/attendance/stats` | Admin | Statistik kehadiran harian untuk panel admin. |
| **Jadwal** | `GET` / `POST` / `PUT` / `DELETE` | `/api/jadwal` | Auth / Admin | Membaca jadwal apel aktif & mengelola jadwal apel. |
| **Lokasi** | `GET` / `POST` / `PUT` / `DELETE` | `/api/lokasi` | Auth / Admin | Membaca lokasi aktif & mengelola titik koordinat apel + radius. |
| **Izin** | `GET` / `POST` | `/api/izin` | Auth | Melihat daftar pengajuan izin dan mengirim pengajuan izin baru. |
| **Izin** | `PUT` | `/api/izin/:id/status` | Admin | Menyetujui (`APPROVED`) atau menolak (`REJECTED`) pengajuan izin. |
| **Users & Master** | `CRUD` | `/api/users`, `/api/jurusan`, `/api/program-studi`, `/api/kelas` | Admin | Pengelolaan mahasiswa, reset password, dan master data akademik. |
| **Health** | `GET` | `/api/health` | Publik | Cek status server dan koneksi database Supabase PostgreSQL. |

</details>

---

## Instalasi & Menjalankan Lokal

### 1. Clone Repositori & Install Dependencies

```bash
git clone https://github.com/tegokkk/ABSENAPEL.git
cd ABSENAPEL
npm run install:all
```

### 2. Setup Database & Backend (`backend/`)

```bash
cd backend
cp .env.example .env
npx prisma generate
npx prisma db push
npm run seed
npm run dev
```

Backend berjalan di `http://localhost:5000`.

### 3. Menjalankan Web Dashboard (`frontend/`)

Buka terminal baru dari root repositori:

```bash
cd frontend
cp .env.example .env.local
npm run dev
```

Web Dashboard berjalan di `http://localhost:5173` (atau jalankan backend & frontend sekaligus dari root dengan `npm run dev`).

### 4. Menjalankan Aplikasi Mobile Flutter (`mobile/`)

Pastikan perangkat Android terhubung via USB (atau emulator berjalan), lalu arahkan port backend ke perangkat fisik menggunakan ADB Reverse:

```bash
adb reverse tcp:5000 tcp:5000
cd mobile
flutter pub get
flutter run
```

> **Catatan:** Jika menjalankan di HP Android tanpa kabel USB (via Wi-Fi LAN yang sama), ketuk ikon setelan di layar Login aplikasi mobile dan ubah Base URL ke IP komputer Anda (misalnya `http://192.168.1.10:5000`).

---

## Variabel Lingkungan

### Backend (`backend/.env`)

<table width="100%">
  <thead>
    <tr>
      <th align="left" width="32%">Variabel</th>
      <th align="left" width="16%">Wajib</th>
      <th align="left" width="52%">Keterangan</th>
    </tr>
  </thead>
  <tbody>
    <tr><td><code>PORT</code></td><td>Opsional</td><td>Port server Express lokal (default: <code>5000</code>).</td></tr>
    <tr><td><code>JWT_SECRET</code></td><td>Ya</td><td>Kunci rahasia penandatanganan token JWT sesi pengguna.</td></tr>
    <tr><td><code>DATABASE_URL</code></td><td>Ya</td><td>URL koneksi PostgreSQL Supabase (Transaction/Session Pooler).</td></tr>
    <tr><td><code>DIRECT_URL</code></td><td>Ya</td><td>URL koneksi langsung PostgreSQL untuk perintah migrasi/push Prisma.</td></tr>
    <tr><td><code>NEXT_PUBLIC_SUPABASE_URL</code></td><td>Opsional</td><td>URL proyek Supabase (jika menggunakan integrasi client Supabase).</td></tr>
    <tr><td><code>NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY</code></td><td>Opsional</td><td>Anon/Publishable key proyek Supabase.</td></tr>
  </tbody>
</table>

### Frontend (`frontend/.env.local`)

<table width="100%">
  <thead>
    <tr>
      <th align="left" width="32%">Variabel</th>
      <th align="left" width="16%">Wajib</th>
      <th align="left" width="52%">Keterangan</th>
    </tr>
  </thead>
  <tbody>
    <tr><td><code>VITE_API_URL</code></td><td>Ya</td><td>Alamat base URL backend API (contoh lokal: <code>http://localhost:5000</code>).</td></tr>
  </tbody>
</table>

---

## Akun Development & Seeding

Jalankan `npm run seed` dari folder `backend/` untuk membuat data awal admin, mahasiswa, lokasi default, dan master data:

<table width="100%">
  <thead>
    <tr>
      <th align="left" width="22%">Peran (Role)</th>
      <th align="left" width="28%">Username</th>
      <th align="left" width="25%">Password</th>
      <th align="left" width="25%">Platform Login</th>
    </tr>
  </thead>
  <tbody>
    <tr><td><strong>Admin TIMDIS 1</strong></td><td><code>TIMDIS1</code></td><td><code>APEL123</code></td><td>Web Dashboard</td></tr>
    <tr><td><strong>Admin TIMDIS 2</strong></td><td><code>TIMDIS2</code></td><td><code>APEL123</code></td><td>Web Dashboard</td></tr>
    <tr><td><strong>Mahasiswa</strong></td><td>Nama lengkap dari seed</td><td>NPM masing-masing</td><td>Mobile App &amp; Web</td></tr>
  </tbody>
</table>

> **Reset Admin Tanpa Menghapus Data:** Jalankan `npm run reset:admin` di folder `backend/`. Untuk lingkungan produksi, pastikan segera mengganti seluruh kata sandi bawaan dan `JWT_SECRET`.

---

## Keamanan & Validasi Anti-Fake GPS

- **Validasi Radius Server-Side:** Jarak antara koordinat mahasiswa dan titik lokasi apel aktif dihitung ulang di backend menggunakan rumus *Haversine* sehingga tidak dapat dimanipulasi dari sisi klien.
- **Batas Akurasi & Format Bukti:** Server menolak presensi jika akurasi GPS buruk (`> 100 meter`) serta memvalidasi ukuran & format foto selfie (`JPEG base64` maksimal `3 MiB`).
- **Jejak Metadata & Keunikan Sesi:** Setiap record presensi menyimpan `accuracy`, `gps_timestamp`, `jarak_dari_titik`, `platform`, dan `device_info`, dengan batasan unik `@@unique([userId, jadwalId])` agar mahasiswa tidak dapat melakukan presensi ganda pada jadwal yang sama.

---

## Daftar Perintah

<table width="100%">
  <thead>
    <tr>
      <th align="left" width="16%">Folder</th>
      <th align="left" width="42%">Perintah</th>
      <th align="left" width="42%">Deskripsi</th>
    </tr>
  </thead>
  <tbody>
    <tr><td><code>root</code></td><td><code>npm run install:all</code></td><td>Menginstal dependensi <code>backend/</code> dan <code>frontend/</code> sekaligus</td></tr>
    <tr><td><code>root</code></td><td><code>npm run dev</code></td><td>Menjalankan backend dan frontend web secara bersamaan (Concurrently)</td></tr>
    <tr><td><code>backend/</code></td><td><code>npm run dev</code></td><td>Menjalankan server Express dengan Nodemon di port <code>5000</code></td></tr>
    <tr><td><code>backend/</code></td><td><code>npx prisma db push</code></td><td>Sinkronisasi skema Prisma ke database PostgreSQL Supabase</td></tr>
    <tr><td><code>backend/</code></td><td><code>npm run seed</code></td><td>Mengisi data awal admin, mahasiswa, lokasi, dan master akademik</td></tr>
    <tr><td><code>backend/</code></td><td><code>npm test</code></td><td>Menjalankan automated test backend (<code>node --test tests/*.test.js</code>)</td></tr>
    <tr><td><code>frontend/</code></td><td><code>npm run dev</code></td><td>Menjalankan Web Dashboard Vite di port <code>5173</code></td></tr>
    <tr><td><code>frontend/</code></td><td><code>npm run build</code></td><td>Membuat build produksi frontend</td></tr>
    <tr><td><code>frontend/</code></td><td><code>npm run lint</code></td><td>Memeriksa standar kode frontend dengan ESLint</td></tr>
    <tr><td><code>mobile/</code></td><td><code>flutter analyze</code></td><td>Analisis statis kode Dart/Flutter</td></tr>
    <tr><td><code>mobile/</code></td><td><code>flutter test</code></td><td>Menjalankan unit &amp; smoke test aplikasi mobile Flutter</td></tr>
    <tr><td><code>mobile/</code></td><td><code>flutter build apk --debug</code></td><td>Membangun file APK Android untuk pengujian perangkat fisik</td></tr>
  </tbody>
</table>

---

## Troubleshooting Operasional

<table width="100%">
  <thead>
    <tr>
      <th align="left" width="34%">Kendala</th>
      <th align="left" width="66%">Solusi Cepat</th>
    </tr>
  </thead>
  <tbody>
    <tr>
      <td>Aplikasi mobile menampilkan <em>"Gagal terhubung ke server"</em></td>
      <td>Jika terhubung lewat kabel USB, jalankan ulang <code>adb reverse tcp:5000 tcp:5000</code> setelah komputer/ADB restart. Jika lewat Wi-Fi, ubah Base URL di layar Login ke IP LAN komputer backend.</td>
    </tr>
    <tr>
      <td>Akurasi GPS selalu &gt; 100 m di Android (MIUI / Android 12+)</td>
      <td>Buka <em>Pengaturan &rarr; Aplikasi &rarr; Smart Attendance &rarr; Izin Lokasi</em>, pilih <strong>Izinkan hanya saat aplikasi digunakan</strong>, lalu aktifkan sakelar <strong>Gunakan lokasi presisi (Use precise location)</strong>.</td>
    </tr>
    <tr>
      <td><code>prisma db push</code> gagal menjangkau database Supabase</td>
      <td>Pastikan <code>DIRECT_URL</code> menggunakan format <strong>Session Pooler (port <code>5432</code>)</strong> yang mendukung IPv4 apabila jaringan lokal tidak mendukung IPv6.</td>
    </tr>
    <tr>
      <td><code>flutter run</code> memilih target Windows &amp; gagal Visual Studio toolchain</td>
      <td>Pastikan HP Android terhubung dengan <strong>USB Debugging</strong> aktif atau nyalakan emulator Android terlebih dahulu sebelum menjalankan <code>flutter run</code>.</td>
    </tr>
  </tbody>
</table>

---

## Lisensi & Kontributor

- **Pengembang &amp; Kontributor**: [tegokkk](https://github.com/tegokkk)
- **Program Studi**: Manajemen Informatika — Politeknik Negeri Lampung
- **Proyek**: SMART ATTENDANCE (Sistem Absensi Apel Mahasiswa Digital)
