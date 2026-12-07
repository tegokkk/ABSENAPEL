import 'package:flutter/material.dart';
import '../core/api_client.dart';
import '../core/exceptions.dart';
import '../models/izin_model.dart';

class IzinProvider with ChangeNotifier {
  bool _isLoading = false;
  bool _isSubmitting = false;
  String? _errorMessage;
  String? _submitError;
  List<IzinModel> _izinList = [];

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;
  String? get errorMessage => _errorMessage;
  String? get submitError => _submitError;
  List<IzinModel> get izinList => _izinList;

  Future<void> loadIzin() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final res = await ApiClient.get('/api/izin');
      if (res is List) {
        _izinList = res.map((item) => IzinModel.fromJson(item)).toList();
      }
      _isLoading = false;
      notifyListeners();
    } on AppException catch (e) {
      _errorMessage = e.message;
      _isLoading = false;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Gagal memuat daftar izin: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<bool> submitIzin({
    required DateTime tanggalAwal,
    required DateTime tanggalAkhir,
    required String jenisIzin,
    required String keterangan,
    String? lampiranUrl,
  }) async {
    // Client-side validations
    if (tanggalAkhir.isBefore(tanggalAwal)) {
      _submitError = 'Tanggal akhir izin tidak boleh sebelum tanggal awal.';
      notifyListeners();
      return false;
    }

    if (keterangan.trim().isEmpty) {
      _submitError = 'Keterangan izin wajib diisi.';
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _submitError = null;
    notifyListeners();

    try {
      final body = {
        'tanggal_awal': tanggalAwal.toIso8601String(),
        'tanggal_akhir': tanggalAkhir.toIso8601String(),
        'jenis_izin': jenisIzin.toUpperCase(),
        'keterangan': keterangan.trim(),
        'lampiran_url': lampiranUrl,
      };

      final res = await ApiClient.post('/api/izin', body: body);
      if (res != null && res['data'] != null) {
        final newIzin = IzinModel.fromJson(res['data']);
        _izinList.insert(0, newIzin);
      }

      _isSubmitting = false;
      notifyListeners();
      return true;
    } on AppException catch (e) {
      _submitError = e.message;
      _isSubmitting = false;
      notifyListeners();
      return false;
    } catch (e) {
      _submitError = 'Gagal mengajukan izin: $e';
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }

  void clearSubmitError() {
    _submitError = null;
    notifyListeners();
  }
}

