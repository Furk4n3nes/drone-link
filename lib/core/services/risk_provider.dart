import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final riskListProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];
  
  final response = await Supabase.instance.client
      .from('risk_degerlendirmeleri')
      .select('*, lokasyonlar(ad, enlem, boylam)')
      .eq('kullanici_id', user.id)
      .order('analiz_tarihi', ascending: false);
      
  return List<Map<String, dynamic>>.from(response);
});

class RiskRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> addRisk(Map<String, dynamic> data) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Kullanıcı bulunamadı');
    
    data['kullanici_id'] = user.id;
    await _supabase.from('risk_degerlendirmeleri').insert(data);
  }

  Future<void> deleteRisk(String id) async {
    await _supabase.from('risk_degerlendirmeleri').delete().eq('id', id);
  }
}

final riskRepositoryProvider = Provider((ref) => RiskRepository());
