require('dotenv').config();
const { PrismaClient } = require('@prisma/client');
const bcrypt = require('bcryptjs');
const prisma = new PrismaClient();

async function main() {
  const admins = await prisma.user.findMany({ where: { role: 'ADMIN' } });

  if (!admins.length) {
    console.log('Tidak ada user ADMIN di database!');
    return;
  }

  const candidates = [
    'admin', 'Admin', 'ADMIN', 'admin123', 'Admin123',
    'password', '123456', '12345678',
    'APEL123', 'apel123',
    'TIMDIS1', 'TIMDIS2',
    'polinela', 'Polinela',
    'smartattendance', 'smart123',
    'admin@123', 'absen123',
    'tegosaputra', 'tego', 'Tego',
  ];

  for (const admin of admins) {
    console.log('');
    console.log('=========================================');
    console.log('Username :', admin.username);
    console.log('Nama     :', admin.name);
    console.log('Role     :', admin.role);
    console.log('-----------------------------------------');
    let found = false;
    for (const pw of candidates) {
      const match = await bcrypt.compare(pw, admin.password);
      if (match) {
        console.log('PASSWORD DITEMUKAN: "' + pw + '"');
        found = true;
      }
    }
    if (!found) {
      console.log('Password tidak ada di daftar kandidat.');
      console.log('Jalankan reset: node reset-admin.js');
    }
    console.log('=========================================');
  }
}

main().catch(console.error).finally(() => prisma.$disconnect());
