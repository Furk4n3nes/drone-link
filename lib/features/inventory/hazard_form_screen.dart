import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/location_provider.dart';
import 'package:drone/core/services/hazard_provider.dart';

class HazardFormScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? hazard;
  const HazardFormScreen({super.key, this.hazard});

  @override
  ConsumerState<HazardFormScreen> createState() => _HazardFormScreenState();
}

class _HazardFormScreenState extends ConsumerState<HazardFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  String? _selectedLocationId;
  LatLng _locationCenter = const LatLng(38.6810, 39.2264);
  LatLng _selectedPos = const LatLng(38.6810, 39.2264);
  final MapController _mapController = MapController();

  final _aciklamaController = TextEditingController();
  final _yukseklikController = TextEditingController();
  final _mesafeController = TextEditingController();

  String _tur = 'Yüksek Gerilim Hattı';
  final List<String> _turListesi = [
    'Yüksek Gerilim Hattı',
    'Ağaç / Orman',
    'Bina / Gökdelen',
    'Verici / Anten',
    'Kuş Sürüsü Güzergahı',
    'Rüzgar Gülü',
    'Diğer'
  ];
  
  String _risk = 'Kritik';
  final List<String> _riskListesi = ['Kritik', 'Yüksek', 'Orta', 'Düşük'];

  bool _dogrulandi = true;
  String _kaynak = 'Pilot Doğrulaması';
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.hazard != null) {
      final h = widget.hazard!;
      _aciklamaController.text = h['aciklama'] ?? '';
      _yukseklikController.text = h['yukseklik_m']?.toString() ?? '';
      _mesafeController.text = h['mesafe_m']?.toString() ?? '';
      _selectedLocationId = h['lokasyon_id'];
      
      _tur = h['tehlike_turu'] ?? 'Yüksek Gerilim Hattı';
      if (!_turListesi.contains(_tur)) _tur = 'Diğer';
      
      _risk = h['risk_seviyesi'] ?? 'Orta';
      if (!_riskListesi.contains(_risk)) _risk = 'Orta';

      _dogrulandi = h['pilot_tarafindan_dogrulandi'] == true;
      _kaynak = h['kaynak'] ?? 'Pilot Doğrulaması';

      _selectedPos = LatLng(
        double.tryParse(h['enlem']?.toString() ?? '38.6810') ?? 38.6810,
        double.tryParse(h['boylam']?.toString() ?? '39.2264') ?? 39.2264,
      );
    }
  }

  void _onLocationSelected(String locId, List<Map<String, dynamic>> locations) {
    setState(() => _selectedLocationId = locId);
    final loc = locations.firstWhere((e) => e['id'] == locId, orElse: () => {});
    if (loc.isNotEmpty) {
      final lat = double.tryParse(loc['enlem']?.toString() ?? '0') ?? 0;
      final lng = double.tryParse(loc['boylam']?.toString() ?? '0') ?? 0;
      if (lat != 0 && lng != 0) {
        final newPos = LatLng(lat, lng);
        setState(() {
          _locationCenter = newPos;
          _selectedPos = newPos;
        });
        _mapController.move(newPos, 16.0); // O lokasyona zoom yap
        _calculateDistance();
      }
    }
  }

  void _calculateDistance() {
    const distance = Distance();
    final distMeters = distance.as(LengthUnit.Meter, _locationCenter, _selectedPos);
    _mesafeController.text = distMeters.toStringAsFixed(0);
  }

  Future<void> _fetchElevationAndBuilding(LatLng point) async {
    setState(() => _selectedPos = point);
    _calculateDistance();

    try {
      // 1. Arazi Yüksekliği
      final elevUrl = Uri.parse('https://api.open-elevation.com/api/v1/lookup');
      final elevRes = await http.post(
        elevUrl,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({"locations": [{"latitude": point.latitude, "longitude": point.longitude}]}),
      );

      double araziElev = 0;
      if (elevRes.statusCode == 200) {
        final elevData = json.decode(elevRes.body);
        final results = elevData['results'] as List;
        if (results.isNotEmpty) {
          araziElev = (results[0]['elevation'] as num).toDouble();
        }
      }

      // 2. Bina Yüksekliği (Overpass API)
      final overpassQuery = """
        [out:json];
        is_in(${point.latitude},${point.longitude})->.a;
        way(pivot.a)[building];
        out tags;
      """;
      final overpassUrl = Uri.parse('https://overpass-api.de/api/interpreter');
      final overpassRes = await http.post(overpassUrl, body: overpassQuery);

      double binaYuksekligi = 0;
      bool isBina = false;

      if (overpassRes.statusCode == 200) {
        final data = json.decode(overpassRes.body);
        final elements = data['elements'] as List;
        if (elements.isNotEmpty) {
          final tags = elements[0]['tags'] ?? {};
          if (tags.containsKey('building:levels')) {
            isBina = true;
            final levels = int.tryParse(tags['building:levels'].toString()) ?? 1;
            binaYuksekligi = levels * 3.0; // Her kat 3 metre
          } else if (tags.containsKey('height')) {
            isBina = true;
            binaYuksekligi = double.tryParse(tags['height'].toString().replaceAll(RegExp(r'[^0-9.]'), '')) ?? 0;
          } else if (tags.containsKey('building')) {
            isBina = true;
            binaYuksekligi = 10.0; // Varsayılan tahmini bina
          }
        }
      }

      final double totalYukseklik = araziElev + binaYuksekligi;
      _yukseklikController.text = totalYukseklik.toStringAsFixed(1);
      
      setState(() {
        if (isBina) {
          _tur = 'Bina / Gökdelen';
          _kaynak = 'AI 3D Radar & Arazi';
        } else {
          _kaynak = 'AI Arazi Radarı';
        }
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Rakım otomatik hesaplandı: $totalYukseklik m'), backgroundColor: AppColors.success, duration: const Duration(seconds: 2)),
        );
      }
    } catch (e) {
      // ignore
    }
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLocationId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen bağlı olduğu lokasyonu seçin.'), backgroundColor: AppColors.warning));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final data = {
        'lokasyon_id': _selectedLocationId,
        'tehlike_turu': _tur,
        'risk_seviyesi': _risk,
        'aciklama': _aciklamaController.text.trim(),
        'enlem': _selectedPos.latitude,
        'boylam': _selectedPos.longitude,
        'yukseklik_m': double.tryParse(_yukseklikController.text.trim()),
        'mesafe_m': double.tryParse(_mesafeController.text.trim()),
        'pilot_tarafindan_dogrulandi': _dogrulandi,
        'kaynak': _kaynak,
      };

      if (widget.hazard == null) {
        await ref.read(hazardRepositoryProvider).addHazard(data);
      } else {
        await ref.read(hazardRepositoryProvider).updateHazard(widget.hazard!['id'], data);
      }

      ref.invalidate(hazardListProvider);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: AppColors.danger));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.hazard != null;
    final locationListAsync = ref.watch(locationListProvider);

    Color dangerColor = AppColors.danger;
    if (_risk == 'Kritik') dangerColor = const Color(0xFFD32F2F);
    if (_risk == 'Yüksek') dangerColor = AppColors.danger;
    if (_risk == 'Orta') dangerColor = Colors.orange;
    if (_risk == 'Düşük') dangerColor = Colors.yellow;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: Text(isEditing ? 'Tehlikeyi Güncelle' : 'Tehlike Ekle', style: const TextStyle(color: AppColors.primaryText)),
        leading: IconButton(icon: const Icon(Icons.close, color: AppColors.primaryAccent), onPressed: () => context.pop()),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // LOKASYON SEÇİMİ
                    locationListAsync.when(
                      loading: () => const LinearProgressIndicator(),
                      error: (err, stack) => Text('Hata: $err'),
                      data: (locations) {
                        return DropdownButtonFormField<String>(
                          initialValue: _selectedLocationId,
                          dropdownColor: AppColors.elevatedCard,
                          style: const TextStyle(color: AppColors.primaryText),
                          decoration: InputDecoration(
                            labelText: 'Bağlı Olduğu Lokasyon (Merkez)*',
                            labelStyle: const TextStyle(color: AppColors.secondaryText),
                            filled: true,
                            fillColor: AppColors.card,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                            prefixIcon: const Icon(Icons.place, color: AppColors.primaryAccent),
                          ),
                          items: locations.map((l) => DropdownMenuItem(value: l['id'].toString(), child: Text(l['ad']))).toList(),
                          onChanged: (v) { if (v != null) _onLocationSelected(v, locations); },
                          validator: (v) => v == null ? 'Gerekli' : null,
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    
                    // HARİTA VE RESTRICTED ZONE (TEHLİKE ÇEMBERİ)
                    Container(
                      height: 250,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: dangerColor, width: 2),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: _selectedPos,
                          initialZoom: 16.0,
                          onTap: (tapPosition, point) => _fetchElevationAndBuilding(point),
                        ),
                        children: [
                          TileLayer(
                            urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                            userAgentPackageName: 'com.example.drone',
                          ),
                          // TEHLİKE ÇEMBERİ
                          CircleLayer(
                            circles: [
                              CircleMarker(
                                point: _selectedPos,
                                color: dangerColor.withValues(alpha: 0.3),
                                borderStrokeWidth: 2,
                                borderColor: dangerColor,
                                useRadiusInMeter: true,
                                radius: 50, // 50 metre yarıçaplı tehlike bölgesi
                              ),
                            ],
                          ),
                          // TEHLİKE PİNİ
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: _selectedPos,
                                width: 40,
                                height: 40,
                                child: const Icon(Icons.warning, color: Colors.white, size: 30),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text('Haritada tehlikenin üstüne dokunun. Kırmızı güvenlik çemberi (50m) ve rakım otomatik oluşacaktır.', style: TextStyle(color: AppColors.secondaryText, fontSize: 12)),
                    ),
                    
                    const SizedBox(height: 24),
                    DropdownButtonFormField<String>(
                      initialValue: _tur,
                      dropdownColor: AppColors.elevatedCard,
                      style: const TextStyle(color: AppColors.primaryText),
                      decoration: InputDecoration(
                        labelText: 'Tehlike Türü',
                        labelStyle: const TextStyle(color: AppColors.secondaryText),
                        filled: true,
                        fillColor: AppColors.card,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                        prefixIcon: const Icon(Icons.category, color: AppColors.primaryAccent),
                      ),
                      items: _turListesi.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                      onChanged: (v) { if (v != null) setState(() => _tur = v); },
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _risk,
                      dropdownColor: AppColors.elevatedCard,
                      style: const TextStyle(color: AppColors.primaryText),
                      decoration: InputDecoration(
                        labelText: 'Risk Seviyesi',
                        labelStyle: const TextStyle(color: AppColors.secondaryText),
                        filled: true,
                        fillColor: AppColors.card,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                        prefixIcon: Icon(Icons.warning_amber, color: dangerColor),
                      ),
                      items: _riskListesi.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                      onChanged: (v) { if (v != null) setState(() => _risk = v); },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _yukseklikController,
                            keyboardType: TextInputType.number,
                            style: const TextStyle(color: AppColors.primaryText),
                            decoration: InputDecoration(
                              labelText: 'Yükseklik/Rakım (m)',
                              labelStyle: const TextStyle(color: AppColors.secondaryText),
                              filled: true,
                              fillColor: AppColors.card,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                            ),
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _mesafeController,
                            keyboardType: TextInputType.number,
                            readOnly: true, // Mesafe otomatik hesaplanıyor
                            style: const TextStyle(color: AppColors.primaryText),
                            decoration: InputDecoration(
                              labelText: 'Merkeze Uzaklık (m)',
                              labelStyle: const TextStyle(color: AppColors.secondaryText),
                              filled: true,
                              fillColor: AppColors.card,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _aciklamaController,
                      maxLines: 3,
                      style: const TextStyle(color: AppColors.primaryText),
                      decoration: InputDecoration(
                        labelText: 'Açıklama / Notlar',
                        labelStyle: const TextStyle(color: AppColors.secondaryText),
                        filled: true,
                        fillColor: AppColors.card,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text('Pilot Tarafından Doğrulandı', style: TextStyle(color: AppColors.primaryText)),
                      subtitle: const Text('Bu tehlikeyi çıplak gözle gördüm.', style: TextStyle(color: AppColors.secondaryText, fontSize: 12)),
                      value: _dogrulandi,
                      activeTrackColor: AppColors.primaryAccent.withValues(alpha: 0.5),
                      activeThumbColor: AppColors.primaryAccent,
                      onChanged: (v) => setState(() => _dogrulandi = v),
                    ),
                    
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _saveForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: dangerColor,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(isEditing ? 'GÜNCELLE' : 'TEHLİKEYİ KAYDET', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }
}
