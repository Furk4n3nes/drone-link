import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/battery_provider.dart';

class BatteryDetailBottomSheet extends ConsumerWidget {
  final Map<String, dynamic> battery;
  final String droneName;

  const BatteryDetailBottomSheet({super.key, required this.battery, required this.droneName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ad = battery['batarya_adi'] ?? 'İsimsiz Batarya';
    
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.secondaryBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(ad, style: const TextStyle(color: AppColors.primaryText, fontSize: 24, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 4),
                    Text('Seri No: ${battery['seri_numarasi'] ?? '-'}', style: const TextStyle(color: AppColors.mutedText, fontSize: 12)),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: AppColors.primaryAccent),
                onPressed: () => context.pop(),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          _buildDetailRow(Icons.flight, 'Bağlı Drone', droneName),
          _buildDetailRow(Icons.info_outline, 'Durum', battery['durum'] ?? 'Bilinmiyor'),
          _buildDetailRow(Icons.notes, 'Notlar', battery['notlar'] ?? 'Yok'),
          
          const SizedBox(height: 32),
          
          // Sil ve Güncelle Butonları
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final confirm = await showDialog<bool>(
                      context: context,
                      builder: (c) => AlertDialog(
                        backgroundColor: AppColors.card,
                        title: const Text('Emin misiniz?', style: TextStyle(color: AppColors.primaryText)),
                        content: const Text('Bu batarya kalıcı olarak silinecek.', style: TextStyle(color: AppColors.secondaryText)),
                        actions: [
                          TextButton(onPressed: () => context.pop(false), child: const Text('İPTAL')),
                          TextButton(
                            onPressed: () => context.pop(true),
                            child: const Text('SİL', style: TextStyle(color: AppColors.danger)),
                          ),
                        ],
                      ),
                    );
                    
                    if (confirm == true) {
                      try {
                        await ref.read(batteryRepositoryProvider).deleteBattery(battery['id']);
                        ref.invalidate(batteryListProvider);
                        if (context.mounted) context.pop();
                      } catch (e) {
                        if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
                      }
                    }
                  },
                  icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                  label: const Text('SİL', style: TextStyle(color: AppColors.danger)),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: AppColors.danger),
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.pop();
                    context.push('/battery_form', extra: battery);
                  },
                  icon: const Icon(Icons.edit, color: AppColors.background),
                  label: const Text('GÜNCELLE', style: TextStyle(color: AppColors.background, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryAccent,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.mutedText, size: 20),
          const SizedBox(width: 16),
          Text(label, style: const TextStyle(color: AppColors.secondaryText)),
          const Spacer(),
          Expanded(
            flex: 2,
            child: Text(
              value,
              style: const TextStyle(color: AppColors.primaryText, fontWeight: FontWeight.w500),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}
