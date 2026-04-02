class User {
  final int id;
  final String name;
  final String email;
  final bool isAdmin;
  final UserDetail? userDetail;

  User({
    required this.id,
    required this.name,
    required this.email,
    required this.isAdmin,
    this.userDetail,
  });

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      isAdmin: json['is_admin'] == 1 || json['is_admin'] == true,
      userDetail: json['user_detail'] != null 
        ? UserDetail.fromJson(json['user_detail']) 
        : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'is_admin': isAdmin ? 1 : 0,
      'user_detail': userDetail?.toJson(),
    };
  }
}

class UserDetail {
  final int id;
  final int userId;
  final int? kontak;
  final String? alamat;
  final DateTime? tglAktif;
  final String? gambar;

  UserDetail({
    required this.id,
    required this.userId,
    this.kontak,
    this.alamat,
    this.tglAktif,
    this.gambar,
  });

  factory UserDetail.fromJson(Map<String, dynamic> json) {
    return UserDetail(
      id: json['id'],
      userId: json['user_id'],
      kontak: json['kontak'],
      alamat: json['alamat'],
      tglAktif: json['tgl_aktif'] != null 
        ? DateTime.parse(json['tgl_aktif']) 
        : null,
      gambar: json['gambar'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'user_id': userId,
      'kontak': kontak,
      'alamat': alamat,
      'tgl_aktif': tglAktif?.toIso8601String(),
      'gambar': gambar,
    };
  }
}