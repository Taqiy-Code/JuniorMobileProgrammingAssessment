import 'pengguna.dart';

class RiwayatKunjungan {
  final dynamic id;
  final dynamic idPengguna;
  final String tanggal;
  final String jamMulai;
  final String jamSelesai;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  final Pengguna? pengguna;

  RiwayatKunjungan({
    this.id,
    required this.idPengguna,
    required this.tanggal,
    required this.jamMulai,
    required this.jamSelesai,
    this.status = 'Terjadwal',
    this.createdAt,
    this.updatedAt,
    this.pengguna,
  });

  factory RiwayatKunjungan.fromJson(Map<String, dynamic> json) {
    return RiwayatKunjungan(
      id: json['id'],
      idPengguna: json['id_pengguna'],
      tanggal: json['tanggal']?.toString() ?? '',
      jamMulai: json['jam_mulai']?.toString() ?? '',
      jamSelesai: json['jam_selesai']?.toString() ?? '',
      status: json['status']?.toString() ?? 'Terjadwal',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
      pengguna: json['pengguna'] != null && json['pengguna'] is Map<String, dynamic>
          ? Pengguna.fromJson(json['pengguna'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      if (id != null) 'id': id,
      'id_pengguna': idPengguna,
      'tanggal': tanggal,
      'jam_mulai': jamMulai,
      'jam_selesai': jamSelesai,
      'status': status,
    };
    if (createdAt != null) {
      data['created_at'] = createdAt!.toIso8601String();
    }
    if (updatedAt != null) {
      data['updated_at'] = updatedAt!.toIso8601String();
    }
    return data;
  }

  RiwayatKunjungan copyWith({
    dynamic id,
    dynamic idPengguna,
    String? tanggal,
    String? jamMulai,
    String? jamSelesai,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    Pengguna? pengguna,
  }) {
    return RiwayatKunjungan(
      id: id ?? this.id,
      idPengguna: idPengguna ?? this.idPengguna,
      tanggal: tanggal ?? this.tanggal,
      jamMulai: jamMulai ?? this.jamMulai,
      jamSelesai: jamSelesai ?? this.jamSelesai,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      pengguna: pengguna ?? this.pengguna,
    );
  }
}

