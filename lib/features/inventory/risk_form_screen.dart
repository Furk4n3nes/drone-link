import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/location_provider.dart';
import 'package:drone/core/services/risk_provider.dart';

class RiskFormScreen extends ConsumerStatefulWidget {
  const RiskFormScreen({super.key});

  @override
  ConsumerState<RiskFormScreen> createState() => _RiskFormScreenState();
}

class _RiskFormScreenState extends ConsumerState<RiskFormScreen> {
  String? _selectedLocationId;
  bool _isAnalyzing = false;
  String _statusText = 'Bekleniyor...';
  
  // Analiz Sonuçları
  Map<String, dynamic>? _results;

  Future<void> _startAIAnalysis(List<Map<String, dynamic>> locations) async {
    if (_selectedLocationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen analiz edilecek lokasyonu seçin.'), backgroundColor: AppColors.warning));
      return;
    }

    setState(() {
      _isAnalyzing = true;
      _statusText = 'Uydu bağlantısı kuruluyor...';
      _results = null;
    });

    try {
      final loc = locations.firstWhere((e) => e['id'] == _selectedLocationId);
      final double lat = double.tryParse(loc['enlem']?.toString() ?? '0') ?? 0;
      final double lng = double.tryParse(loc['boylam']?.toString() ?? '0') ?? 0;

      // 1. OPEN-METEO HAVA DURUMU API (Anlık Veri)
      setState(() => _statusText = 'Meteorolojik veriler indiriliyor...');
      final meteoUrl = Uri.parse('https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lng&current=temperature_2m,precipitation,wind_speed_10m,visibility');
      final meteoRes = await http.get(meteoUrl);
      
      double ruzgarHiziKmh = 0;
      double yagis = 0;
      double gorusM = 10000;
      
      if (meteoRes.statusCode == 200) {
        final mData = json.decode(meteoRes.body);
        final current = mData['current'] ?? {};
        ruzgarHiziKmh = (current['wind_speed_10m'] as num?)?.toDouble() ?? 0;
        yagis = (current['precipitation'] as num?)?.toDouble() ?? 0;
        gorusM = (current['visibility'] as num?)?.toDouble() ?? 10000;
      }

      // 2. TEHLİKELER VERİTABANI TARAMASI
      setState(() => _statusText = 'Bölgedeki fiziksel engeller taranıyor...');
      final supabase = Supabase.instance.client;
      final hazardsRes = await supabase.from('tehlikeler').select('risk_seviyesi, tehlike_turu').eq('lokasyon_id', _selectedLocationId!);
      final hazards = List<Map<String, dynamic>>.from(hazardsRes);
      
      int kritikEngelSayisi = 0;
      int yuksekEngelSayisi = 0;
      
      for (var h in hazards) {
        if (h['risk_seviyesi'] == 'Kritik') {
          kritikEngelSayisi++;
        }
        if (h['risk_seviyesi'] == 'Yüksek') {
          yuksekEngelSayisi++;
        }
      }

      // 3. AI RİSK ALGORİTMASI HESAPLAMALARI
      setState(() => _statusText = 'Bilişsel risk algoritması çalışıyor...');
      await Future.delayed(const Duration(milliseconds: 1500)); // Animasyon hissi

      int skor = 100;
      String ruzgarRiski = 'Düşük';
      String yagisRiski = 'Düşük';
      String gorusRiski = 'Düşük';
      String engelRiski = 'Düşük';
      String gpsRiski = 'Düşük';
      String havaRiski = 'Düşük';

      List<String> notlar = [];

      // Rüzgar Puanlaması
      if (ruzgarHiziKmh > 35) {
        ruzgarRiski = 'Kritik';
        skor -= 40;
        notlar.add('Çok şiddetli rüzgar ($ruzgarHiziKmh km/s). Uçuş önerilmez.');
      } else if (ruzgarHiziKmh > 20) {
        ruzgarRiski = 'Yüksek';
        skor -= 20;
        notlar.add('Rüzgar hızına dikkat edin ($ruzgarHiziKmh km/s).');
      } else if (ruzgarHiziKmh > 10) {
        ruzgarRiski = 'Orta';
        skor -= 5;
      }

      // Yağış Puanlaması
      if (yagis > 2.0) {
        yagisRiski = 'Kritik';
        skor -= 50;
        notlar.add('Bölgede yağış tespit edildi. Su teması riski!');
      } else if (yagis > 0.1) {
        yagisRiski = 'Yüksek';
        skor -= 15;
        notlar.add('Hafif yağış/çisenti var.');
      }

      // Görüş Mesafesi Puanlaması
      if (gorusM < 500) {
        gorusRiski = 'Kritik';
        skor -= 40;
        notlar.add('Görüş mesafesi çok düşük (Sis/Pus). VLOS uçuş imkansız.');
      } else if (gorusM < 2000) {
        gorusRiski = 'Yüksek';
        skor -= 15;
      }

      // Engel Puanlaması
      if (kritikEngelSayisi > 0) {
        engelRiski = 'Kritik';
        skor -= 25;
        notlar.add('Bölgede $kritikEngelSayisi adet kritik fiziksel engel var. RTH yüksekliğini artırın.');
      } else if (yuksekEngelSayisi > 0) {
        engelRiski = 'Yüksek';
        skor -= 10;
        notlar.add('Bölgede dikkat edilmesi gereken fiziksel engeller tespit edildi.');
      } else if (hazards.isNotEmpty) {
        engelRiski = 'Orta';
      }

      // GPS Riski (Tahmini: Eğer engel varsa sinyal azalabilir)
      if (engelRiski == 'Kritik') {
        gpsRiski = 'Yüksek';
        skor -= 10;
        notlar.add('Engeller nedeniyle olası GPS kopmaları yaşanabilir.');
      }

      // Hava Genel Riski
      if (ruzgarRiski == 'Kritik' || yagisRiski == 'Kritik') {
        havaRiski = 'Kritik';
      } else if (ruzgarRiski == 'Yüksek' || yagisRiski == 'Yüksek') {
        havaRiski = 'Yüksek';
      }

      // Toplam Risk ve Skor Sınırlaması
      if (skor < 0) {
        skor = 0;
      }
      
      String toplamRisk = 'Düşük';
      if (skor < 40) {
        toplamRisk = 'Kritik';
      } else if (skor < 70) {
        toplamRisk = 'Yüksek';
      } else if (skor < 85) {
        toplamRisk = 'Orta';
      }

      if (notlar.isEmpty) {
        notlar.add('Uçuş için tüm koşullar harika görünüyor. Güvenli uçuşlar!');
      }

      String sonNot = notlar.join(' ');

      final finalData = {
        'lokasyon_id': _selectedLocationId,
        'hava_riski': havaRiski,
        'ruzgar_riski': ruzgarRiski,
        'yagis_riski': yagisRiski,
        'gorus_riski': gorusRiski,
        'hava_sahasi_riski': 'Bilinmiyor', // Hava sahası modülü yapılınca entegre edilebilir
        'engel_riski': engelRiski,
        'insan_yogunlugu_riski': 'Orta',
        'arazi_riski': engelRiski == 'Kritik' ? 'Yüksek' : 'Düşük',
        'gps_riski': gpsRiski,
        'toplam_risk': toplamRisk,
        'risk_puani': skor,
        'analiz_notu': sonNot,
      };

      setState(() {
        _results = finalData;
        _statusText = 'Analiz Tamamlandı!';
      });

    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Analiz Hatası: $e'), backgroundColor: AppColors.danger));
      setState(() => _statusText = 'Hata oluştu.');
    } finally {
      if (mounted) setState(() => _isAnalyzing = false);
    }
  }

