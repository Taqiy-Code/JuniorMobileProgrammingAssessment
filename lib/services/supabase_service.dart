import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  static SupabaseClient get client => Supabase.instance.client;

  static const String tablePengguna = 'pengguna';
  static const String tableDokter = 'dokter';
  static const String tableJadwalDokter = 'jadwal_dokter';
  static const String tableSpesialisasiDokter = 'spesialisasi_dokter';
  static const String tablePuskesmas = 'puskesmas';
  static const String tableRiwayatKunjungan = 'riwayat_kunjungan';

  static const String bucketFotoProfil = 'foto_profil';

  Future<void> signOut() async {
    await client.auth.signOut();
  }
}