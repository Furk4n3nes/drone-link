import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:drone/core/services/supabase_service.dart';

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return AuthRepository(supabase);
});

class AuthRepository {
  final SupabaseClient _supabase;

  AuthRepository(this._supabase);

  // Sign in
  Future<AuthResponse> signIn({required String email, required String password}) async {
    return await _supabase.auth.signInWithPassword(email: email, password: password);
  }

  // Sign up
  Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
    String? phone,
    String? shgmNo,
    String? licenseType,
    String? licenseNo,
  }) async {
    // 1. Supabase Auth Kaydı
    // SQL Trigger, "full_name" verisini ad_soyad olarak profiller tablosuna otomatik yazacak.
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        'full_name': fullName,
      },
    );

    // 2. SQL Trigger sonrası eksik alanları UPDATE ile profiller tablosuna ekle
    final userId = response.user?.id;
    if (userId != null && (phone != null || shgmNo != null || licenseType != null || licenseNo != null)) {
      try {
        await _supabase.from('profiller').update({
          if (phone != null && phone.isNotEmpty) 'telefon': phone,
          if (shgmNo != null && shgmNo.isNotEmpty) 'shgm_kayit_no': shgmNo,
          if (licenseType != null && licenseType.isNotEmpty) 'lisans_turu': licenseType,
          if (licenseNo != null && licenseNo.isNotEmpty) 'lisans_numarasi': licenseNo,
        }).eq('id', userId);
      } catch (e) {
        // Hata loglanabilir ancak kullanıcının başarılı kaydını engellememeli.
        debugPrint('Profil güncellenirken hata: $e');
      }
    }

    return response;
  }

  // Sign out
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }
}
