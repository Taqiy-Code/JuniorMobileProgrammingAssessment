import 'dart:typed_data';
import 'package:bcrypt/bcrypt.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/pengguna.dart';
import 'session_service.dart';
import 'supabase_service.dart';

class AuthService {
  final SupabaseClient _supabase = SupabaseService.client;
  final SessionService _sessionService = SessionService();

  User? get currentAuthUser => _supabase.auth.currentUser;

  Future<bool> isAuthenticated() async {
    final localLoggedIn = await _sessionService.isLoggedIn();
    if (localLoggedIn) return true;
    return currentAuthUser != null;
  }

  String hashPassword(String password) {
    return BCrypt.hashpw(password, BCrypt.gensalt());
  }

  bool verifyPassword(String password, String hashedPassword) {
    try {
      return BCrypt.checkpw(password, hashedPassword);
    } catch (_) {
      return false;
    }
  }

  Future<Pengguna> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _supabase
          .from(SupabaseService.tablePengguna)
          .select(
            '*, dokter!id_dokter(*, spesialisasi_dokter(*), puskesmas(*), jadwal_dokter(*))',
          )
          .eq('email', email)
          .maybeSingle();

      if (response == null) {
        throw Exception('Email atau password yang Anda masukkan salah.');
      }

      final storedHash = response['password']?.toString() ?? '';
      final isPasswordValid = verifyPassword(password, storedHash);

      if (!isPasswordValid) {
        throw Exception('Email atau password yang Anda masukkan salah.');
      }

      try {
        await _supabase.auth.signInWithPassword(
          email: email,
          password: password,
        );
      } catch (_) {}

      final pengguna = Pengguna.fromJson(response);
      await _sessionService.saveSession(pengguna);

