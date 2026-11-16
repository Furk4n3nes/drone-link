import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

// Portföyleri Listeleme
final portfolioListProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];

  final response = await Supabase.instance.client
      .from('portfoyler')
      .select('*, portfoy_medyalari(count)')
      .eq('kullanici_id', user.id)
      .order('olusturulma_tarihi', ascending: false);
      
  return List<Map<String, dynamic>>.from(response);
});

// Halka Açık Portföyleri Listeleme
final publicPortfoliosProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final response = await Supabase.instance.client
      .from('portfoyler')
      .select('*, portfoy_medyalari(count), profiller(ad_soyad)')
      .eq('herkese_acik', true)
      .order('olusturulma_tarihi', ascending: false)
      .limit(5);
      
  return List<Map<String, dynamic>>.from(response);
});

// Bir portföyün içindeki medyaları (portfoy_medyalari tablosu üzerinden inner join ile) getiren provider
final portfolioMediasProvider = FutureProvider.autoDispose.family<List<Map<String, dynamic>>, String>((ref, portfoyId) async {
  final response = await Supabase.instance.client
      .from('portfoy_medyalari')
      .select('id, sira_no, medya_dosyalari(*)')
      .eq('portfoy_id', portfoyId)
      .order('sira_no', ascending: true);
      
  return List<Map<String, dynamic>>.from(response);
});

class PortfolioRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  // Portföy Oluştur
  Future<String> addPortfolio(Map<String, dynamic> data) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Kullanıcı bulunamadı');

    data['kullanici_id'] = user.id;
    final response = await _supabase.from('portfoyler').insert(data).select().single();
    return response['id'];
  }

  // Portföy Sil
  Future<void> deletePortfolio(String id) async {
    await _supabase.from('portfoyler').delete().eq('id', id);
  }

  // Portföye Medya Ekle
  Future<void> addMediaToPortfolio(String portfoyId, String medyaId, {int siraNo = 0}) async {
    await _supabase.from('portfoy_medyalari').insert({
      'portfoy_id': portfoyId,
      'medya_id': medyaId,
      'sira_no': siraNo,
    });
  }

  // Portföyden Medya Çıkar
  Future<void> removeMediaFromPortfolio(String portfoyMedyaId) async {
    await _supabase.from('portfoy_medyalari').delete().eq('id', portfoyMedyaId);
  }

  // Otonom Uçuştan Portföy Üretme
  Future<void> createAutonomousPortfolioFromFlight(Map<String, dynamic> flightData) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Kullanıcı bulunamadı');
    
    final ucusId = flightData['id'];
    final lokasyonAd = flightData['lokasyonlar']?['ad'] ?? 'Bilinmeyen Lokasyon';
    final tarih = flightData['tarih'] ?? '';
    
    // 1. Otonom Portföyü Oluştur
    final portfoyId = await addPortfolio({
      'baslik': 'Otonom Vitrin: $lokasyonAd',
      'aciklama': '$tarih tarihinde $lokasyonAd konumunda gerçekleştirilen uçuşun otonom olarak oluşturulan medya koleksiyonu. (Maks İrtifa: ${flightData['maksimum_irtifa_m'] ?? 0}m, Uçuş Süresi: ${flightData['toplam_sure_dakika'] ?? 0}dk)',
      'slug': 'otonom-${DateTime.now().millisecondsSinceEpoch}',
      'herkese_acik': true,
    });
    
    // 2. Bu uçuşa ait tüm medyaları bul
    final medyaResponse = await _supabase.from('medya_dosyalari').select('id, dosya_url').eq('ucus_id', ucusId);
    final List<dynamic> medyalar = medyaResponse;
    
    // 3. Portföye ekle ve ilk medyayı kapak görseli yap
    if (medyalar.isNotEmpty) {
      await _supabase.from('portfoyler').update({'kapak_fotografi_url': medyalar.first['dosya_url']}).eq('id', portfoyId);
      
      final insertList = medyalar.asMap().entries.map((entry) => {
        'portfoy_id': portfoyId,
        'medya_id': entry.value['id'],
        'sira_no': entry.key,
      }).toList();
      
      await _supabase.from('portfoy_medyalari').insert(insertList);
    }
  }
}

final portfolioRepositoryProvider = Provider((ref) => PortfolioRepository());
