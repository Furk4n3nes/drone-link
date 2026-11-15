import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final flightLogListProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];
  
  final response = await Supabase.instance.client
      .from('ucuslar')
      .select('*, lokasyonlar(ad), dronelar(marka, model), bataryalar(batarya_adi, seri_numarasi)')
      .eq('kullanici_id', user.id)
      .order('tarih', ascending: false)
      .order('olusturulma_tarihi', ascending: false);
      
  return List<Map<String, dynamic>>.from(response);
});

final flightStatisticsProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final logs = await ref.watch(flightLogListProvider.future);
  int totalFlights = logs.length;
  int totalMinutes = 0;
  double totalDistance = 0.0;
  
  for (var log in logs) {
    totalMinutes += (log['toplam_sure_dakika'] as num?)?.toInt() ?? 0;
    totalDistance += (log['toplam_mesafe_m'] as num?)?.toDouble() ?? 0.0;
  }
  
  return {
    'total_flights': totalFlights,
    'total_minutes': totalMinutes,
    'total_distance_km': totalDistance / 1000.0,
  };
});

class FlightLogRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> addFlightLog(Map<String, dynamic> data) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Kullanıcı bulunamadı');
    
    data['kullanici_id'] = user.id;
    
    // Uçuşu ekle
    await _supabase.from('ucuslar').insert(data);
    
    // Eğer bir batarya seçildiyse, döngü sayısını 1 artır
    if (data['batarya_id'] != null) {
      final bataryaId = data['batarya_id'];
      
      // Mevcut bataryayı çek
      final bataryaResp = await _supabase.from('bataryalar').select('toplam_dongu_sayisi').eq('id', bataryaId).single();
      int currentCycle = (bataryaResp['toplam_dongu_sayisi'] as num?)?.toInt() ?? 0;
      
      // Döngüyü 1 artırıp güncelle
      await _supabase.from('bataryalar').update({
        'toplam_dongu_sayisi': currentCycle + 1,
        'son_kullanim_tarihi': DateTime.now().toIso8601String(),
      }).eq('id', bataryaId);
    }
  }

  Future<void> updateFlightLog(String id, Map<String, dynamic> data) async {
    await _supabase.from('ucuslar').update(data).eq('id', id);
  }

  Future<void> deleteFlightLog(String id) async {
    await _supabase.from('ucuslar').delete().eq('id', id);
  }
}

final flightLogRepositoryProvider = Provider((ref) => FlightLogRepository());
