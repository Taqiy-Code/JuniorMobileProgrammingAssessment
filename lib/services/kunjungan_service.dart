import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/riwayat_kunjungan.dart';
import 'supabase_service.dart';

class KunjunganService {
  final SupabaseClient _supabase = SupabaseService.client;

  Future<List<RiwayatKunjungan>> getRiwayatByPengguna(dynamic idPengguna) async {
    try {
      final response = await _supabase
          .from(SupabaseService.tableRiwayatKunjungan)
          .select('*, pengguna(*)')
          .eq('id_pengguna', idPengguna)
          .order('created_at', ascending: false);

      return (response as List).map((item) => RiwayatKunjungan.fromJson(item)).toList();
    } catch (e) {
      throw Exception('Gagal memuat riwayat kunjungan Anda.');
    }
  }

  Future<List<RiwayatKunjungan>> getAllRiwayat() async {
    try {
      final response = await _supabase
          .from(SupabaseService.tableRiwayatKunjungan)
          .select('*, pengguna(*)')
          .order('created_at', ascending: false);

      return (response as List).map((item) => RiwayatKunjungan.fromJson(item)).toList();
    } catch (e) {
      throw Exception('Gagal memuat daftar riwayat kunjungan.');
    }
  }

  Future<RiwayatKunjungan?> getKunjunganById(dynamic id) async {
    try {
      final response = await _supabase
          .from(SupabaseService.tableRiwayatKunjungan)
          .select('*, pengguna(*)')
          .eq('id', id)
          .maybeSingle();

      if (response == null) return null;
      return RiwayatKunjungan.fromJson(response);
    } catch (e) {
      throw Exception('Gagal memuat detail data kunjungan.');
    }
  }

  Future<RiwayatKunjungan> createKunjungan({
    required dynamic idPengguna,
    required String tanggal,
    required String jamMulai,
    required String jamSelesai,
    String status = 'Terjadwal',
  }) async {
    try {
      final data = {
        'id_pengguna': idPengguna,
        'tanggal': tanggal,
        'jam_mulai': jamMulai,
        'jam_selesai': jamSelesai,
        'status': status,
      };

      final response = await _supabase
          .from(SupabaseService.tableRiwayatKunjungan)
          .insert(data)
          .select('*, pengguna(*)')
          .single();

      return RiwayatKunjungan.fromJson(response);
    } catch (e) {
      throw Exception('Gagal membuat pendaftaran kunjungan. Silakan coba lagi.');
    }
  }

  Future<RiwayatKunjungan> updateStatusKunjungan({
    required dynamic id,
    required String status,
  }) async {
    try {
      final data = {
        'status': status,
        'updated_at': DateTime.now().toIso8601String(),
      };

      final response = await _supabase
          .from(SupabaseService.tableRiwayatKunjungan)
          .update(data)
          .eq('id', id)
          .select('*, pengguna(*)')
          .single();

      return RiwayatKunjungan.fromJson(response);
    } catch (e) {
      throw Exception('Gagal memperbarui status kunjungan.');
    }
  }

  Future<RiwayatKunjungan> updateKunjungan({
    required dynamic id,
    required String tanggal,
    required String jamMulai,
    required String jamSelesai,
  }) async {
    try {
      final data = {
        'tanggal': tanggal,
        'jam_mulai': jamMulai,
        'jam_selesai': jamSelesai,
        'updated_at': DateTime.now().toIso8601String(),
      };

      final response = await _supabase
          .from(SupabaseService.tableRiwayatKunjungan)
          .update(data)
          .eq('id', id)
          .select('*, pengguna(*)')
          .single();

      return RiwayatKunjungan.fromJson(response);
    } catch (e) {
      throw Exception('Gagal mengubah jadwal kunjungan. Silakan coba lagi.');
    }
  }

  Future<void> deleteKunjungan(dynamic id) async {
    try {
      await _supabase
          .from(SupabaseService.tableRiwayatKunjungan)
          .delete()
          .eq('id', id);
    } catch (e) {
      throw Exception('Gagal membatalkan jadwal kunjungan.');
    }
  }
}
