import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final weatherListProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];
  
  final response = await Supabase.instance.client
      .from('hava_durumu_kayitlari')
      .select('*, lokasyonlar(ad)')
      .eq('kullanici_id', user.id)
      .order('olusturulma_tarihi', ascending: false);
      
  return List<Map<String, dynamic>>.from(response);
});

class WeatherRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> addWeatherRecord(Map<String, dynamic> data) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Kullanıcı bulunamadı');
    
    data['kullanici_id'] = user.id;
    await _supabase.from('hava_durumu_kayitlari').insert(data);
  }

  Future<void> deleteWeatherRecord(String id) async {
    await _supabase.from('hava_durumu_kayitlari').delete().eq('id', id);
  }
}

final weatherRepositoryProvider = Provider((ref) => WeatherRepository());
