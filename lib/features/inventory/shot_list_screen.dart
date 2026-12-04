import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/shot_list_provider.dart';

class ShotListScreen extends ConsumerWidget {
  const ShotListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncLists = ref.watch(shotListsProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: const Text('Çekim Listeleri', style: TextStyle(color: AppColors.primaryText)),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.primaryAccent),
          onPressed: () => context.pop(),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/shot_list_form'),
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: AppColors.background,
        icon: const Icon(Icons.video_library),
        label: const Text('YENİ ÇEKİM LİSTESİ', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: asyncLists.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
        error: (err, stack) => Center(child: Text('Hata: $err', style: const TextStyle(color: AppColors.danger))),
        data: (lists) {
          if (lists.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.movie_creation, size: 80, color: AppColors.mutedText),
                  SizedBox(height: 16),
                  Text('Henüz bir çekim listesi oluşturmadınız.', style: TextStyle(color: AppColors.secondaryText)),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: lists.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              return _buildListCard(context, ref, lists[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildListCard(BuildContext context, WidgetRef ref, Map<String, dynamic> item) {
    final ad = item['ad'] ?? 'İsimsiz Liste';
    final lokasyon = item['lokasyonlar']?['ad'] ?? 'Lokasyon Belirtilmedi';
    final durum = item['durum'] ?? 'Taslak';

    return GestureDetector(
      onTap: () {
        context.push('/shot_detail', extra: item);
      },
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primaryAccent.withValues(alpha: 0.3)),
          boxShadow: [BoxShadow(color: AppColors.primaryAccent.withValues(alpha: 0.05), blurRadius: 10)],
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              color: AppColors.primaryAccent.withValues(alpha: 0.1),
              child: Row(
                children: [
                  const Icon(Icons.movie, color: AppColors.primaryAccent, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(ad, style: const TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(durum, style: const TextStyle(color: AppColors.secondaryText, fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.location_on, color: AppColors.secondaryText, size: 18),
                      const SizedBox(width: 8),
                      Expanded(child: Text(lokasyon, style: const TextStyle(color: AppColors.primaryText))),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      _buildStat('Süre Hedefi', '${item['hedef_sure_dakika'] ?? 0} dk'),
                      _buildStat('Çekim Türü', item['cekim_turu'] ?? 'Genel'),
                      IconButton(
                        icon: const Icon(Icons.delete, color: AppColors.danger),
                        onPressed: () async {
                          final confirm = await showDialog<bool>(
                            context: context,
                            builder: (ctx) => AlertDialog(
                              backgroundColor: AppColors.elevatedCard,
                              title: const Text('Listeyi Sil', style: TextStyle(color: AppColors.primaryText)),
                              content: const Text('Bu çekim listesini silmek istediğinize emin misiniz?', style: TextStyle(color: AppColors.secondaryText)),
                              actions: [
                                TextButton(onPressed: () => ctx.pop(false), child: const Text('İptal', style: TextStyle(color: AppColors.secondaryText))),
                                TextButton(onPressed: () => ctx.pop(true), child: const Text('SİL', style: TextStyle(color: AppColors.danger))),
                              ],
                            ),
                          );
                          
                          if (confirm == true && context.mounted) {
                            await ref.read(shotListRepositoryProvider).deleteShotList(item['id']);
                            ref.invalidate(shotListsProvider);
                          }
                        },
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

  Widget _buildStat(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: const TextStyle(color: AppColors.primaryText, fontSize: 14, fontWeight: FontWeight.bold)),
        const SizedBox(height: 2),
        Text(label, style: const TextStyle(color: AppColors.mutedText, fontSize: 11)),
      ],
    );
  }
}
