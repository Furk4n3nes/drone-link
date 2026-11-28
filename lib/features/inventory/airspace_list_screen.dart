import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/airspace_provider.dart';
import 'package:intl/intl.dart';

class AirspaceListScreen extends ConsumerWidget {
  const AirspaceListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncAirspaces = ref.watch(airspaceListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: const Text('Hava Sahası & NOTAM', style: TextStyle(color: AppColors.primaryText)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryAccent),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/airspace_form'),
        backgroundColor: AppColors.danger,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.radar),
        label: const Text('HAVA SAHASI TARA', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: asyncAirspaces.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
        error: (err, stack) => Center(child: Text('Hata: $err', style: const TextStyle(color: AppColors.danger))),
        data: (airspaces) {
          if (airspaces.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.flight_takeoff, size: 80, color: AppColors.success),
                  SizedBox(height: 16),
                  Text('Kısıtlama Yok. Hava Sahası Temiz.', style: TextStyle(color: AppColors.secondaryText)),
                ],
              ),
            );
          }

          // Kısıtlamaları Filtrele (Tümü yasaklı kabul ediliyor şimdilik)
          final hasKritik = airspaces.isNotEmpty;

          return Column(
            children: [
              if (hasKritik) _buildKritikBanner(),
              Expanded(
                child: ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: airspaces.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 16),
                  itemBuilder: (context, index) {
                    final airspace = airspaces[index];
                    return _buildAirspaceCard(context, ref, airspace);
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildKritikBanner() {
    return Container(
      width: double.infinity,
      color: AppColors.danger,
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 24),
      child: const Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.warning, color: Colors.white, size: 28),
              SizedBox(width: 12),
              Text('KRİTİK UYARI', style: TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 2)),
              SizedBox(width: 12),
              Icon(Icons.warning, color: Colors.white, size: 28),
            ],
          ),
          SizedBox(height: 8),
          Text(
            'Seçilen uçuş alanlarında hava sahası kısıtlaması (NFZ) bulundu!',
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
          ),
        ],
      ),
    );
  }

  Widget _buildAirspaceCard(BuildContext context, WidgetRef ref, Map<String, dynamic> item) {
    final lokasyon = item['lokasyonlar']?['ad'] ?? 'Bilinmeyen Lokasyon';
    final baslik = item['baslik'] ?? 'Uyarı';
    final tur = item['uyari_turu'] ?? 'NOTAM';
    final kaynak = item['kaynak'] ?? 'Bilinmiyor';
    
    DateTime? tarih;
    if (item['olusturulma_tarihi'] != null) {
      tarih = DateTime.tryParse(item['olusturulma_tarihi']);
    }
    final tarihStr = tarih != null ? DateFormat('dd.MM.yyyy HH:mm').format(tarih) : '';

    IconData tipIcon = Icons.warning;
    if (tur.contains('Havalimanı') || tur.contains('CTR')) {
      tipIcon = Icons.local_airport;
    } else if (tur.contains('Askeri')) {
      tipIcon = Icons.security;
    } else if (tur.contains('Heliport')) {
      tipIcon = Icons.flight_takeoff;
    }

    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.danger.withValues(alpha: 0.3)),
        boxShadow: [BoxShadow(color: AppColors.danger.withValues(alpha: 0.1), blurRadius: 10)],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            color: AppColors.danger.withValues(alpha: 0.1),
            child: Row(
              children: [
                Icon(tipIcon, color: AppColors.danger, size: 24),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(tur.toUpperCase(), style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.bold, letterSpacing: 1)),
                ),
                Text(tarihStr, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(baslik, style: const TextStyle(color: AppColors.primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.place, color: AppColors.secondaryText, size: 14),
                    const SizedBox(width: 4),
                    Text(lokasyon, style: const TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                  ],
                ),
                const SizedBox(height: 16),
                Container(height: 1, color: AppColors.mutedText.withValues(alpha: 0.2)),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.radar, color: AppColors.mutedText, size: 14),
                        const SizedBox(width: 4),
                        Text('Kaynak: $kaynak', style: const TextStyle(color: AppColors.mutedText, fontSize: 12)),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: AppColors.danger),
                      onPressed: () async {
                        await ref.read(airspaceRepositoryProvider).deleteAirspaceWarning(item['id']);
                        ref.invalidate(airspaceListProvider);
                      },
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
