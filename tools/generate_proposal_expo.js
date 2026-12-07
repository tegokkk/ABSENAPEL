const fs = require('fs');
const path = require('path');
const JSZip = require('jszip');
const sharp = require('sharp');
const {
  AlignmentType,
  BorderStyle,
  Document,
  ExternalHyperlink,
  Footer,
  Header,
  HeadingLevel,
  ImageRun,
  LevelFormat,
  PageBreak,
  PageNumber,
  Packer,
  Paragraph,
  SectionType,
  ShadingType,
  Table,
  TableCell,
  TableOfContents,
  TableRow,
  TextRun,
  VerticalAlign,
  WidthType,
} = require('docx');

const root = path.resolve(__dirname, '..');
const output = path.join(root, 'docs', 'PROPOSAL_TI_EXPO_2026_SMART_ATTENDANCE.docx');
const template = 'C:/Users/ACER/Downloads/TIEXPO2026_MANAJEMEN INFORMATIKA_NAMA_TIM_RIRI_PHOTOBOOTH.docx';
const banner = path.join(root, 'docs', 'banner.png');
const adminShot = 'C:/Users/ACER/AppData/Local/Temp/codex-smart-attendance/admin-dashboard.png';
const teal = '0F766E';
const tealDark = '134E4A';
const tealLight = 'DFF7F3';
const cyan = '0891B2';
const navy = '0F172A';
const gray = '475569';
const pale = 'F8FAFC';
const amber = 'D97706';
const red = 'B91C1C';
const pageWidth = 11906;
const contentWidth = 7937;
const margin = { top: 1701, right: 1701, bottom: 1701, left: 2268, header: 720, footer: 720 };
const border = { style: BorderStyle.SINGLE, size: 4, color: 'CBD5E1' };
const borders = { top: border, bottom: border, left: border, right: border };

const tr = (text, options = {}) => new TextRun({ text, font: 'Times New Roman', size: 24, ...options });

function body(text, options = {}) {
  return new Paragraph({
    alignment: options.alignment || AlignmentType.JUSTIFIED,
    spacing: { line: 360, after: options.after ?? 120, before: options.before ?? 0 },
    indent: options.noIndent ? undefined : { firstLine: 709 },
    keepNext: options.keepNext,
    children: [tr(text, options.run || {})],
  });
}

function rich(runs, options = {}) {
  return new Paragraph({
    alignment: options.alignment || AlignmentType.JUSTIFIED,
    spacing: { line: 360, after: options.after ?? 120 },
    indent: options.noIndent ? undefined : { firstLine: 709 },
    children: runs.map((r) => tr(r.text, r)),
  });
}

const h1 = (text) => new Paragraph({ heading: HeadingLevel.HEADING_1, children: [tr(text, { bold: true })] });
const h2 = (text) => new Paragraph({ heading: HeadingLevel.HEADING_2, children: [tr(text, { bold: true })] });
const pageBreak = () => new Paragraph({ children: [new PageBreak()] });

function list(items, reference, numbered = false) {
  return items.map((item) => new Paragraph({
    numbering: { reference, level: 0 },
    alignment: AlignmentType.JUSTIFIED,
    spacing: { line: 360, after: 80 },
    children: [tr(item)],
  }));
}

function makeCell(content, width, header = false, alignment = AlignmentType.LEFT) {
  const children = Array.isArray(content)
    ? content
    : [new Paragraph({
        alignment,
        spacing: { line: 240, after: 0 },
        children: [tr(String(content), { size: 20, bold: header, color: header ? 'FFFFFF' : navy })],
      })];
  return new TableCell({
    borders,
    width: { size: width, type: WidthType.DXA },
    shading: header ? { fill: teal, type: ShadingType.CLEAR } : undefined,
    verticalAlign: VerticalAlign.CENTER,
    children,
  });
}

function makeTable(headers, rows, widths) {
  return new Table({
    width: { size: contentWidth, type: WidthType.DXA },
    columnWidths: widths,
    margins: { top: 90, bottom: 90, left: 120, right: 120 },
    rows: [
      new TableRow({
        tableHeader: true,
        cantSplit: true,
        children: headers.map((h, i) => makeCell(h, widths[i], true, AlignmentType.CENTER)),
      }),
      ...rows.map((row) => new TableRow({
        cantSplit: false,
        children: row.map((value, i) => makeCell(value, widths[i])),
      })),
    ],
  });
}

function callout(title, text, color = tealLight) {
  return new Table({
    width: { size: contentWidth, type: WidthType.DXA },
    columnWidths: [contentWidth],
    margins: { top: 140, bottom: 140, left: 180, right: 180 },
    rows: [new TableRow({ children: [new TableCell({
      borders: {
        top: { style: BorderStyle.SINGLE, size: 8, color: teal },
        bottom: { style: BorderStyle.SINGLE, size: 8, color: teal },
        left: { style: BorderStyle.SINGLE, size: 18, color: teal },
        right: { style: BorderStyle.SINGLE, size: 8, color: teal },
      },
      width: { size: contentWidth, type: WidthType.DXA },
      shading: { fill: color, type: ShadingType.CLEAR },
      children: [
        new Paragraph({ spacing: { after: 70 }, children: [tr(title, { bold: true, color: tealDark })] }),
        new Paragraph({ alignment: AlignmentType.JUSTIFIED, spacing: { line: 300 }, children: [tr(text, { size: 22 })] }),
      ],
    })] })],
  });
}

function picture(data, type, width, height, alt) {
  return new Paragraph({
    alignment: AlignmentType.CENTER,
    spacing: { before: 120, after: 80 },
    children: [new ImageRun({
      type,
      data,
      transformation: { width, height },
      altText: { title: alt, description: alt, name: alt },
    })],
  });
}

function caption(text) {
  return new Paragraph({
    alignment: AlignmentType.CENTER,
    spacing: { after: 180 },
    children: [tr(text, { size: 20, bold: true, italics: true, color: gray })],
  });
}

function sourceLine(label, url) {
  return new Paragraph({
    spacing: { line: 300, after: 100 },
    indent: { left: 567, hanging: 567 },
    children: [tr(label, { size: 22 }), new ExternalHyperlink({
      link: url,
      children: [new TextRun({ text: url, style: 'Hyperlink', font: 'Times New Roman', size: 22 })],
    })],
  });
}

