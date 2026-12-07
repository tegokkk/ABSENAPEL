class LokasiModel {
  final int id;
  final String namaLokasi;
  final double latitude;
  final double longitude;
  final double radiusMeter;
  final bool isActive;
  final bool isDefault;

  LokasiModel({
    required this.id,
    required this.namaLokasi,
    required this.latitude,
    required this.longitude,
    required this.radiusMeter,
    required this.isActive,
    required this.isDefault,
  });

  factory LokasiModel.fromJson(Map<String, dynamic> json) {
    return LokasiModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      namaLokasi: json['nama_lokasi']?.toString() ?? 'Lokasi Apel',
      latitude: (json['latitude'] as num?)?.toDouble() ?? 0.0,
      longitude: (json['longitude'] as num?)?.toDouble() ?? 0.0,
      radiusMeter: (json['radius_meter'] as num?)?.toDouble() ?? 100.0,
      isActive: json['is_active'] == true || json['is_active'] == 1,
      isDefault: json['is_default'] == true || json['is_default'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nama_lokasi': namaLokasi,
      'latitude': latitude,
      'longitude': longitude,
      'radius_meter': radiusMeter,
      'is_active': isActive,
      'is_default': isDefault,
    };
  }
}

