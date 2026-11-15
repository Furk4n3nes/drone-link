import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final flightPlanListProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];
  
  final response = await Supabase.instance.client
      .from('ucus_planlari')
      .select('*, lokasyonlar(ad), dronelar(marka, model)')
      .eq('kullanici_id', user.id)
      .order('olusturulma_tarihi', ascending: false);
      
  return List<Map<String, dynamic>>.from(response);
});

class FlightPlanRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> addFlightPlan(Map<String, dynamic> data) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Kullanıcı bulunamadı');
    
    data['kullanici_id'] = user.id;
    await _supabase.from('ucus_planlari').insert(data);
  }

  Future<void> deleteFlightPlan(String id) async {
    await _supabase.from('ucus_planlari').delete().eq('id', id);
  }
}

final flightPlanRepositoryProvider = Provider((ref) => FlightPlanRepository());
