# PRD Smart Attendance Mobile

**Status:** Draf perencanaan · **Tanggal:** 10 November 2026 · **Platform utama:** Android menggunakan Flutter dan Dart. iOS menjadi target berikutnya setelah lingkungan build, izin, dan perangkat pengujian tersedia.

## 1. Latar belakang dan tujuan

Smart Attendance saat ini memiliki aplikasi web untuk absensi apel mahasiswa. Mahasiswa melakukan absensi dengan lokasi dan selfie, melihat riwayat, dan mengajukan izin. Admin mengelola jadwal, lokasi, izin, dan rekap melalui web. Aplikasi mobile akan menghubungkan mahasiswa ke backend yang sama dengan alur yang lebih mudah digunakan di ponsel.

Tujuan versi awal: mahasiswa dapat melihat jadwal dan status, mengirim absensi dengan GPS dan selfie, memperoleh bukti, melihat riwayat dan rekap, mengajukan izin, serta menerima notifikasi yang relevan. Rencana fitur tidak berarti fitur mobile sudah diimplementasikan.

## 2. Pengguna dan ruang lingkup

- **Mahasiswa:** pengguna utama untuk absensi, bukti, jadwal, izin, riwayat, dan notifikasi.
- **Admin:** tetap menggunakan web untuk mengatur jadwal dan lokasi serta memproses izin. Dashboard admin mobile tidak termasuk versi awal.
- **Lingkungan:** satu backend Express/Prisma dan database PostgreSQL yang sama dengan web. Hindari mengubah kontrak web tanpa memastikan kompatibilitas.

**Di luar versi awal:** face recognition atau deteksi keaktifan, QR, pengajuan koreksi, absensi yang disahkan offline, login biometrik, ekspor PDF/bagi bukti, dan admin mobile. Bukti invoice adalah bukti kehadiran, bukan tagihan.

## 3. Kondisi awal yang telah diperiksa

- Backend memiliki login JWT, jadwal, lokasi aktif, absensi, izin, dan daftar kehadiran. Laporan `GET /api/attendance/stats` hanya untuk admin, sehingga tidak dapat langsung dipakai sebagai statistik mahasiswa.
- Absensi mensyaratkan jadwal aktif tunggal, koordinat, akurasi GPS, dan selfie. Server menentukan jadwal aktif, jarak, status dan waktu absen; satu pengguna hanya boleh sekali untuk satu jadwal.
- `Flutter/flutter` adalah checkout SDK Flutter, bukan aplikasi absensi; `latihan_flutter` adalah proyek latihan yang belum diidentifikasi sebagai aplikasi produksi. Disarankan membuat `mobile/` sebagai proyek baru di root repository tanpa memodifikasi SDK.
- `Attendance.jadwalId` bersifat opsional untuk data lama; `PengajuanIzin` menggunakan rentang tanggal dan belum terhubung langsung ke jadwal. Notifikasi dan token perangkat belum ada di skema yang diperiksa.

## 4. Kebutuhan fungsional dan kriteria penerimaan

| ID    | Fitur dan kebutuhan    | Kriteria penerimaan                                                                                                                                                                                                                                    |
| ----- | ---------------------- | ------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------------ |
| FR-01 | Login dan sesi         | Login memakai username/password; sesi hanya berlaku sesuai JWT; kredensial salah mendapat pesan jelas; logout menghapus token dan data pengguna lokal.                                                                                                 |
| FR-02 | Beranda dan jadwal     | Tampilkan identitas, jadwal aktif atau terdekat, jam, lokasi aktif bila ada, dan status mahasiswa. Jika tidak ada jadwal, tampilkan keadaan kosong yang jelas.                                                                                         |
| FR-03 | Alur absensi terpandu  | Tampilkan langkah lokasi, selfie, konfirmasi, dan pengiriman. Izin lokasi/kamera diminta saat diperlukan; jarak dan radius merupakan perkiraan sebelum validasi server.                                                                                |
| FR-04 | Kirim absensi          | Sukses hanya setelah respons server diterima; tampilkan status server HADIR/TERLAMBAT. Jadwal tidak aktif, duplikat, lokasi di luar radius, akurasi buruk, dan kegagalan jaringan memiliki pesan serta tindakan lanjut.                                |
| FR-05 | Bukti kehadiran        | Setelah sukses tampilkan ID absensi, nama, NPM jika tersedia, waktu server, status, nama lokasi dan jadwal jika tersedia. Bukti bisa dibuka kembali dari riwayat; tampilkan tanda tidak tersedia untuk data lama yang kosong.                          |
| FR-06 | Riwayat dan rekap      | Mahasiswa hanya melihat datanya sendiri; filter rentang tanggal/bulan dan rincian, jumlah HADIR dan TERLAMBAT. Izin ditampilkan berdasarkan rentang tanggal dan status persetujuan.                                                                    |
| FR-07 | Izin                   | Ajukan SAKIT/IZIN/CUTI dengan tanggal, keterangan, dan lampiran opsional; tampilkan PENDING/APPROVED/REJECTED. Tampilkan alasan penolakan hanya jika backend menyediakan field tersebut.                                                               |
| FR-08 | Notifikasi             | Pengingat jadwal, informasi pembukaan absensi, belum absen, perubahan jadwal/lokasi, dan hasil izin direncanakan. Mahasiswa dapat melihat daftar notifikasi dan menandai dibaca; push diterima pada perangkat yang memberi izin jika layanan tersedia. |
| FR-09 | Privasi dan pengaturan | Jelaskan penggunaan lokasi dan kamera saat dibutuhkan; sediakan logout, status izin perangkat, dan tindakan membuka pengaturan jika izin ditolak permanen.                                                                                             |

