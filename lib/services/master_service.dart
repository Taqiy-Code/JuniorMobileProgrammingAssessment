import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/models.dart';
import 'supabase_service.dart';

class MasterService {
  final SupabaseClient _supabase = SupabaseService.client;

  Future<List<SpesialisasiDokter>> getAllSpesialisasi() async {
    try {
      final response = await _supabase
          .from(SupabaseService.tableSpesialisasiDokter)
          .select()
          .order('nama_spesialisasi', ascending: true);

      return (response as List).map((item) => SpesialisasiDokter.fromJson(item)).toList();
    } catch (e) {
      throw Exception('Gagal memuat data spesialisasi dokter.');
    }
  }

  Future<List<JadwalDokter>> getAllJadwal() async {
    try {
      final response = await _supabase
          .from(SupabaseService.tableJadwalDokter)
          .select()
          .order('jam_mulai', ascending: true);

      return (response as List).map((item) => JadwalDokter.fromJson(item)).toList();
    } catch (e) {
      throw Exception('Gagal memuat data jadwal dokter.');
    }
  }
}

