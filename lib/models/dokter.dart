import 'jadwal_dokter.dart';
import 'pengguna.dart';
import 'puskesmas.dart';
import 'spesialisasi_dokter.dart';

class Dokter {
  final dynamic id;
  final String namaDokter;
  final dynamic idSpesialisasi;
  final dynamic idPuskesmas;
  final dynamic idJadwal;
  final dynamic idPengguna;
  final String? fotoDirect;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  final SpesialisasiDokter? spesialisasi;
  final Puskesmas? puskesmas;
  final JadwalDokter? jadwal;
  final Pengguna? pengguna;

  Dokter({
    this.id,
    required this.namaDokter,
    required this.idSpesialisasi,
    required this.idPuskesmas,
    required this.idJadwal,
    this.idPengguna,
    this.fotoDirect,
    this.createdAt,
    this.updatedAt,
    this.spesialisasi,
    this.puskesmas,
    this.jadwal,
    this.pengguna,
  });

  String? get fotoProfil =>
      (fotoDirect != null && fotoDirect!.isNotEmpty) ? fotoDirect : pengguna?.fotoProfil;

  factory Dokter.fromJson(Map<String, dynamic> json) {
    Map<String, dynamic>? penggunaMap;
    if (json['pengguna'] != null && json['pengguna'] is Map<String, dynamic>) {
      penggunaMap = json['pengguna'] as Map<String, dynamic>;
    } else if (json['pengguna!id_pengguna'] != null &&
        json['pengguna!id_pengguna'] is Map<String, dynamic>) {
      penggunaMap = json['pengguna!id_pengguna'] as Map<String, dynamic>;
    }

    return Dokter(
      id: json['id'],
      namaDokter: json['nama_dokter']?.toString() ?? json['nama']?.toString() ?? '',
      idSpesialisasi: json['id_spesialisasi'],
      idPuskesmas: json['id_puskesmas'],
      idJadwal: json['id_jadwal'],
      idPengguna: json['id_pengguna'],
      fotoDirect: json['foto_profil']?.toString() ?? json['foto']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
      spesialisasi: json['spesialisasi_dokter'] != null && json['spesialisasi_dokter'] is Map<String, dynamic>
          ? SpesialisasiDokter.fromJson(json['spesialisasi_dokter'] as Map<String, dynamic>)
          : null,
      puskesmas: json['puskesmas'] != null && json['puskesmas'] is Map<String, dynamic>
          ? Puskesmas.fromJson(json['puskesmas'] as Map<String, dynamic>)
          : null,
      jadwal: json['jadwal_dokter'] != null && json['jadwal_dokter'] is Map<String, dynamic>
          ? JadwalDokter.fromJson(json['jadwal_dokter'] as Map<String, dynamic>)
          : null,
      pengguna: penggunaMap != null ? Pengguna.fromJson(penggunaMap) : null,
    );
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = {
      if (id != null) 'id': id,
      'nama_dokter': namaDokter,
      'id_spesialisasi': idSpesialisasi,
      'id_puskesmas': idPuskesmas,
      'id_jadwal': idJadwal,
      if (idPengguna != null) 'id_pengguna': idPengguna,
    };
    if (createdAt != null) {
      data['created_at'] = createdAt!.toIso8601String();
    }
    if (updatedAt != null) {
      data['updated_at'] = updatedAt!.toIso8601String();
    }
    return data;
  }

  Dokter copyWith({
    dynamic id,
    String? namaDokter,
    dynamic idSpesialisasi,
    dynamic idPuskesmas,
    dynamic idJadwal,
    dynamic idPengguna,
    String? fotoDirect,
    DateTime? createdAt,
    DateTime? updatedAt,
    SpesialisasiDokter? spesialisasi,
    Puskesmas? puskesmas,
    JadwalDokter? jadwal,
    Pengguna? pengguna,
  }) {
    return Dokter(
      id: id ?? this.id,
      namaDokter: namaDokter ?? this.namaDokter,
      idSpesialisasi: idSpesialisasi ?? this.idSpesialisasi,
      idPuskesmas: idPuskesmas ?? this.idPuskesmas,
      idJadwal: idJadwal ?? this.idJadwal,
      idPengguna: idPengguna ?? this.idPengguna,
      fotoDirect: fotoDirect ?? this.fotoDirect,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      spesialisasi: spesialisasi ?? this.spesialisasi,
      puskesmas: puskesmas ?? this.puskesmas,
      jadwal: jadwal ?? this.jadwal,
      pengguna: pengguna ?? this.pengguna,
    );
  }
}
