import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/portfolio_provider.dart';
import 'package:drone/core/services/flight_log_provider.dart';

final portfolioSearchQueryProvider = StateProvider.autoDispose<String>((ref) => '');

class PortfolioListScreen extends ConsumerWidget {
  const PortfolioListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final asyncPortfolios = ref.watch(portfolioListProvider);
    final searchQuery = ref.watch(portfolioSearchQueryProvider).toLowerCase();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: const Text('Portföylerim', style: TextStyle(color: AppColors.primaryText)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.primaryAccent), onPressed: () => context.pop()),
        actions: [
          IconButton(
            icon: const Icon(Icons.auto_awesome, color: AppColors.primaryAccent),
            tooltip: 'Otonom Uçuştan Portföy Üret',
            onPressed: () => _showAutonomousSheet(context, ref),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(60.0),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: TextField(
              onChanged: (value) => ref.read(portfolioSearchQueryProvider.notifier).state = value,
              style: const TextStyle(color: AppColors.primaryText),
              decoration: InputDecoration(
                hintText: 'Portföy Ara (Başlık)...',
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => context.push('/portfolio_form'),
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: AppColors.background,
        icon: const Icon(Icons.add_to_photos),
        label: const Text('YENİ PORTFÖY', style: TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: asyncPortfolios.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
        error: (err, stack) => Center(child: Text('Hata: $err', style: const TextStyle(color: AppColors.danger))),
        data: (allPortfolios) {
          final portfolios = allPortfolios.where((p) {
            final baslik = (p['baslik'] ?? '').toString().toLowerCase();
            return baslik.contains(searchQuery);
          }).toList();

          if (allPortfolios.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.collections, size: 80, color: AppColors.mutedText),
                  SizedBox(height: 16),
                  Text('Henüz bir portföy (albüm) oluşturmadınız.', style: TextStyle(color: AppColors.secondaryText)),
                ],
              ),
            );
          }

          if (portfolios.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.search_off, size: 80, color: AppColors.mutedText),
                  SizedBox(height: 16),
                  Text('Aramanızla eşleşen portföy bulunamadı.', style: TextStyle(color: AppColors.secondaryText)),
                ],
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: portfolios.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              return _buildPortfolioCard(context, ref, portfolios[index]);
            },
          );
        },
      ),
    );
  }

  Widget _buildPortfolioCard(BuildContext context, WidgetRef ref, Map<String, dynamic> item) {
    final baslik = item['baslik'] ?? 'İsimsiz Portföy';
    final aciklama = item['aciklama'] ?? '';
    final kapak = item['kapak_fotografi_url'];
    final yayinda = item['herkese_acik'] == true;

    return GestureDetector(
      onTap: () {
        context.push('/portfolio_detail', extra: item);
      },
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primaryAccent.withValues(alpha: 0.3)),
          image: kapak != null
              ? DecorationImage(image: NetworkImage(kapak), fit: BoxFit.cover, colorFilter: ColorFilter.mode(Colors.black.withValues(alpha: 0.5), BlendMode.darken))
              : null,
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            // İçerik
            Positioned(
              bottom: 16, left: 16, right: 16,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(baslik, style: const TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  if (aciklama.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Text(aciklama, style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontSize: 12), maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Icon(yayinda ? Icons.public : Icons.public_off, color: yayinda ? AppColors.success : AppColors.warning, size: 14),
                      const SizedBox(width: 4),
                      Text(yayinda ? 'Yayında' : 'Gizli', style: TextStyle(color: yayinda ? AppColors.success : AppColors.warning, fontSize: 12, fontWeight: FontWeight.bold)),
                      const SizedBox(width: 12),
                      const Icon(Icons.remove_red_eye, color: Colors.white70, size: 14),
                      const SizedBox(width: 4),
                      Text('${item['goruntulenme_sayisi'] ?? 0}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                      const SizedBox(width: 12),
                      const Icon(Icons.photo_library, color: Colors.white70, size: 14),
                      const SizedBox(width: 4),
                      Text('${item['portfoy_medyalari'] != null && item['portfoy_medyalari'] is List && item['portfoy_medyalari'].isNotEmpty ? item['portfoy_medyalari'][0]['count'] ?? 0 : 0}', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ],
              ),
            ),
            // Sil Butonu
            Positioned(
              top: 8, right: 8,
              child: IconButton(
                icon: const Icon(Icons.delete, color: AppColors.danger),
                onPressed: () async {
                  final confirm = await showDialog<bool>(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: AppColors.elevatedCard,
                      title: const Text('Sil', style: TextStyle(color: AppColors.primaryText)),
                      content: const Text('Bu portföyü silmek istiyor musunuz? (İçindeki fotoğraflar galerinizde kalacaktır)', style: TextStyle(color: AppColors.secondaryText)),
                      actions: [
                        TextButton(onPressed: () => ctx.pop(false), child: const Text('İptal', style: TextStyle(color: AppColors.secondaryText))),
                        TextButton(onPressed: () => ctx.pop(true), child: const Text('SİL', style: TextStyle(color: AppColors.danger))),
                      ],
                    ),
                  );
                  if (confirm == true && context.mounted) {
                    await ref.read(portfolioRepositoryProvider).deletePortfolio(item['id']);
                    ref.invalidate(portfolioListProvider);
                  }
                },
              ),
            )
          ],
        ),
      ),
    );
  }

  void _showAutonomousSheet(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(16),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            const Icon(Icons.auto_awesome, size: 48, color: AppColors.primaryAccent),
            const SizedBox(height: 16),
            const Text('Otonom Vitrin Üret', style: TextStyle(color: AppColors.primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            const Text('Seçtiğiniz uçuşa ait (önceden yüklenmiş) tüm medyaları bularak otomatik bir portföy albümü oluşturur.', style: TextStyle(color: AppColors.secondaryText), textAlign: TextAlign.center),
            const SizedBox(height: 16),
            
            Expanded(
              child: Consumer(
                builder: (context, ref, child) {
                  final flightLogs = ref.watch(flightLogListProvider);
                  
                  return flightLogs.when(
                    loading: () => const Center(child: CircularProgressIndicator()),
                    error: (e, s) => Center(child: Text('Hata: $e')),
                    data: (flights) {
                      if (flights.isEmpty) return const Center(child: Text('Geçmiş uçuş kaydı bulunamadı.', style: TextStyle(color: AppColors.secondaryText)));
                      
                      return ListView.builder(
                        itemCount: flights.length,
                        itemBuilder: (context, index) {
                          final f = flights[index];
                          final lokasyon = f['lokasyonlar']?['ad'] ?? 'Bilinmeyen Lokasyon';
                          
                          return Card(
                            color: AppColors.elevatedCard,
                            child: ListTile(
                              leading: const Icon(Icons.flight, color: AppColors.primaryAccent),
                              title: Text('$lokasyon Uçuşu', style: const TextStyle(color: AppColors.primaryText)),
                              subtitle: Text(f['tarih'] ?? '', style: const TextStyle(color: AppColors.secondaryText)),
                              trailing: ElevatedButton(
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.primaryAccent, foregroundColor: AppColors.background),
                                onPressed: () async {
                                  Navigator.pop(ctx);
                                  
                                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Yapay zeka portföyü hazırlıyor...')));
                                  
                                  await ref.read(portfolioRepositoryProvider).createAutonomousPortfolioFromFlight(f);
                                  ref.invalidate(portfolioListProvider);
                                  
                                  if (context.mounted) {
                                    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Otonom Vitrin başarıyla oluşturuldu!'), backgroundColor: AppColors.success));
                                  }
                                },
                                child: const Text('ÜRET'),
                              ),
                            ),
                          );
                        },
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
