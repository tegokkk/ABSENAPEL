import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/date_utils.dart';
import '../core/exceptions.dart';
import '../models/attendance_model.dart';
import '../models/jadwal_model.dart';
import '../models/lokasi_model.dart';

class HomeProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;

  List<JadwalModel> _allSchedules = [];
  JadwalModel? _activeJadwal;
  JadwalModel? _nextJadwal;
  LokasiModel? _activeLocation;
  AttendanceModel? _todayAttendance;
  List<AttendanceModel> _recentAttendances = [];

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  List<JadwalModel> get allSchedules => _allSchedules;
  JadwalModel? get activeJadwal => _activeJadwal;
  JadwalModel? get nextJadwal => _nextJadwal;
  LokasiModel? get activeLocation => _activeLocation;
  AttendanceModel? get todayAttendance => _todayAttendance;
  List<AttendanceModel> get recentAttendances => _recentAttendances;
  AttendanceModel? get recentAttendance =>
      _recentAttendances.isNotEmpty ? _recentAttendances.first : null;

  bool get hasActiveJadwal => _activeJadwal != null;
  bool get hasAttendedActiveJadwal => _todayAttendance != null;

  /// Load all data for Home screen
  Future<void> loadHomeData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Fetch schedules
      final schedulesRes = await ApiClient.get('/api/jadwal');
      if (schedulesRes is List) {
        _allSchedules = schedulesRes.map((item) => JadwalModel.fromJson(item)).toList();
      }

      // 2. Fetch locations
      final locationsRes = await ApiClient.get('/api/lokasi');
      if (locationsRes is List) {
        final locations = locationsRes.map((item) => LokasiModel.fromJson(item)).toList();
        _activeLocation = locations.firstWhere(
          (loc) => loc.isActive,
          orElse: () => locations.isNotEmpty ? locations.first : LokasiModel(
            id: 0,
            namaLokasi: 'Lokasi Belum Ditentukan',
            latitude: 0,
            longitude: 0,
            radiusMeter: 100,
            isActive: false,
            isDefault: false,
          ),
        );
      }

      // 3. Fetch user's attendance records
      final attendanceRes = await ApiClient.get('/api/attendance');
      if (attendanceRes is List) {
        _recentAttendances = attendanceRes.map((item) => AttendanceModel.fromJson(item)).toList();
      }

      // Determine active and next schedule
      _determineSchedulesAndStatus();

      _isLoading = false;
      notifyListeners();
    } on AppException catch (e) {
      _errorMessage = e.message;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Gagal memuat data beranda: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  void _determineSchedulesAndStatus() {
    final now = DateTime.now();

    // 1. Find currently active schedule
    _activeJadwal = null;
    for (final schedule in _allSchedules) {
      if (schedule.isCurrentlyActive(now)) {
        _activeJadwal = schedule;
        break;
      }
    }

    // 2. Find upcoming schedule if no active schedule, or next after active
    final upcomingList = _allSchedules.where((s) => s.isUpcoming(now)).toList();
    if (upcomingList.isNotEmpty) {
      upcomingList.sort((a, b) => a.waktuMulai.compareTo(b.waktuMulai));
      _nextJadwal = upcomingList.first;
    } else {
      _nextJadwal = null;
    }

    // 3. Check if user already attended today or for the active schedule
    _todayAttendance = null;
    if (_activeJadwal != null) {
      // Check attendance specific to this active schedule
      for (final att in _recentAttendances) {
        if (att.jadwalId == _activeJadwal!.id) {
          _todayAttendance = att;
          break;
        }
      }
    } else {
      // Check any attendance today (WIB)
      for (final att in _recentAttendances) {
        if (DateUtilsWib.isTodayWib(att.jamAbsen)) {
          _todayAttendance = att;
          break;
        }
      }
    }
  }

  /// Called after successful attendance submission
  void onAttendanceSubmitted(AttendanceModel record) {
    _todayAttendance = record;
    _recentAttendances.insert(0, record);
    notifyListeners();
  }
}

