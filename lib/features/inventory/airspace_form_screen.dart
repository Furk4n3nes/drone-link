import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:http/http.dart' as http;
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/location_provider.dart';
import 'package:drone/core/services/airspace_provider.dart';

class AirspaceFormScreen extends ConsumerStatefulWidget {
  const AirspaceFormScreen({super.key});

  @override
  ConsumerState<AirspaceFormScreen> createState() => _AirspaceFormScreenState();
}

class _AirspaceFormScreenState extends ConsumerState<AirspaceFormScreen> {
  String? _selectedLocationId;
  bool _isScanning = false;
  
  // Map State
  final MapController _mapController = MapController();
  LatLng _mapCenter = const LatLng(39.92077, 32.85411); // Default Ankara
  List<CircleMarker> _nfzCircles = [];

  // Scanned Results
  List<Map<String, dynamic>> _foundWarnings = [];

  Future<void> _scanAirspace(List<Map<String, dynamic>> locations) async {
    if (_selectedLocationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen tarama yapılacak lokasyonu seçin.'), backgroundColor: AppColors.warning));
      return;
    }

    setState(() {
      _isScanning = true;
      _foundWarnings = [];
      _nfzCircles = [];
    });

    final loc = locations.firstWhere((e) => e['id'] == _selectedLocationId);
    final double lat = double.tryParse(loc['enlem']?.toString() ?? '0') ?? 0;
    final double lng = double.tryParse(loc['boylam']?.toString() ?? '0') ?? 0;
    
    setState(() {
      _mapCenter = LatLng(lat, lng);
      _mapController.move(_mapCenter, 11.0);
    });

    try {
      // Overpass API Query for Airports, Helipads, and Military Zones within 10000 meters (10 km)
      final query = '''
        [out:json];
        (
          node["aeroway"~"aerodrome|heliport|helipad"](around:10000, $lat, $lng);
          way["aeroway"~"aerodrome|heliport|helipad"](around:10000, $lat, $lng);
          node["landuse"="military"](around:10000, $lat, $lng);
          way["landuse"="military"](around:10000, $lat, $lng);
        );
        out center;
      ''';

      final uri = Uri.parse('https://overpass-api.de/api/interpreter');
      final res = await http.post(uri, body: query).timeout(const Duration(seconds: 15));
      final resBody = res.body;

      if (res.statusCode == 200) {
        final data = json.decode(resBody);
        final elements = data['elements'] as List<dynamic>;

        List<CircleMarker> newCircles = [];
        List<Map<String, dynamic>> newWarnings = [];

        for (var el in elements) {
          double elLat = el['lat'] ?? el['center']?['lat'] ?? 0.0;
          double elLon = el['lon'] ?? el['center']?['lon'] ?? 0.0;
          
          if (elLat == 0.0 || elLon == 0.0) continue;

          final tags = el['tags'] ?? {};
          final name = tags['name'] ?? 'Bilinmeyen Tesis';
          final aeroway = tags['aeroway'];
          final landuse = tags['landuse'];

          String uyariTuru = 'Kısıtlı Bölge';
          double radius = 1000;
          
          if (aeroway == 'aerodrome') {
            uyariTuru = 'Havalimanı / CTR';
            radius = 5000; // 5 KM Kırmızı CTR bölgesi
          } else if (aeroway == 'heliport' || aeroway == 'helipad') {
            uyariTuru = 'Heliport';
            radius = 1500;
          } else if (landuse == 'military') {
            uyariTuru = 'Askeri / Yasak Bölge';
            radius = 3000;
          }

          newCircles.add(
            CircleMarker(
              point: LatLng(elLat, elLon),
              color: AppColors.danger.withValues(alpha: 0.3),
              borderColor: AppColors.danger,
              borderStrokeWidth: 2,
              useRadiusInMeter: true,
              radius: radius,
            ),
          );

          newWarnings.add({
            'lokasyon_id': _selectedLocationId,
            'uyari_turu': uyariTuru,
            'baslik': '$name ($uyariTuru)',
            'aciklama': 'Sistem tarafından otomatik olarak $radius m çapında uçuşa yasak bölge tanımlanmıştır.',
            'kaynak': 'AI Hava Sahası Radarı (OSM)',
            'merkez_enlem': elLat,
            'merkez_boylam': elLon,
            'yaricap_m': radius,
            'minimum_irtifa_m': 0,
            'maksimum_irtifa_m': 0, // No flight
          });
        }

        setState(() {
          _nfzCircles = newCircles;
          _foundWarnings = newWarnings;
        });
        
        // Animasyonlu harita uzaklaşması
        if (newCircles.isNotEmpty) {
           _mapController.move(_mapCenter, 10.5); 
        } else {
           if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Bölge Temiz! Kritik Hava Sahası kısıtlaması bulunamadı.'), backgroundColor: AppColors.success));
        }
      } else {
         if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Sunucu Hatası: ${res.statusCode}. API yoğun olabilir, lütfen bekleyip tekrar deneyin.'), backgroundColor: AppColors.danger));
      }
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Bağlantı Hatası: Lütfen internetinizi kontrol edin.'), backgroundColor: AppColors.danger));
    } finally {
      if (mounted) setState(() => _isScanning = false);
    }
  }

