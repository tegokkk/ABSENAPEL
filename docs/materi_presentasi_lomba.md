# Naskah Presentasi SMART ATTENDANCE (Absensi Apel)

**Tema/Judul:** SMART ATTENDANCE - Inovasi Digital Absensi Apel Manajemen Informatika
**Waktu:** ± 10-15 Menit
**Pembicara:**

1. **Orlean** (Pembuka, Hook, Latar Belakang, & Konsep Utama)
2. **Egi** (Fitur Unggulan, Arsitektur Sistem, & Teknologi)
3. **Tego** (Alur Penggunaan, Analisis Dampak, & Penutup)

---

## 🎤 BAGIAN 1: ORLEAN

_(Fokus: Membangun ketertarikan (Hook), mengidentifikasi masalah akar, dan menawarkan solusi visioner)_

**[Slide: Judul Aplikasi & Tim]**

**Orlean:**
"Assalamualaikum Wr. Wb. Selamat pagi/siang Dewan Juri yang terhormat, Bapak/Ibu Dosen, serta rekan-rekan audiens sekalian. Kami dari tim [Nama Tim] sangat bangga bisa hadir di sini.

Bayangkan sebuah pagi di kampus, ratusan mahasiswa berkumpul untuk apel. Berapa banyak kertas absen yang dicetak? Berapa jam waktu yang dihabiskan admin untuk merekap? Dan yang paling penting, seberapa yakin kita bahwa data yang terkumpul itu 100% valid? Hari ini, kami hadir membawa solusi untuk menjawab tantangan tersebut melalui **SMART ATTENDANCE**.

**[Slide: Latar Belakang & Permasalahan]**

**Orlean:**
"Kegiatan 'Apel' adalah pilar kedisiplinan di Manajemen Informatika. Namun, kita masih terjebak pada metode konvensional yang memiliki tiga _pain points_ utama:

1. **Integritas Data Rendah:** Praktik 'titip absen' sangat mudah dilakukan.
2. **Inefisiensi Operasional:** Rekapitulasi manual memakan waktu berhari-hari dan rawan _human error_.
3. **Tidak Real-time:** Dosen atau pimpinan kesulitan melihat tingkat kehadiran saat itu juga.

Ketidakefisienan ini justru mengurangi muruah dari kedisiplinan itu sendiri."

**[Slide: Solusi - Pengenalan Smart Attendance]**

**Orlean:**
"Oleh karena itu, kami merancang **SMART ATTENDANCE**. Bukan sekadar aplikasi presensi biasa, melainkan sebuah ekosistem digital terintegrasi yang kami bangun dari nol secara _full-stack_. Misi kami sederhana: mewujudkan presensi yang **cepat, transparan, dan anti-manipulasi**.

Bagaimana kami memastikan sistem ini benar-benar tidak bisa diakali? Rekan saya, Egi, akan membedah teknologi di baliknya. Silakan, Egi."

---

## 🎤 BAGIAN 2: EGI

_(Fokus: Keunggulan kompetitif fitur, keamanan data, dan Tech Stack)_

**[Slide: Double Validation System (GPS & Live Selfie)]**

**Egi:**
"Terima kasih, Orlean. Selamat pagi/siang Dewan Juri sekalian. Saya Egi. Jantung dari Smart Attendance terletak pada keamanannya. Kami menerapkan **Double Validation System**:

1. **Precision Geofencing (Validasi Radius GPS):** Sistem melacak koordinat _device_ secara _real-time_. Kami menetapkan titik pusat lokasi apel (Latitude & Longitude) beserta radius toleransinya (misal 50 meter). Jika mahasiswa berada di luar zona hijau, akses absen otomatis diblokir.
2. **Anti-Spoofing Live Capture:** Menekan tombol hadir di lokasi saja tidak cukup. Mahasiswa wajib melakukan foto wajah (_selfie_) secara _live_ menggunakan _Webcam/Kamera HP_. Sistem kami memblokir upaya _upload_ dari galeri, sehingga memastikan kehadiran fisik yang bersangkutan."

**[Slide: Modul Admin & Digitalisasi Izin]**

**Egi:**
"Kami juga mendigitalkan birokrasi izin. Melalui modul **Pengajuan Izin**, mahasiswa bisa melampirkan surat sakit/izin secara digital. Admin dapat melakukan validasi (_Approve/Reject_) dengan satu klik, tanpa tumpukan kertas.
Selain itu, **Admin Panel** memberikan kendali penuh atas manajemen jadwal, titik lokasi koordinat, serta _dashboard_ rekapitulasi data harian."

**[Slide: Arsitektur & Tech Stack Modern]**

**Egi:**
"Untuk memastikan aplikasi ini berjalan cepat meski diakses ratusan mahasiswa secara bersamaan, kami menggunakan _Tech Stack_ kelas industri:

