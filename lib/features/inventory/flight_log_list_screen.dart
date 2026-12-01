import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/flight_log_provider.dart';

final flightLogSearchQueryProvider = StateProvider.autoDispose<String>((ref) => '');

class FlightLogListScreen extends ConsumerWidget {
  const FlightLogListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncLogs = ref.watch(flightLogListProvider);
    final asyncStats = ref.watch(flightStatisticsProvider);
    final searchQuery = ref.watch(flightLogSearchQueryProvider).toLowerCase();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: const Text('Uçuş Defteri (Logbook)', style: TextStyle(color: AppColors.primaryText)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryAccent),
          onPressed: () => context.pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60.0),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              onChanged: (value) => ref.read(flightLogSearchQueryProvider.notifier).state = value,
              style: const TextStyle(color: AppColors.primaryText),
              decoration: InputDecoration(
                hintText: 'Uçuş Ara (Lokasyon)...',
                hintStyle: const TextStyle(color: AppColors.secondaryText),
                prefixIcon: const Icon(Icons.search, color: AppColors.primaryAccent),
                filled: true,
                fillColor: AppColors.background,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/flight_log_form'),
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: AppColors.background,
        icon: const Icon(Icons.add_task),
        label: const Text('YENİ UÇUŞ KAYDI', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: Column(
        children: [
          // İstatistik Paneli
          asyncStats.when(
            loading: () => const LinearProgressIndicator(),
            error: (e, s) => const SizedBox(),
            data: (stats) => Container(
              padding: const EdgeInsets.all(20),
              margin: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: AppColors.primaryAccent.withValues(alpha: 0.3)),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildStatItem('UÇUŞ', '${stats['total_flights']}', Icons.flight_takeoff),
                  _buildStatItem('SÜRE (Dk)', '${stats['total_minutes']}', Icons.timer),
                  _buildStatItem('MESAFE', '${stats['total_distance_km'].toStringAsFixed(1)}km', Icons.route),
                ],
              ),
            ),
          ),
          
          // Uçuş Listesi
          Expanded(
            child: asyncLogs.when(
              loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
              error: (err, stack) => Center(child: Text('Hata: $err', style: const TextStyle(color: AppColors.danger))),
              data: (allLogs) {
                final logs = allLogs.where((log) {
                  final lokasyon = (log['lokasyonlar']?['ad'] ?? '').toString().toLowerCase();
                  return lokasyon.contains(searchQuery);
                }).toList();

                if (allLogs.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.menu_book, size: 80, color: AppColors.mutedText),
                        SizedBox(height: 16),
                        Text('Henüz bir uçuş kaydınız yok.', style: TextStyle(color: AppColors.secondaryText)),
                      ],
                    ),
                  );
                }

                if (logs.isEmpty) {
                  return const Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.search_off, size: 80, color: AppColors.mutedText),
                        SizedBox(height: 16),
                        Text('Aramanızla eşleşen uçuş bulunamadı.', style: TextStyle(color: AppColors.secondaryText)),
                      ],
                    ),
                  );
                }

                return ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: logs.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    return _buildLogCard(context, ref, logs[index]);
                  },
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primaryAccent, size: 28),
        const SizedBox(height: 8),
        Text(value, style: const TextStyle(color: AppColors.primaryText, fontSize: 20, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        Text(label, style: const TextStyle(color: AppColors.mutedText, fontSize: 12, letterSpacing: 1)),
      ],
    );
  }

  Widget _buildLogCard(BuildContext context, WidgetRef ref, Map<String, dynamic> item) {
    final lokasyon = item['lokasyonlar']?['ad'] ?? 'Bilinmeyen Lokasyon';
    final droneMarka = item['dronelar']?['marka'] ?? '';
    final droneModel = item['dronelar']?['model'] ?? 'Bilinmeyen Drone';
    final batarya = item['bataryalar'] != null ? '${item['bataryalar']['batarya_adi']} (${item['bataryalar']['seri_numarasi']})' : 'Belirtilmedi';
    final basarili = item['basarili'] == true;
    final tarih = item['tarih']?.toString().split(' ').first ?? '';

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.mutedText.withValues(alpha: 0.2)),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: basarili ? AppColors.success.withValues(alpha: 0.1) : AppColors.danger.withValues(alpha: 0.1),
            child: Row(
              children: [
                Icon(basarili ? Icons.check_circle : Icons.error, color: basarili ? AppColors.success : AppColors.danger, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(tarih, style: TextStyle(color: basarili ? AppColors.success : AppColors.danger, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                Text(basarili ? 'BAŞARILI' : 'SORUNLU', style: TextStyle(color: basarili ? AppColors.success : AppColors.danger, fontSize: 14, fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  children: [
                    const Icon(Icons.location_on, color: AppColors.secondaryText, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(lokasyon, style: const TextStyle(color: AppColors.primaryText))),
                    const Icon(Icons.flight, color: AppColors.secondaryText, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text('$droneMarka $droneModel', style: const TextStyle(color: AppColors.primaryText))),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.battery_charging_full, color: AppColors.secondaryText, size: 18),
                    const SizedBox(width: 8),
                    Expanded(child: Text(batarya, style: const TextStyle(color: AppColors.secondaryText, fontSize: 13))),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildMiniStat('Süre', '${item['toplam_sure_dakika'] ?? 0} dk'),
                    _buildMiniStat('İrtifa', '${item['maksimum_irtifa_m'] ?? 0} m'),
                    _buildMiniStat('Mesafe', '${item['toplam_mesafe_m'] ?? 0} m'),
                  ],
                ),
              ],
            ),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: IconButton(
              icon: const Icon(Icons.delete, color: AppColors.danger),
              onPressed: () async {
                final confirm = await showDialog<bool>(
                  context: context,
                  builder: (ctx) => AlertDialog(
                    backgroundColor: AppColors.elevatedCard,
                    title: const Text('Kaydı Sil', style: TextStyle(color: AppColors.primaryText)),
                    content: const Text('Bu uçuş kaydını silmek istediğinize emin misiniz?', style: TextStyle(color: AppColors.secondaryText)),
                    actions: [
                      TextButton(onPressed: () => ctx.pop(false), child: const Text('İptal', style: TextStyle(color: AppColors.secondaryText))),
                      TextButton(onPressed: () => ctx.pop(true), child: const Text('SİL', style: TextStyle(color: AppColors.danger))),
                    ],
                  ),
                );
                
                if (confirm == true && context.mounted) {
                  try {
                    await ref.read(flightLogRepositoryProvider).deleteFlightLog(item['id']);
                    ref.invalidate(flightLogListProvider);
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: AppColors.danger));
                    }
                  }
                }
              },
            ),
          )
        ],
      ),
    );
  }

  Widget _buildMiniStat(String label, String value) {
    return Column(
      children: [
        Text(value, style: const TextStyle(color: AppColors.primaryText, fontSize: 14, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: AppColors.mutedText, fontSize: 11)),
      ],
    );
  }
}
