import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/risk_provider.dart';
import 'package:intl/intl.dart';

class RiskListScreen extends ConsumerWidget {
  const RiskListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncRisks = ref.watch(riskListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: const Text('Risk Değerlendirmeleri', style: TextStyle(color: AppColors.primaryText)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryAccent),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/risk_form'),
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: AppColors.background,
        icon: const Icon(Icons.analytics),
        label: const Text('YENİ AI ANALİZİ', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: asyncRisks.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
        error: (err, stack) => Center(child: Text('Hata: $err', style: const TextStyle(color: AppColors.danger))),
        data: (risks) {
          if (risks.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.shield_outlined, size: 80, color: AppColors.mutedText),
                  SizedBox(height: 16),
                  Text('Henüz analiz yapmadınız.', style: TextStyle(color: AppColors.secondaryText)),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: risks.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final risk = risks[index];
              return _buildRiskCard(context, ref, risk);
            },
          );
        },
      ),
    );
  }

  Widget _buildRiskCard(BuildContext context, WidgetRef ref, Map<String, dynamic> risk) {
    final lokasyon = risk['lokasyonlar']?['ad'] ?? 'Bilinmeyen Lokasyon';
    final toplamRisk = risk['toplam_risk'] ?? 'Orta';
    final int skor = risk['risk_puani'] ?? 50;
    
    DateTime? tarih;
    if (risk['analiz_tarihi'] != null) {
      tarih = DateTime.tryParse(risk['analiz_tarihi']);
    }
    final tarihStr = tarih != null ? DateFormat('dd.MM.yyyy HH:mm').format(tarih) : '';

    Color skorColor = AppColors.warning;
    if (skor >= 80) {
      skorColor = AppColors.success;
    } else if (skor >= 50) {
      skorColor = AppColors.warning;
    } else {
      skorColor = AppColors.danger;
    }

    return GestureDetector(
      onTap: () => _showDetailBottomSheet(context, ref, risk, skorColor),
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.mutedText.withValues(alpha: 0.1)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Row(
          children: [
            // Skor Kutusu
            Container(
              width: 100,
              height: 100,
              color: skorColor.withValues(alpha: 0.15),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    skor.toString(),
                    style: TextStyle(color: skorColor, fontSize: 36, fontWeight: FontWeight.w900, height: 1.0),
                  ),
                  const Text('SKOR', style: TextStyle(color: AppColors.secondaryText, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
                ],
              ),
            ),
            
            // Detaylar
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lokasyon, style: const TextStyle(color: AppColors.primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.shield, size: 14, color: AppColors.secondaryText),
                        const SizedBox(width: 4),
                        Text('Sonuç: $toplamRisk', style: TextStyle(color: skorColor, fontSize: 14, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(Icons.access_time, size: 14, color: AppColors.mutedText),
                        const SizedBox(width: 4),
                        Text(tarihStr, style: const TextStyle(color: AppColors.mutedText, fontSize: 12)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailBottomSheet(BuildContext context, WidgetRef ref, Map<String, dynamic> risk, Color skorColor) {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.secondaryBackground,
      isScrollControlled: true,
      builder: (ctx) => SafeArea(
        child: DraggableScrollableSheet(
          initialChildSize: 0.8,
          minChildSize: 0.5,
          maxChildSize: 0.95,
          expand: false,
          builder: (_, controller) => Padding(
            padding: const EdgeInsets.all(24),
            child: ListView(
              controller: controller,
              children: [
                Center(
                  child: Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(shape: BoxShape.circle, color: skorColor.withValues(alpha: 0.1), border: Border.all(color: skorColor, width: 4)),
                    child: Text(
                      risk['risk_puani']?.toString() ?? '50',
                      style: TextStyle(color: skorColor, fontSize: 48, fontWeight: FontWeight.w900),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Center(
                  child: Text(
                    risk['toplam_risk']?.toString().toUpperCase() ?? '',
                    style: TextStyle(color: skorColor, fontSize: 24, fontWeight: FontWeight.bold, letterSpacing: 2),
                  ),
                ),
                const SizedBox(height: 32),
                
                const Text('AI ANALİZ NOTU', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold, letterSpacing: 1)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(color: AppColors.elevatedCard, borderRadius: BorderRadius.circular(12)),
                  child: Text(risk['analiz_notu'] ?? 'Not bulunamadı', style: const TextStyle(color: AppColors.primaryText, fontSize: 16, height: 1.5)),
                ),
                
                const SizedBox(height: 24),
                const Text('DETAYLI PARAMETRELER', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold, letterSpacing: 1)),
                const SizedBox(height: 12),
                
                _buildParamRow('Hava Riski', risk['hava_riski']),
                _buildParamRow('Rüzgar Riski', risk['ruzgar_riski']),
                _buildParamRow('Yağış Riski', risk['yagis_riski']),
                _buildParamRow('Görüş Riski', risk['gorus_riski']),
                _buildParamRow('Fiziksel Engel Riski', risk['engel_riski']),
                _buildParamRow('GPS Sinyal Riski', risk['gps_riski']),
                
                const SizedBox(height: 32),
                OutlinedButton.icon(
                  onPressed: () async {
                    await ref.read(riskRepositoryProvider).deleteRisk(risk['id']);
                    ref.invalidate(riskListProvider);
                    if (context.mounted) context.pop();
                  },
                  icon: const Icon(Icons.delete, color: AppColors.danger),
                  label: const Text('BU ANALİZİ SİL', style: TextStyle(color: AppColors.danger)),
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildParamRow(String title, dynamic val) {
    final value = val?.toString() ?? 'Bilinmiyor';
    Color c = AppColors.success;
    if (value == 'Kritik') {
      c = AppColors.danger;
    } else if (value == 'Yüksek') {
      c = Colors.orange;
    } else if (value == 'Orta') {
      c = Colors.yellow;
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: const TextStyle(color: AppColors.secondaryText, fontSize: 15)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: c.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: c.withValues(alpha: 0.3)),
            ),
            child: Text(value, style: TextStyle(color: c, fontSize: 13, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }
}
