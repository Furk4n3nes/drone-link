import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/drone_provider.dart';

class DroneDetailBottomSheet extends ConsumerWidget {
  final Map<String, dynamic> drone;

  const DroneDetailBottomSheet({super.key, required this.drone});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ad = drone['model'] ?? 'Bilinmeyen Model';
    final marka = drone['marka'] ?? 'Bilinmeyen Marka';
    final imageUrl = drone['resim_url'];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.secondaryBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      constraints: BoxConstraints(
        maxHeight: MediaQuery.of(context).size.height * 0.9,
      ),
      child: Column(
        children: [
          // Kapak Resmi
          Container(
            height: 250,
            width: double.infinity,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              color: AppColors.card,
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              fit: StackFit.expand,
              children: [
                if (imageUrl != null && imageUrl.toString().isNotEmpty)
                  Image.network(imageUrl, fit: BoxFit.cover)
                else
                  const Icon(Icons.flight, size: 80, color: AppColors.mutedText),
                
                // Geri Butonu gibi bir kapama butonu
                Positioned(
                  top: 16,
                  right: 16,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: AppColors.primaryAccent),
                    onPressed: () => context.pop(),
                    style: IconButton.styleFrom(backgroundColor: Colors.black45),
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    ad,
                    style: const TextStyle(color: AppColors.primaryText, fontSize: 28, fontWeight: FontWeight.bold),
                  ),
                  Text(
                    marka,
                    style: const TextStyle(color: AppColors.secondaryText, fontSize: 16, letterSpacing: 1.2),
                  ),
                  
                  const SizedBox(height: 24),
                  const Text('Teknik Bilgiler', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  
                  _buildDetailRow(Icons.scale, 'Ağırlık', '${drone['agirlik_gram'] ?? '?'} gr'),
                  _buildDetailRow(Icons.timer, 'Uçuş Süresi', '${drone['maksimum_ucus_suresi_dakika'] ?? '?'} dk'),
                  _buildDetailRow(Icons.speed, 'Yatay Hız', '${drone['maksimum_yatay_hiz_ms'] ?? '?'} m/s'),
                  _buildDetailRow(Icons.air, 'Rüzgar Dayanımı', '${drone['maksimum_ruzgara_dayanim_kmh'] ?? '?'} km/h'),
                  _buildDetailRow(Icons.camera_alt, 'Kamera Modeli', drone['kamera_modeli'] ?? 'Yok'),
                  _buildDetailRow(Icons.hd, 'Kamera Çözünürlüğü', drone['kamera_cozunurlugu'] ?? 'Yok'),
                  
                  const SizedBox(height: 24),
                  const Text('Donanım', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  
                  _buildFeatureRow('Gimbal', drone['gimbal_var'] ?? false),
                  _buildFeatureRow('Engel Algılama', drone['engel_algilama_var'] ?? false),
                  _buildFeatureRow('GPS', drone['gps_var'] ?? false),
                  
                  const SizedBox(height: 48),
                ],
              ),
            ),
          ),
          
          // Sil ve Güncelle Butonları
          Container(
            padding: const EdgeInsets.all(16),
            color: AppColors.elevatedCard,
            child: SafeArea(
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: () async {
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (c) => AlertDialog(
                            backgroundColor: AppColors.card,
                            title: const Text('Emin misiniz?', style: TextStyle(color: AppColors.primaryText)),
                            content: const Text('Bu drone kalıcı olarak silinecek.', style: TextStyle(color: AppColors.secondaryText)),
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
                            await ref.read(droneRepositoryProvider).deleteDrone(drone['id']);
                            ref.invalidate(droneListProvider);
                            if (context.mounted) context.pop();
                          } catch (e) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
                            }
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
                        context.pop(); // Modalı kapat
                        context.push('/drone_form', extra: drone); // Güncelleme formunu aç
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
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(icon, color: AppColors.mutedText, size: 20),
          const SizedBox(width: 16),
          Text(label, style: const TextStyle(color: AppColors.secondaryText)),
          const Spacer(),
          Text(value, style: const TextStyle(color: AppColors.primaryText, fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildFeatureRow(String label, bool value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12.0),
      child: Row(
        children: [
          Icon(
            value ? Icons.check_circle : Icons.cancel,
            color: value ? AppColors.success : AppColors.danger,
            size: 20,
          ),
          const SizedBox(width: 16),
          Text(label, style: const TextStyle(color: AppColors.primaryText)),
        ],
      ),
    );
  }
}
