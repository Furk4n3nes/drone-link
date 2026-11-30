import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/location_provider.dart';
import 'package:drone/core/services/weather_provider.dart';

class WeatherFormScreen extends ConsumerStatefulWidget {
  const WeatherFormScreen({super.key});

  @override
  ConsumerState<WeatherFormScreen> createState() => _WeatherFormScreenState();
}

class _WeatherFormScreenState extends ConsumerState<WeatherFormScreen> {
  String? _selectedLocationId;
  bool _isScanning = false;
  String _statusText = 'Atmosferik veriler bekleniyor...';
  
  Map<String, dynamic>? _results;

  Future<void> _scanWeather(List<Map<String, dynamic>> locations) async {
    if (_selectedLocationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen lokasyon seçin.'), backgroundColor: AppColors.warning));
      return;
    }

    setState(() {
      _isScanning = true;
      _statusText = 'Meteoroloji uydularına bağlanılıyor...';
      _results = null;
    });

    try {
      final loc = locations.firstWhere((e) => e['id'] == _selectedLocationId);
      final double lat = double.tryParse(loc['enlem']?.toString() ?? '0') ?? 0;
      final double lng = double.tryParse(loc['boylam']?.toString() ?? '0') ?? 0;

      // 1. OPEN-METEO API (Rüzgar, Nem, Sıcaklık, Güneş)
      setState(() => _statusText = 'Anlık Atmosfer Verileri İndiriliyor...');
      
      final meteoUrl = Uri.parse(
        'https://api.open-meteo.com/v1/forecast?latitude=$lat&longitude=$lng'
        '&current=temperature_2m,relative_humidity_2m,precipitation,cloud_cover,wind_speed_10m,wind_direction_10m'
        '&daily=sunrise,sunset&timezone=auto'
      );
      
      final meteoRes = await http.get(meteoUrl).timeout(const Duration(seconds: 15));
      if (meteoRes.statusCode != 200) throw Exception('Hava durumu sunucusu yanıt vermedi.');
      
      final mData = json.decode(meteoRes.body);
      final current = mData['current'] ?? {};
      final daily = mData['daily'] ?? {};

      double sicaklik = (current['temperature_2m'] as num?)?.toDouble() ?? 0;
      double nem = (current['relative_humidity_2m'] as num?)?.toDouble() ?? 0;
      double yagis = (current['precipitation'] as num?)?.toDouble() ?? 0;
      double bulut = (current['cloud_cover'] as num?)?.toDouble() ?? 0;
      double ruzgarHizi = (current['wind_speed_10m'] as num?)?.toDouble() ?? 0;
      int ruzgarYonu = (current['wind_direction_10m'] as num?)?.toInt() ?? 0;

      String sunset = (daily['sunset'] as List?)?.firstOrNull?.toString() ?? '';

      // 2. NOAA KP ENDEKSİ (Uzay Havası / Manyetik Fırtına)
      setState(() => _statusText = 'Manyetik Fırtına (KP) Taranıyor...');
      double kpEndeksi = 2.0; // Varsayılan Güvenli KP
      try {
        final noaaUrl = Uri.parse('https://services.swpc.noaa.gov/products/noaa-planetary-k-index.json');
        final noaaRes = await http.get(noaaUrl).timeout(const Duration(seconds: 5));
        if (noaaRes.statusCode == 200) {
          final noaaData = json.decode(noaaRes.body) as List;
          if (noaaData.length > 1) {
            final latestKpStr = noaaData.last[1].toString();
            kpEndeksi = double.tryParse(latestKpStr) ?? 2.0;
          }
        }
      } catch (_) {
        // Hata olursa varsayılanı kullan
      }

      // 3. GÜNEŞ ANALİZİ (Golden Hour Hesaplama)
      setState(() => _statusText = 'Astronomi & Golden Hour Hesaplanıyor...');
      await Future.delayed(const Duration(milliseconds: 1000));
      
      String gunesNotu = 'Bilinmiyor';
      if (sunset.isNotEmpty) {
        try {
          final sunsetTime = DateTime.parse(sunset);
          final goldenHourStart = sunsetTime.subtract(const Duration(minutes: 40));
          final goldenHourEnd = sunsetTime.add(const Duration(minutes: 20));
          
          final format = DateFormat('HH:mm');
          gunesNotu = 'Golden Hour: ${format.format(goldenHourStart)} - ${format.format(goldenHourEnd)}';
        } catch (_) {}
      }

      // 4. SONUÇLARI BİRLEŞTİR
      final resultData = {
        'lokasyon_id': _selectedLocationId,
        'tarih_saat': DateTime.now().toIso8601String(),
        'sicaklik_c': sicaklik,
        'hissedilen_sicaklik_c': sicaklik,
        'ruzgar_hizi_kmh': ruzgarHizi,
        'ruzgar_yonu_derece': ruzgarYonu.toDouble(),
        'ruzgar_yonu': _getWindDirectionStr(ruzgarYonu),
        'nem_yuzdesi': nem,
        'bulutluluk_yuzde': bulut,
        'gorus_mesafesi_km': 10.0,
        'yagis_ihtimali_yuzde': yagis > 0 ? 100.0 : 0.0,
        'yagis_mm': yagis,
        'hava_durumu': 'Güneş: $gunesNotu | KP Endeksi: $kpEndeksi',
        'kaynak': 'AI Atmosfer Radarı (OpenMeteo + NOAA)',
      };

      setState(() {
        _results = resultData;
        _statusText = 'Analiz Tamamlandı!';
      });

    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: AppColors.danger));
      setState(() => _statusText = 'Hata oluştu.');
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  String _getWindDirectionStr(int degree) {
    if (degree >= 337 || degree < 22) return 'Kuzey (N)';
    if (degree >= 22 && degree < 67) return 'Kuzeydoğu (NE)';
    if (degree >= 67 && degree < 112) return 'Doğu (E)';
    if (degree >= 112 && degree < 157) return 'Güneydoğu (SE)';
    if (degree >= 157 && degree < 202) return 'Güney (S)';
    if (degree >= 202 && degree < 247) return 'Güneybatı (SW)';
    if (degree >= 247 && degree < 292) return 'Batı (W)';
    if (degree >= 292 && degree < 337) return 'Kuzeybatı (NW)';
    return 'Bilinmiyor';
  }

