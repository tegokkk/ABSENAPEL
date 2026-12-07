class JadwalModel {
  final int id;
  final String namaKegiatan;
  final DateTime waktuMulai;
  final DateTime? batasTerlambat;
  final DateTime waktuSelesai;
  final String? deskripsi;
  final bool isActive;

  JadwalModel({
    required this.id,
    required this.namaKegiatan,
    required this.waktuMulai,
    this.batasTerlambat,
    required this.waktuSelesai,
    this.deskripsi,
    required this.isActive,
  });

  bool isCurrentlyActive([DateTime? now]) {
    final current = now ?? DateTime.now();
    return isActive &&
        (current.isAfter(waktuMulai) || current.isAtSameMomentAs(waktuMulai)) &&
        (current.isBefore(waktuSelesai) || current.isAtSameMomentAs(waktuSelesai));
  }

  bool isUpcoming([DateTime? now]) {
    final current = now ?? DateTime.now();
    return current.isBefore(waktuMulai);
  }

  bool isPast([DateTime? now]) {
    final current = now ?? DateTime.now();
    return current.isAfter(waktuSelesai);
  }

  bool isLate([DateTime? now]) {
    final current = now ?? DateTime.now();
    final lateLimit = batasTerlambat ?? waktuMulai;
    return current.isAfter(lateLimit);
  }

  factory JadwalModel.fromJson(Map<String, dynamic> json) {
    return JadwalModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      namaKegiatan: json['nama_kegiatan']?.toString() ?? 'Apel',
      waktuMulai: DateTime.tryParse(json['waktu_mulai']?.toString() ?? '') ?? DateTime.now(),
      batasTerlambat: json['batas_terlambat'] != null
          ? DateTime.tryParse(json['batas_terlambat'].toString())
          : null,
      waktuSelesai: DateTime.tryParse(json['waktu_selesai']?.toString() ?? '') ??
          DateTime.now().add(const Duration(hours: 1)),
      deskripsi: json['deskripsi']?.toString(),
      isActive: json['is_active'] == true || json['is_active'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_kegiatan': namaKegiatan,
      'waktu_mulai': waktuMulai.toIso8601String(),
      'batas_terlambat': batasTerlambat?.toIso8601String(),
      'waktu_selesai': waktuSelesai.toIso8601String(),
      'deskripsi': deskripsi,
      'is_active': isActive,
    };
  }
}

