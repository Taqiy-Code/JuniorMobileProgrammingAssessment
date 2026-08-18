class SpesialisasiDokter {
  final dynamic id;
  final String namaSpesialisasi;
  final String? deskripsi;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  SpesialisasiDokter({
    this.id,
    required this.namaSpesialisasi,
    this.deskripsi,
    this.createdAt,
    this.updatedAt,
  });

  factory SpesialisasiDokter.fromJson(Map<String, dynamic> json) {
    return SpesialisasiDokter(
      id: json['id'],
      namaSpesialisasi: json['nama_spesialisasi']?.toString() ?? '',
      deskripsi: json['deskripsi']?.toString(),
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
      'nama_spesialisasi': namaSpesialisasi,
      'deskripsi': deskripsi,
    };
    if (createdAt != null) {
      data['created_at'] = createdAt!.toIso8601String();
    }
    if (updatedAt != null) {
      data['updated_at'] = updatedAt!.toIso8601String();
    }
    return data;
  }

  SpesialisasiDokter copyWith({
    dynamic id,
    String? namaSpesialisasi,
    String? deskripsi,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return SpesialisasiDokter(
      id: id ?? this.id,
      namaSpesialisasi: namaSpesialisasi ?? this.namaSpesialisasi,
      deskripsi: deskripsi ?? this.deskripsi,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
