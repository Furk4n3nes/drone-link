import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/flight_plan_provider.dart';

class FlightPlanListScreen extends ConsumerWidget {
  const FlightPlanListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPlans = ref.watch(flightPlanListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: const Text('Uçuş Planları', style: TextStyle(color: AppColors.primaryText)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryAccent),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/flight_plan_form'),
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: AppColors.background,
        icon: const Icon(Icons.flight_takeoff),
        label: const Text('YENİ PLAN OLUŞTUR', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: asyncPlans.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
        error: (err, stack) => Center(child: Text('Hata: $err', style: const TextStyle(color: AppColors.danger))),
        data: (plans) {
          if (plans.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.flight_land, size: 80, color: AppColors.mutedText),
                  SizedBox(height: 16),
                  Text('Henüz bir uçuş planınız yok.', style: TextStyle(color: AppColors.secondaryText)),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: plans.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              return _buildPlanCard(context, ref, plans[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildPlanCard(BuildContext context, WidgetRef ref, Map<String, dynamic> item) {
    final lokasyon = item['lokasyonlar']?['ad'] ?? 'Bilinmeyen Lokasyon';
    final droneMarka = item['dronelar']?['marka'] ?? '';
    final droneModel = item['dronelar']?['model'] ?? 'Seçilmedi';
    final ad = item['ad'] ?? 'İsimsiz Plan';
    final durum = item['durum'] ?? 'Taslak';

    Color durumColor = AppColors.warning;
    IconData durumIcon = Icons.hourglass_empty;
    if (durum == 'Hazır') {
      durumColor = AppColors.success;
      durumIcon = Icons.check_circle;
    } else if (durum == 'İptal') {
      durumColor = AppColors.danger;
      durumIcon = Icons.cancel;
    } else if (durum == 'Tamamlandı') {
      durumColor = AppColors.primaryAccent;
      durumIcon = Icons.done_all;
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: durumColor.withValues(alpha: 0.3)),
        boxShadow: [BoxShadow(color: durumColor.withValues(alpha: 0.05), blurRadius: 10)],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: durumColor.withValues(alpha: 0.1),
            child: Row(
              children: [
                Icon(durumIcon, color: durumColor, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(ad, style: TextStyle(color: durumColor, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                Text(durum, style: TextStyle(color: durumColor, fontSize: 14, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on, color: AppColors.secondaryText, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text(lokasyon, style: const TextStyle(color: AppColors.primaryText))),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.flight, color: AppColors.secondaryText, size: 20),
                    const SizedBox(width: 8),
                    Expanded(child: Text('$droneMarka $droneModel', style: const TextStyle(color: AppColors.primaryText))),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildStat('Maks İrtifa', '${item['maksimum_irtifa_m'] ?? 120}m'),
                    _buildStat('Süre', '${item['tahmini_ucus_suresi_dakika'] ?? 0}dk'),
                    _buildStat('Batarya', '${item['tahmini_batarya_sayisi'] ?? 1} Adet'),
                  ],
                ),
              ],
            ),
          ),
          // İŞLEM BUTONLARI
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                if (durum == 'Hazır')
                  TextButton.icon(
                    onPressed: () {
                      context.push('/flight_log_form', extra: item);
                    },
                    icon: const Icon(Icons.flight_takeoff, color: AppColors.primaryAccent),
                    label: const Text('UÇUŞU TAMAMLA', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                  )
                else
                  const SizedBox(),
                IconButton(
                  icon: const Icon(Icons.delete, color: AppColors.danger),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: AppColors.elevatedCard,
                    title: const Text('Planı Sil', style: TextStyle(color: AppColors.primaryText)),
                    content: const Text('Bu uçuş planını silmek istediğinize emin misiniz?', style: TextStyle(color: AppColors.secondaryText)),
                    actions: [
                      TextButton(onPressed: () => ctx.pop(false), child: const Text('İptal', style: TextStyle(color: AppColors.secondaryText))),
                      TextButton(onPressed: () => ctx.pop(true), child: const Text('SİL', style: TextStyle(color: AppColors.danger))),
                    ],
                  ),
                );
                
                if (confirm == true && context.mounted) {
                  try {
                    await ref.read(flightPlanRepositoryProvider).deleteFlightPlan(item['id']);
                    ref.invalidate(flightPlanListProvider);
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('Uçuş planı silindi'), backgroundColor: AppColors.success)
                      );
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Hata: $e'), backgroundColor: AppColors.danger)
                      );
                    }
                  }
                }
              },
            ),
          ],
        ),
      ),
    ],
  ),
);
  }

  Widget _buildStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: AppColors.primaryText, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: AppColors.mutedText, fontSize: 12)),
      ],
    );
  }
}
