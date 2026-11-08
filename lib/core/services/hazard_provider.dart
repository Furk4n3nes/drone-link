import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final hazardListProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];
  
  final response = await Supabase.instance.client
      .from('tehlikeler')
      .select('*, lokasyonlar(ad, enlem, boylam)')
      .eq('kullanici_id', user.id)
      .order('olusturulma_tarihi', ascending: false);
      
  return List<Map<String, dynamic>>.from(response);
});

class HazardRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> addHazard(Map<String, dynamic> data) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Kullanıcı bulunamadı');
    
    data['kullanici_id'] = user.id;
    await _supabase.from('tehlikeler').insert(data);
  }

  Future<void> updateHazard(String id, Map<String, dynamic> data) async {
    await _supabase.from('tehlikeler').update(data).eq('id', id);
  }

  Future<void> deleteHazard(String id) async {
    await _supabase.from('tehlikeler').delete().eq('id', id);
  }
}

final hazardRepositoryProvider = Provider((ref) => HazardRepository());