- **Frontend:** Kami menggunakan **React 19** dan **Vite** dipadukan dengan **Tailwind CSS**, menghasilkan antarmuka (_UI_) yang sangat modern, ringan, dan _Mobile-First_.
- **Backend:** Kami membangun _RESTful API_ menggunakan **Node.js, Express, dan Prisma ORM**.
- **Database:** Kami beralih ke **PostgreSQL via Supabase** untuk menjamin integritas relasi data yang kuat serta skalabilitas tingkat tinggi.

Lalu, semudah apa mahasiswa dan admin menggunakan sistem canggih ini? Rekan saya, Tego, akan mendemonstrasikannya. Silakan, Tego."

---

## 🎤 BAGIAN 3: TEGO

_(Fokus: Pembuktian kemudahan (UI/UX), ringkasan dampak (Impact), dan ajakan penutup)_

**[Slide: Demo Alur Penggunaan / Flowchart]**

**Tego:**
"Terima kasih, Egi. Halo Dewan Juri, saya Tego. Teknologi yang hebat harus diimbangi dengan kemudahan penggunaan. Mari kita lihat alurnya:

_[Jika ada live demo, Tego melakukan demo singkat. Jika tidak, jelaskan dari slide]_

1. **Buka & Login:** Mahasiswa masuk ke _dashboard_ responsif kami.
2. **Klik Absen:** Saat jadwal apel aktif, tombol absen akan muncul.
3. **Otomatisasi Validasi:** Begitu diklik, sistem mengecek GPS. Jika valid, kamera menyala.
4. **Jepret & Selesai:** Mahasiswa _selfie_, data terkirim, dan status langsung berubah menjadi 'Hadir' secara _real-time_. Keseluruhan proses ini memakan waktu kurang dari 10 detik!

Bagi Admin? Tidak ada lagi rekap manual. Di layar admin, grafik kehadiran dan persentase kedisiplinan langsung ter-_update_ detik itu juga. Laporan bisa di-_export_ ke PDF/Excel kapan saja."

**[Slide: Dampak & Keberlanjutan (Impact & Sustainability)]**

**Tego:**
"Dengan **SMART ATTENDANCE**, kami tidak sekadar membuat aplikasi. Kami menciptakan dampak nyata:

1. **Integritas Kedisiplinan 100% Terjaga:** Menutup rapat celah manipulasi.
2. **Efisiensi & Eco-Friendly:** Menghemat ratusan jam kerja dan 100% _paperless_.
3. **Data-Driven Decision:** Pimpinan kini memiliki data _real-time_ yang akurat untuk mengevaluasi tingkat kedisiplinan mahasiswa."

**[Slide: Penutup]**

**Tego:**
"Dewan Juri yang terhormat, di era transformasi digital ini, Manajemen Informatika harus menjadi pionir. Melalui Smart Attendance, kami siap membawa budaya disiplin kita melangkah ke masa depan—lebih cepat, lebih akurat, dan lebih terukur.

Sekian presentasi dari tim kami: Orlean, Egi, dan Tego. Kami sangat antusias untuk berdiskusi lebih lanjut dan siap menjawab pertanyaan Bapak/Ibu.
Wassalamualaikum Wr. Wb."

---

## 💡 LAMPIRAN: Antisipasi Pertanyaan Juri (Q&A Preparation)

Berikut adalah beberapa pertanyaan yang mungkin ditanyakan oleh Juri, beserta panduan jawabannya:

1. **Bagaimana jika mahasiswa memanipulasi GPS (Fake GPS)?**
   _Jawaban (Egi/Tego):_ "Sistem kami mengambil koordinat langsung dari API browser tingkat dasar. Untuk pengembangan ke depannya, kami bisa menambahkan sistem deteksi mock-location pada level aplikasi native jika dibungkus menjadi PWA/APK. Namun saat ini, kombinasi Fake GPS tetap bisa digagalkan karena mahasiswa harus tetap melakukan Live Selfie di lokasi yang sesuai (jika ada _background_ spesifik yang diwajibkan)."

2. **Bagaimana jika koneksi internet sedang buruk saat apel?**
   _Jawaban (Orlean/Tego):_ "Aplikasi ini dirancang sangat ringan (menggunakan React + Vite). Payload data absensi beserta foto sudah dikompresi sebelum dikirim. Jika gagal, _error handling_ di _frontend_ akan meminta _user_ mencoba ulang tanpa harus memuat ulang seluruh halaman."

3. **Berapa kapasitas user yang bisa ditampung bersamaan?**
   _Jawaban (Egi):_ "Karena kami menggunakan PostgreSQL di Supabase dan Node.js di backend, aplikasi ini sangat _scalable_ dan mampu menangani ribuan _request_ bersamaan (_concurrent requests_) tanpa kendala."

4. **Apa bedanya aplikasi ini dengan Google Form biasa?**
   _Jawaban (Semua Tim):_ "Google Form tidak memiliki validasi radius GPS otomatis dan tidak bisa memaksakan _live camera_ (orang bisa upload foto lama). Selain itu, sistem kami memiliki _Dashboard_ terintegrasi untuk pengajuan izin dan kalkulasi statistik otomatis yang tidak dimiliki Google Form."
