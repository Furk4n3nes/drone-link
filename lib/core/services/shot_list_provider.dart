import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Çekim Listeleri (Projeler)
final shotListsProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];
  
  final response = await Supabase.instance.client
      .from('cekim_listeleri')
      .select('*, lokasyonlar(ad)')
      .eq('kullanici_id', user.id)
      .order('olusturulma_tarihi', ascending: false);
      
  return List<Map<String, dynamic>>.from(response);
});

// Belirli bir Çekim Listesine ait Shot'lar
final shotsProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, String>((ref, listId) async {
  final response = await Supabase.instance.client
      .from('cekimler')
      .select('*')
      .eq('cekim_listesi_id', listId)
      .order('sira_no', ascending: true);
      
  return List<Map<String, dynamic>>.from(response);
});

class ShotListRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Çekim Listesi İşlemleri
  Future<String> addShotList(Map<String, dynamic> data) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Kullanıcı bulunamadı');
    
    data['kullanici_id'] = user.id;
    final response = await _supabase.from('cekim_listeleri').insert(data).select().single();
    return response['id'];
  }

  Future<void> deleteShotList(String id) async {
    await _supabase.from('cekim_listeleri').delete().eq('id', id);
  }

  // Tekil Shot İşlemleri
  Future<void> addShot(Map<String, dynamic> data) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Kullanıcı bulunamadı');
    
    data['kullanici_id'] = user.id;
    await _supabase.from('cekimler').insert(data);
  }

  Future<void> updateShotStatus(String shotId, {bool tamamlandi = false, bool tekrarGerekli = false}) async {
    await _supabase.from('cekimler').update({
      'tamamlandi': tamamlandi,
      'tekrar_gerekli': tekrarGerekli,
    }).eq('id', shotId);
  }

  Future<void> deleteShot(String id) async {
    await _supabase.from('cekimler').delete().eq('id', id);
  }
}

final shotListRepositoryProvider = Provider((ref) => ShotListRepository());
