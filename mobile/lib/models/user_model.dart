class UserModel {
  final int id;
  final String username;
  final String name;
  final String role;
  final String? npm;
  final String? kelas;
  final String? email;
  final String? noHp;
  final String? alamat;
  final String? profilePicture;

  UserModel({
    required this.id,
    required this.username,
    required this.name,
    required this.role,
    this.npm,
    this.kelas,
    this.email,
    this.noHp,
    this.alamat,
    this.profilePicture,
  });

  bool get isMahasiswa => role.toUpperCase() == 'MAHASISWA';
  bool get isAdmin => role.toUpperCase() == 'ADMIN';

  UserModel copyWith({
    int? id,
    String? username,
    String? name,
    String? role,
    String? npm,
    String? kelas,
    String? email,
    String? noHp,
    String? alamat,
    String? profilePicture,
    bool clearProfilePicture = false,
  }) {
    return UserModel(
      id: id ?? this.id,
      username: username ?? this.username,
      name: name ?? this.name,
      role: role ?? this.role,
      npm: npm ?? this.npm,
      kelas: kelas ?? this.kelas,
      email: email ?? this.email,
      noHp: noHp ?? this.noHp,
      alamat: alamat ?? this.alamat,
      profilePicture: clearProfilePicture ? null : (profilePicture ?? this.profilePicture),
    );
  }

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int ? json['id'] : int.tryParse(json['id'].toString()) ?? 0,
      username: json['username']?.toString() ?? '',
      name: json['name']?.toString() ?? json['username']?.toString() ?? 'Pengguna',
      role: json['role']?.toString() ?? 'MAHASISWA',
      npm: json['npm']?.toString(),
      kelas: json['kelas']?.toString(),
      email: json['email']?.toString(),
      noHp: json['no_hp']?.toString() ?? json['noHp']?.toString(),
      alamat: json['alamat']?.toString(),
      profilePicture: json['profile_picture']?.toString() ?? json['profilePicture']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'username': username,
      'name': name,
      'role': role,
      'npm': npm,
      'kelas': kelas,
      'email': email,
      'no_hp': noHp,
      'alamat': alamat,
      'profile_picture': profilePicture,
    };
  }
}
