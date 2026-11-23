import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/battery_provider.dart';
import 'package:drone/features/inventory/widgets/battery_detail_bottom_sheet.dart';

class BatteryListScreen extends ConsumerWidget {
  const BatteryListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final batteryListAsync = ref.watch(batteryListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        elevation: 0,
        title: const Text('Batarya Envanterim', style: TextStyle(color: AppColors.primaryText)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryAccent),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/battery_form'),
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: AppColors.background,
        child: const Icon(Icons.add),
      ),
      body: batteryListAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
        error: (err, stack) => Center(child: Text('Hata: $err', style: const TextStyle(color: AppColors.danger))),
        data: (batteries) {
          if (batteries.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.battery_alert, size: 80, color: AppColors.mutedText),
                  const SizedBox(height: 16),
                  const Text('Henüz batarya eklemediniz.', style: TextStyle(color: AppColors.secondaryText)),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: batteries.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final battery = batteries[index];
              return _buildBatteryCard(context, battery);
            },
          );
        },
      ),
    );
  }

  Widget _buildBatteryCard(BuildContext context, Map<String, dynamic> battery) {
    final bataryaAdi = battery['batarya_adi'] ?? 'İsimsiz Batarya';
    
    // Dronelar JOIN tablosundan drone bilgilerini al
    String droneName = 'Bilinmeyen Drone';
    if (battery['dronelar'] != null) {
      final drone = battery['dronelar'];
      droneName = '${drone['marka']} ${drone['model']}';
    }

    final double saglik = double.tryParse(battery['saglik_yuzdesi']?.toString() ?? '100') ?? 100;
    final double sarj = double.tryParse(battery['mevcut_sarj_yuzdesi']?.toString() ?? '100') ?? 100;
    final int dongu = int.tryParse(battery['toplam_dongu_sayisi']?.toString() ?? '0') ?? 0;

    // Sağlık durumuna göre renk (60+ Yeşil, 30-60 Turuncu, 30 altı Kırmızı)
    Color healthColor = AppColors.success;
    if (saglik <= 30) {
      healthColor = AppColors.danger;
    } else if (saglik <= 60) {
      healthColor = AppColors.warning;
    }

    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => BatteryDetailBottomSheet(battery: battery, droneName: droneName),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.mutedText.withValues(alpha: 0.2)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        bataryaAdi,
                        style: const TextStyle(color: AppColors.primaryText, fontSize: 18, fontWeight: FontWeight.bold),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          const Icon(Icons.flight, color: AppColors.mutedText, size: 14),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              droneName,
                              style: const TextStyle(color: AppColors.mutedText, fontSize: 13, letterSpacing: 1.1),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                // Büyük Sarı Şarj Yüzdesi
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: AppColors.warning.withValues(alpha: 0.5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(Icons.bolt, color: AppColors.warning, size: 24),
                      Text(
                        '%${sarj.toStringAsFixed(0)}',
                        style: const TextStyle(color: AppColors.warning, fontSize: 22, fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 24),
            
            // Sağlık Barı (Linear Progress)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Pil Sağlığı', style: TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                Text('%${saglik.toStringAsFixed(0)}', style: TextStyle(color: healthColor, fontWeight: FontWeight.bold)),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: saglik / 100,
                minHeight: 12,
                backgroundColor: AppColors.background,
                valueColor: AlwaysStoppedAnimation<Color>(healthColor),
              ),
            ),
            
            const SizedBox(height: 20),
            Container(height: 1, color: AppColors.mutedText.withValues(alpha: 0.2)),
            const SizedBox(height: 12),
            
            // Alt Kısım: Döngü ve Durum
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.loop, color: AppColors.mutedText, size: 16),
                    const SizedBox(width: 6),
                    Text('Toplam Döngü: $dongu', style: const TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: AppColors.primaryAccent.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    battery['durum'] ?? 'Bilinmiyor',
                    style: const TextStyle(color: AppColors.primaryAccent, fontSize: 11, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
