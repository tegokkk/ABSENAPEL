import 'jadwal_model.dart';
import 'user_model.dart';

class AttendanceModel {
  final int idAbsensi;
  final int userId;
  final int? jadwalId;
  final DateTime tanggal;
  final DateTime jamAbsen;
  final String status; // 'HADIR', 'TERLAMBAT', 'PENDING'
  final double latitude;
  final double longitude;
  final String? alamatLokasi;
  final String? fotoSelfie;
  final double? accuracy;
  final double? gpsTimestamp;
  final double? jarakDariTitik;
  final String? namaLokasiAktif;
  final DateTime? createdAt;
  final UserModel? user;
  final JadwalModel? jadwal;

  AttendanceModel({
    required this.idAbsensi,
    required this.userId,
    this.jadwalId,
    required this.tanggal,
    required this.jamAbsen,
    required this.status,
    required this.latitude,
    required this.longitude,
    this.alamatLokasi,
    this.fotoSelfie,
    this.accuracy,
    this.gpsTimestamp,
    this.jarakDariTitik,
    this.namaLokasiAktif,
    this.createdAt,
    this.user,
    this.jadwal,
  });

  bool get isHadir => status.toUpperCase() == 'HADIR';
  bool get isTerlambat => status.toUpperCase() == 'TERLAMBAT';

  AttendanceModel copyWith({
    int? idAbsensi,
    int? userId,
    int? jadwalId,
    DateTime? tanggal,
    DateTime? jamAbsen,
    String? status,
    double? latitude,
    double? longitude,
    String? alamatLokasi,
    String? fotoSelfie,
    double? accuracy,
    double? gpsTimestamp,
    double? jarakDariTitik,
    String? namaLokasiAktif,
    DateTime? createdAt,
    UserModel? user,
    JadwalModel? jadwal,
  }) {
    return AttendanceModel(
      idAbsensi: idAbsensi ?? this.idAbsensi,
      userId: userId ?? this.userId,
      jadwalId: jadwalId ?? this.jadwalId,
      tanggal: tanggal ?? this.tanggal,
      jamAbsen: jamAbsen ?? this.jamAbsen,
      status: status ?? this.status,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      alamatLokasi: alamatLokasi ?? this.alamatLokasi,
      fotoSelfie: fotoSelfie ?? this.fotoSelfie,
      accuracy: accuracy ?? this.accuracy,
      gpsTimestamp: gpsTimestamp ?? this.gpsTimestamp,
      jarakDariTitik: jarakDariTitik ?? this.jarakDariTitik,
      namaLokasiAktif: namaLokasiAktif ?? this.namaLokasiAktif,
      createdAt: createdAt ?? this.createdAt,
      user: user ?? this.user,
      jadwal: jadwal ?? this.jadwal,
    );
  }

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      idAbsensi: json['id_absensi'] is int
          ? json['id_absensi']
          : int.tryParse(json['id_absensi']?.toString() ?? json['id']?.toString() ?? '0') ?? 0,
      userId: json['userId'] is int
          ? json['userId']
          : int.tryParse(json['userId']?.toString() ?? '0') ?? 0,
      jadwalId: json['jadwalId'] != null ? int.tryParse(json['jadwalId'].toString()) : null,
      tanggal: DateTime.tryParse(json['tanggal']?.toString() ?? '') ?? DateTime.now(),
      jamAbsen: DateTime.tryParse(json['jam_absen']?.toString() ?? '') ?? DateTime.now(),
      status: json['status']?.toString() ?? 'HADIR',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      alamatLokasi: json['alamat_lokasi']?.toString(),
      fotoSelfie: json['foto_selfie']?.toString(),
      accuracy: (json['accuracy'] as num?)?.toDouble(),
      gpsTimestamp: (json['gps_timestamp'] as num?)?.toDouble(),
      jarakDariTitik: (json['jarak_dari_titik'] as num?)?.toDouble() ??
          (json['distance'] as num?)?.toDouble(),
      namaLokasiAktif: json['nama_lokasi_aktif']?.toString(),
      createdAt: json['created_at'] != null ? DateTime.tryParse(json['created_at'].toString()) : null,
      user: json['user'] != null && json['user'] is Map<String, dynamic>
          ? UserModel.fromJson(json['user'])
          : null,
      jadwal: json['jadwal'] != null && json['jadwal'] is Map<String, dynamic>
          ? JadwalModel.fromJson(json['jadwal'])
          : null,
    );
  }
}

