import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/flight_plan_provider.dart';
import 'package:drone/core/services/drone_provider.dart';
import 'package:drone/core/services/location_provider.dart';
import 'package:drone/core/services/weather_provider.dart';
import 'package:drone/core/services/airspace_provider.dart';
import 'package:drone/core/services/risk_provider.dart';
import 'package:drone/core/services/battery_provider.dart';

class FlightPlanFormScreen extends ConsumerStatefulWidget {
  const FlightPlanFormScreen({super.key});

  @override
  ConsumerState<FlightPlanFormScreen> createState() => _FlightPlanFormScreenState();
}

class _FlightPlanFormScreenState extends ConsumerState<FlightPlanFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  String _ad = 'Yeni Uçuş Planı';
  String? _selectedLocationId;
  String? _selectedDroneId;
  double _maxIrtifa = 120.0;
  int _tahminiSureDk = 15;
  int _hesaplananBatarya = 1;
  int _sahipOlunanBatarya = 0;
  double _sahipOlunanUcusDk = 0;
  int _ekBataryaIhtiyaci = 0;

  bool _isAnalyzing = false;
  bool _isReady = false;
  
  // Analiz Sonuçları
  bool _havaUygun = false;
  bool _havaSahasiUygun = false;
  bool _riskUygun = false;
  bool _bataryaUygun = false;
  
  String _havaSebebi = '';
  String _havaSahasiSebebi = '';
  String _riskSebebi = '';
  String _bataryaSebebi = '';

  Future<void> _analyzeReadiness() async {
    if (_selectedLocationId == null || _selectedDroneId == null) return;

    setState(() => _isAnalyzing = true);
    await Future.delayed(const Duration(seconds: 1)); // Yapay Zeka Hissi

    // 1. Batarya Uyumluluğu
    final drones = ref.read(droneListProvider).value ?? [];
    final selectedDrone = drones.firstWhere((d) => d['id'] == _selectedDroneId, orElse: () => {});
    final maxSureDk = (selectedDrone['maks_ucus_suresi_dk'] as num?)?.toInt() ?? 30;
    
    // Sahip olunan bataryaları çek
    final allBatteries = ref.read(batteryListProvider).value ?? [];
    final droneBatteries = allBatteries.where((b) => b['drone_id'] == _selectedDroneId).toList();
    _sahipOlunanBatarya = droneBatteries.length;
    
    _sahipOlunanUcusDk = droneBatteries.fold<double>(
      0, (sum, b) => sum + ((b['ucus_suresi_dk'] as num?)?.toDouble() ?? maxSureDk.toDouble())
    );
    
    // %30 güvenlik payı ile batarya başına ortalama uçuş süresi (Taslak hesap)
    final guvenliUcusSuresi = maxSureDk * 0.7;
    _hesaplananBatarya = (_tahminiSureDk / guvenliUcusSuresi).ceil();
    if (_hesaplananBatarya == 0) _hesaplananBatarya = 1;
    
    _ekBataryaIhtiyaci = _hesaplananBatarya - _sahipOlunanBatarya;
    if (_ekBataryaIhtiyaci < 0) _ekBataryaIhtiyaci = 0;
    
    _bataryaUygun = _ekBataryaIhtiyaci == 0;
    _bataryaSebebi = _bataryaUygun 
        ? 'Planlanan süre için envanter yeterli.' 
        : 'Tahmini uçuş süresi için toplam kapasite yetersiz.';

    // 2. Hava Durumu Analizi (Son eklenen hava durumu kaydını al)
    final weathers = ref.read(weatherListProvider).value ?? [];
    final locWeathers = weathers.where((w) => w['lokasyon_id'] == _selectedLocationId).toList();
    _havaUygun = false;
    if (locWeathers.isNotEmpty) {
      final latestWeather = locWeathers.first;
      final ruzgar = (latestWeather['ruzgar_hizi_kmh'] as num?)?.toDouble() ?? 0;
      // Manyetik endeks hava_durumu stringine kayıtlıydı.
      final havaTxt = latestWeather['hava_durumu']?.toString() ?? '';
      double kp = 2.0;
      if (havaTxt.contains('KP Endeksi:')) {
        final match = RegExp(r'KP Endeksi:\s*([0-9.]+)').firstMatch(havaTxt);
        if (match != null) kp = double.tryParse(match.group(1) ?? '2.0') ?? 2.0;
      }
      _havaUygun = ruzgar <= 35 && kp <= 5;
      _havaSebebi = 'Rüzgar: ${ruzgar.toStringAsFixed(1)} km/h | Manyetik KP: ${kp.toStringAsFixed(1)}';
    } else {
      _havaUygun = true; // Veri yoksa manuel uçuşa izin ver
      _havaSebebi = 'Güncel hava durumu verisi bulunamadı.';
    }

    // 3. Hava Sahası (NOTAM) Analizi
    final airspaces = ref.read(airspaceListProvider).value ?? [];
    final locAirspaces = airspaces.where((a) => a['lokasyon_id'] == _selectedLocationId).toList();
    _havaSahasiUygun = locAirspaces.isEmpty; // Herhangi bir uyarı (NFZ) yoksa uygun
    if (_havaSahasiUygun) {
      _havaSahasiSebebi = 'Kısıtlı hava sahası veya NOTAM ihlali yok.';
    } else {
      _havaSahasiSebebi = '${locAirspaces.length} adet hava sahası ihlali veya yasak tespit edildi!';
    }

    // 4. Risk Analizi
    final risks = ref.read(riskListProvider).value ?? [];
    final locRisks = risks.where((r) => r['lokasyon_id'] == _selectedLocationId).toList();
    _riskUygun = true;
    _riskSebebi = 'Risk analizi verisi bulunamadı.';
    if (locRisks.isNotEmpty) {
      final latestRisk = locRisks.first;
      final skor = (latestRisk['risk_skoru'] as num?)?.toDouble() ?? 100;
      _riskUygun = skor >= 50; // Skor 50 ve üzeriyse uçar
      _riskSebebi = 'Bölge Güvenlik Skoru: %${skor.round()}';
    }

    setState(() {
      _isReady = _bataryaUygun && _havaUygun && _havaSahasiUygun && _riskUygun;
      _isAnalyzing = false;
    });
  }

  Future<void> _savePlan() async {
    if (!_formKey.currentState!.validate()) return;
    _formKey.currentState!.save();

    if (_selectedLocationId == null || _selectedDroneId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lokasyon ve Drone seçmek zorunludur!'), backgroundColor: AppColors.danger));
      return;
    }

    try {
      await ref.read(flightPlanRepositoryProvider).addFlightPlan({
        'ad': _ad,
        'lokasyon_id': _selectedLocationId,
        'drone_id': _selectedDroneId,
        'maksimum_irtifa_m': _maxIrtifa,
        'tahmini_ucus_suresi_dakika': _tahminiSureDk,
        'tahmini_batarya_sayisi': _hesaplananBatarya,
        'durum': _isReady ? 'Hazır' : 'Taslak',
      });
      ref.invalidate(flightPlanListProvider);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: AppColors.danger));
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationAsync = ref.watch(locationListProvider);
    final droneAsync = ref.watch(droneListProvider);
    
    // Veritabanından verilerin yüklenmesini tetiklemek için watch ediyoruz.
    ref.watch(batteryListProvider);
    ref.watch(weatherListProvider);
    ref.watch(airspaceListProvider);
    ref.watch(riskListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: const Text('Uçuşa Hazırlık Kokpiti', style: TextStyle(color: AppColors.primaryText)),
        leading: IconButton(icon: const Icon(Icons.close, color: AppColors.primaryAccent), onPressed: () => context.pop()),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                initialValue: _ad,
                decoration: InputDecoration(
                  labelText: 'Görev Adı',
                  filled: true,
                  fillColor: AppColors.card,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                ),
                style: const TextStyle(color: AppColors.primaryText),
                onSaved: (v) => _ad = v ?? 'Yeni Uçuş Planı',
              ),
              const SizedBox(height: 16),

              // LOKASYON & DRONE
              Row(
                children: [
                  Expanded(
                    child: locationAsync.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (err, stack) => Text('Hata: $err'),
                      data: (locations) => DropdownButtonFormField<String>(
                        initialValue: _selectedLocationId,
                        dropdownColor: AppColors.elevatedCard,
                        style: const TextStyle(color: AppColors.primaryText),
                        decoration: InputDecoration(
                          labelText: 'Lokasyon',
                          filled: true,
                          fillColor: AppColors.card,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                        items: locations.map((l) => DropdownMenuItem(value: l['id'].toString(), child: Text(l['ad']))).toList(),
                        onChanged: (v) {
                          setState(() {
                            _selectedLocationId = v;
                            final loc = locations.firstWhere((l) => l['id'].toString() == v, orElse: () => {});
                            final safeAlt = (loc['varsayilan_guvenli_irtifa_m'] as num?)?.toDouble() ?? 120.0;
                            _maxIrtifa = safeAlt > 120 ? 120 : (safeAlt < 10 ? 10 : safeAlt); // 10-120 aralığında tut
                          });
                          _analyzeReadiness();
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: droneAsync.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (err, stack) => Text('Hata: $err'),
                      data: (drones) => DropdownButtonFormField<String>(
                        initialValue: _selectedDroneId,
                        dropdownColor: AppColors.elevatedCard,
                        style: const TextStyle(color: AppColors.primaryText),
                        decoration: InputDecoration(
                          labelText: 'Drone',
                          filled: true,
                          fillColor: AppColors.card,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                        ),
                        items: drones.map((d) => DropdownMenuItem(value: d['id'].toString(), child: Text('${d['marka']} ${d['model']}', overflow: TextOverflow.ellipsis))).toList(),
                        onChanged: (v) {
                          setState(() => _selectedDroneId = v);
                          _analyzeReadiness();
                        },
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),

              // KONTROLLER
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(16)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Yasal Sınır: Maksimum İrtifa', style: TextStyle(color: AppColors.secondaryText, fontWeight: FontWeight.bold)),
                    Slider(
                      value: _maxIrtifa,
                      min: 10,
                      max: 120,
                      divisions: 11,
                      activeColor: AppColors.primaryAccent,
                      label: '${_maxIrtifa.round()} m',
                      onChanged: (v) => setState(() => _maxIrtifa = v),
                    ),
                    Text('Ayarlanan İrtifa: ${_maxIrtifa.round()}m (Yasal sınır: 120m)', style: const TextStyle(color: AppColors.mutedText, fontSize: 12)),
                    const Divider(color: AppColors.mutedText, height: 32),
                    
                    const Text('Tahmini Uçuş Süresi (Dakika)', style: TextStyle(color: AppColors.secondaryText, fontWeight: FontWeight.bold)),
                    Slider(
                      value: _tahminiSureDk.toDouble(),
                      min: 5,
                      max: 120,
                      divisions: 23,
                      activeColor: Colors.orange,
                      label: '$_tahminiSureDk dk',
                      onChanged: (v) {
                        setState(() {
                          _tahminiSureDk = v.round();
                          _analyzeReadiness();
                        });
                      },
                    ),
                    if (_selectedDroneId != null)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: AppColors.primaryAccent.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          'Envanterinizde $_sahipOlunanBatarya batarya var. Toplam uçuş kapasiteniz: ${_sahipOlunanUcusDk.toStringAsFixed(0)} dk.',
                          style: const TextStyle(color: AppColors.primaryAccent, fontSize: 13),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // OTONOM CHECKLIST DASHBOARD
              if (_selectedDroneId != null && _selectedLocationId != null)
                _isAnalyzing
                  ? const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent))
                  : Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: _isReady ? AppColors.success.withValues(alpha: 0.1) : AppColors.danger.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: _isReady ? AppColors.success : AppColors.danger, width: 2),
                        boxShadow: [BoxShadow(color: (_isReady ? AppColors.success : AppColors.danger).withValues(alpha: 0.2), blurRadius: 20)],
                      ),
                      child: Column(
                        children: [
                          Icon(_isReady ? Icons.check_circle : Icons.warning, size: 60, color: _isReady ? AppColors.success : AppColors.danger),
                          const SizedBox(height: 8),
                          Text(
                            _isReady ? 'UÇUŞA HAZIR' : 'UÇUŞ İÇİN GÜVENLİ DEĞİL',
                            style: TextStyle(color: _isReady ? AppColors.success : AppColors.danger, fontSize: 24, fontWeight: FontWeight.w900, letterSpacing: 1.5),
                          ),
                          const SizedBox(height: 20),
                          _buildChecklistItem(
                            Icons.battery_charging_full, 
                            _bataryaUygun ? 'Batarya Yeterli ($_sahipOlunanBatarya Adet)' : '+$_ekBataryaIhtiyaci Ek Batarya Gerekiyor!', 
                            _bataryaSebebi,
                            _bataryaUygun
                          ),
                          _buildChecklistItem(Icons.wb_sunny, 'Hava ve Manyetik Durum', _havaSebebi, _havaUygun),
                          _buildChecklistItem(Icons.policy, 'Hava Sahası (NOTAM)', _havaSahasiSebebi, _havaSahasiUygun),
                          _buildChecklistItem(Icons.security, 'Genel Saha Risk Skoru', _riskSebebi, _riskUygun),
                        ],
                      ),
                    ),

              const SizedBox(height: 32),
              ElevatedButton.icon(
                onPressed: _savePlan,
                icon: const Icon(Icons.flight_takeoff, color: AppColors.background),
                label: Text(_isReady ? 'PLANI ONAYLA' : 'TASLAK OLARAK KAYDET', style: const TextStyle(color: AppColors.background, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: _isReady ? AppColors.primaryAccent : AppColors.mutedText,
                  minimumSize: const Size(double.infinity, 56),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChecklistItem(IconData icon, String label, String subtitle, bool isOk) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 2),
            child: Icon(isOk ? Icons.check_circle : Icons.cancel, color: isOk ? AppColors.success : AppColors.danger, size: 24),
          ),
          const SizedBox(width: 12),
          Icon(icon, color: AppColors.secondaryText, size: 24),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: TextStyle(color: isOk ? AppColors.primaryText : AppColors.danger, fontWeight: isOk ? FontWeight.bold : FontWeight.w900, fontSize: 16)),
                const SizedBox(height: 4),
                Text(subtitle, style: TextStyle(color: isOk ? AppColors.secondaryText : AppColors.danger.withValues(alpha: 0.8), fontSize: 13)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
