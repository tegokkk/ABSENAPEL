import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/date_utils.dart';
import '../core/exceptions.dart';
import '../models/attendance_model.dart';
import '../models/izin_model.dart';

class HistoryProvider with ChangeNotifier {
  bool _isLoading = false;
  String? _errorMessage;

  List<AttendanceModel> _allRecords = [];
  List<IzinModel> _allIzin = [];

  // Filter: Month & Year (WIB)
  late int _selectedYear;
  late int _selectedMonth;

  HistoryProvider() {
    final nowWib = DateUtilsWib.toWib(DateTime.now());
    _selectedYear = nowWib.year;
    _selectedMonth = nowWib.month;
  }

  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get selectedYear => _selectedYear;
  int get selectedMonth => _selectedMonth;

  List<AttendanceModel> get filteredRecords {
    return _allRecords.where((record) {
      final dateWib = DateUtilsWib.toWib(record.jamAbsen);
      return dateWib.year == _selectedYear && dateWib.month == _selectedMonth;
    }).toList();
  }

  int get totalHadirCount {
    return filteredRecords.where((r) => r.isHadir).length;
  }

  int get totalTerlambatCount {
    return filteredRecords.where((r) => r.isTerlambat).length;
  }

  /// PRD FR-06 & 4.0: Jumlah pengajuan izin yang berstatus APPROVED dalam periode
  /// berdasarkan tanggal awal pengajuan. PENDING dan REJECTED tidak dihitung.
  int get totalApprovedIzinCount {
    return _allIzin.where((izin) {
      if (!izin.isApproved) return false;
      final startWib = DateUtilsWib.toWib(izin.tanggalAwal);
      return startWib.year == _selectedYear && startWib.month == _selectedMonth;
    }).length;
  }

  void setFilter(int year, int month) {
    _selectedYear = year;
    _selectedMonth = month;
    notifyListeners();
  }

  Future<void> loadHistory() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      // 1. Fetch attendance records
      final attRes = await ApiClient.get('/api/attendance');
      if (attRes is List) {
        _allRecords = attRes.map((item) => AttendanceModel.fromJson(item)).toList();
      }

      // 2. Fetch izin records to calculate approved izin count for the period
      final izinRes = await ApiClient.get('/api/izin');
      if (izinRes is List) {
        _allIzin = izinRes.map((item) => IzinModel.fromJson(item)).toList();
      }

      _isLoading = false;
      notifyListeners();
    } on AppException catch (e) {
      _errorMessage = e.message;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Gagal memuat riwayat: $e';
      _isLoading = false;
      notifyListeners();
    }
  }
}

