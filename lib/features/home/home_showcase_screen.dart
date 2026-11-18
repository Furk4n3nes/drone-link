import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:drone/core/services/portfolio_provider.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeShowcaseScreen extends ConsumerStatefulWidget {
  const HomeShowcaseScreen({super.key});

  @override
  ConsumerState<HomeShowcaseScreen> createState() => _HomeShowcaseScreenState();
}

class _HomeShowcaseScreenState extends ConsumerState<HomeShowcaseScreen>
    with SingleTickerProviderStateMixin {
  late final MapController _mapController;
  late final AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _mapController = MapController();

    // Haritayı yavaşça döndürmek ve hafifçe kaydırmak için animasyon
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 40),
    )..repeat(reverse: true);

    _animationController.addListener(() {
      if (_mapController.camera.zoom != 0) {
        // Sürekli yavaş bir hareket simüle edelim (hafif sağa sola kayma)
        final value = _animationController.value; // 0 ile 1 arası
        final lat = 41.0082 + (value * 0.02); // Enlemde küçük değişim
        final lng = 28.9784 + (value * 0.02); // Boylamda küçük değişim

        _mapController.move(LatLng(lat, lng), 13.0);
      }
    });
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final publicPortfoliosAsync = ref.watch(publicPortfoliosProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Üst Kapak Resmi (Yeni Eklenen)
              Stack(
                children: [
                  Container(
                    height: 280,
                    decoration: BoxDecoration(
                      image: DecorationImage(
                        image: const AssetImage(
                          'images/resim5.png',
                        ), // Uçuş/Drone resmi
                        fit: BoxFit.cover,
                        colorFilter: ColorFilter.mode(
                          Colors.black.withValues(
                            alpha: 0.5,
                          ), // Karanlık filtre
                          BlendMode.darken,
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 30,
                    left: 20,
                    right: 20,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Sınırları\nGökyüzünde Çizin',
                          style: GoogleFonts.inter(
                            fontSize: 34,
                            fontWeight: FontWeight.w900,
                            color: Colors.white,
                            height: 1.1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: AppColors.primaryAccent.withValues(
                              alpha: 0.2,
                            ),
                            border: Border.all(
                              color: AppColors.primaryAccent.withValues(
                                alpha: 0.5,
                              ),
                            ),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'Profesyoneller İçin Tasarlandı',
                            style: TextStyle(
                              color: AppColors.primaryAccent,
                              fontWeight: FontWeight.w600,
                              fontSize: 12,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // 2. Harita ve Teaser Alanı (Hareketli Harita)
              Container(
                height: 280,
                margin: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.3),
                      blurRadius: 15,
                      offset: const Offset(0, 8),
                    ),
                  ],
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Hareketli Harita
                    FlutterMap(
                      mapController: _mapController,
                      options: const MapOptions(
                        initialCenter: LatLng(41.0082, 28.9784),
                        initialZoom: 13.0,
                        interactionOptions: InteractionOptions(
                          flags: InteractiveFlag.none,
                        ), // Kullanıcı etkileşimi kapalı
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.example.drone',
                        ),
                      ],
                    ),

                    // Bulanıklık ve Karartma
                    Positioned.fill(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 5.0, sigmaY: 5.0),
                        child: Container(
                          color: Colors.black.withValues(
                            alpha: 0.5,
                          ), // Haritayı biraz daha kararttık ki kilit iyi görünsün
                        ),
                      ),
                    ),

                    // Üstündeki Yazı ve CTA
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(
                              Icons.lock_person,
                              size: 40,
                              color: AppColors.primaryAccent,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Uçuş Bölgelerini Keşfetmek\nİçin Giriş Yapın',
                              style: GoogleFonts.inter(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 20),
                            SizedBox(
                              width: double.infinity,
                              height: 48,
                              child: ElevatedButton(
                                onPressed: () => context.push('/register'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primaryAccent,
                                  foregroundColor: AppColors.background,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  elevation: 0,
                                ),
                                child: const Text(
                                  'KAYIT OL ve BAŞLA',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 32),

              // 3. Başlık ve Bento Grid
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  children: [
                    Text(
                      'Yeni Nesil\nUçuş Kokpiti',
                      style: GoogleFonts.inter(
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                        height: 1.2,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Tüm operasyonlarınızı tek bir ekrandan, profesyonelce yönetin.',
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        color: AppColors.secondaryText,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 32),

                    // Bento Grid Tasarımı
                    AspectRatio(
                      aspectRatio: 1.5,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            flex: 1,
                            child: _buildFeatureCard(
                              icon: Icons.map,
                              color: AppColors.primaryAccent,
                              title: '3D Uçuş\nPlanlama',
                              subtitle: 'Otonom rotalar çizin.',
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 1,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: _buildFeatureCard(
                                    icon: Icons.cloud,
                                    color: AppColors.warning,
                                    title: 'Canlı Hava',
                                    subtitle: 'Anlık NOTAM ve rüzgar.',
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Expanded(
                                  child: _buildFeatureCard(
                                    icon: Icons.battery_charging_full,
                                    color: AppColors.success,
                                    title: 'Akıllı Batarya',
                                    subtitle: 'Sağlık takibi.',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 48),

              // 4. İlham Alın (Public Portfolios)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Row(
                  children: [
                    const Icon(Icons.explore, color: AppColors.primaryAccent),
                    const SizedBox(width: 8),
                    Text(
                      'İlham Alın',
                      style: GoogleFonts.inter(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Text(
                  'Diğer pilotlar Drone Link kullanarak neler çekmiş?',
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
              const SizedBox(height: 16),

              // Portföy Slider
              SizedBox(
                height: 220,
                child: publicPortfoliosAsync.when(
                  loading: () => const Center(
                    child: CircularProgressIndicator(
                      color: AppColors.primaryAccent,
                    ),
                  ),
                  error: (e, s) => Center(
                    child: Text(
                      'Yüklenemedi: $e',
                      style: const TextStyle(color: AppColors.danger),
                    ),
                  ),
                  data: (portfolios) {
                    if (portfolios.isEmpty) {
                      return const Center(
                        child: Text(
                          'Henüz paylaşılan portföy yok.',
                          style: TextStyle(color: AppColors.mutedText),
                        ),
                      );
                    }

                    return ListView.separated(
                      padding: const EdgeInsets.symmetric(horizontal: 20.0),
                      scrollDirection: Axis.horizontal,
                      physics: const BouncingScrollPhysics(),
                      itemCount: portfolios.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(width: 16),
                      itemBuilder: (context, index) {
                        return _buildPublicPortfolioCard(context, ref, portfolios[index]);
                      },
                    );
                  },
                ),
              ),

              const SizedBox(height: 100),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard({
    required IconData icon,
    required Color color,
    required String title,
    required String subtitle,
    double? height,
  }) {
    return Container(
      width: double.infinity,
      height: height,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, color: color, size: 28),
          const Spacer(),
          Text(
            title,
            style: GoogleFonts.inter(
              color: AppColors.primaryText,
              fontWeight: FontWeight.bold,
              fontSize: 15,
              height: 1.2,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 12,
            ),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildPublicPortfolioCard(BuildContext context, WidgetRef ref, Map<String, dynamic> portfolio) {
    final title = portfolio['baslik'] ?? 'İsimsiz';
    final locationName = portfolio['lokasyon_adi'] ?? '';
    final kapak = portfolio['kapak_fotografi_url'];
    final yazar = portfolio['profiller']?['ad_soyad'] ?? 'Anonim Pilot';
    final count = portfolio['portfoy_medyalari']?[0]?['count'] ?? 0;
    final views = portfolio['goruntulenme_sayisi'] ?? 0;

    return GestureDetector(
      onTap: () async {
        try {
          // Supabase üzerinden RPC çağrısı ile sayacı artır (Bypass RLS)
          await Supabase.instance.client.rpc(
            'increment_portfolio_view',
            params: {'p_id': portfolio['id']},
          );
          // Provider'ı güncelleyerek ekrana anında yansımasını sağla
          ref.invalidate(publicPortfoliosProvider);
        } catch (e) {
          debugPrint('Görüntülenme sayısı güncellenemedi: $e');
        }

        if (!context.mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Bu albümü ve yüksek çözünürlüklü medyaları detaylı incelemek için kayıt olun!'),
            backgroundColor: AppColors.primaryAccent,
            behavior: SnackBarBehavior.floating,
            action: SnackBarAction(
              label: 'KAYIT OL',
              textColor: AppColors.background,
              onPressed: () => context.push('/register'),
            ),
          ),
        );
      },
      child: Container(
        width: 200,
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.white.withValues(alpha: 0.05)),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Container(
                width: double.infinity,
                color: AppColors.elevatedCard,
                child: kapak != null
                    ? Image.network(kapak, fit: BoxFit.cover)
                    : const Center(
                        child: Icon(
                          Icons.image_not_supported,
                          color: AppColors.mutedText,
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: GoogleFonts.inter(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primaryText,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (locationName.isNotEmpty) ...[
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          size: 12,
                          color: AppColors.primaryAccent,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            locationName,
                            style: const TextStyle(
                              fontSize: 11,
                              color: AppColors.secondaryText,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          '👤 $yazar',
                          style: const TextStyle(
                            fontSize: 10,
                            color: AppColors.mutedText,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.remove_red_eye, size: 12, color: AppColors.mutedText),
                          const SizedBox(width: 2),
                          Text(
                            '$views',
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.mutedText,
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.photo_library, size: 12, color: AppColors.mutedText),
                          const SizedBox(width: 2),
                          Text(
                            '$count',
                            style: const TextStyle(
                              fontSize: 10,
                              color: AppColors.mutedText,
                            ),
                          ),
                        ],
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
