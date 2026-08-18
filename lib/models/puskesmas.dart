class Puskesmas {
  final dynamic id;
  final String namaPuskesmas;
  final double latitude;
  final double longitude;
  final String? foto;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final double? distanceInKm;

  Puskesmas({
    this.id,
    required this.namaPuskesmas,
    required this.latitude,
    required this.longitude,
    this.foto,
    this.createdAt,
    this.updatedAt,
    this.distanceInKm,
  });

  factory Puskesmas.fromJson(Map<String, dynamic> json) {
    return Puskesmas(
      id: json['id'],
      namaPuskesmas: json['nama_puskesmas']?.toString() ?? '',
      latitude: (json['latitude'] is num)
          ? (json['latitude'] as num).toDouble()
          : double.tryParse(json['latitude']?.toString() ?? '0') ?? 0.0,
      longitude: (json['longitude'] is num)
          ? (json['longitude'] as num).toDouble()
          : double.tryParse(json['longitude']?.toString() ?? '0') ?? 0.0,
      foto: json['foto']?.toString(),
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
      'nama_puskesmas': namaPuskesmas,
      'latitude': latitude,
      'longitude': longitude,
      if (foto != null) 'foto': foto,
    };
    if (createdAt != null) {
      data['created_at'] = createdAt!.toIso8601String();
    }
    if (updatedAt != null) {
      data['updated_at'] = updatedAt!.toIso8601String();
    }
    return data;
  }

  Puskesmas copyWith({
    dynamic id,
    String? namaPuskesmas,
    double? latitude,
    double? longitude,
    String? foto,
    DateTime? createdAt,
    DateTime? updatedAt,
    double? distanceInKm,
  }) {
    return Puskesmas(
      id: id ?? this.id,
      namaPuskesmas: namaPuskesmas ?? this.namaPuskesmas,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      foto: foto ?? this.foto,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      distanceInKm: distanceInKm ?? this.distanceInKm,
    );
  }
}
