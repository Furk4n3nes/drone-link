import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/location_provider.dart';
import 'package:drone/features/inventory/widgets/location_detail_bottom_sheet.dart';

final locationSearchQueryProvider = StateProvider.autoDispose<String>((ref) => '');

class LocationListScreen extends ConsumerWidget {
  const LocationListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locationListAsync = ref.watch(locationListProvider);
    final searchQuery = ref.watch(locationSearchQueryProvider).toLowerCase();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        elevation: 0,
        title: const Text('Lokasyonlarım', style: TextStyle(color: AppColors.primaryText)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryAccent),
          onPressed: () => context.pop(),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60.0),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              onChanged: (value) => ref.read(locationSearchQueryProvider.notifier).state = value,
              style: const TextStyle(color: AppColors.primaryText),
              decoration: InputDecoration(
                hintText: 'Lokasyon Ara (Ad, İl, İlçe)...',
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
      floatingActionButton: FloatingActionButton(
        onPressed: () => context.push('/location_form'),
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: AppColors.background,
        child: const Icon(Icons.add_location_alt),
      ),
      body: locationListAsync.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
        error: (err, stack) => Center(child: Text('Hata: $err', style: const TextStyle(color: AppColors.danger))),
        data: (allLocations) {
          final locations = allLocations.where((loc) {
            final ad = (loc['ad'] ?? '').toString().toLowerCase();
            final il = (loc['il'] ?? '').toString().toLowerCase();
            final ilce = (loc['ilce'] ?? '').toString().toLowerCase();
            return ad.contains(searchQuery) || il.contains(searchQuery) || ilce.contains(searchQuery);
          }).toList();

          if (allLocations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.map, size: 80, color: AppColors.mutedText),
                  const SizedBox(height: 16),
                  const Text('Henüz lokasyon kaydetmediniz.', style: TextStyle(color: AppColors.secondaryText)),
                ],
              ),
            );
          }

          if (locations.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.search_off, size: 80, color: AppColors.mutedText),
                  const SizedBox(height: 16),
                  const Text('Aramanızla eşleşen lokasyon bulunamadı.', style: TextStyle(color: AppColors.secondaryText)),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: locations.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final loc = locations[index];
              return _buildLocationCard(context, ref, loc);
            },
          );
        },
      ),
    );
  }

  Widget _buildLocationCard(BuildContext context, WidgetRef ref, Map<String, dynamic> loc) {
    final ad = loc['ad'] ?? 'İsimsiz Lokasyon';
    final il = loc['il'] ?? '';
    final ilce = loc['ilce'] ?? '';
    final tamKonum = (il.isNotEmpty && ilce.isNotEmpty) ? '$ilce, $il' : (il.isNotEmpty ? il : 'Bilinmeyen Konum');
    final durum = loc['cekim_durumu'] ?? 'Kesfedilmedi';
    final tur = loc['lokasyon_turu'] ?? 'Diğer';
    final bool favori = loc['favori'] == true;
    final double lat = double.tryParse(loc['enlem']?.toString() ?? '0') ?? 0;
    final double lng = double.tryParse(loc['boylam']?.toString() ?? '0') ?? 0;

    Color durumColor = AppColors.warning;
    if (durum == 'Çekildi') durumColor = AppColors.success;
    if (durum == 'Çekilecek') durumColor = AppColors.primaryAccent;

    return GestureDetector(
      onTap: () {
        showModalBottomSheet(
          context: context,
          isScrollControlled: true,
          backgroundColor: Colors.transparent,
          builder: (context) => LocationDetailBottomSheet(location: loc),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: favori ? AppColors.primaryAccent.withValues(alpha: 0.5) : AppColors.mutedText.withValues(alpha: 0.1)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // MİNİ HARİTA (THUMBNAIL)
            SizedBox(
              height: 100,
              width: double.infinity,
              child: FlutterMap(
                options: MapOptions(
                  initialCenter: LatLng(lat, lng),
                  initialZoom: 14.0,
                  interactionOptions: const InteractionOptions(flags: InteractiveFlag.none),
                ),
                children: [
                  TileLayer(
                    urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                    userAgentPackageName: 'com.example.drone',
                  ),
                  MarkerLayer(
                    markers: [
                      Marker(
                        point: LatLng(lat, lng),
                        width: 30,
                        height: 30,
                        child: const Icon(Icons.location_on, color: AppColors.primaryAccent, size: 30),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // KART İÇERİĞİ
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              ad,
                              style: const TextStyle(color: AppColors.primaryText, fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 6),
                            Row(
                              children: [
                                const Icon(Icons.location_on, color: AppColors.mutedText, size: 14),
                                const SizedBox(width: 4),
                                Text(tamKonum, style: const TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                              ],
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        icon: Icon(
                          favori ? Icons.star : Icons.star_border,
                          color: favori ? Colors.amber : AppColors.mutedText,
                          size: 28,
                        ),
                        onPressed: () async {
                          await ref.read(locationRepositoryProvider).toggleFavorite(loc['id'], favori);
                          ref.invalidate(locationListProvider);
                        },
                        padding: EdgeInsets.zero,
                        constraints: const BoxConstraints(),
                      ),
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
                          const Icon(Icons.category, color: AppColors.mutedText, size: 14),
                          const SizedBox(width: 4),
                          Text(tur, style: const TextStyle(color: AppColors.mutedText, fontSize: 12)),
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
}
