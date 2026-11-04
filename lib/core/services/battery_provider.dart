import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Sadece o anki pilota ait bataryaları çeker (RLS)
// Aynı zamanda dronelar tablosuyla JOIN yaparak eşleşen drone'un adını da alır.
final batteryListProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];
  
  final response = await Supabase.instance.client
      .from('bataryalar')
      .select('*, dronelar(marka, model)')
      .eq('kullanici_id', user.id)
      .order('olusturulma_tarihi', ascending: false);
      
  return List<Map<String, dynamic>>.from(response);
});

class BatteryRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> addBattery(Map<String, dynamic> data) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Kullanıcı bulunamadı');
    
    data['kullanici_id'] = user.id;
    await _supabase.from('bataryalar').insert(data);
  }

  Future<void> updateBattery(String id, Map<String, dynamic> data) async {
    await _supabase.from('bataryalar').update(data).eq('id', id);
  }

  Future<void> deleteBattery(String id) async {
    await _supabase.from('bataryalar').delete().eq('id', id);
  }
}

final batteryRepositoryProvider = Provider((ref) => BatteryRepository());