  Future<void> _saveWarnings() async {
    if (_foundWarnings.isEmpty) return;
    try {
      final repo = ref.read(airspaceRepositoryProvider);
      for (var warning in _foundWarnings) {
        await repo.addAirspaceWarning(warning);
      }
      ref.invalidate(airspaceListProvider);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${_foundWarnings.length} adet NFZ veritabanına kaydedildi.'), backgroundColor: AppColors.success));
        context.pop();
      }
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
        title: const Text('Otonom Hava Sahası Taraması', style: TextStyle(color: AppColors.primaryText)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.primaryAccent), onPressed: () => context.pop()),
      ),
      body: Column(
        children: [
          // MAP AREA (Upper Half)
          Expanded(
            flex: 5,
            child: Stack(
              children: [
                FlutterMap(
                  mapController: _mapController,
                  options: MapOptions(
                    initialCenter: _mapCenter,
                    initialZoom: 6,
                  ),
                  children: [
                    TileLayer(
                      urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                      userAgentPackageName: 'com.example.drone',
                    ),
                    CircleLayer(circles: _nfzCircles),
                    if (_selectedLocationId != null)
                      MarkerLayer(
                        markers: [
                          Marker(
                            point: _mapCenter,
                            width: 60,
                            height: 60,
                            child: const Icon(Icons.location_on, color: AppColors.primaryAccent, size: 40),
                          ),
                        ],
                      ),
                  ],
                ),
                
                // Overlay for scanning effect
                if (_isScanning)
                  Container(
                    color: Colors.black.withValues(alpha: 0.3),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const SizedBox(
                            width: 80,
                            height: 80,
                            child: CircularProgressIndicator(color: AppColors.danger, strokeWidth: 8),
                          ),
                          const SizedBox(height: 16),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(8)),
                            child: const Text('NFZ RADARI AKTİF...', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 2)),
                          )
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
          
          // CONTROL PANEL (Lower Half)
          Expanded(
            flex: 4,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: const BoxDecoration(
                color: AppColors.background,
                boxShadow: [BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, -5))],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text('LOKASYON SEÇİMİ', style: TextStyle(color: AppColors.secondaryText, fontSize: 12, fontWeight: FontWeight.bold, letterSpacing: 1.5)),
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
                          prefixIcon: const Icon(Icons.satellite_alt, color: AppColors.primaryAccent),
                          hintText: 'Tarama yapılacak lokasyonu seçin',
                          hintStyle: const TextStyle(color: AppColors.mutedText),
                        ),
                        items: locations.map((l) => DropdownMenuItem(value: l['id'].toString(), child: Text(l['ad']))).toList(),
                        onChanged: (v) => setState(() {
                          _selectedLocationId = v;
                          _foundWarnings = [];
                          _nfzCircles = [];
                          final loc = locations.firstWhere((e) => e['id'] == v);
                          final double lat = double.tryParse(loc['enlem']?.toString() ?? '0') ?? 0;
                          final double lng = double.tryParse(loc['boylam']?.toString() ?? '0') ?? 0;
                          _mapCenter = LatLng(lat, lng);
                          _mapController.move(_mapCenter, 11.0);
                        }),
                      );
                    },
                  ),
                  
                  const Spacer(),
                  
                  if (_foundWarnings.isNotEmpty) ...[
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(color: AppColors.danger.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8), border: Border.all(color: AppColors.danger)),
                      child: Row(
                        children: [
                          const Icon(Icons.warning, color: AppColors.danger),
                          const SizedBox(width: 8),
                          Expanded(child: Text('${_foundWarnings.length} Adet Uçuşa Yasak Bölge (NFZ) Bulundu!', style: const TextStyle(color: AppColors.danger, fontWeight: FontWeight.bold))),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _saveWarnings,
                      icon: const Icon(Icons.save, color: Colors.white),
                      label: const Text('NFZ VERİLERİNİ KAYDET', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, letterSpacing: 1)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.danger,
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ] else ...[
                    ElevatedButton.icon(
                      onPressed: _isScanning ? null : () {
                        final locations = locationListAsync.value ?? [];
                        _scanAirspace(locations);
                      },
                      icon: const Icon(Icons.radar, color: AppColors.background),
                      label: Text(_isScanning ? 'TARANIYOR...' : 'UYDU İLE HAVA SAHASINI TARA', style: const TextStyle(color: AppColors.background, fontWeight: FontWeight.bold, letterSpacing: 1)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryAccent,
                        minimumSize: const Size(double.infinity, 56),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                    ),
                  ]
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
