import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final mediaListProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];
  
  final response = await Supabase.instance.client
      .from('medya_dosyalari')
      .select('*, lokasyonlar(ad), ucuslar(id)')
      .eq('kullanici_id', user.id)
      .order('olusturulma_tarihi', ascending: false);
      
  return List<Map<String, dynamic>>.from(response);
});

class MediaRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> uploadMedia(File file, String dosyaTuru, {String? lokasyonId, String? ucusId, String? aciklama}) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Kullanıcı bulunamadı');

    final originalName = file.path.split(RegExp(r'[/\\]')).last.replaceAll(' ', '_');
    final fileName = '${DateTime.now().millisecondsSinceEpoch}_$originalName';
    final filePath = '${user.id}/$fileName';

    // 1. Storage'a Yükle
    await _supabase.storage.from('medya_dosyalari').upload(filePath, file);

    // 2. Public URL'i Al
    final publicUrl = _supabase.storage.from('medya_dosyalari').getPublicUrl(filePath);

    // 3. Veritabanına Kaydet
    final data = {
      'kullanici_id': user.id,
      'lokasyon_id': lokasyonId,
      'ucus_id': ucusId,
      'dosya_adi': fileName,
      'dosya_url': publicUrl,
      'dosya_turu': dosyaTuru,
      'dosya_boyutu_bytes': await file.length(),
      'aciklama': aciklama,
    };

    await _supabase.from('medya_dosyalari').insert(data);
  }

  Future<void> deleteMedia(String id, String dosyaAdi) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return;
    
    // 1. Veritabanından Sil
    await _supabase.from('medya_dosyalari').delete().eq('id', id);
    
    // 2. Storage'dan Sil
    await _supabase.storage.from('medya_dosyalari').remove(['${user.id}/$dosyaAdi']);
  }
}

final mediaRepositoryProvider = Provider((ref) => MediaRepository());
