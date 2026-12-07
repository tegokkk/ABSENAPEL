import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import '../app/config.dart';
import '../core/api_client.dart';
import '../core/exceptions.dart';
import '../models/attendance_model.dart';
import '../models/jadwal_model.dart';
import '../models/lokasi_model.dart';

enum AttendanceStep { location, selfie, confirmation }

class AttendanceProvider with ChangeNotifier {
  AttendanceStep _currentStep = AttendanceStep.location;
  
  // Schedule & Location target
  JadwalModel? _targetJadwal;
  LokasiModel? _targetLocation;

  // Step 1: GPS State
  bool _isGettingLocation = false;
  Position? _currentPosition;
  double? _estimatedDistanceMeters;
  bool _isWithinRadius = false;
  String? _locationError;
  bool _isGpsPermissionDeniedForever = false;

  // Step 2: Selfie State
  File? _selfieFile;
  String? _selfieBase64DataUrl;
  bool _isCapturingSelfie = false;
  String? _selfieError;

  // Step 3: Submission State
  bool _isSubmitting = false;
  String? _submitError;
  AttendanceModel? _submissionReceipt;

  // Getters
  AttendanceStep get currentStep => _currentStep;
  JadwalModel? get targetJadwal => _targetJadwal;
  LokasiModel? get targetLocation => _targetLocation;

  bool get isGettingLocation => _isGettingLocation;
  Position? get currentPosition => _currentPosition;
  double? get estimatedDistanceMeters => _estimatedDistanceMeters;
  bool get isWithinRadius => _isWithinRadius;
  String? get locationError => _locationError;
  bool get isGpsPermissionDeniedForever => _isGpsPermissionDeniedForever;

  File? get selfieFile => _selfieFile;
  String? get selfieBase64DataUrl => _selfieBase64DataUrl;
  bool get isCapturingSelfie => _isCapturingSelfie;
  String? get selfieError => _selfieError;

  bool get isSubmitting => _isSubmitting;
  String? get submitError => _submitError;
  AttendanceModel? get submissionReceipt => _submissionReceipt;

  /// Initialize flow with target schedule and target location
  void initFlow(JadwalModel jadwal, LokasiModel location) {
    _currentStep = AttendanceStep.location;
    _targetJadwal = jadwal;
    _targetLocation = location;
    _currentPosition = null;
    _estimatedDistanceMeters = null;
    _isWithinRadius = false;
    _locationError = null;
    _isGpsPermissionDeniedForever = false;
    _selfieFile = null;
    _selfieBase64DataUrl = null;
    _selfieError = null;
    _isSubmitting = false;
    _submitError = null;
    _submissionReceipt = null;
    notifyListeners();

    // Auto-fetch location on start
    refreshLocation();
  }

  void goToStep(AttendanceStep step) {
    _currentStep = step;
    notifyListeners();
  }

  // ==========================================
  // STEP 1: GPS ACQUISITION & DISTANCE
  // ==========================================

