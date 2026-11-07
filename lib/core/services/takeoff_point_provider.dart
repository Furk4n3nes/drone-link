import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:image_picker/image_picker.dart';

final takeoffPointListProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];
  
  // Tablo join ile lokasyon adını da alalım
  final response = await Supabase.instance.client
      .from('kalkis_inis_noktalari')
      .select('*, lokasyonlar(ad)')
      .eq('kullanici_id', user.id)
      .order('olusturulma_tarihi', ascending: false);
      
  return List<Map<String, dynamic>>.from(response);
});

class TakeoffPointRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<void> addPoint(Map<String, dynamic> data, XFile? imageFile) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Kullanıcı bulunamadı');
    
    data['kullanici_id'] = user.id;

    if (imageFile != null) {
      final String fileName = '${user.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final file = File(imageFile.path);
      
      await _supabase.storage.from('fotograf_url').upload(fileName, file);
      final String publicUrl = _supabase.storage.from('fotograf_url').getPublicUrl(fileName);
      data['fotograf_url'] = publicUrl;
    }

    await _supabase.from('kalkis_inis_noktalari').insert(data);
  }

  Future<void> updatePoint(String id, Map<String, dynamic> data, XFile? imageFile) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Kullanıcı bulunamadı');

    if (imageFile != null) {
      final String fileName = '${user.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      final file = File(imageFile.path);
      
      await _supabase.storage.from('fotograf_url').upload(fileName, file);
      final String publicUrl = _supabase.storage.from('fotograf_url').getPublicUrl(fileName);
      data['fotograf_url'] = publicUrl;
    }

    await _supabase.from('kalkis_inis_noktalari').update(data).eq('id', id);
  }

  Future<void> deletePoint(String id) async {
    await _supabase.from('kalkis_inis_noktalari').delete().eq('id', id);
  }
}

final takeoffPointRepositoryProvider = Provider((ref) => TakeoffPointRepository());
