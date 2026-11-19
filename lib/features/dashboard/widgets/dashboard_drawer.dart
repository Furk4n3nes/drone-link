import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/auth_repository.dart';

class DashboardDrawer extends ConsumerWidget {
  const DashboardDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Drawer(
      backgroundColor: AppColors.elevatedCard,
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.all(16.0),
              child: Text(
                'KOKPİT MENÜSÜ',
                style: TextStyle(
                  color: AppColors.primaryText,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
                textAlign: TextAlign.center,
              ),
            ),
            const Divider(color: AppColors.mutedText, height: 1),
            
            Expanded(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  _buildExpansionTile(
                    context: context,
                    title: '📦 Envanter Yönetimi',
                    children: [
                      _buildDrawerItem(context, 'Drone Ekle', Icons.flight, '/add_drone'),
                      _buildDrawerItem(context, 'Batarya Ekle', Icons.battery_charging_full, '/add_battery'),
                    ],
                  ),
                  _buildExpansionTile(
                    context: context,
                    title: '🗺️ Saha ve Lokasyon',
                    children: [
                      _buildDrawerItem(context, 'Lokasyon Ekle', Icons.place, '/add_location'),
                      _buildDrawerItem(context, 'Kalkış/İniş Noktası', Icons.flight_takeoff, '/add_takeoff_point'),
                      _buildDrawerItem(context, 'Tehlike Ekle', Icons.warning_amber, '/add_hazard'),
                    ],
                  ),
                  _buildExpansionTile(
                    context: context,
                    title: '🌤️ Operasyon & Güvenlik',
                    children: [
                      _buildDrawerItem(context, 'Risk Değerlendirmesi', Icons.assignment_late, '/add_risk'),
                      _buildDrawerItem(context, 'Hava Sahası Bildirimi', Icons.air, '/add_airspace'),
                      _buildDrawerItem(context, 'Hava Durumu', Icons.cloud, '/add_weather'),
                    ],
                  ),
                  _buildExpansionTile(
                    context: context,
                    title: '✈️ Uçuş Yönetimi',
                    children: [
                      _buildDrawerItem(context, 'Uçuş Planı Oluştur', Icons.map, '/add_flight_plan'),
                      _buildDrawerItem(context, 'Yeni Uçuş Ekle', Icons.send, '/add_flight'),
                    ],
                  ),
                  _buildExpansionTile(
                    context: context,
                    title: '🎬 Medya ve Portföy',
                    children: [
                      _buildDrawerItem(context, 'Çekim Listesi Ekle', Icons.video_camera_back, '/add_shot_list'),
                      _buildDrawerItem(context, 'Medya Galerisi', Icons.perm_media, '/add_media'),
                      _buildDrawerItem(context, 'Portföylerim (Vitrin)', Icons.collections, '/portfolio_list'),
                    ],
                  ),
                ],
              ),
            ),
            
            const Divider(color: AppColors.mutedText, height: 1),
            ListTile(
              leading: const Icon(Icons.settings, color: AppColors.primaryAccent),
              title: const Text('Profil ve Ayarlar', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
              onTap: () {
                context.pop();
                context.push('/settings');
              },
            ),
            ListTile(
              leading: const Icon(Icons.logout, color: AppColors.danger),
              title: const Text('Çıkış Yap', style: TextStyle(color: AppColors.danger, fontWeight: FontWeight.bold)),
              onTap: () async {
                await ref.read(authRepositoryProvider).signOut();
                if (context.mounted) {
                  context.go('/home');
                }
              },
            ),
          ],
        ),
      ),
    );
  }

  // DRY Prensibi: Tekrar eden genişletilebilir listeler ortak fonskiyona alındı
  Widget _buildExpansionTile({required BuildContext context, required String title, required List<Widget> children}) {
    return Theme(
      data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
      child: ExpansionTile(
        title: Text(title, style: const TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
        iconColor: AppColors.primaryAccent,
        collapsedIconColor: AppColors.mutedText,
        children: children,
      ),
    );
  }

  // DRY Prensibi: Tekrar eden butonlar ortak fonskiyona alındı
  Widget _buildDrawerItem(BuildContext context, String title, IconData icon, String route) {
    return ListTile(
      contentPadding: const EdgeInsets.only(left: 40, right: 16),
      leading: Icon(icon, color: AppColors.secondaryText, size: 20),
      title: Text(title, style: const TextStyle(color: AppColors.secondaryText, fontSize: 14)),
      onTap: () {
        context.pop(); // Slide bar'ı kapat
        context.push(route); // Seçilen sayfaya yönlendir
      },
    );
  }
}