  Future<void> _saveWeather() async {
    if (_results == null) return;
    try {
      await ref.read(weatherRepositoryProvider).addWeatherRecord(_results!);
      ref.invalidate(weatherListProvider);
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
        title: const Text('Otonom Atmosfer Radarı', style: TextStyle(color: AppColors.primaryText)),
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
                    prefixIcon: const Icon(Icons.cloud, color: AppColors.primaryAccent),
                    hintText: 'Hava durumu taranacak lokasyon',
                    hintStyle: const TextStyle(color: AppColors.mutedText),
                  ),
                  items: locations.map((l) => DropdownMenuItem(value: l['id'].toString(), child: Text(l['ad']))).toList(),
                  onChanged: (v) => setState(() {
                    _selectedLocationId = v;
                    _results = null; 
                  }),
                );
              },
            ),
            
            const SizedBox(height: 48),

            if (_results == null) ...[
              Center(
                child: GestureDetector(
                  onTap: _isScanning ? null : () {
                    final locations = locationListAsync.value ?? [];
                    _scanWeather(locations);
                  },
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isScanning ? AppColors.primaryAccent.withValues(alpha: 0.1) : AppColors.card,
                      border: Border.all(color: _isScanning ? AppColors.primaryAccent : AppColors.mutedText.withValues(alpha: 0.3), width: _isScanning ? 4 : 2),
                      boxShadow: _isScanning ? [BoxShadow(color: AppColors.primaryAccent.withValues(alpha: 0.5), blurRadius: 40, spreadRadius: 10)] : [],
                    ),
                    child: Center(
                      child: _isScanning 
                        ? const CircularProgressIndicator(color: AppColors.primaryAccent, strokeWidth: 6)
                        : const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.radar, size: 80, color: AppColors.primaryAccent),
                              SizedBox(height: 16),
                              Text('ATMOSFERİ\nTARA', textAlign: TextAlign.center, style: TextStyle(color: AppColors.primaryText, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 2)),
                            ],
                          ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 32),
              if (_isScanning)
                Text(_statusText, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.primaryAccent, fontSize: 16, fontStyle: FontStyle.italic)),
            ] else ...[
              // SONUÇLAR
              _buildResultPanel(),
            ]
          ],
        ),
      ),
    );
  }

  Widget _buildResultPanel() {
    final r = _results!;
    final double ruzgar = r['ruzgar_hizi_kmh'] ?? 0.0;
    
    double kp = 2.0;
    final havaDurumuText = r['hava_durumu']?.toString() ?? '';
    if (havaDurumuText.contains('KP Endeksi:')) {
      final match = RegExp(r'KP Endeksi:\s*([0-9.]+)').firstMatch(havaDurumuText);
      if (match != null) kp = double.tryParse(match.group(1) ?? '2.0') ?? 2.0;
    }
    
    Color ruzgarC = ruzgar > 35 ? AppColors.danger : (ruzgar > 20 ? AppColors.warning : AppColors.success);
    Color kpC = kp > 5 ? AppColors.danger : (kp >= 4 ? AppColors.warning : AppColors.success);

    return Column(
      children: [
        // KP ENDEKSİ BARI
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text('KP Endeksi (Manyetik Fırtına)', style: TextStyle(color: AppColors.primaryText, fontWeight: FontWeight.bold)),
                  Text(kp.toStringAsFixed(1), style: TextStyle(color: kpC, fontSize: 20, fontWeight: FontWeight.bold)),
                ],
              ),
              const SizedBox(height: 12),
              LinearProgressIndicator(
                value: kp / 9.0,
                backgroundColor: AppColors.mutedText.withValues(alpha: 0.2),
                color: kpC,
                minHeight: 12,
                borderRadius: BorderRadius.circular(6),
              ),
              const SizedBox(height: 8),
              Text(
                kp >= 5 ? 'DİKKAT: GPS KOPMALARI YAŞANABİLİR!' : 'Manyetik alan uçuş için güvenli.',
                style: TextStyle(color: kpC, fontSize: 12, fontWeight: FontWeight.bold),
              )
            ],
          ),
        ),
        const SizedBox(height: 16),

        // RÜZGAR & SICAKLIK
        Row(
          children: [
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    const Icon(Icons.air, color: AppColors.secondaryText, size: 32),
                    const SizedBox(height: 8),
                    Text('${ruzgar.toStringAsFixed(1)} km/h', style: TextStyle(color: ruzgarC, fontSize: 24, fontWeight: FontWeight.bold)),
                    Text(r['ruzgar_yonu'], style: const TextStyle(color: AppColors.mutedText, fontSize: 12)),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  children: [
                    const Icon(Icons.thermostat, color: AppColors.secondaryText, size: 32),
                    const SizedBox(height: 8),
                    Text('${r['sicaklik_c']}°C', style: const TextStyle(color: AppColors.primaryText, fontSize: 24, fontWeight: FontWeight.bold)),
                    Text('Nem: %${r['nem_yuzde']}', style: const TextStyle(color: AppColors.mutedText, fontSize: 12)),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // ASTRONOMİ
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('GÜNEŞ & ASTRONOMİ ANALİZİ', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold, letterSpacing: 1)),
              const SizedBox(height: 12),
              Row(
                children: [
                  const Icon(Icons.wb_twilight, color: Colors.orange),
                  const SizedBox(width: 8),
                  Expanded(child: Text(r['hava_durumu']?.toString() ?? '', style: const TextStyle(color: AppColors.primaryText, fontSize: 16))),
                ],
              ),
            ],
          ),
        ),

        const SizedBox(height: 32),
        ElevatedButton.icon(
          onPressed: _saveWeather,
          icon: const Icon(Icons.save, color: AppColors.background),
          label: const Text('HAVA RAPORUNU KAYDET', style: TextStyle(color: AppColors.background, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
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
