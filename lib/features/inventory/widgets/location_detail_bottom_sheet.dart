import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/location_provider.dart';

class LocationDetailBottomSheet extends ConsumerWidget {
  final Map<String, dynamic> location;

  const LocationDetailBottomSheet({super.key, required this.location});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ad = location['ad'] ?? 'İsimsiz Lokasyon';
    final aciklama = location['aciklama'] ?? 'Açıklama bulunmuyor.';
    final lat = double.tryParse(location['enlem']?.toString() ?? '0') ?? 0;
    final lng = double.tryParse(location['boylam']?.toString() ?? '0') ?? 0;
    final pos = LatLng(lat, lng);

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.secondaryBackground,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.9),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Üstteki Harita Görünümü
          Container(
            height: 200,
            decoration: const BoxDecoration(
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
              color: AppColors.card,
            ),
            clipBehavior: Clip.antiAlias,
            child: Stack(
              children: [
                FlutterMap(
                  options: MapOptions(
                    initialCenter: pos,
                    initialZoom: 13.0,
                    interactionOptions: const InteractionOptions(flags: InteractiveFlag.none), // Harita sabit dursun
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.drone',
                    ),
                    MarkerLayer(
                      markers: [
                        Marker(
                          point: pos,
                          width: 40,
                          height: 40,
                          child: const Icon(Icons.location_on, color: AppColors.primaryAccent, size: 40),
                        ),
                      ],
                    ),
                  ],
                ),
                Positioned(
                  top: 16,
                  right: 16,
                  child: IconButton(
                    icon: const Icon(Icons.close, color: AppColors.primaryAccent),
                    onPressed: () => context.pop(),
                    style: IconButton.styleFrom(backgroundColor: Colors.black54),
                  ),
                ),
              ],
            ),
          ),
          
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ad, style: const TextStyle(color: AppColors.primaryText, fontSize: 24, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 8),
                  Text(aciklama, style: const TextStyle(color: AppColors.secondaryText, fontSize: 14)),
                  const SizedBox(height: 24),
                  
                  const Text('Lokasyon Bilgileri', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _buildDetailRow(Icons.map, 'İl / İlçe', '${location['il'] ?? '-'} / ${location['ilce'] ?? '-'}'),
                  _buildDetailRow(Icons.my_location, 'Koordinat', '${lat.toStringAsFixed(4)}, ${lng.toStringAsFixed(4)}'),
                  _buildDetailRow(Icons.landscape, 'Deniz Seviyesi Yüks.', '${location['deniz_seviyesinden_yukseklik_m'] ?? '?'} m'),
                  _buildDetailRow(Icons.flight_takeoff, 'Güvenli İrtifa', '${location['varsayilan_guvenli_irtifa_m'] ?? '?'} m'),
                  _buildDetailRow(Icons.category, 'Tür', location['lokasyon_turu'] ?? '-'),
                  _buildDetailRow(Icons.camera_alt, 'Çekim Durumu', location['cekim_durumu'] ?? '-'),
                  
                  const SizedBox(height: 32),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (c) => AlertDialog(
                                backgroundColor: AppColors.card,
                                title: const Text('Sil?', style: TextStyle(color: AppColors.primaryText)),
                                content: const Text('Lokasyon kalıcı olarak silinecek.', style: TextStyle(color: AppColors.secondaryText)),
                                actions: [
                                  TextButton(onPressed: () => context.pop(false), child: const Text('İPTAL')),
                                  TextButton(onPressed: () => context.pop(true), child: const Text('SİL', style: TextStyle(color: AppColors.danger))),
                                ],
                              ),
                            );
                            
                            if (confirm == true) {
                              try {
                                await ref.read(locationRepositoryProvider).deleteLocation(location['id']);
                                ref.invalidate(locationListProvider);
                                if (context.mounted) context.pop();
                              } catch (e) {
                                if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e')));
                              }
                            }
                          },
                          icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                          label: const Text('SİL', style: TextStyle(color: AppColors.danger)),
                          style: OutlinedButton.styleFrom(side: const BorderSide(color: AppColors.danger), padding: const EdgeInsets.symmetric(vertical: 16)),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: () {
                            context.pop();
                            context.push('/location_form', extra: location);
                          },
                          icon: const Icon(Icons.edit, color: AppColors.background),
                          label: const Text('GÜNCELLE', style: TextStyle(color: AppColors.background, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryAccent, padding: const EdgeInsets.symmetric(vertical: 16)),
                        ),
                      ),
                    ],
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.mutedText, size: 18),
          const SizedBox(width: 12),
          Text(label, style: const TextStyle(color: AppColors.secondaryText, fontSize: 13)),
          const Spacer(),
          Text(value, style: const TextStyle(color: AppColors.primaryText, fontWeight: FontWeight.w500, fontSize: 13)),
        ],
      ),
    );
  }
}
