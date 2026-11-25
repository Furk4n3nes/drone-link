import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/takeoff_point_provider.dart';

class TakeoffPointListScreen extends ConsumerWidget {
  const TakeoffPointListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPoints = ref.watch(takeoffPointListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: const Text('Kalkış ve İniş Noktaları', style: TextStyle(color: AppColors.primaryText)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryAccent),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/takeoff_point_form'),
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: AppColors.background,
        child: const Icon(Icons.add),
      ),
      body: asyncPoints.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
        error: (err, stack) => Center(child: Text('Hata: $err', style: const TextStyle(color: AppColors.danger))),
        data: (points) {
          if (points.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.flight_takeoff, size: 80, color: AppColors.mutedText),
                  SizedBox(height: 16),
                  Text('Henüz nokta eklemediniz.', style: TextStyle(color: AppColors.secondaryText)),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: points.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final pt = points[index];
              return _buildPointCard(context, ref, pt);
            },
          );
        },
      ),
    );
  }

  Widget _buildPointCard(BuildContext context, WidgetRef ref, Map<String, dynamic> pt) {
    final ad = pt['ad'] ?? 'İsimsiz';
    final tur = pt['nokta_turu'] ?? 'Kalkış';
    final durum = pt['uygunluk_durumu'] ?? 'Bilinmiyor';
    final lokasyonAd = pt['lokasyonlar']?['ad'] ?? 'Bağımsız Nokta';
    final fotoUrl = pt['fotograf_url'];

    IconData tipIcon = Icons.flight_takeoff;
    if (tur == 'İniş') tipIcon = Icons.flight_land;
    if (tur == 'Acil İniş') tipIcon = Icons.warning_amber;

    Color durumColor = AppColors.primaryAccent;
    if (durum == 'Tehlikeli' || durum == 'Uygun Değil') durumColor = AppColors.danger;
    if (durum == 'Uygun') durumColor = AppColors.success;
    if (durum == 'Orta') durumColor = AppColors.warning;

    return GestureDetector(
      onTap: () => _showDetailBottomSheet(context, ref, pt),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.mutedText.withValues(alpha: 0.1)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (fotoUrl != null && fotoUrl.toString().isNotEmpty)
              Image.network(fotoUrl, height: 120, width: double.infinity, fit: BoxFit.cover)
            else
              Container(
                height: 60,
                width: double.infinity,
                color: AppColors.elevatedCard,
                child: Icon(tipIcon, color: AppColors.mutedText.withValues(alpha: 0.5), size: 30),
              ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ad, style: const TextStyle(color: AppColors.primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.place, color: AppColors.secondaryText, size: 14),
                      const SizedBox(width: 4),
                      Text(lokasyonAd, style: const TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(tipIcon, color: AppColors.primaryAccent, size: 16),
                          const SizedBox(width: 4),
                          Text(tur, style: const TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                        decoration: BoxDecoration(
                          color: durumColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: durumColor.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          durum,
                          style: TextStyle(color: durumColor, fontSize: 11, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailBottomSheet(BuildContext context, WidgetRef ref, Map<String, dynamic> pt) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.secondaryBackground,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(pt['ad'] ?? '', style: const TextStyle(color: AppColors.primaryText, fontSize: 22, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text(pt['aciklama'] ?? 'Açıklama yok', style: const TextStyle(color: AppColors.secondaryText)),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await ref.read(takeoffPointRepositoryProvider).deletePoint(pt['id']);
                        ref.invalidate(takeoffPointListProvider);
                        if (context.mounted) context.pop();
                      },
                      icon: const Icon(Icons.delete, color: AppColors.danger),
                      label: const Text('SİL', style: TextStyle(color: AppColors.danger)),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: () {
                        context.pop();
                        context.push('/takeoff_point_form', extra: pt);
                      },
                      icon: const Icon(Icons.edit, color: AppColors.background),
                      label: const Text('GÜNCELLE', style: TextStyle(color: AppColors.background)),
                      style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryAccent),
                    ),
                  ),
                ],
              )
            ],
          ),
        ),
      ),
    );
  }
}
