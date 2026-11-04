import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final locationListProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];
  
  final response = await Supabase.instance.client
      .from('lokasyonlar')
      .select()
      .eq('kullanici_id', user.id)
      .order('favori', ascending: false) // Favoriler üstte
      .order('olusturulma_tarihi', ascending: false);
      
  return List<Map<String, dynamic>>.from(response);
});

class LocationRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> addLocation(Map<String, dynamic> data) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Kullanıcı bulunamadı');
    
    data['kullanici_id'] = user.id;
    await _supabase.from('lokasyonlar').insert(data);
  }

  Future<void> updateLocation(String id, Map<String, dynamic> data) async {
    await _supabase.from('lokasyonlar').update(data).eq('id', id);
  }

  Future<void> deleteLocation(String id) async {
    await _supabase.from('lokasyonlar').delete().eq('id', id);
  }

  Future<void> toggleFavorite(String id, bool currentStatus) async {
    await _supabase.from('lokasyonlar').update({'favori': !currentStatus}).eq('id', id);
  }
}

final locationRepositoryProvider = Provider((ref) => LocationRepository());
