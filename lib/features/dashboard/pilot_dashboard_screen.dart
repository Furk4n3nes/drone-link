import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:supabase_flutter/supabase_flutter.dart';


import 'package:drone/features/dashboard/widgets/dashboard_drawer.dart';

// Aktif pilotun profil verilerini Supabase'den çeken Provider
final pilotProfileProvider = FutureProvider.autoDispose<Map<String, dynamic>>((ref) async {
  final user = Supabase.instance.client.auth.currentUser;
  if (user == null) throw Exception('Kullanıcı bulunamadı');

  final response = await Supabase.instance.client
      .from('profiller')
      .select()
      .eq('id', user.id)
      .single();
  
  return response;
});

class PilotDashboardScreen extends ConsumerWidget {
  const PilotDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(pilotProfileProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        elevation: 0,
        // Sola dayalı Ad Soyad ve Lisans Numarası
        centerTitle: false,
        title: profileAsync.when(
          data: (profile) {
            final adSoyad = profile['ad_soyad'] ?? 'Bilinmeyen Pilot';
            final lisansNo = profile['lisans_numarasi'] ?? 'Lisans Yok';
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  adSoyad,
                  style: const TextStyle(
                    color: AppColors.primaryText,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Lisans: $lisansNo',
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
              ],
            );
          },
          loading: () => const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.primaryAccent),
          ),
          error: (err, stack) => const Text('Profil Yüklenemedi', style: TextStyle(color: AppColors.danger, fontSize: 14)),
        ),
        actions: [
          // En sağda Slide Bar'ı (Drawer) açacak olan buton
          Builder(
            builder: (context) {
              return IconButton(
                icon: const Icon(Icons.menu, color: AppColors.primaryAccent),
                onPressed: () {
                  Scaffold.of(context).openEndDrawer();
                },
              );
            },
          ),
        ],
      ),
      // Sağdan açılan Modüler Slide Bar (Drawer)
      endDrawer: const DashboardDrawer(),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.shield_outlined, size: 80, color: AppColors.primaryAccent),
              const SizedBox(height: 24),
              Text(
                'Uçuşa Hazır',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                      color: AppColors.primaryText,
                      fontWeight: FontWeight.bold,
                    ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                '(Drone yönetim ve harita araçları buraya eklenecek)',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: AppColors.secondaryText,
                    ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