  Future<void> refreshLocation() async {
    _isGettingLocation = true;
    _locationError = null;
    _isGpsPermissionDeniedForever = false;
    notifyListeners();

    try {
      // 1. Check if location service is enabled
      final isServiceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!isServiceEnabled) {
        throw GpsException('Layanan GPS perangkat nonaktif. Mohon aktifkan GPS di pengaturan perangkat Anda.');
      }

      // 2. Check and request permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.denied) {
          throw GpsException('Izin akses lokasi ditolak. Izin diperlukan untuk memvalidasi lokasi kehadiran Anda.');
        }
      }

      if (permission == LocationPermission.deniedForever) {
        _isGpsPermissionDeniedForever = true;
        throw GpsException(
          'Izin lokasi ditolak permanen. Buka pengaturan aplikasi untuk memberikan izin lokasi secara manual.',
        );
      }

      // 3. Get position
      final position = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 15),
        ),
      );

      _currentPosition = position;

      // Check accuracy (Backend requires <= 100 meters)
      if (position.accuracy > AppConfig.maxGpsAccuracyMeters) {
        _locationError =
            'Akurasi GPS kurang baik (±${position.accuracy.toStringAsFixed(1)} m > 100 m). Silakan berada di ruang terbuka dan perbarui lokasi.';
      } else {
        _locationError = null;
      }

      // Calculate distance to active location
      if (_targetLocation != null && _targetLocation!.latitude != 0.0) {
        final dist = _calculateDistance(
          position.latitude,
          position.longitude,
          _targetLocation!.latitude,
          _targetLocation!.longitude,
        );
        _estimatedDistanceMeters = dist;
        _isWithinRadius = dist <= _targetLocation!.radiusMeter;
      }

      _isGettingLocation = false;
      notifyListeners();
    } on GpsException catch (e) {
      _locationError = e.message;
      _isGettingLocation = false;
      notifyListeners();
    } catch (e) {
      _locationError = 'Gagal mendeteksi lokasi: ${e.toString()}';
      _isGettingLocation = false;
      notifyListeners();
    }
  }

  /// Open Android App Settings if permission is permanently denied
  Future<void> openAppSettings() async {
    await Geolocator.openAppSettings();
  }

  /// Open Location Settings if GPS is disabled
  Future<void> openLocationSettings() async {
    await Geolocator.openLocationSettings();
  }

  /// Haversine distance formula in meters
  double _calculateDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadius = 6371000; // meters
    final dLat = (lat2 - lat1) * (math.pi / 180.0);
    final dLon = (lon2 - lon1) * (math.pi / 180.0);

    final a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(lat1 * (math.pi / 180.0)) *
            math.cos(lat2 * (math.pi / 180.0)) *
            math.sin(dLon / 2) *
            math.sin(dLon / 2);
    final c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadius * c;
  }

  // ==========================================
  // STEP 2: SELFIE CAMERA
  // ==========================================

  Future<void> takeSelfie() async {
    _isCapturingSelfie = true;
    _selfieError = null;
    notifyListeners();

    try {
      final picker = ImagePicker();
      final photo = await picker.pickImage(
        source: ImageSource.camera,
        preferredCameraDevice: CameraDevice.front,
        maxWidth: 1080,
        maxHeight: 1440,
        imageQuality: 80, // Compresses to ensure payload stays well below 3 MiB
      );

      if (photo == null) {
        // User cancelled camera
        _isCapturingSelfie = false;
        notifyListeners();
        return;
      }

      final file = File(photo.path);
      final bytes = await file.readAsBytes();

      if (bytes.lengthInBytes > AppConfig.maxPhotoBytes) {
        throw ApiException('Ukuran foto melebihi batas 3 MiB. Silakan ambil foto kembali.');
      }

      final base64String = base64Encode(bytes);
      _selfieFile = file;
      _selfieBase64DataUrl = 'data:image/jpeg;base64,$base64String';

      _isCapturingSelfie = false;
      notifyListeners();
    } catch (e) {
      _selfieError = 'Gagal mengambil foto: ${e.toString()}';
      _isCapturingSelfie = false;
      notifyListeners();
    }
  }

  void resetSelfie() {
    _selfieFile = null;
    _selfieBase64DataUrl = null;
    _selfieError = null;
    notifyListeners();
  }

  // ==========================================
  // STEP 3: SUBMIT ATTENDANCE
  // ==========================================

  Future<bool> submitAttendance() async {
    if (_currentPosition == null) {
      _submitError = 'Koordinat lokasi belum tersedia. Silakan periksa lokasi terlebih dahulu.';
      notifyListeners();
      return false;
    }

    if (_selfieBase64DataUrl == null || _selfieBase64DataUrl!.isEmpty) {
      _submitError = 'Foto selfie wajib disertakan. Silakan ambil foto selfie Anda.';
      notifyListeners();
      return false;
    }

    _isSubmitting = true;
    _submitError = null;
    notifyListeners();

    final payload = {
      'latitude': _currentPosition!.latitude,
      'longitude': _currentPosition!.longitude,
      'accuracy': _currentPosition!.accuracy,
      'gps_timestamp': _currentPosition!.timestamp.millisecondsSinceEpoch,
      'foto_selfie': _selfieBase64DataUrl,
      'platform': 'Android',
      'browser': 'Smart Attendance Mobile Flutter',
      'device_info': 'Flutter Android Device',
      'alamat_lokasi': _targetLocation?.namaLokasi ?? 'Titik Apel',
    };

    try {
      final res = await ApiClient.post('/api/attendance/apel', body: payload);

      if (res != null && res['success'] == true) {
        // Build receipt model
        _submissionReceipt = AttendanceModel.fromJson(res);
        _isSubmitting = false;
        notifyListeners();
        return true;
      } else {
        final msg = res?['message'] ?? 'Gagal memproses absensi.';
        throw ApiException(msg);
      }
    } on TimeoutException {
      // PRD 5.4 & T14: If timeout occurs after submission, verify against attendance history
      // before declaring failure or prompting retry to prevent false duplicate errors.
      try {
        final checkRes = await ApiClient.get('/api/attendance');
        if (checkRes is List && _targetJadwal != null) {
          final matched = checkRes.firstWhere(
            (r) => r['jadwalId'] == _targetJadwal!.id,
            orElse: () => null,
          );
          if (matched != null) {
            _submissionReceipt = AttendanceModel.fromJson(matched);
            _isSubmitting = false;
            notifyListeners();
            return true;
          }
        }
      } catch (_) {}

      _submitError = 'Koneksi terputus saat menunggu konfirmasi server. Periksa menu Riwayat untuk mengecek status absensi Anda.';
      _isSubmitting = false;
      notifyListeners();
      return false;
    } on ApiException catch (e) {
      // Check for detailed out-of-radius message
      if (e.details is Map && e.details['distance'] != null && e.details['allowedRadius'] != null) {
        _submitError =
            'Anda berada di luar area apel (${e.details['distance']} meter). Radius yang diperbolehkan adalah ${e.details['allowedRadius']} meter.';
      } else {
        _submitError = e.message;
      }
      _isSubmitting = false;
      notifyListeners();
      return false;
    } on AppException catch (e) {
      _submitError = e.message;
      _isSubmitting = false;
      notifyListeners();
      return false;
    } catch (e) {
      _submitError = 'Gagal mengirim absensi: ${e.toString()}';
      _isSubmitting = false;
      notifyListeners();
      return false;
    }
  }
}
