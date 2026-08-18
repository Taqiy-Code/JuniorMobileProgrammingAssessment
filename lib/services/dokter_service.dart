import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/dokter.dart';
import 'supabase_service.dart';

class DokterService {
  final SupabaseClient _supabase = SupabaseService.client;

  Future<List<Dokter>> getAllDokter({
    String? query,
    dynamic idSpesialisasi,
    dynamic idPuskesmas,
  }) async {
    try {
      var request = _supabase
          .from(SupabaseService.tableDokter)
          .select('*, spesialisasi_dokter(*), puskesmas(*), jadwal_dokter(*), pengguna!id_pengguna(*)');

      if (idSpesialisasi != null) {
        request = request.eq('id_spesialisasi', idSpesialisasi);
      }

      if (idPuskesmas != null) {
        request = request.eq('id_puskesmas', idPuskesmas);
      }
    
      if (query != null && query.trim().isNotEmpty) {
        request = request.ilike('nama_dokter', '%${query.trim()}%');
      }

      final response = await request.order('nama_dokter', ascending: true);
      return (response as List).map((item) => Dokter.fromJson(item)).toList();
    } catch (e) {
      throw Exception('Gagal memuat daftar dokter. Silakan periksa koneksi internet Anda.');
    }
  }

  Future<Dokter?> getDokterById(dynamic id) async {
    try {
      final response = await _supabase
          .from(SupabaseService.tableDokter)
          .select('*, spesialisasi_dokter(*), puskesmas(*), jadwal_dokter(*), pengguna!id_pengguna(*)')
          .eq('id', id)
          .maybeSingle();

      if (response == null) return null;
      return Dokter.fromJson(response);
    } catch (e) {
      throw Exception('Gagal memuat informasi dokter.');
    }
  }

  Future<Dokter> createDokter(Dokter dokter) async {
    try {
      final response = await _supabase
          .from(SupabaseService.tableDokter)
          .insert(dokter.toJson())
          .select('*, spesialisasi_dokter(*), puskesmas(*), jadwal_dokter(*), pengguna!id_pengguna(*)')
          .single();

      return Dokter.fromJson(response);
    } catch (e) {
      throw Exception('Gagal menambahkan data dokter.');
    }
  }

  Future<Dokter> updateDokter(Dokter dokter) async {
    try {
      final response = await _supabase
          .from(SupabaseService.tableDokter)
          .update(dokter.toJson())
          .eq('id', dokter.id)
          .select('*, spesialisasi_dokter(*), puskesmas(*), jadwal_dokter(*), pengguna!id_pengguna(*)')
          .single();

      return Dokter.fromJson(response);
    } catch (e) {
      throw Exception('Gagal memperbarui data dokter.');
    }
  }

  Future<void> deleteDokter(dynamic id) async {
    try {
      await _supabase
          .from(SupabaseService.tableDokter)
          .delete()
          .eq('id', id);
    } catch (e) {
      throw Exception('Gagal menghapus data dokter.');
    }
  }
}
