import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/weather_provider.dart';
import 'package:intl/intl.dart';

class WeatherListScreen extends ConsumerWidget {
  const WeatherListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncWeathers = ref.watch(weatherListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: const Text('Atmosfer Raporları', style: TextStyle(color: AppColors.primaryText)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryAccent),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/weather_form'),
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: AppColors.background,
        icon: const Icon(Icons.wb_sunny),
        label: const Text('ATMOSFERİ TARA', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: asyncWeathers.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
        error: (err, stack) => Center(child: Text('Hata: $err', style: const TextStyle(color: AppColors.danger))),
        data: (weathers) {
          if (weathers.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.cloud_off, size: 80, color: AppColors.mutedText),
                  SizedBox(height: 16),
                  Text('Henüz hava durumu raporu almadınız.', style: TextStyle(color: AppColors.secondaryText)),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: weathers.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              return _buildWeatherCard(context, ref, weathers[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildWeatherCard(BuildContext context, WidgetRef ref, Map<String, dynamic> item) {
    final lokasyon = item['lokasyonlar']?['ad'] ?? 'Bilinmeyen Lokasyon';
    
    DateTime? tarih;
    if (item['olusturulma_tarihi'] != null) {
      tarih = DateTime.tryParse(item['olusturulma_tarihi']);
    }
    final tarihStr = tarih != null ? DateFormat('dd.MM.yyyy HH:mm').format(tarih) : '';

    final sicaklik = item['sicaklik_c'] ?? 0;
    final ruzgar = item['ruzgar_hizi_kmh'] ?? 0;
    
    // hava_durumu alanından KP endeksini parse etmeye çalışalım
    final havaDurumuText = item['hava_durumu']?.toString() ?? '';
    double kp = 2.0;
    if (havaDurumuText.contains('KP Endeksi:')) {
      final match = RegExp(r'KP Endeksi:\s*([0-9.]+)').firstMatch(havaDurumuText);
      if (match != null) kp = double.tryParse(match.group(1) ?? '2.0') ?? 2.0;
    }

    Color durumColor = AppColors.success;
    if (ruzgar > 35 || kp > 5) {
      durumColor = AppColors.danger;
    } else if (ruzgar > 20 || kp >= 4) {
      durumColor = AppColors.warning;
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
                Icon(Icons.wb_cloudy, color: durumColor, size: 20),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(lokasyon, style: TextStyle(color: durumColor, fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                Text(tarihStr, style: TextStyle(color: durumColor, fontSize: 12)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMiniStat(Icons.thermostat, '$sicaklik°C', 'Sıcaklık', AppColors.primaryAccent),
                _buildMiniStat(Icons.air, '${ruzgar.toStringAsFixed(1)} km', 'Rüzgar', ruzgar > 25 ? AppColors.danger : AppColors.primaryText),
                _buildMiniStat(Icons.satellite_alt, 'KP $kp', 'Manyetik', kp >= 4 ? AppColors.danger : AppColors.success),
              ],
            ),
          ),
          if (havaDurumuText.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(color: AppColors.elevatedCard, borderRadius: BorderRadius.circular(8)),
                child: Row(
                  children: [
                    const Icon(Icons.wb_twilight, color: Colors.orange, size: 16),
                    const SizedBox(width: 8),
                    Expanded(child: Text(havaDurumuText, style: const TextStyle(color: AppColors.secondaryText, fontSize: 13, fontStyle: FontStyle.italic))),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildMiniStat(IconData icon, String value, String label, Color color) {
    return Column(
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(height: 8),
        Text(value, style: TextStyle(color: color, fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: AppColors.mutedText, fontSize: 12)),
      ],
    );
  }
}
