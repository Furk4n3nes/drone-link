import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/media_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class MediaGalleryScreen extends ConsumerWidget {
  const MediaGalleryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncMedia = ref.watch(mediaListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: const Text('Medya Galerisi', style: TextStyle(color: AppColors.primaryText)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.primaryAccent), onPressed: () => context.pop()),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/media_upload'),
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: AppColors.background,
        icon: const Icon(Icons.upload),
        label: const Text('YÜKLE', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: asyncMedia.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
        error: (err, stack) => Center(child: Text('Hata: $err', style: const TextStyle(color: AppColors.danger))),
        data: (mediaList) {
          if (mediaList.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.photo_library, size: 80, color: AppColors.mutedText),
                  SizedBox(height: 16),
                  Text('Henüz bir medya yüklemediniz.', style: TextStyle(color: AppColors.secondaryText)),
                ],
              ),
            );
          }

          return GridView.builder(
            padding: const EdgeInsets.all(12),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 0.8,
            ),
            itemCount: mediaList.length,
            itemBuilder: (context, index) {
              final item = mediaList[index];
              return _buildMediaCard(context, ref, item);
            },
          );
        },
      ),
    );
  }

  Widget _buildMediaCard(BuildContext context, WidgetRef ref, Map<String, dynamic> item) {
    final bool isVideo = item['dosya_turu']?.contains('video') ?? false;
    final String url = item['dosya_url'];
    final String lokasyon = item['lokasyonlar']?['ad'] ?? 'Bilinmeyen Konum';

    return GestureDetector(
      onTap: () async {
        final uri = Uri.parse(url);
        if (await canLaunchUrl(uri)) {
          await launchUrl(uri);
        }
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.elevatedCard),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          fit: StackFit.expand,
          children: [
            // Resim ise göster, video ise ikon
            if (!isVideo)
              Image.network(url, fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.broken_image, color: AppColors.mutedText))
            else
              Container(color: AppColors.elevatedCard, child: const Icon(Icons.videocam, size: 48, color: AppColors.primaryAccent)),

            // Karartma ve Bilgi
            Positioned(
              bottom: 0, left: 0, right: 0,
              child: Container(
                padding: const EdgeInsets.all(8),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    colors: [Colors.black87, Colors.transparent],
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                  )
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(lokasyon, style: const TextStyle(color: AppColors.primaryText, fontSize: 12, fontWeight: FontWeight.bold), maxLines: 1, overflow: TextOverflow.ellipsis),
                    const SizedBox(height: 4),
                    Text(isVideo ? 'Video' : 'Fotoğraf', style: const TextStyle(color: AppColors.primaryAccent, fontSize: 10)),
                  ],
                ),
              ),
            ),
            
            // Sil Butonu
            Positioned(
              top: 4, right: 4,
              child: IconButton(
                icon: const Icon(Icons.delete, color: AppColors.danger, size: 20),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: AppColors.elevatedCard,
                      title: const Text('Sil', style: TextStyle(color: AppColors.primaryText)),
                      content: const Text('Medyayı silmek istiyor musunuz?', style: TextStyle(color: AppColors.secondaryText)),
                      actions: [
                        TextButton(onPressed: () => ctx.pop(false), child: const Text('İptal', style: TextStyle(color: AppColors.secondaryText))),
                        TextButton(onPressed: () => ctx.pop(true), child: const Text('SİL', style: TextStyle(color: AppColors.danger))),
                      ],
                    ),
                  );
                  if (confirm == true) {
                    await ref.read(mediaRepositoryProvider).deleteMedia(item['id'], item['dosya_adi']);
                    ref.invalidate(mediaListProvider);
                  }
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
