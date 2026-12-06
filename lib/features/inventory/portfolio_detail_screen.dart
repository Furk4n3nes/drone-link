import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/portfolio_provider.dart';
import 'package:drone/core/services/media_provider.dart';
import 'package:url_launcher/url_launcher.dart';

class PortfolioDetailScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> portfolio;
  const PortfolioDetailScreen({super.key, required this.portfolio});

  @override
  ConsumerState<PortfolioDetailScreen> createState() => _PortfolioDetailScreenState();
}

class _PortfolioDetailScreenState extends ConsumerState<PortfolioDetailScreen> {
  void _showAddMediaSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => _buildMediaSelectionSheet(),
    );
  }

  Widget _buildMediaSelectionSheet() {
    return Container(
      height: MediaQuery.of(context).size.height * 0.7,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          const Text('Galeriden Medya Seç', style: TextStyle(color: AppColors.primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
          const SizedBox(height: 16),
          Expanded(
            child: Consumer(
              builder: (context, ref, child) {
                final mediaAsync = ref.watch(mediaListProvider);
                
                return mediaAsync.when(
                  loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
                  error: (e, s) => Center(child: Text('Hata: $e')),
                  data: (mediaList) {
                    if (mediaList.isEmpty) return const Center(child: Text('Galeride medya bulunamadı.', style: TextStyle(color: AppColors.secondaryText)));
                    
                    return GridView.builder(
                      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 3,
                        crossAxisSpacing: 8,
                        mainAxisSpacing: 8,
                      ),
                      itemCount: mediaList.length,
                      itemBuilder: (context, index) {
                        final media = mediaList[index];
                        final isVideo = media['dosya_turu']?.contains('video') ?? false;
                        
                        return GestureDetector(
                          onTap: () async {
                            await ref.read(portfolioRepositoryProvider).addMediaToPortfolio(widget.portfolio['id'], media['id']);
                            ref.invalidate(portfolioMediasProvider);
                            if (context.mounted) Navigator.pop(context);
                          },
                          child: Stack(
                            fit: StackFit.expand,
                            children: [
                              if (!isVideo)
                                Image.network(media['dosya_url'], fit: BoxFit.cover)
                              else
                                Container(color: AppColors.elevatedCard, child: const Icon(Icons.videocam, color: AppColors.primaryAccent)),
                              
                              Positioned.fill(
                                child: Container(
                                  color: Colors.black.withValues(alpha: 0.3),
                                  child: const Center(child: Icon(Icons.add_circle_outline, color: Colors.white, size: 32)),
                                ),
                              )
                            ],
                          ),
                        );
                      },
                    );
                  }
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final portfoyId = widget.portfolio['id'];
    final asyncMedias = ref.watch(portfolioMediasProvider(portfoyId));
    final kapak = widget.portfolio['kapak_fotografi_url'];

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: AppColors.elevatedCard,
            expandedHeight: 200,
            pinned: true,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(widget.portfolio['baslik'] ?? 'Portföy', style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
              background: kapak != null
                  ? ColorFiltered(
                      colorFilter: ColorFilter.mode(Colors.black.withValues(alpha: 0.4), BlendMode.darken),
                      child: Image.network(kapak, fit: BoxFit.cover),
                    )
                  : Container(color: AppColors.primaryAccent.withValues(alpha: 0.2)),
            ),
            leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.primaryAccent), onPressed: () => context.pop()),
            actions: [
              IconButton(icon: const Icon(Icons.add_photo_alternate, color: AppColors.primaryAccent), onPressed: _showAddMediaSheet),
            ],
          ),
          
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(widget.portfolio['aciklama'] ?? '', style: const TextStyle(color: AppColors.secondaryText, fontSize: 14)),
            ),
          ),

          asyncMedias.when(
            loading: () => const SliverFillRemaining(child: Center(child: CircularProgressIndicator(color: AppColors.primaryAccent))),
            error: (err, stack) => SliverFillRemaining(child: Center(child: Text('Hata: $err', style: const TextStyle(color: AppColors.danger)))),
            data: (medias) {
              if (medias.isEmpty) {
                return SliverFillRemaining(
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wallpaper, size: 80, color: AppColors.mutedText),
                        const SizedBox(height: 16),
                        const Text('Bu portföye henüz medya eklemediniz.', style: TextStyle(color: AppColors.secondaryText)),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _showAddMediaSheet,
                          icon: const Icon(Icons.add),
                          label: const Text('Medya Ekle'),
                          style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryAccent, foregroundColor: AppColors.background),
                        )
                      ],
                    ),
                  ),
                );
              }

              return SliverPadding(
                padding: const EdgeInsets.all(8),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    mainAxisSpacing: 8,
                    crossAxisSpacing: 8,
                    childAspectRatio: 0.9,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final item = medias[index];
                      final medya = item['medya_dosyalari'];
                      final bool isVideo = medya['dosya_turu']?.contains('video') ?? false;
                      final String url = medya['dosya_url'];

                      return GestureDetector(
                        onTap: () async {
                          final uri = Uri.parse(url);
                          if (await canLaunchUrl(uri)) await launchUrl(uri);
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
                              if (!isVideo)
                                Image.network(url, fit: BoxFit.cover)
                              else
                                Container(color: AppColors.elevatedCard, child: const Icon(Icons.videocam, size: 48, color: AppColors.primaryAccent)),
                              
                              Positioned(
                                top: 4, right: 4,
                                child: IconButton(
                                  icon: const Icon(Icons.remove_circle, color: AppColors.danger),
                                  onPressed: () async {
                                    await ref.read(portfolioRepositoryProvider).removeMediaFromPortfolio(item['id']);
                                    ref.invalidate(portfolioMediasProvider);
                                  },
                                ),
                              )
                            ],
                          ),
                        ),
                      );
                    },
                    childCount: medias.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