**Definisi rekap izin:** versi awal menampilkan jumlah _pengajuan_ yang berstatus APPROVED dalam periode, berdasarkan tanggal awal pengajuan. Ini bukan jumlah hari atau jumlah apel yang diizinkan. Pemetaan izin per apel dan aturan irisan periode harus disepakati sebelum menghitung persentase kehadiran atau jumlah apel izin. PENDING dan REJECTED tidak dihitung sebagai izin disetujui. Tidak menyimpulkan ALPHA dari tidak adanya absensi tanpa daftar peserta dan aturan jadwal yang jelas.

## 5. Aturan utama dan kondisi khusus

1. Perangkat memperkirakan jarak, tetapi server adalah sumber kebenaran untuk lokasi, radius, jadwal, waktu, dan status.
2. GPS: `latitude`, `longitude`, dan `accuracy` wajib; akurasi di atas 100 meter ditolak oleh backend. Lokasi bukan bukti mutlak bahwa GPS tidak dipalsukan.
3. Foto saat ini harus JPEG data URL `data:image/jpeg;base64,` dengan ukuran terdekode maksimum 3 MiB dan maksimum 12 megapiksel; lakukan kompresi sesuai kebutuhan dan jangan mencatat isi foto dalam log.
4. Tidak ada konfirmasi hadir ketika offline atau saat respons belum jelas. Jika terjadi timeout setelah kirim, muat ulang riwayat berdasarkan pengguna dan jadwal terlebih dahulu; tampilkan hasil yang ditemukan dan baru tawarkan kirim ulang jika status dapat dipastikan. Kendala duplikasi tetap divalidasi server.
5. Status izin dan absensi tetap terpisah; tampilkan konflik yang ditemukan untuk ditangani admin, jangan otomatis mengubah data.
6. Waktu disimpan dan dikirim dalam format standar; tampilkan WIB (Asia/Jakarta) untuk jadwal kampus dan periksa batas hari/periode pada WIB.

## 6. Kebutuhan nonfungsional

- Android sebagai target awal; ukuran layar kecil, teks dapat diperbesar, label kontrol jelas, dan status tidak hanya dibedakan berdasarkan warna.
- HTTPS untuk lingkungan yang dapat diakses pengguna; token di penyimpanan aman OS, tanpa token atau password di log. Terapkan otorisasi server untuk semua data pribadi.
- Selfie, koordinat, dan lampiran adalah data sensitif: tampilkan seperlunya, batasi akses, tentukan masa simpan serta kebijakan penghapusan bersama pengelola sebelum rilis.
- Loading, daftar kosong, offline, izin ditolak, server error, sesi kedaluwarsa, dan keadaan kirim belum pasti harus tertangani.
- Target pengukuran awal, bukan hasil aktual: keberhasilan alur absensi valid ≥95% pada pengujian penerimaan; 0 kasus absensi ganda untuk jadwal yang sama; catat durasi absensi dan tingkat keberhasilan notifikasi dalam pilot.

## 7. Prioritas dan tahapan

- **P0 / inti:** login, jadwal, lokasi, selfie, kirim, penanganan kegagalan, bukti, riwayat, izin, dan keamanan dasar.
- **P1 / rilis mobile lengkap:** notifikasi beserta pendaftaran perangkat, jadwal pengiriman, pembacaan, pengujian serta rekap periode. P1 tetap termasuk tujuan proyek; urutan dibuat setelah alur inti stabil.
- **P2:** unduh/bagi bukti, iOS setelah kesiapan perangkat dan infrastruktur, dan pengembangan lanjutan.

## 8. Keputusan dan risiko yang perlu dikonfirmasi

- Tanggal rilis, nama aplikasi final, minimum Android, dan daftar perangkat target.
- Aturan lengkap rekap, keterlambatan, hari libur, izin lintas hari, dan resolusi konflik absensi/izin.
- Penyedia push, biaya/akun, retensi data, kebijakan privasi, dan otorisasi admin untuk notifikasi.
- Apakah bukti cukup bersifat dinamis atau harus memiliki arsip/nomor dokumen tetap.
- Kredensial testing dan lingkungan staging yang tidak berisi data produksi.
