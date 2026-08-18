class JadwalDokter {
  final dynamic id;
  final String jamMulai;
  final String jamSelesai;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  JadwalDokter({
    this.id,
    required this.jamMulai,
    required this.jamSelesai,
    this.createdAt,
    this.updatedAt,
  });

  factory JadwalDokter.fromJson(Map<String, dynamic> json) {
    return JadwalDokter(
      id: json['id'],
      jamMulai: json['jam_mulai']?.toString() ?? '',
      jamSelesai: json['jam_selesai']?.toString() ?? '',
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      if (id != null) 'id': id,
      'jam_mulai': jamMulai,
      'jam_selesai': jamSelesai,
    };
    if (createdAt != null) {
      data['created_at'] = createdAt!.toIso8601String();
    }
    if (updatedAt != null) {
      data['updated_at'] = updatedAt!.toIso8601String();
    }
    return data;
  }

  String get formattedJadwal => '$jamMulai - $jamSelesai';

  JadwalDokter copyWith({
    dynamic id,
    String? jamMulai,
    String? jamSelesai,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return JadwalDokter(
      id: id ?? this.id,
      jamMulai: jamMulai ?? this.jamMulai,
      jamSelesai: jamSelesai ?? this.jamSelesai,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
