import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/hazard_provider.dart';

class HazardListScreen extends ConsumerWidget {
  const HazardListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncHazards = ref.watch(hazardListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: const Text('Fiziksel Engeller & Tehlikeler', style: TextStyle(color: AppColors.primaryText)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryAccent),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/hazard_form'),
        backgroundColor: AppColors.danger,
        foregroundColor: AppColors.primaryText,
        child: const Icon(Icons.warning),
      ),
      body: asyncHazards.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
        error: (err, stack) => Center(child: Text('Hata: $err', style: const TextStyle(color: AppColors.danger))),
        data: (hazards) {
          if (hazards.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.security, size: 80, color: AppColors.mutedText),
                  SizedBox(height: 16),
                  Text('Güvenli bölge. Kayıtlı tehlike yok.', style: TextStyle(color: AppColors.secondaryText)),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: hazards.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final hazard = hazards[index];
              return _buildHazardCard(context, ref, hazard);
            },
          );
        },
      ),
    );
  }

  Widget _buildHazardCard(BuildContext context, WidgetRef ref, Map<String, dynamic> hazard) {
    final tur = hazard['tehlike_turu'] ?? 'Bilinmeyen';
    final risk = hazard['risk_seviyesi'] ?? 'Orta';
    final lokasyon = hazard['lokasyonlar']?['ad'] ?? 'Bağımsız Nokta';
    final dogrulandi = hazard['pilot_tarafindan_dogrulandi'] == true;
    final mesafe = hazard['mesafe_m']?.toString() ?? '?';

    IconData tipIcon = Icons.warning;
    if (tur.contains('Gerilim')) {
      tipIcon = Icons.electrical_services;
    } else if (tur.contains('Ağaç')) {
      tipIcon = Icons.park;
    } else if (tur.contains('Bina')) {
      tipIcon = Icons.location_city;
    } else if (tur.contains('Verici')) {
      tipIcon = Icons.cell_tower;
    } else if (tur.contains('Kuş')) {
      tipIcon = Icons.pets;
    }

    Color riskColor = AppColors.warning;
    if (risk == 'Kritik') {
      riskColor = const Color(0xFFD32F2F); // Darker red
    } else if (risk == 'Yüksek') {
      riskColor = AppColors.danger;
    } else if (risk == 'Düşük') {
      riskColor = AppColors.success;
    }

    return GestureDetector(
      onTap: () => _showDetailBottomSheet(context, ref, hazard),
      child: Container(
        decoration: BoxDecoration(
          color: risk == 'Kritik' ? riskColor.withValues(alpha: 0.1) : AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: risk == 'Kritik' ? riskColor : AppColors.mutedText.withValues(alpha: 0.1),
            width: risk == 'Kritik' ? 2 : 1,
          ),
          boxShadow: risk == 'Kritik'
              ? [BoxShadow(color: riskColor.withValues(alpha: 0.3), blurRadius: 12, spreadRadius: 1)]
              : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            // Top banner
            Container(
              height: 4,
              width: double.infinity,
              color: riskColor,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: riskColor.withValues(alpha: 0.2),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(tipIcon, color: riskColor, size: 24),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              tur,
                              style: const TextStyle(color: AppColors.primaryText, fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(Icons.place, color: AppColors.secondaryText, size: 14),
                                const SizedBox(width: 4),
                                Text(lokasyon, style: const TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                                const SizedBox(width: 12),
                                const Icon(Icons.straighten, color: AppColors.secondaryText, size: 14),
                                const SizedBox(width: 4),
                                Text('$mesafe m', style: const TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      // Check icon if verified
                      if (dogrulandi)
                        const Icon(Icons.verified, color: AppColors.primaryAccent, size: 28),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(height: 1, color: AppColors.mutedText.withValues(alpha: 0.2)),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        hazard['aciklama']?.toString().isNotEmpty == true 
                            ? hazard['aciklama']!.length > 30 ? '${hazard['aciklama']!.substring(0, 30)}...' : hazard['aciklama'] 
                            : 'Açıklama yok',
                        style: const TextStyle(color: AppColors.mutedText, fontSize: 12),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                        decoration: BoxDecoration(
                          color: riskColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: riskColor.withValues(alpha: 0.3)),
                        ),
                        child: Text(
                          'RİSK: ${risk.toUpperCase()}',
                          style: TextStyle(color: riskColor, fontSize: 11, fontWeight: FontWeight.bold, letterSpacing: 1),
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

  void _showDetailBottomSheet(BuildContext context, WidgetRef ref, Map<String, dynamic> hazard) {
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
              Row(
                children: [
                  const Icon(Icons.warning_amber, color: AppColors.danger, size: 30),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(hazard['tehlike_turu'] ?? '', style: const TextStyle(color: AppColors.primaryText, fontSize: 22, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _buildDetailRow('Risk Seviyesi', hazard['risk_seviyesi'] ?? 'Orta'),
              _buildDetailRow('Yükseklik', '${hazard['yukseklik_m'] ?? '?'} metre'),
              _buildDetailRow('Merkeze Uzaklık', '${hazard['mesafe_m'] ?? '?'} metre'),
              _buildDetailRow('Kaynak', hazard['kaynak'] ?? 'Belirtilmemiş'),
              const SizedBox(height: 16),
              const Text('Açıklama:', style: TextStyle(color: AppColors.secondaryText, fontSize: 14)),
              const SizedBox(height: 4),
              Text(hazard['aciklama'] ?? 'Yok', style: const TextStyle(color: AppColors.primaryText, fontSize: 16)),
              const SizedBox(height: 24),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        await ref.read(hazardRepositoryProvider).deleteHazard(hazard['id']);
                        ref.invalidate(hazardListProvider);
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
                        context.push('/hazard_form', extra: hazard);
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

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: AppColors.secondaryText, fontSize: 14)),
          Text(value, style: const TextStyle(color: AppColors.primaryText, fontSize: 14, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
