import 'package:flutter_test/flutter_test.dart';
import 'package:smart_attendance_mobile/core/date_utils.dart';
import 'package:smart_attendance_mobile/main.dart';
import 'package:smart_attendance_mobile/models/attendance_model.dart';
import 'package:smart_attendance_mobile/models/jadwal_model.dart';
import 'package:smart_attendance_mobile/models/lokasi_model.dart';
import 'package:smart_attendance_mobile/models/user_model.dart';

void main() {
  group('Smart Attendance Unit Tests', () {
    test('UserModel JSON parsing and role verification', () {
      final json = {
        'id': 421,
        'username': 'Abdur Rouf Hanafi',
        'role': 'MAHASISWA',
        'name': 'Abdur Rouf Hanafi',
        'npm': '24781001',
        'kelas': 'MI 4A',
      };

      final user = UserModel.fromJson(json);
      expect(user.id, 421);
      expect(user.username, 'Abdur Rouf Hanafi');
      expect(user.isMahasiswa, true);
      expect(user.isAdmin, false);
      expect(user.npm, '24781001');
      expect(user.kelas, 'MI 4A');
    });

    test('JadwalModel active schedule and late status calculations', () {
      final now = DateTime.now();
      final activeJadwal = JadwalModel(
        id: 1,
        namaKegiatan: 'Apel Pagi Mahasiswa',
        waktuMulai: now.subtract(const Duration(minutes: 15)),
        batasTerlambat: now.subtract(const Duration(minutes: 5)),
        waktuSelesai: now.add(const Duration(minutes: 30)),
        isActive: true,
      );

      expect(activeJadwal.isCurrentlyActive(now), true);
      expect(activeJadwal.isUpcoming(now), false);
      expect(activeJadwal.isPast(now), false);
      expect(activeJadwal.isLate(now), true);
    });

    test('LokasiModel JSON parsing and coordinates', () {
      final json = {
        'id': 1,
        'nama_lokasi': 'Lapangan GSG Polinela',
        'latitude': -5.3569503,
        'longitude': 105.2317229,
        'radius_meter': 100.0,
        'is_active': true,
        'is_default': true,
      };

      final loc = LokasiModel.fromJson(json);
      expect(loc.namaLokasi, 'Lapangan GSG Polinela');
      expect(loc.latitude, -5.3569503);
      expect(loc.longitude, 105.2317229);
      expect(loc.radiusMeter, 100.0);
      expect(loc.isActive, true);
    });

    test('AttendanceModel JSON parsing with nested user and jadwal', () {
      final json = {
        'id_absensi': 101,
        'userId': 421,
        'jadwalId': 1,
        'tanggal': '2026-11-10T07:15:00.000Z',
        'jam_absen': '2026-11-10T07:15:00.000Z',
        'status': 'HADIR',
        'latitude': -5.3569,
        'longitude': 105.2317,
        'accuracy': 12.5,
        'jarak_dari_titik': 25.0,
        'nama_lokasi_aktif': 'Lapangan GSG Polinela',
        'user': {
          'id': 421,
          'name': 'Abdur Rouf Hanafi',
          'npm': '24781001',
          'kelas': 'MI 4A',
          'role': 'MAHASISWA',
        },
        'jadwal': {
          'id': 1,
          'nama_kegiatan': 'Apel Pagi Mahasiswa',
          'waktu_mulai': '2026-11-10T07:00:00.000Z',
          'waktu_selesai': '2026-11-10T08:00:00.000Z',
          'is_active': true,
        },
      };

      final att = AttendanceModel.fromJson(json);
      expect(att.idAbsensi, 101);
      expect(att.isHadir, true);
      expect(att.isTerlambat, false);
      expect(att.jarakDariTitik, 25.0);
      expect(att.user?.name, 'Abdur Rouf Hanafi');
      expect(att.jadwal?.namaKegiatan, 'Apel Pagi Mahasiswa');
    });

    test('DateUtilsWib converts UTC to WIB accurately (UTC+7)', () {
      // 00:00 UTC is 07:00 WIB
      final utcTime = DateTime.utc(2026, 11, 10, 0, 0);
      final wib = DateUtilsWib.toWib(utcTime);

      expect(wib.hour, 7);
      expect(DateUtilsWib.formatTime(utcTime), '07:00 WIB');
    });
  });

  testWidgets('SmartAttendanceApp basic smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const SmartAttendanceApp());
    // Initial frame shows SplashScreen
    expect(find.text('SMART ATTENDANCE'), findsOneWidget);

    // Advance past the 800ms splash delay to allow navigation to login
    await tester.pump(const Duration(milliseconds: 900));
    await tester.pump();
  });
}
