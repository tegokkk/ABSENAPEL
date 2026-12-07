class IzinModel {
  final int id;
  final int userId;
  final DateTime tanggalAwal;
  final DateTime tanggalAkhir;
  final String jenisIzin; // 'SAKIT', 'IZIN', 'CUTI'
  final String keterangan;
  final String? lampiranUrl;
  final String status; // 'PENDING', 'APPROVED', 'REJECTED'
  final int? approvedBy;
  final DateTime createdAt;

  IzinModel({
    required this.id,
    required this.userId,
    required this.tanggalAwal,
    required this.tanggalAkhir,
    required this.jenisIzin,
    required this.keterangan,
    this.lampiranUrl,
    required this.status,
    this.approvedBy,
    required this.createdAt,
  });

  bool get isPending => status.toUpperCase() == 'PENDING';
  bool get isApproved => status.toUpperCase() == 'APPROVED';
  bool get isRejected => status.toUpperCase() == 'REJECTED';

  factory IzinModel.fromJson(Map<String, dynamic> json) {
    return IzinModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      userId: json['userId'] is int ? json['userId'] : int.tryParse(json['userId'].toString()) ?? 0,
      tanggalAwal: DateTime.tryParse(json['tanggal_awal']?.toString() ?? '') ?? DateTime.now(),
      tanggalAkhir: DateTime.tryParse(json['tanggal_akhir']?.toString() ?? '') ?? DateTime.now(),
      jenisIzin: json['jenis_izin']?.toString() ?? 'IZIN',
      keterangan: json['keterangan']?.toString() ?? '',
      lampiranUrl: json['lampiran_url']?.toString(),
      status: json['status']?.toString() ?? 'PENDING',
      approvedBy: json['approved_by'] != null ? int.tryParse(json['approved_by'].toString()) : null,
      createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '') ?? DateTime.now(),
    );
  }
}