function makeHeader() {
  return new Header({ children: [new Paragraph({
    alignment: AlignmentType.RIGHT,
    spacing: { after: 0 },
    children: [tr('PROPOSAL SMART ATTENDANCE  |  TI EXPO 2026', { size: 16, color: '64748B', bold: true })],
  })] });
}

function makeFooter() {
  return new Footer({ children: [new Paragraph({
    alignment: AlignmentType.CENTER,
    spacing: { before: 0, after: 0 },
    children: [tr('—  ', { size: 18, color: '64748B' }), new TextRun({ children: [PageNumber.CURRENT], font: 'Times New Roman', size: 18, color: '64748B' }), tr('  —', { size: 18, color: '64748B' })],
  })] });
}

function svgEscape(text) {
  return text.replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;');
}

async function pngFromSvg(svg, width) {
  return sharp(Buffer.from(svg)).resize({ width }).png().toBuffer();
}

async function extractLogo() {
  if (!fs.existsSync(template)) return null;
  const zip = await JSZip.loadAsync(fs.readFileSync(template));
  const logo = zip.file('word/media/image1.png');
  return logo ? logo.async('nodebuffer') : null;
}

async function buildVisuals() {
  const architecture = `
  <svg xmlns="http://www.w3.org/2000/svg" width="1600" height="760" viewBox="0 0 1600 760">
    <defs><marker id="a" markerWidth="10" markerHeight="10" refX="8" refY="3" orient="auto"><path d="M0,0 L0,6 L9,3 z" fill="#0F766E"/></marker></defs>
    <rect width="1600" height="760" rx="32" fill="#F8FAFC"/>
    <text x="800" y="70" text-anchor="middle" font-family="Arial" font-size="42" font-weight="700" fill="#0F172A">Arsitektur SMART ATTENDANCE</text>
    <g font-family="Arial" text-anchor="middle">
      <rect x="80" y="190" width="300" height="160" rx="24" fill="#0F172A"/><text x="230" y="255" font-size="30" font-weight="700" fill="#5EEAD4">MAHASISWA</text><text x="230" y="300" font-size="24" fill="#E2E8F0">GPS • Selfie • Izin</text>
      <rect x="80" y="430" width="300" height="160" rx="24" fill="#0F172A"/><text x="230" y="495" font-size="30" font-weight="700" fill="#38BDF8">ADMIN</text><text x="230" y="540" font-size="24" fill="#E2E8F0">Monitor • Validasi • Rekap</text>
      <rect x="525" y="300" width="310" height="180" rx="24" fill="#0F766E"/><text x="680" y="365" font-size="30" font-weight="700" fill="white">REACT + VITE</text><text x="680" y="410" font-size="24" fill="#CCFBF1">Web responsif</text><text x="680" y="447" font-size="22" fill="#CCFBF1">Axios • Leaflet • Webcam</text>
      <rect x="970" y="210" width="300" height="160" rx="24" fill="#155E75"/><text x="1120" y="275" font-size="30" font-weight="700" fill="white">EXPRESS API</text><text x="1120" y="320" font-size="24" fill="#CFFAFE">JWT • Validasi • Upload</text>
      <rect x="970" y="460" width="300" height="160" rx="24" fill="#334155"/><text x="1120" y="525" font-size="30" font-weight="700" fill="white">PRISMA ORM</text><text x="1120" y="570" font-size="24" fill="#E2E8F0">Lapisan akses data</text>
      <rect x="1370" y="335" width="180" height="160" rx="24" fill="#7C3AED"/><text x="1460" y="400" font-size="28" font-weight="700" fill="white">POSTGRESQL</text><text x="1460" y="445" font-size="22" fill="#EDE9FE">Supabase</text>
    </g>
    <g stroke="#0F766E" stroke-width="9" fill="none" marker-end="url(#a)"><path d="M380 270 L525 350"/><path d="M380 510 L525 430"/><path d="M835 390 L970 290"/><path d="M1120 370 L1120 460"/><path d="M1270 540 L1370 450"/></g>
  </svg>`;
  const flow = `
  <svg xmlns="http://www.w3.org/2000/svg" width="1700" height="620" viewBox="0 0 1700 620">
    <defs><marker id="b" markerWidth="10" markerHeight="10" refX="8" refY="3" orient="auto"><path d="M0,0 L0,6 L9,3 z" fill="#0891B2"/></marker></defs>
    <rect width="1700" height="620" rx="32" fill="#F8FAFC"/>
    <text x="850" y="65" text-anchor="middle" font-family="Arial" font-size="40" font-weight="700" fill="#0F172A">Alur Validasi Kehadiran</text>
    <g font-family="Arial" text-anchor="middle">
      ${[
        ['1', 'LOGIN', 'JWT & role'], ['2', 'CEK JADWAL', 'Jadwal aktif'], ['3', 'AMBIL GPS', 'Lat • lon • akurasi'],
        ['4', 'VALIDASI RADIUS', 'Haversine'], ['5', 'SELFIE LANGSUNG', 'Kamera browser'], ['6', 'SIMPAN', 'Hadir/terlambat']
      ].map((d, i) => { const x = 55 + i * 275; const fill = i < 3 ? '#0F766E' : i < 5 ? '#155E75' : '#7C3AED'; return `<rect x="${x}" y="190" width="225" height="220" rx="24" fill="${fill}"/><circle cx="${x+112}" cy="235" r="28" fill="white" opacity=".18"/><text x="${x+112}" y="246" font-size="28" font-weight="700" fill="white">${d[0]}</text><text x="${x+112}" y="315" font-size="25" font-weight="700" fill="white">${svgEscape(d[1])}</text><text x="${x+112}" y="360" font-size="20" fill="#E2E8F0">${svgEscape(d[2])}</text>`; }).join('')}
    </g>
    <g stroke="#0891B2" stroke-width="8" fill="none" marker-end="url(#b)">${[0,1,2,3,4].map(i => { const x = 280 + i * 275; return `<path d="M${x} 300 L${x+45} 300"/>`; }).join('')}</g>
    <text x="850" y="505" text-anchor="middle" font-family="Arial" font-size="24" fill="#475569">Permintaan ditolak bila jadwal tidak aktif, data GPS tidak valid, berada di luar radius, selfie tidak sah, atau absensi ganda.</text>
  </svg>`;
  const badge = `
  <svg xmlns="http://www.w3.org/2000/svg" width="600" height="600" viewBox="0 0 600 600">
    <circle cx="300" cy="300" r="280" fill="#F0FDFA" stroke="#0F766E" stroke-width="18"/>
    <path d="M300 105 L445 165 V285 C445 390 382 469 300 505 C218 469 155 390 155 285 V165 Z" fill="#0F766E"/>
    <path d="M225 300 L276 351 L390 225" fill="none" stroke="white" stroke-width="34" stroke-linecap="round" stroke-linejoin="round"/>
    <circle cx="300" cy="300" r="245" fill="none" stroke="#5EEAD4" stroke-width="8" stroke-dasharray="18 16"/>
  </svg>`;
  return {
    architecture: await pngFromSvg(architecture, 1500),
    flow: await pngFromSvg(flow, 1500),
    badge: await pngFromSvg(badge, 700),
  };
}

