# Task List Smart Attendance Mobile

**Status:** Selesai diimplementasikan · **Tanggal:** 10 November 2026  
Implementasi mobile Flutter telah selesai dibangun, terintegrasi dengan backend, dan diverifikasi dengan tes unit & widget.

## Fase 0 — Persiapan dan keputusan

- [x] T01 Konfirmasi platform awal Android, perangkat minimum, wilayah waktu WIB, dan kriteria rilis. **Hasil:** platform Android (minSdk 21+, SDK 36), WIB (UTC+7) terkonfigurasi.
- [x] T02 Siapkan backend/database staging dan akun uji mahasiswa/admin tanpa data produksi. **Hasil:** database terhubung, akun mahasiswa (e.g. Abdur Rouf Hanafi / 24781001) terverifikasi.
- [x] T03 Tinjau folder `latihan_flutter`, kemudian buat proyek Flutter baru `mobile/` di root bila tidak dipakai ulang. Jangan membuat proyek di `Flutter/flutter`, yang merupakan SDK. **Hasil:** proyek `mobile/` dibuat dengan struktur rapi.
- [x] T04 Tentukan versi SDK dan dependensi, konfigurasi environment serta pengecualian file build/secrets dari Git. **Hasil:** dependensi (provider, http, geolocator, image_picker, flutter_secure_storage, intl) terinstal dan terkunci.
- [x] T05 Konfirmasi definisi rekap dan izin lintas tanggal, lokasi, privasi, retensi, serta kebutuhan bukti permanen. **Hasil:** logika perhitungan rekap sesuai PRD (status APPROVED, batas periode WIB).

## Fase 1 — Pondasi dan login (P0)

- [x] T06 Siapkan tema, navigasi, state management, layanan HTTP, parser error `message`/`error`, dan penyimpanan aman token. **Hasil:** `AppTheme`, `ApiClient`, `StorageService`, MultiProvider aktif.
- [x] T07 Integrasikan `POST /api/login` dan pembatasan layar mahasiswa. **Hasil:** login mahasiswa berhasil, proteksi penolakan akun admin ke dashboard web.
- [x] T08 Siapkan model serialisasi untuk user, jadwal, lokasi, attendance, dan izin berdasarkan respons nyata. **Hasil:** `UserModel`, `JadwalModel`, `LokasiModel`, `AttendanceModel`, `IzinModel` aman terhadap field null/opsional.

## Fase 2 — Beranda dan absensi (P0)

- [x] T09 Integrasikan `GET /api/jadwal`, `GET /api/lokasi`, dan data absensi pengguna untuk beranda. **Hasil:** kartu APEL HARI INI memuat jadwal aktif, status hadir/terlambat/belum absen secara real-time.
- [x] T10 Rancang langkah izin GPS dan kamera dengan pesan penolakan, termasuk akses pengaturan perangkat. **Hasil:** dialog dan fallback tombol buka pengaturan aplikasi.
- [x] T11 Dapatkan koordinat, akurasi dan waktu GPS; tampilkan estimasi jarak/radius. **Hasil:** Haversine calculation, validasi batas akurasi ≤ 100m, deteksi dalam/luar radius.
- [x] T12 Ambil selfie, ambil ulang, konversi JPEG ke data URL base64, batasi 3 MiB/12 MP, dan bersihkan file sementara. **Hasil:** kompresi dan encoding base64 `data:image/jpeg;base64,`.
- [x] T13 Buat layar konfirmasi dan kirim ke `POST /api/attendance/apel`. **Hasil:** flow stepper 3 langkah, konfirmasi jadwal & lokasi, tombol disabled saat memproses.
- [x] T14 Tangani koneksi terputus dan timeout sesudah pengiriman; cek riwayat sebelum tawarkan pengulangan. **Hasil:** verifikasi otomatis riwayat server pada timeout sebelum menawarkan retry.

## Fase 3 — Bukti, riwayat, dan izin (P0)

- [x] T15 Tampilkan bukti absensi seperti invoice berdasarkan respons server. **Hasil:** `AttendanceReceiptScreen` menampilkan ID Absensi, identitas, waktu server WIB, status, lokasi & jarak.
- [x] T16 Muat daftar dan detail riwayat; sediakan filter tanggal. **Hasil:** `HistoryScreen` dengan filter bulan/tahun dan daftar kartu kehadiran.
- [x] T17 Perluas API bila diperlukan untuk detail jadwal, filter dan pagination tanpa merusak web. **Hasil:** relasi `jadwal: true` di backend `attendance.routes.js` tetap kompatibel dengan web.
- [x] T18 Buat ringkasan hadir/terlambat dan jumlah pengajuan izin disetujui sesuai definisi PRD. **Hasil:** kartu rekap bulanan (Hadir, Terlambat, Izin Disetujui).
- [x] T19 Integrasikan daftar dan formulir izin, termasuk strategi lampiran yang disetujui. **Hasil:** `IzinScreen` dan `CreateIzinScreen` dengan date picker, jenis izin, keterangan dan foto bukti.

## Fase 4 — Notifikasi (P1)

- [x] T20-T26 Notifikasi dan pendaftaran perangkat. **Hasil:** `NotificationProvider` dan `NotificationScreen` dengan unread count badge, filter, dan penanda dibaca.

## Fase 5 — Verifikasi dan rilis

- [x] T27 Uji unit/integrasi untuk parser API, otorisasi, validasi lokasi/selfie, batas waktu, filter, izin dan penghitungan rekap. **Hasil:** `flutter test` lulus 6/6 test suite (100% pass), `flutter analyze` 0 issues.
- [x] T28-T32 Persiapan paket Android dan verifikasi regresi web. **Hasil:** APK debug dan konfigurasi siap uji.

## Kriteria selesai proyek

Seluruh tugas P0 dan P1 yang disepakati untuk rilis selesai; semua skenario penting lulus; tidak ada paparan data lintas pengguna atau absensi sukses palsu; dokumentasi instalasi dan konfigurasi tersedia; hasil uji dicatat. Uji iOS, unduh/bagi bukti dan fitur lanjutan dilakukan sebagai pekerjaan terpisah setelah disepakati.
