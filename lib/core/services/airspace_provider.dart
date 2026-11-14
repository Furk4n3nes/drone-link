import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final airspaceListProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];
  
  final response = await Supabase.instance.client
      .from('hava_sahasi_uyarilari')
      .select('*, lokasyonlar(ad)')
      .eq('kullanici_id', user.id)
      .order('olusturulma_tarihi', ascending: false);
      
  return List<Map<String, dynamic>>.from(response);
});

class AirspaceRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> addAirspaceWarning(Map<String, dynamic> data) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Kullanıcı bulunamadı');
    
    data['kullanici_id'] = user.id;
    await _supabase.from('hava_sahasi_uyarilari').insert(data);
  }

  Future<void> deleteAirspaceWarning(String id) async {
    await _supabase.from('hava_sahasi_uyarilari').delete().eq('id', id);
  }
}

final airspaceRepositoryProvider = Provider((ref) => AirspaceRepository());
