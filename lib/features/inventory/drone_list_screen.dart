import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/drone_provider.dart';
import 'package:drone/features/inventory/widgets/drone_detail_bottom_sheet.dart';

class DroneListScreen extends ConsumerWidget {
  const DroneListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final droneListAsync = ref.watch(droneListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        elevation: 0,
        title: const Text('Drone Envanterim', style: TextStyle(color: AppColors.primaryText)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryAccent),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Yeni ekleme modunda form sayfasına git
          context.push('/drone_form');
        },
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: AppColors.background,
        child: const Icon(Icons.add),
      ),
      body: droneListAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
        error: (err, stack) => Center(child: Text('Hata: $err', style: const TextStyle(color: AppColors.danger))),
        data: (drones) {
          if (drones.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.flight_outlined, size: 80, color: AppColors.mutedText),
                  const SizedBox(height: 16),
                  const Text('Henüz drone eklemediniz.', style: TextStyle(color: AppColors.secondaryText)),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: drones.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final drone = drones[index];
              return SizedBox(
                height: 240, // Kartın yüksekliğini dengelemek için
                child: _buildDroneCard(context, drone),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildDroneCard(BuildContext context, Map<String, dynamic> drone) {
    final ad = drone['model'] ?? 'Bilinmeyen Model';
    final marka = drone['marka'] ?? 'Bilinmeyen Marka';
    final imageUrl = drone['resim_url'];

    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => DroneDetailBottomSheet(drone: drone),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.3),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Resim Alanı
            Expanded(
              child: Stack(
                fit: StackFit.expand,
                children: [
                  if (imageUrl != null && imageUrl.toString().isNotEmpty)
                    Image.network(
                      imageUrl,
                      fit: BoxFit.cover,
                      errorBuilder: (context, error, stackTrace) => _buildPlaceholderImage(),
                    )
                  else
                    _buildPlaceholderImage(),
                  // Glassmorphism gölgeli isim
                  Positioned(
                    bottom: 0,
                    left: 0,
                    right: 0,
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [
                            Colors.black.withValues(alpha: 0.8),
                            Colors.transparent,
                          ],
                        ),
                      ),
                      child: Text(
                        ad,
                        style: const TextStyle(
                          color: AppColors.primaryText,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            // Alt Bilgi Alanı
            Container(
              padding: const EdgeInsets.all(12),
              color: AppColors.elevatedCard,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 1,
                    width: double.infinity,
                    color: AppColors.mutedText.withValues(alpha: 0.3),
                    margin: const EdgeInsets.only(bottom: 8),
                  ),
                  Row(
                    children: [
                      const Icon(Icons.flight, color: AppColors.mutedText, size: 14),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          marka.toString().toUpperCase(),
                          style: const TextStyle(
                            color: AppColors.mutedText,
                            fontSize: 11,
                            letterSpacing: 1.2,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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

  Widget _buildPlaceholderImage() {
    return Container(
      color: AppColors.background,
      child: const Icon(Icons.flight, size: 48, color: AppColors.mutedText),
    );
  }
}
