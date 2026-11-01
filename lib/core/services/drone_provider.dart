import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final droneListProvider = FutureProvider.autoDispose<List<Map<String, dynamic>>>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) return [];
  
  final response = await Supabase.instance.client
      .from('dronelar')
      .select()
      .eq('kullanici_id', user.id)
      .order('olusturulma_tarihi', ascending: false);
      
  return List<Map<String, dynamic>>.from(response);
});

class DroneRepository {
  final SupabaseClient _supabase = Supabase.instance.client;

  Future<String?> uploadDroneImage(File imageFile, String fileName) async {
    try {
      await _supabase.storage.from('drone_images').upload(
            fileName,
            imageFile,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
          );
      return _supabase.storage.from('drone_images').getPublicUrl(fileName);
    } catch (e) {
      debugPrint('Resim yükleme hatası: $e');
      throw Exception('Resim yüklenemedi: $e');
    }
  }

  Future<void> addDrone(Map<String, dynamic> data) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('Kullanıcı bulunamadı');
    
    data['kullanici_id'] = user.id;
    await _supabase.from('dronelar').insert(data);
  }

  Future<void> updateDrone(String id, Map<String, dynamic> data) async {
    await _supabase.from('dronelar').update(data).eq('id', id);
  }

  Future<void> deleteDrone(String id) async {
    await _supabase.from('dronelar').delete().eq('id', id);
  }
}

final droneRepositoryProvider = Provider((ref) => DroneRepository());
