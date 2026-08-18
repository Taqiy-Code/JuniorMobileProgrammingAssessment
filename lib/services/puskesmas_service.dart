import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/puskesmas.dart';
import 'location_service.dart';
import 'supabase_service.dart';

class PuskesmasService {
  final SupabaseClient _supabase = SupabaseService.client;
  final LocationService _locationService = LocationService();

  Future<List<Puskesmas>> getAllPuskesmas() async {
    try {
      final response = await _supabase
          .from(SupabaseService.tablePuskesmas)
          .select()
          .order('nama_puskesmas', ascending: true);

      return (response as List).map((item) => Puskesmas.fromJson(item)).toList();
    } catch (e) {
      throw Exception('Gagal memuat data puskesmas.');
    }
  }

  Future<List<Puskesmas>> getPuskesmasNearUser({
    double? userLat,
    double? userLng,
  }) async {
    try {
      double latitude = userLat ?? 0;
      double longitude = userLng ?? 0;

      if (userLat == null || userLng == null) {
        try {
          final position = await _locationService.getCurrentLocation();
          latitude = position.latitude;
          longitude = position.longitude;
        } catch (_) {
          return await getAllPuskesmas();
        }
      }

      final listPuskesmas = await getAllPuskesmas();

      final result = listPuskesmas.map((puskesmas) {
        final distance = _locationService.calculateDistanceInKm(
          startLatitude: latitude,
          startLongitude: longitude,
          endLatitude: puskesmas.latitude,
          endLongitude: puskesmas.longitude,
        );
        return puskesmas.copyWith(distanceInKm: distance);
      }).toList();

      result.sort((a, b) => (a.distanceInKm ?? 0).compareTo(b.distanceInKm ?? 0));
      return result;
    } catch (e) {
      throw Exception('Gagal menghitung jarak lokasi puskesmas terdekat.');
    }
  }

  Future<Puskesmas?> getPuskesmasById(dynamic id) async {
    try {
      final response = await _supabase
          .from(SupabaseService.tablePuskesmas)
          .select()
          .eq('id', id)
          .maybeSingle();

      if (response == null) return null;
      return Puskesmas.fromJson(response);
    } catch (e) {
      throw Exception('Gagal memuat detail puskesmas.');
    }
  }

  Future<Puskesmas> createPuskesmas(Puskesmas puskesmas) async {
    try {
      final response = await _supabase
          .from(SupabaseService.tablePuskesmas)
          .insert(puskesmas.toJson())
          .select()
          .single();

      return Puskesmas.fromJson(response);
    } catch (e) {
      throw Exception('Gagal menambahkan puskesmas.');
    }
  }

  Future<Puskesmas> updatePuskesmas(Puskesmas puskesmas) async {
    try {
      final response = await _supabase
          .from(SupabaseService.tablePuskesmas)
          .update(puskesmas.toJson())
          .eq('id', puskesmas.id)
          .select()
          .single();

      return Puskesmas.fromJson(response);
    } catch (e) {
      throw Exception('Gagal memperbarui data puskesmas.');
    }
  }

  Future<void> deletePuskesmas(dynamic id) async {
    try {
      await _supabase
          .from(SupabaseService.tablePuskesmas)
          .delete()
          .eq('id', id);
    } catch (e) {
      throw Exception('Gagal menghapus data puskesmas.');
    }
  }
}