async function main() {
  const [logo, visuals] = await Promise.all([extractLogo(), buildVisuals()]);
  const brandLogo = logo || visuals.badge;
  const bannerData = fs.readFileSync(banner);
  const adminData = fs.existsSync(adminShot) ? fs.readFileSync(adminShot) : bannerData;

  const numbering = [];
  for (let i = 1; i <= 14; i += 1) {
    numbering.push({ reference: `bullet-${i}`, levels: [{ level: 0, format: LevelFormat.BULLET, text: '•', alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 720, hanging: 360 } } } }] });
    numbering.push({ reference: `number-${i}`, levels: [{ level: 0, format: LevelFormat.DECIMAL, text: '%1.', alignment: AlignmentType.LEFT, style: { paragraph: { indent: { left: 720, hanging: 360 } } } }] });
  }

  const cover = [
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 100 }, children: [tr('TI EXPO 2026', { bold: true, size: 32, color: tealDark })] }),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 220 }, children: [tr('PROPOSAL LOMBA INOVASI TI EXPO', { bold: true, size: 32 })] }),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 80 }, children: [tr('SMART ATTENDANCE', { bold: true, size: 48, color: teal })] }),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 140 }, children: [tr('Web Absensi Apel Digital dengan Validasi GPS dan Selfie Langsung', { bold: true, size: 28, italics: true })] }),
    picture(brandLogo, 'png', 165, 165, 'Logo Himpunan Mahasiswa Jurusan Teknologi Informasi'),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { before: 120, after: 60 }, children: [tr('Disusun oleh:', { size: 24 })] }),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 80 }, children: [tr('TIM SMART ATTENDANCE', { bold: true, size: 28, color: tealDark })] }),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 30 }, children: [tr('Ketua: Tego Saputra – 24781059', { size: 22 })] }),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 30 }, children: [tr('Anggota: Putri Sari Rizkiyah – 24781082', { size: 22 })] }),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 30 }, children: [tr('Anggota: Desty Angelina – 24781038', { size: 22 })] }),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 30 }, children: [tr('Anggota: Az Zahra Juas Dinda Dinata – 24781066', { size: 22 })] }),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 180 }, children: [tr('Anggota: Nyken Sekar Ayuningtyas – 24781020', { size: 22 })] }),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 30 }, children: [tr('PROGRAM STUDI MANAJEMEN INFORMATIKA', { bold: true, size: 24 })] }),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 30 }, children: [tr('JURUSAN TEKNOLOGI INFORMASI', { bold: true, size: 24 })] }),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 30 }, children: [tr('POLITEKNIK NEGERI LAMPUNG', { bold: true, size: 24 })] }),
    new Paragraph({ alignment: AlignmentType.CENTER, children: [tr('2026', { bold: true, size: 24 })] }),
  ];

  const prelim = [
    h1('KATA PENGANTAR'),
    body('Puji syukur kami panjatkan ke hadirat Tuhan Yang Maha Esa karena proposal inovasi berjudul SMART ATTENDANCE: Web Absensi Apel Digital dengan Validasi GPS dan Selfie Langsung ini dapat disusun. Proposal ini diajukan sebagai penjelasan mengenai latar belakang, nilai inovasi, spesifikasi teknis, mekanisme kerja, hasil pengujian, dan kesiapan produk yang akan dipamerkan pada kegiatan TI EXPO/JTI 2026.'),
    body('SMART ATTENDANCE dikembangkan untuk menjawab kebutuhan presensi apel mahasiswa yang cepat, tertib, terukur, dan sulit dimanipulasi. Mahasiswa melakukan presensi melalui validasi posisi perangkat dan pengambilan selfie langsung, sedangkan admin mengelola jadwal, titik lokasi, data mahasiswa, pengajuan izin, serta rekap kehadiran melalui satu dashboard.'),
    body('Proposal ini disusun berdasarkan kode sumber pada repositori ABSENAPEL dan hasil pemeriksaan aktual pada 21 September 2026. Pengujian perangkat GPS, kamera, koneksi, dan beban akses di lokasi pameran tetap dicantumkan sebagai pekerjaan persiapan agar demonstrasi dapat dipertanggungjawabkan.'),
    body('Kami mengucapkan terima kasih kepada seluruh pihak yang mendukung pengembangan produk. Semoga proposal ini memberi gambaran yang jelas mengenai manfaat SMART ATTENDANCE bagi peningkatan disiplin mahasiswa dan transformasi layanan digital di lingkungan Jurusan Teknologi Informasi.'),
    new Paragraph({ alignment: AlignmentType.RIGHT, spacing: { before: 260, after: 0 }, children: [tr('Bandar Lampung, 21 September 2026')] }),
    new Paragraph({ alignment: AlignmentType.RIGHT, spacing: { before: 720, after: 0 }, children: [tr('Tim SMART ATTENDANCE', { bold: true })] }),

    h1('DAFTAR ISI'),
    new TableOfContents('Daftar Isi', { hyperlink: true, headingStyleRange: '1-3' }),
    new Paragraph({ spacing: { before: 240 }, children: [tr('Catatan: bila nomor halaman belum muncul, klik kanan pada daftar isi lalu pilih Update Field.', { size: 20, italics: true, color: gray })] }),

    h1('DAFTAR GAMBAR'),
    ...[
      'Gambar 1. Tampilan halaman login SMART ATTENDANCE',
      'Gambar 2. Arsitektur SMART ATTENDANCE',
      'Gambar 3. Alur validasi kehadiran',
      'Gambar 4. Dashboard admin dengan data demonstrasi',
    ].map((t) => body(t, { noIndent: true })),

    h1('DAFTAR TABEL'),
    ...[
      'Tabel 1. Kebutuhan pengguna dan solusi',
      'Tabel 2. Perbandingan metode presensi',
      'Tabel 3. Spesifikasi teknis sistem',
      'Tabel 4. Alur input–proses–output',
      'Tabel 5. Hasil pengujian aktual',
      'Tabel 6. Status kesiapan produk',
      'Tabel 7. Rencana demonstrasi pameran',
      'Tabel 8. Risiko dan mitigasi',
      'Tabel 9. Identitas dan tanda tangan tim',
    ].map((t) => body(t, { noIndent: true })),
  ];

  const mainContent = [
    h1('BAB I PENDAHULUAN'),
    h2('1.1 Latar Belakang dan Keresahan Masalah'),
    body('Kegiatan apel menjadi salah satu sarana pembinaan disiplin dan penyampaian informasi kepada mahasiswa. Dalam pelaksanaannya, pencatatan kehadiran masih berpotensi menghadapi antrean, kesalahan rekap, bukti kehadiran yang lemah, keterlambatan informasi, serta kesulitan membedakan mahasiswa yang hadir tepat waktu dan terlambat.'),
    body('Metode berbasis kertas atau formulir umum hanya mencatat jawaban yang dikirimkan. Metode tersebut belum secara terpadu membuktikan bahwa mahasiswa berada di titik apel dan melakukan presensi sendiri pada waktu yang ditentukan. Rekap manual juga memerlukan pekerjaan tambahan untuk mengelompokkan data berdasarkan kelas, status kehadiran, dan periode kegiatan.'),
    body('SMART ATTENDANCE menawarkan sistem presensi apel berbasis web dengan validasi berlapis. Aplikasi mengambil koordinat dan tingkat akurasi dari perangkat, menghitung jarak terhadap titik apel menggunakan formula Haversine, meminta selfie secara langsung, memeriksa jadwal aktif, mencegah absensi ganda, lalu menentukan status hadir atau terlambat berdasarkan batas waktu yang ditetapkan admin.'),
    body('Solusi ini tidak hanya memindahkan daftar hadir ke layar, tetapi membangun alur data dari mahasiswa hingga dashboard pengelola. Pengajuan izin, validasi admin, pengelolaan jadwal dan lokasi, rekap per kelas, serta ekspor PDF/Excel disatukan dalam aplikasi yang responsif dan dapat diakses melalui perangkat bergerak.'),
    picture(bannerData, 'png', 600, 297, 'Halaman login SMART ATTENDANCE'),
    caption('Gambar 1. Tampilan halaman login SMART ATTENDANCE'),
    h2('1.2 Rumusan Masalah'),
    ...list([
      'Bagaimana merancang presensi apel digital yang singkat, mudah digunakan, dan tetap memiliki bukti kehadiran?',
      'Bagaimana memvalidasi posisi mahasiswa terhadap titik dan radius apel yang ditetapkan admin?',
      'Bagaimana mengurangi peluang titip absen melalui kombinasi data lokasi dan selfie langsung?',
      'Bagaimana menyediakan rekap kehadiran, pengajuan izin, dan status hadir/terlambat secara terintegrasi?',
      'Bagaimana menyiapkan produk agar layak didemonstrasikan secara aman dan terukur pada pameran JTI?',
    ], 'number-1', true),
    h2('1.3 Tujuan dan Manfaat Produk'),
    body('Tujuan pengembangan SMART ATTENDANCE adalah:'),
    ...list([
      'Menghasilkan working prototype sistem absensi apel digital berbasis web.',
      'Menerapkan validasi radius GPS, akurasi posisi, selfie langsung, jadwal aktif, dan pencegahan absensi ganda.',
      'Memberikan dashboard pemantauan dan rekap yang membantu admin mengambil keputusan berbasis data.',
      'Mendigitalkan pengajuan izin dan proses persetujuan atau penolakan oleh admin.',
      'Menyiapkan demonstrasi inovasi yang mudah dipahami pengunjung dan juri TI EXPO/JTI 2026.',
    ], 'bullet-1'),
    body('Manfaat produk meliputi:'),
    ...list([
      'Bagi mahasiswa: proses presensi lebih cepat, status tercatat jelas, dan riwayat dapat dilihat kembali.',
      'Bagi admin: jadwal, lokasi, kehadiran, izin, dan data mahasiswa dikelola melalui satu panel.',
      'Bagi jurusan: data disiplin lebih terukur serta rekap dapat diekspor ke PDF dan Excel.',
      'Bagi tim pengembang: menjadi penerapan nyata rekayasa frontend, backend, basis data, multimedia, keamanan, dan pelaporan.',
    ], 'bullet-2'),
    h2('1.4 Batasan Masalah'),
    ...list([
      'Produk merupakan aplikasi web; kualitas data lokasi bergantung pada sensor, izin browser, dan kondisi perangkat pengguna.',
      'Selfie langsung menjadi bukti visual, tetapi versi saat ini belum menerapkan pengenalan wajah atau liveness detection berbasis kecerdasan buatan.',
      'Deteksi mock location tingkat sistem operasi belum tersedia pada aplikasi web; kontrol saat ini mengandalkan validasi akurasi, radius, jadwal, dan selfie.',
      'Aplikasi memerlukan jaringan untuk berkomunikasi dengan API dan basis data; mode offline penuh belum tersedia.',
      'Uji beban serentak dan uji lapangan pada perangkat serta jaringan pameran perlu dilakukan sebelum operasional skala luas.',
    ], 'bullet-3'),
    body('Pemetaan masalah dan solusi utama disajikan pada tabel berikut.'),
    makeTable(['Kebutuhan/Masalah', 'Solusi SMART ATTENDANCE'], [
      ['Bukti kehadiran fisik lemah', 'Validasi koordinat, radius, akurasi GPS, dan selfie langsung.'],
      ['Rekap manual memakan waktu', 'Dashboard admin, statistik harian, filter kelas, dan ekspor PDF/Excel.'],
      ['Status terlambat tidak konsisten', 'Status ditentukan server berdasarkan jadwal dan batas keterlambatan.'],
      ['Pengajuan izin berbasis kertas', 'Form izin digital dengan lampiran dan validasi approve/reject.'],
      ['Data tersebar', 'Jadwal, lokasi, mahasiswa, izin, dan absensi tersimpan dalam basis data relasional.'],
    ], [2700, 5237]),
    caption('Tabel 1. Kebutuhan pengguna dan solusi'),

    h1('BAB II TINJAUAN PUSTAKA'),
    h2('2.1 Kajian Teori dan Landasan Teknologi'),
    rich([{ text: 'Presensi digital. ', bold: true }, { text: 'Presensi digital mengubah pencatatan kehadiran menjadi data terstruktur yang dapat diproses secara otomatis. Nilai utamanya tidak hanya pada penggantian kertas, tetapi juga pada konsistensi aturan, ketepatan waktu rekap, dan kemampuan menelusuri bukti transaksi.' }]),
    rich([{ text: 'Geolocation dan geofencing. ', bold: true }, { text: 'Geolocation API menyediakan koordinat, akurasi, dan waktu pengambilan posisi setelah pengguna memberikan izin. SMART ATTENDANCE memakai data tersebut untuk membandingkan posisi pengguna dengan titik apel. Spesifikasi W3C menegaskan bahwa sumber lokasi dapat berasal dari GPS maupun sinyal jaringan dan tidak menjamin posisi selalu sama dengan lokasi fisik sebenarnya; karena itu aplikasi juga memvalidasi akurasi dan memakai selfie sebagai bukti pendamping (W3C, 2026).' }]),
    rich([{ text: 'Perhitungan Haversine. ', bold: true }, { text: 'Formula Haversine menghitung jarak busur antara dua titik berdasarkan lintang dan bujur. Dalam sistem ini hasil perhitungan dinyatakan dalam meter dan dibandingkan dengan radius lokasi aktif. Pendekatan ini sesuai untuk jarak pendek di permukaan bumi dan diuji pada titik sama, simetri, serta jarak antipodal (Sinnott, 1984).' }]),
    rich([{ text: 'Kamera browser dan bukti selfie. ', bold: true }, { text: 'Akses kamera dilakukan melalui MediaDevices/getUserMedia dan memerlukan izin pengguna serta konteks aman seperti HTTPS atau localhost. Pengambilan langsung membatasi alur agar bukti berasal dari kamera pada sesi presensi, sedangkan backend memeriksa format JPEG, ukuran, magic bytes, dan batas jumlah piksel.' }]),
    rich([{ text: 'Autentikasi dan otorisasi. ', bold: true }, { text: 'Sistem menggunakan JWT untuk membawa identitas dan role pengguna, bcrypt untuk penyimpanan password ter-hash, middleware autentikasi, dan guard admin pada endpoint sensitif. Praktik produksi tetap memerlukan secret yang kuat, masa berlaku token, HTTPS, dan pembatasan endpoint sesuai rekomendasi keamanan JWT dari OWASP.' }]),
    rich([{ text: 'Arsitektur aplikasi web. ', bold: true }, { text: 'Frontend React mengelola antarmuka berbasis komponen dan state, Express menyediakan REST API, Prisma menjadi lapisan akses data, dan PostgreSQL/Supabase menyimpan data relasional. Pemisahan ini memudahkan pengembangan, pengujian, pemeliharaan, dan deployment setiap lapisan.' }]),
    h2('2.2 Kebaruan dan Nilai Inovasi'),
    body('Nilai inovasi SMART ATTENDANCE terletak pada integrasi beberapa bukti dan proses operasional dalam satu alur. Sistem tidak hanya menerima jawaban hadir, tetapi memeriksa jadwal, posisi, akurasi, radius, selfie, duplikasi, dan batas waktu pada sisi server sebelum menyimpan transaksi. Admin memperoleh konteks yang lebih lengkap daripada daftar respons biasa.'),
    makeTable(['Aspek', 'Presensi Manual/Form Umum', 'SMART ATTENDANCE'], [
      ['Validasi lokasi', 'Tidak tersedia atau berdasarkan pernyataan pengguna.', 'Koordinat, akurasi, titik aktif, radius, dan jarak Haversine.'],
      ['Bukti visual', 'Tidak ada atau dapat mengunggah foto lama.', 'Selfie langsung melalui kamera browser dan validasi JPEG backend.'],
      ['Aturan waktu', 'Diperiksa manual.', 'Status hadir/terlambat ditentukan server dari jadwal aktif.'],
      ['Izin', 'Terpisah dan berbasis kertas/pesan.', 'Pengajuan, lampiran, serta validasi status dalam satu modul.'],
      ['Monitoring', 'Rekap setelah kegiatan.', 'Dashboard, statistik, riwayat, filter kelas, dan ekspor.'],
      ['Kontrol akses', 'Dokumen atau tautan dapat tersebar.', 'Login, JWT, role mahasiswa/admin, dan endpoint terproteksi.'],
    ], [1450, 2800, 3687]),
    caption('Tabel 2. Perbandingan metode presensi'),
    h2('2.3 Dampak dan Keberlanjutan'),
    ...list([
      'Efisiensi: mengurangi rekap manual dan mempercepat penyediaan data kehadiran.',
      'Integritas: menggabungkan bukti lokasi, waktu, akun, dan selfie dalam satu transaksi.',
      'Paperless: mengurangi kebutuhan lembar presensi serta berkas izin fisik.',
      'Skalabilitas dan replikasi: struktur modular memungkinkan penambahan notifikasi, analitik, PWA, integrasi sistem akademik, serta penyesuaian jadwal, lokasi, radius, program studi, dan kelas untuk kegiatan lain.',
    ], 'bullet-4'),

    h1('BAB III SPESIFIKASI TEKNIS DAN GAMBARAN INOVASI'),
    h2('3.1 Deskripsi Produk dan Solusi Inovasi'),
    body('SMART ATTENDANCE adalah aplikasi full-stack untuk pengelolaan absensi apel mahasiswa. Mahasiswa masuk menggunakan akun, memperoleh lokasi perangkat, mengambil selfie langsung, lalu mengirim presensi. Server memvalidasi data dan menyimpan status. Admin memantau dashboard, mengelola jadwal dan lokasi, memeriksa data absensi, memvalidasi izin, mengelola mahasiswa dan master data, serta mengekspor laporan.'),
    callout('Proposisi Nilai', 'Satu transaksi presensi menghubungkan siapa yang hadir, kapan melakukan presensi, di mana perangkat berada, seberapa akurat posisi tersebut, bukti visual, jadwal yang berlaku, dan status hasil validasi.'),
    h2('3.2 Spesifikasi Teknis'),
    makeTable(['Komponen', 'Spesifikasi/Implementasi'], [
      ['Frontend', 'React 19, Vite 8, React Router, Axios, custom UI components.'],
      ['Antarmuka', 'Tailwind CSS 4, Framer Motion, Lucide React, desain responsif/mobile-first.'],
      ['Peta & kamera', 'Leaflet/React-Leaflet, React Webcam, browser Geolocation API.'],
      ['Backend', 'Node.js, Express 5, REST API modular, middleware autentikasi dan error handling.'],
      ['Basis data', 'PostgreSQL/Supabase melalui Prisma ORM.'],
      ['Keamanan', 'JWT, bcryptjs, role ADMIN/MAHASISWA, CORS, validasi input, pembatasan request duplikat.'],
      ['Validasi selfie', 'Data URL JPEG, batas ukuran, magic bytes, decode Sharp, dan batas piksel.'],
      ['Pelaporan', 'ExcelJS serta jsPDF/jsPDF-AutoTable untuk ekspor Excel dan PDF.'],
      ['Data utama', 'User, jurusan, program studi, kelas, jadwal, lokasi, absensi, izin, settings.'],
      ['Deployment', 'Frontend statis dan backend Node.js dengan environment variable production.'],
    ], [1900, 6037]),
    caption('Tabel 3. Spesifikasi teknis sistem'),
    h2('3.3 Arsitektur Sistem'),
    body('Arsitektur memisahkan antarmuka, API, lapisan akses data, dan basis data. Mahasiswa dan admin menggunakan frontend yang sama dengan tampilan sesuai role. Semua operasi sensitif diteruskan ke backend agar aturan jadwal, lokasi, validasi data, dan otorisasi tidak hanya bergantung pada browser.'),
    picture(visuals.architecture, 'png', 620, 314, 'Arsitektur SMART ATTENDANCE'),
    caption('Gambar 2. Arsitektur SMART ATTENDANCE'),
    h2('3.4 Cara Kerja dan Mekanisme Sistem'),
    picture(visuals.flow, 'png', 620, 256, 'Alur validasi kehadiran'),
    caption('Gambar 3. Alur validasi kehadiran'),
    makeTable(['Tahap', 'Input', 'Proses', 'Output'], [
      ['1. Login', 'Username/NPM dan password', 'Verifikasi kredensial, penerbitan JWT, pembacaan role', 'Sesi mahasiswa/admin'],
      ['2. Persiapan', 'Jadwal aktif dan lokasi aktif', 'Server memastikan hanya konfigurasi valid yang digunakan', 'Konteks apel'],
      ['3. Lokasi', 'Latitude, longitude, accuracy, timestamp', 'Validasi tipe/rentang dan hitung jarak Haversine', 'Jarak terhadap titik apel'],
      ['4. Selfie', 'Foto kamera dalam data URL JPEG', 'Validasi format, ukuran, magic bytes, dan piksel', 'Bukti visual tervalidasi'],
      ['5. Aturan', 'User, tanggal, batas terlambat', 'Cek absensi ganda dan tentukan hadir/terlambat', 'Status kehadiran'],
      ['6. Penyimpanan', 'Data transaksi valid', 'Prisma menyimpan ke PostgreSQL', 'Record absensi'],
      ['7. Monitoring', 'Data absensi/izin/master', 'Agregasi, filter, statistik, dan ekspor', 'Dashboard dan laporan'],
    ], [1200, 1900, 3000, 1837]),
    caption('Tabel 4. Alur input–proses–output'),
    h2('3.5 Target Pengguna dan Sasaran Implementasi'),
    ...list([
      'Mahasiswa Manajemen Informatika sebagai pengguna presensi, riwayat, dan pengajuan izin.',
      'Tim disiplin/admin sebagai pengelola jadwal, titik apel, radius, izin, dan rekap.',
      'Ketua program studi atau pimpinan sebagai penerima informasi kedisiplinan berbasis data.',
      'Pengunjung dan juri pameran sebagai audiens demonstrasi transformasi proses manual menjadi sistem digital terintegrasi.',
    ], 'bullet-5'),

    h1('BAB IV HASIL UJI COBA DAN KESIAPAN PRODUK'),
    h2('4.1 Hasil Pengujian Produk/Sistem'),
    body('Pemeriksaan dilakukan pada repositori lokal yang terhubung ke GitHub ABSENAPEL, branch main, commit 4ba0eaa27782193bc94f688c1262cf7b69dcb11f. Pengujian dijalankan pada 21 September 2026. Hasil ini menggambarkan kondisi software pada saat pemeriksaan dan tidak menggantikan uji perangkat serta jaringan di lokasi pameran.'),
    makeTable(['Jenis Pengujian', 'Hasil', 'Catatan'], [
      ['Backend automated test', 'LULUS: 19/19', 'Autentikasi, otorisasi, absensi valid, GPS/selfie tidak valid, radius, jadwal, duplikasi, izin, validasi numerik, JPEG, Haversine, dan batas hari WIB.'],
      ['Frontend lint', 'LULUS', 'Perintah eslint selesai dengan exit code 0 dan tanpa error.'],
      ['Frontend production build', 'LULUS', 'Vite 8.0.14 mentransformasi 2.485 modul dan menghasilkan bundle produksi.'],
      ['Peringatan build', 'PERLU OPTIMASI', 'Beberapa chunk melebihi 500 kB setelah minifikasi; pertimbangkan code splitting lanjutan.'],
      ['Uji perangkat lapangan', 'BELUM DILAKUKAN', 'Perlu verifikasi GPS, izin kamera, HTTPS, kualitas jaringan, dan beberapa tipe ponsel di lokasi pameran.'],
      ['Uji beban serentak', 'BELUM DILAKUKAN', 'Kapasitas pengguna bersamaan tidak boleh diklaim sebelum load test terukur.'],
    ], [2100, 1450, 4387]),
    caption('Tabel 5. Hasil pengujian aktual'),
    h2('4.2 Status Kesiapan Produk (Working Prototype)'),
    body('Berdasarkan fitur yang tersedia, backend test yang seluruhnya lulus, lint yang bersih, dan build produksi yang berhasil, SMART ATTENDANCE layak diposisikan sebagai working prototype untuk demonstrasi terkontrol. Fitur utama telah terimplementasi, sedangkan kesiapan operasional penuh masih bergantung pada konfigurasi production dan hasil uji lapangan.'),
    makeTable(['Area', 'Status', 'Tindak Lanjut'], [
      ['Login dan role', 'Siap software', 'Ganti password default, perkuat JWT secret, dan gunakan HTTPS.'],
      ['Absensi GPS + selfie', 'Siap software', 'Uji variasi ponsel, izin browser, akurasi, pencahayaan, dan jaringan.'],
      ['Jadwal/lokasi/izin', 'Siap demonstrasi', 'Isi data pameran dan lakukan simulasi end-to-end.'],
      ['Dashboard dan ekspor', 'Siap demonstrasi', 'Periksa format PDF/Excel dan data dummy sebelum sesi.'],
      ['Basis data production', 'Perlu konfigurasi', 'Gunakan kredensial aman, migrasi, backup, dan pembatasan koneksi.'],
      ['Performa', 'Perlu validasi', 'Lakukan load test dan optimasi chunk frontend.'],
      ['Privasi foto', 'Perlu SOP', 'Tetapkan retensi, akses admin, persetujuan pengguna, dan penghapusan data.'],
    ], [1800, 1700, 4437]),
    caption('Tabel 6. Status kesiapan produk'),
    picture(adminData, 'png', 620, 611, 'Dashboard admin SMART ATTENDANCE dengan data demonstrasi'),
    caption('Gambar 4. Dashboard admin menggunakan data demonstrasi'),
    new Paragraph({ alignment: AlignmentType.CENTER, spacing: { after: 180 }, children: [tr('Catatan: data pada tangkapan layar merupakan data simulasi untuk memperlihatkan tata letak antarmuka, bukan data kehadiran produksi.', { size: 19, italics: true, color: gray })] }),
    h2('4.3 Rencana Demonstrasi TI EXPO/JTI 2026'),
    makeTable(['Komponen', 'Rencana Demonstrasi'], [
      ['Durasi', '5–7 menit untuk alur utama, dilanjutkan eksplorasi dashboard dan tanya jawab.'],
      ['Perangkat', 'Laptop admin, satu atau dua ponsel mahasiswa, hotspot cadangan, charger/power bank.'],
      ['Alur', 'Admin aktifkan jadwal/lokasi → mahasiswa login → ambil GPS → selfie → kirim → dashboard terbarui → ekspor rekap.'],
      ['Skenario valid', 'Perangkat berada dalam radius dan mengirim selfie yang memenuhi validasi.'],
      ['Skenario ditolak', 'Tunjukkan penolakan di luar radius, foto tidak valid, atau absensi ganda melalui data demonstrasi aman.'],
      ['Cadangan', 'Video/screenshot alur, database demo lokal, data dummy, dan jaringan alternatif.'],
      ['Indikator berhasil', 'Transaksi tercatat sekali, status benar, data terlihat pada dashboard, dan rekap dapat diekspor.'],
    ], [1800, 6137]),
    caption('Tabel 7. Rencana demonstrasi pameran'),
    h2('4.4 Risiko dan Mitigasi'),
    makeTable(['Risiko', 'Dampak', 'Mitigasi'], [
      ['GPS tidak akurat di dalam gedung', 'Mahasiswa dianggap di luar radius.', 'Demo dekat area terbuka, tampilkan accuracy, siapkan radius wajar, dan sediakan skenario data demo.'],
      ['Izin kamera/lokasi ditolak', 'Alur presensi tidak dapat dilanjutkan.', 'Briefing izin browser, gunakan HTTPS/localhost, uji browser target, dan siapkan perangkat cadangan.'],
      ['Internet tidak stabil', 'Request gagal atau dashboard terlambat.', 'Hotspot cadangan, backend lokal untuk demo, dan rekam video alur.'],
      ['Data foto sensitif', 'Risiko privasi peserta.', 'Gunakan data dummy saat pameran, batasi admin, tetapkan retensi, dan hapus data demo setelah acara.'],
      ['Lonjakan akses', 'Respons melambat.', 'Load test sebelum acara, batasi payload, optimasi bundle, dan pantau server/database.'],
      ['Kredensial demo bocor', 'Akses tidak sah.', 'Gunakan akun khusus demo, ganti password setelah acara, dan jangan tampilkan secret.'],
    ], [2150, 2200, 3587]),
    caption('Tabel 8. Risiko dan mitigasi'),

    h1('BAB V PENUTUP'),
    h2('5.1 Kesimpulan'),
    body('SMART ATTENDANCE merupakan inovasi web absensi apel yang mengintegrasikan validasi lokasi, akurasi GPS, radius Haversine, selfie langsung, jadwal, status hadir/terlambat, pengajuan izin, monitoring admin, dan ekspor laporan. Integrasi tersebut memberi bukti dan konteks yang lebih kuat dibanding pencatatan manual atau formulir umum.'),
    body('Hasil pemeriksaan aktual menunjukkan backend lulus 19 dari 19 pengujian, frontend lulus lint, dan build produksi berhasil. Dengan kondisi tersebut, produk layak didemonstrasikan sebagai working prototype pada TI EXPO/JTI 2026. Klaim operasional skala besar tetap menunggu uji perangkat lapangan, uji beban, konfigurasi production, optimasi bundle, dan penetapan kebijakan privasi foto.'),
    body('Melalui pameran, SMART ATTENDANCE diharapkan memperlihatkan bagaimana teknologi informasi dapat memperkuat disiplin, efisiensi administrasi, transparansi, dan pengambilan keputusan berbasis data di lingkungan kampus.'),
    h2('5.2 Rencana Pengembangan'),
    ...list([
      'Membangun Progressive Web App atau aplikasi mobile untuk kontrol perangkat yang lebih kuat dan dukungan deteksi mock location.',
      'Menambahkan liveness detection atau face verification dengan kajian privasi, persetujuan, dan akurasi yang memadai.',
      'Mengembangkan notifikasi jadwal, izin, dan status presensi.',
      'Menambahkan analitik kedisiplinan per periode serta integrasi sistem akademik.',
      'Menerapkan object storage privat, retensi foto otomatis, audit log, rate limit, dan observability production.',
      'Melakukan load testing, usability testing, dan evaluasi aksesibilitas pada kelompok pengguna nyata.',
    ], 'bullet-6'),

    h1('DAFTAR PUSTAKA'),
    sourceLine('1. World Wide Web Consortium. (2026). Geolocation. ', 'https://www.w3.org/TR/geolocation/'),
    sourceLine('2. MDN Web Docs. (2026). MediaDevices: getUserMedia() method. ', 'https://developer.mozilla.org/en-US/docs/Web/API/MediaDevices/getUserMedia'),
    sourceLine('3. OWASP Foundation. (2026). JSON Web Token Cheat Sheet for Java. ', 'https://cheatsheetseries.owasp.org/cheatsheets/JSON_Web_Token_for_Java_Cheat_Sheet.html'),
    sourceLine('4. React Team. (2026). React Documentation. ', 'https://react.dev/learn'),
    sourceLine('5. Prisma Data, Inc. (2026). Prisma ORM Documentation. ', 'https://www.prisma.io/docs/orm'),
    body('6. Sinnott, R. W. (1984). Virtues of the Haversine. Sky and Telescope, 68(2), 159.', { noIndent: true }),
    sourceLine('7. Saputra, T. dan Tim SMART ATTENDANCE. (2026). ABSENAPEL (commit 4ba0eaa, 10 September 2026). ', 'https://github.com/tegokkk/ABSENAPEL'),

    h1('LAMPIRAN'),
    h2('Lampiran 1. Surat Pernyataan Orisinalitas'),
    body('Kami yang bertanda tangan di bawah ini menyatakan bahwa proposal dan produk inovasi SMART ATTENDANCE merupakan hasil karya tim yang kami susun dan kembangkan dengan itikad baik. Setiap sumber teori, dokumentasi, atau referensi pihak lain telah dicantumkan pada daftar pustaka. Kami bersedia menerima konsekuensi sesuai ketentuan TI EXPO/JTI 2026 apabila pernyataan ini terbukti tidak benar.'),
    makeTable(['No.', 'Nama', 'NPM', 'Tanda Tangan'], [
      ['1', 'Tego Saputra', '24781059', '________________'],
      ['2', 'Putri Sari Rizkiyah', '24781082', '________________'],
      ['3', 'Desty Angelina', '24781038', '________________'],
      ['4', 'Az Zahra Juas Dinda Dinata', '24781066', '________________'],
      ['5', 'Nyken Sekar Ayuningtyas', '24781020', '________________'],
    ], [650, 3300, 1600, 2387]),
    caption('Tabel 9. Identitas dan tanda tangan tim'),
    new Paragraph({ alignment: AlignmentType.RIGHT, spacing: { before: 300 }, children: [tr('Bandar Lampung, 21 September 2026')] }),
    new Paragraph({ alignment: AlignmentType.RIGHT, spacing: { before: 800 }, children: [tr('Tego Saputra', { bold: true })] }),
    new Paragraph({ alignment: AlignmentType.RIGHT, children: [tr('24781059')] }),
    h2('Lampiran 2. Checklist Persiapan Pameran'),
    ...list([
      '[ ] Konfirmasi nama tim, identitas anggota, tanggal pengumpulan, dan ketentuan lomba.',
      '[ ] Siapkan akun demo admin dan mahasiswa tanpa memakai data pribadi produksi.',
      '[ ] Deploy melalui HTTPS dan uji izin kamera serta lokasi pada seluruh perangkat target.',
      '[ ] Verifikasi titik koordinat dan radius di lokasi booth/pameran.',
      '[ ] Jalankan simulasi minimal 30–50 sesi; catat waktu respons, kegagalan, dan pemulihan.',
      '[ ] Jalankan load test dengan target pengguna serentak yang realistis.',
      '[ ] Uji penolakan di luar radius, selfie tidak valid, jadwal tidak aktif, dan absensi ganda.',
      '[ ] Uji ekspor PDF/Excel dan siapkan data demonstrasi yang bersih.',
      '[ ] Siapkan hotspot, charger, power bank, perangkat cadangan, dan video demo.',
      '[ ] Ganti password default, gunakan JWT secret kuat, dan batasi endpoint admin.',
      '[ ] Tetapkan SOP persetujuan, retensi, akses, dan penghapusan foto selfie.',
      '[ ] Hapus seluruh data demonstrasi setelah kegiatan selesai.',
    ], 'bullet-7'),
    h2('Lampiran 3. Informasi Repositori'),
    body('Nama repositori: tegokkk/ABSENAPEL', { noIndent: true }),
    body('Branch yang diperiksa: main', { noIndent: true }),
    body('Commit acuan: 4ba0eaa27782193bc94f688c1262cf7b69dcb11f', { noIndent: true }),
    body('Tanggal commit: 10 September 2026', { noIndent: true }),
    sourceLine('Tautan repositori: ', 'https://github.com/tegokkk/ABSENAPEL'),
  ];

  const doc = new Document({
    creator: 'Tim SMART ATTENDANCE',
    title: 'Proposal TI EXPO 2026 – SMART ATTENDANCE',
    subject: 'Proposal inovasi web absensi apel digital',
    description: 'Proposal berdasarkan repositori tegokkk/ABSENAPEL',
    styles: {
      default: { document: { run: { font: 'Times New Roman', size: 24, color: navy }, paragraph: { spacing: { line: 360 } } } },
      paragraphStyles: [
        { id: 'Title', name: 'Title', basedOn: 'Normal', next: 'Normal', run: { font: 'Times New Roman', size: 40, bold: true }, paragraph: { alignment: AlignmentType.CENTER, spacing: { after: 180 } } },
        { id: 'Heading1', name: 'Heading 1', basedOn: 'Normal', next: 'Normal', quickFormat: true, run: { font: 'Times New Roman', size: 28, bold: true, color: tealDark }, paragraph: { alignment: AlignmentType.CENTER, spacing: { before: 120, after: 240 }, pageBreakBefore: true, keepNext: true, outlineLevel: 0 } },
        { id: 'Heading2', name: 'Heading 2', basedOn: 'Normal', next: 'Normal', quickFormat: true, run: { font: 'Times New Roman', size: 24, bold: true, color: navy }, paragraph: { spacing: { before: 220, after: 100 }, keepNext: true, outlineLevel: 1 } },
      ],
    },
    numbering: { config: numbering },
    sections: [
      {
        properties: { page: { size: { width: pageWidth, height: 16838 }, margin } },
        children: cover,
      },
      {
        properties: { type: SectionType.NEXT_PAGE, page: { size: { width: pageWidth, height: 16838 }, margin, pageNumbers: { start: 1, formatType: 'lowerRoman' } } },
        headers: { default: makeHeader() },
        footers: { default: makeFooter() },
        children: prelim,
      },
      {
        properties: { type: SectionType.NEXT_PAGE, page: { size: { width: pageWidth, height: 16838 }, margin, pageNumbers: { start: 1, formatType: 'decimal' } } },
        headers: { default: makeHeader() },
        footers: { default: makeFooter() },
        children: mainContent,
      },
    ],
  });

  fs.mkdirSync(path.dirname(output), { recursive: true });
  fs.writeFileSync(output, await Packer.toBuffer(doc));
  console.log(output);
}

main().catch((error) => {
  console.error(error);
  process.exit(1);
});
