import 'dokter.dart';

class Pengguna {
  final dynamic id;
  final String namaPengguna;
  final String email;
  final String? noHp;
  final String? password;
  final String? fotoProfil;
  final dynamic idDokter;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  final Dokter? dokter;

  Pengguna({
    this.id,
    required this.namaPengguna,
    required this.email,
    this.noHp,
    this.password,
    this.fotoProfil,
    this.idDokter,
    this.createdAt,
    this.updatedAt,
    this.dokter,
  });

  factory Pengguna.fromJson(Map<String, dynamic> json) {
    return Pengguna(
      id: json['id'],
      namaPengguna: json['nama_pengguna']?.toString() ?? json['nama']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      noHp: json['no_hp']?.toString(),
      password: json['password']?.toString(),
      fotoProfil: json['foto_profil']?.toString(),
      idDokter: json['id_dokter'],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
      dokter: json['dokter'] != null && json['dokter'] is Map<String, dynamic>
          ? Dokter.fromJson(json['dokter'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson({bool includePassword = false}) {
    final Map<String, dynamic> data = {
      if (id != null) 'id': id,
      'nama_pengguna': namaPengguna,
      'email': email,
      'no_hp': noHp,
      'foto_profil': fotoProfil,
      'id_dokter': idDokter,
    };
    if (includePassword && password != null) {
      data['password'] = password;
    }
    if (createdAt != null) {
      data['created_at'] = createdAt!.toIso8601String();
    }
    if (updatedAt != null) {
      data['updated_at'] = updatedAt!.toIso8601String();
    }
    return data;
  }

  Pengguna copyWith({
    dynamic id,
    String? namaPengguna,
    String? email,
    String? noHp,
    String? password,
    String? fotoProfil,
    dynamic idDokter,
    DateTime? createdAt,
    DateTime? updatedAt,
    Dokter? dokter,
  }) {
    return Pengguna(
      id: id ?? this.id,
      namaPengguna: namaPengguna ?? this.namaPengguna,
      email: email ?? this.email,
      noHp: noHp ?? this.noHp,
      password: password ?? this.password,
      fotoProfil: fotoProfil ?? this.fotoProfil,
      idDokter: idDokter ?? this.idDokter,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      dokter: dokter ?? this.dokter,
    );
  }
}