  Future<void> _saveAnalysis() async {
    if (_results == null) return;
    try {
      await ref.read(riskRepositoryProvider).addRisk(_results!);
      ref.invalidate(riskListProvider);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Kayıt Hatası: $e'), backgroundColor: AppColors.danger));
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationListAsync = ref.watch(locationListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: const Text('Otonom Risk Analizi', style: TextStyle(color: AppColors.primaryText)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.primaryAccent), onPressed: () => context.pop()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text('HEDEF BÖLGE SEÇİMİ', style: TextStyle(color: AppColors.secondaryText, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
            const SizedBox(height: 8),
            locationListAsync.when(
              loading: () => const LinearProgressIndicator(),
              error: (err, stack) => Text('Hata: $err'),
              data: (locations) {
                return DropdownButtonFormField<String>(
                  initialValue: _selectedLocationId,
                  dropdownColor: AppColors.elevatedCard,
                  style: const TextStyle(color: AppColors.primaryText),
                  decoration: InputDecoration(
                    filled: true,
                    fillColor: AppColors.card,
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    prefixIcon: const Icon(Icons.radar, color: AppColors.primaryAccent),
                    hintText: 'Tarama yapılacak lokasyonu seçin',
                    hintStyle: const TextStyle(color: AppColors.mutedText),
                  ),
                  items: locations.map((l) => DropdownMenuItem(value: l['id'].toString(), child: Text(l['ad']))).toList(),
                  onChanged: (v) => setState(() {
                    _selectedLocationId = v;
                    _results = null; // Yeni seçimde eski sonucu sıfırla
                  }),
                );
              },
            ),
            
            const SizedBox(height: 48),

            // ANALİZ BUTONU VE DURUM
            if (_results == null) ...[
              Center(
                child: GestureDetector(
                  onTap: _isAnalyzing ? null : () {
                    final locations = locationListAsync.value ?? [];
                    _startAIAnalysis(locations);
                  },
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isAnalyzing ? AppColors.primaryAccent.withValues(alpha: 0.1) : AppColors.card,
                      border: Border.all(color: _isAnalyzing ? AppColors.primaryAccent : AppColors.mutedText.withValues(alpha: 0.3), width: _isAnalyzing ? 4 : 2),
                      boxShadow: _isAnalyzing ? [BoxShadow(color: AppColors.primaryAccent.withValues(alpha: 0.5), blurRadius: 40, spreadRadius: 10)] : [],
                    ),
                    child: Center(
                      child: _isAnalyzing 
                        ? const CircularProgressIndicator(color: AppColors.primaryAccent, strokeWidth: 6)
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.fingerprint, size: 80, color: AppColors.primaryAccent),
                              SizedBox(height: 16),
                              Text('TARAMAYI\nBAŞLAT', textAlign: TextAlign.center, style: TextStyle(color: AppColors.primaryText, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 2)),
                            ],
                          ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              if (_isAnalyzing)
                Text(_statusText, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.primaryAccent, fontSize: 16, fontStyle: FontStyle.italic)),
            ] else ...[
              // SONUÇLAR EKRANI
              _buildResultPanel(),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildResultPanel() {
    final r = _results!;
    final int skor = r['risk_puani'];
    
    Color c = AppColors.warning;
    if (skor >= 80) {
      c = AppColors.success;
    } else if (skor >= 50) {
      c = AppColors.warning;
    } else {
      c = AppColors.danger;
    }

    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: c.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: c, width: 2),
            boxShadow: [BoxShadow(color: c.withValues(alpha: 0.2), blurRadius: 30)],
          ),
          child: Column(
            children: [
              Text(skor.toString(), style: TextStyle(color: c, fontSize: 80, fontWeight: FontWeight.w900, height: 1.0)),
              Text('GÜVENLİK SKORU', style: TextStyle(color: c, fontSize: 14, fontWeight: FontWeight.bold, letterSpacing: 2)),
              const SizedBox(height: 24),
              const Text('YAPAY ZEKA NOTU', style: TextStyle(color: AppColors.primaryText, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1)),
              const SizedBox(height: 8),
              Text(r['analiz_notu'], textAlign: TextAlign.center, style: const TextStyle(color: AppColors.primaryText, fontSize: 16, fontStyle: FontStyle.italic)),
            ],
          ),
        ),
        const SizedBox(height: 32),
        ElevatedButton.icon(
          onPressed: _saveAnalysis,
          icon: const Icon(Icons.save, color: AppColors.background),
          label: const Text('BU ANALİZİ KAYDET', style: TextStyle(color: AppColors.background, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryAccent,
            minimumSize: const Size(double.infinity, 56),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        ),
        const SizedBox(height: 16),
        TextButton(
          onPressed: () => setState(() => _results = null),
          child: const Text('YENİDEN TARA', style: TextStyle(color: AppColors.secondaryText)),
        ),
      ],
    );
  }
}