      return pengguna;
    } on AuthException {
      throw Exception(
        'Gagal melakukan login. Silakan periksa kembali data Anda.',
      );
    } catch (e) {
      if (e.toString().contains('Email atau password')) {
        rethrow;
      }
      throw Exception(
        'Terjadi gangguan: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  Future<Pengguna> register({
    required String namaPengguna,
    required String email,
    required String password,
    String? noHp,
    dynamic idDokter,
    String? fotoProfil,
  }) async {
    try {
      final hashedPassword = hashPassword(password);

      String? userId;
      try {
        final authResponse = await _supabase.auth.signUp(
          email: email,
          password: password,
          data: {'nama_pengguna': namaPengguna, 'no_hp': noHp},
        );
        userId = authResponse.user?.id;
      } catch (_) {}

      final Map<String, dynamic> dataPengguna = {
        'nama_pengguna': namaPengguna,
        'email': email,
        'no_hp': noHp,
        'password': hashedPassword,
        'foto_profil': fotoProfil,
        'id_dokter': idDokter,
      };
      if (userId != null) {
        dataPengguna['id'] = userId;
      }

      final insertResponse = await _supabase
          .from(SupabaseService.tablePengguna)
          .insert(dataPengguna)
          .select(
            '*, dokter!id_dokter(*, spesialisasi_dokter(*), puskesmas(*), jadwal_dokter(*))',
          )
          .single();

      final pengguna = Pengguna.fromJson(insertResponse);
      await _sessionService.saveSession(pengguna);

      return pengguna;
    } on PostgrestException catch (e) {
      if (e.code == '23505' || e.message.toLowerCase().contains('unique')) {
        throw Exception(
          'Email ini sudah terdaftar. Silakan gunakan email lain.',
        );
      }
      throw Exception('Gagal mendaftar: ${e.message}');
    } catch (e) {
      if (e.toString().contains('Email ini sudah')) {
        rethrow;
      }
      throw Exception(
        'Gagal mendaftar: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  Future<Pengguna?> getCurrentPengguna() async {
    try {
      final sessionUser = await _sessionService.getSessionUser();
      if (sessionUser != null) {
        try {
          final response = await _supabase
              .from(SupabaseService.tablePengguna)
              .select(
                '*, dokter!id_dokter(*, spesialisasi_dokter(*), puskesmas(*), jadwal_dokter(*))',
              )
              .eq('id', sessionUser.id)
              .maybeSingle();

          if (response != null) {
            final freshPengguna = Pengguna.fromJson(response);
            await _sessionService.saveSession(freshPengguna);
            return freshPengguna;
          }
        } catch (_) {}
        return sessionUser;
      }

      final user = currentAuthUser;
      if (user == null) return null;

      final response = await _supabase
          .from(SupabaseService.tablePengguna)
          .select(
            '*, dokter!id_dokter(*, spesialisasi_dokter(*), puskesmas(*), jadwal_dokter(*))',
          )
          .eq('email', user.email!)
          .maybeSingle();

      if (response != null) {
        final pengguna = Pengguna.fromJson(response);
        await _sessionService.saveSession(pengguna);
        return pengguna;
      }
      return null;
    } catch (e) {
      return await _sessionService.getSessionUser();
    }
  }

  Future<Pengguna?> getPenggunaById(dynamic id) async {
    try {
      final response = await _supabase
          .from(SupabaseService.tablePengguna)
          .select(
            '*, dokter!id_dokter(*, spesialisasi_dokter(*), puskesmas(*), jadwal_dokter(*))',
          )
          .eq('id', id)
          .maybeSingle();

      if (response == null) return null;
      return Pengguna.fromJson(response);
    } catch (_) {
      return null;
    }
  }


  Future<Pengguna> updateProfile(Pengguna pengguna) async {
    try {
      final updateData = {
        'nama_pengguna': pengguna.namaPengguna,
        'no_hp': pengguna.noHp,
        if (pengguna.fotoProfil != null) 'foto_profil': pengguna.fotoProfil,
        if (pengguna.idDokter != null) 'id_dokter': pengguna.idDokter,
        'updated_at': DateTime.now().toIso8601String(),
      };

      final response = await _supabase
          .from(SupabaseService.tablePengguna)
          .update(updateData)
          .eq('id', pengguna.id)
          .select(
            '*, dokter!id_dokter(*, spesialisasi_dokter(*), puskesmas(*), jadwal_dokter(*))',
          )
          .single();

      final updatedPengguna = Pengguna.fromJson(response);
      await _sessionService.saveSession(updatedPengguna);

      return updatedPengguna;
    } catch (e) {
      throw Exception('Gagal memperbarui profil pengguna.');
    }
  }

  Future<String> uploadFotoProfil({
    required String userId,
    required Uint8List fileBytes,
    required String fileExtension,
  }) async {
    try {
      final filePath =
          '$userId-${DateTime.now().millisecondsSinceEpoch}.$fileExtension';

      await _supabase.storage
          .from(SupabaseService.bucketFotoProfil)
          .uploadBinary(
            filePath,
            fileBytes,
            fileOptions: const FileOptions(upsert: true),
          );

      final publicUrl = _supabase.storage
          .from(SupabaseService.bucketFotoProfil)
          .getPublicUrl(filePath);

      return publicUrl;
    } catch (e) {
      throw Exception(
        'Gagal mengunggah foto profil. Pastikan ukuran gambar sesuai.',
      );
    }
  }

  Future<void> signOut() async {
    try {
      await _sessionService.clearSession();
      await _supabase.auth.signOut();
    } catch (e) {
      await _sessionService.clearSession();
    }
  }

  Future<void> changePassword({
    required dynamic userId,
    required String oldPassword,
    required String newPassword,
  }) async {
    try {
      final response = await _supabase
          .from(SupabaseService.tablePengguna)
          .select('password')
          .eq('id', userId)
          .single();

      final storedHash = response['password']?.toString() ?? '';
      if (storedHash.isNotEmpty && !verifyPassword(oldPassword, storedHash)) {
        throw Exception('Password saat ini yang Anda masukkan salah.');
      }

      final newHashedPassword = hashPassword(newPassword);

      await _supabase
          .from(SupabaseService.tablePengguna)
          .update({
            'password': newHashedPassword,
            'updated_at': DateTime.now().toIso8601String(),
          })
          .eq('id', userId);

      try {
        await _supabase.auth.updateUser(UserAttributes(password: newPassword));
      } catch (_) {}
    } catch (e) {
      if (e.toString().contains('Password saat ini')) rethrow;
      throw Exception(
        'Gagal mengubah password: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }

  Future<void> deleteAccount(dynamic userId) async {
    try {
      if (userId != null) {
        await _supabase
            .from(SupabaseService.tablePengguna)
            .delete()
            .eq('id', userId);
      }

      await signOut();
    } catch (e) {
      await signOut();
      throw Exception(
        'Gagal menghapus akun: ${e.toString().replaceAll('Exception: ', '')}',
      );
    }
  }
}
