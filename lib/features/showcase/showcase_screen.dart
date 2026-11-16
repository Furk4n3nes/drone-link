import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:drone/core/services/storage_service.dart';

class ShowcaseScreen extends ConsumerStatefulWidget {
  const ShowcaseScreen({super.key});

  @override
  ConsumerState<ShowcaseScreen> createState() => _ShowcaseScreenState();
}

class _ShowcaseScreenState extends ConsumerState<ShowcaseScreen> {
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  final List<Map<String, String>> _showcaseItems = [
    {
      'image': 'images/resim1.png',
      'title': 'PROFESYONEL UÇUŞ KONTROLÜ',
      'subtitle': 'DJI RC 2 deneyimini aratmayan, tamamen profesyonel, yüksek kontrastlı ve harita merkezli kokpit tasarımı.',
    },
    {
      'image': 'images/resim2.png',
      'title': 'GELİŞMİŞ SAHA ANALİZİ',
      'subtitle': 'Uçuş öncesi arazi yüksekliği (MSL/AGL), hava sahası kısıtlamaları ve güneş açısı (Golden Hour) analizi.',
    },
    {
      'image': 'images/resim3.png',
      'title': 'RÜZGAR VE RİSK MOTORU',
      'subtitle': 'Saatlik rüzgar yönü, şiddeti ve çevresel tehlikeleri (enerji hatları, yapılar) değerlendiren akıllı risk sistemi.',
    },
    {
      'image': 'images/resim4.png',
      'title': 'SİNEMATİK ÇEKİM PLANLARI',
      'subtitle': 'Establishing, Orbit, Reveal ve Tracking gibi hazır çekim rotalarıyla kusursuz sinematografik sonuçlar.',
    },
    {
      'image': 'images/resim5.png',
      'title': 'BATARYA VE ENVANTER YÖNETİMİ',
      'subtitle': 'Dronelarınızı ve bataryalarınızı döngü sayılarına kadar takip edin, uçuş öncesi batarya kullanım planınızı yapın.',
    },
    {
      'image': 'images/resim6.png',
      'title': 'PORTFÖYÜNÜZÜ SERGİLEYİN',
      'subtitle': 'Tamamladığınız uçuşları ve medya dosyalarınızı portföyünüze ekleyin, müşterilerinizle paylaşın.',
    },
  ];

  void _finishOnboarding() async {
    final storageService = ref.read(storageServiceProvider);
    await storageService.setHasSeenOnboarding();
    if (mounted) {
      context.go('/home');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemCount: _showcaseItems.length,
            itemBuilder: (context, index) {
              return Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(
                    _showcaseItems[index]['image']!,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          AppColors.background.withValues(alpha: 0.2),
                          AppColors.background.withValues(alpha: 0.8),
                          AppColors.background,
                        ],
                        stops: const [0.0, 0.6, 1.0],
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 32.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.end,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: List.generate(
                      _showcaseItems.length,
                      (index) => AnimatedContainer(
                        duration: 300.ms,
                        margin: const EdgeInsets.only(right: 8),
                        height: 4,
                        width: _currentIndex == index ? 24 : 8,
                        decoration: BoxDecoration(
                          color: _currentIndex == index
                              ? AppColors.primaryAccent
                              : AppColors.mutedText,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 32),
                  Text(
                    _showcaseItems[_currentIndex]['title']!,
                    style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                          color: AppColors.primaryAccent,
                          letterSpacing: 1.2,
                        ),
                  ).animate(key: ValueKey(_currentIndex)).fadeIn().slideY(begin: 0.2, end: 0),
                  const SizedBox(height: 16),
                  Text(
                    _showcaseItems[_currentIndex]['subtitle']!,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                          color: AppColors.secondaryText,
                          height: 1.5,
                        ),
                  ).animate(key: ValueKey('sub_$_currentIndex')).fadeIn(delay: 100.ms).slideY(begin: 0.2, end: 0),
                  const SizedBox(height: 48),
                  Row(
                    children: [
                      Expanded(
                        child: ElevatedButton(
                          onPressed: () {
                            if (_currentIndex < _showcaseItems.length - 1) {
                              _pageController.nextPage(
                                duration: 400.ms,
                                curve: Curves.easeInOut,
                              );
                            } else {
                              _finishOnboarding();
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primaryAccent,
                            foregroundColor: AppColors.background,
                          ),
                          child: Text(
                            _currentIndex == _showcaseItems.length - 1
                                ? 'BAŞLA'
                                : 'İLERİ',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                      if (_currentIndex < _showcaseItems.length - 1) ...[
                        const SizedBox(width: 16),
                        TextButton(
                          onPressed: () {
                            _finishOnboarding();
                          },
                          child: const Text(
                            'ATLA',
                            style: TextStyle(color: AppColors.secondaryText),
                          ),
                        ),
                      ]
                    ],
                  )
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
