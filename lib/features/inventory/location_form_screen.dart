import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/location_provider.dart';

class LocationFormScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? location;

  const LocationFormScreen({super.key, this.location});

  @override
  ConsumerState<LocationFormScreen> createState() => _LocationFormScreenState();
}

class _LocationFormScreenState extends ConsumerState<LocationFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _adController = TextEditingController();
  final _aciklamaController = TextEditingController();
  final _ilController = TextEditingController();
  final _ilceController = TextEditingController();
  final _mahalleController = TextEditingController();
  final _yukseklikController = TextEditingController();
  final _irtifaController = TextEditingController();

  LatLng _selectedPos = const LatLng(38.6810, 39.2264);
  final MapController _mapController = MapController();

  String _tur = 'Doğa';
  final List<String> _turListesi = ['Doğa', 'Şehir', 'Tarihi', 'Su Kenarı', 'Diğer'];
  
  String _durum = 'Kesfedilmedi';
  final List<String> _durumListesi = ['Kesfedilmedi', 'Çekilecek', 'Çekildi'];
  
  bool _favori = false;
  bool _isLoading = false;
  bool _isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    if (widget.location != null) {
      final loc = widget.location!;
      _adController.text = loc['ad'] ?? '';
      _aciklamaController.text = loc['aciklama'] ?? '';
      _ilController.text = loc['il'] ?? '';
      _ilceController.text = loc['ilce'] ?? '';
      _mahalleController.text = loc['mahalle'] ?? '';
      _yukseklikController.text = loc['deniz_seviyesinden_yukseklik_m']?.toString() ?? '';
      _irtifaController.text = loc['varsayilan_guvenli_irtifa_m']?.toString() ?? '';
      
      _selectedPos = LatLng(
        double.tryParse(loc['enlem']?.toString() ?? '38.6810') ?? 38.6810,
        double.tryParse(loc['boylam']?.toString() ?? '39.2264') ?? 39.2264,
      );
      
      _tur = loc['lokasyon_turu'] ?? 'Diğer';
      if (!_turListesi.contains(_tur)) _tur = 'Diğer';
      
      _durum = loc['cekim_durumu'] ?? 'Kesfedilmedi';
      if (!_durumListesi.contains(_durum)) _durum = 'Kesfedilmedi';
      
      _favori = loc['favori'] == true;
    }
  }

  // Akıllı Analiz Fonksiyonu
  Future<void> _analyzeLocation(LatLng point) async {
    setState(() {
      _selectedPos = point;
      _isAnalyzing = true;
    });

    try {
      // 1. Ters Geocoding (Adres Bulma) - Nominatim
      final geoUrl = Uri.parse('https://nominatim.openstreetmap.org/reverse?format=jsonv2&lat=${point.latitude}&lon=${point.longitude}');
      final geoRes = await http.get(geoUrl, headers: {'User-Agent': 'com.example.drone'});
      
      if (geoRes.statusCode == 200) {
        final geoData = json.decode(geoRes.body);
        final address = geoData['address'] ?? {};
        
        // POI adı veya sokak adı
        final name = geoData['name'] ?? address['road'] ?? address['pedestrian'] ?? '';
        final il = address['province'] ?? address['state'] ?? address['city'] ?? '';
        final ilce = address['town'] ?? address['county'] ?? address['district'] ?? '';
        final mahalle = address['suburb'] ?? address['neighbourhood'] ?? address['village'] ?? '';

        _adController.text = name;
        _ilController.text = il;
        _ilceController.text = ilce;
        _mahalleController.text = mahalle;
      }

      // 2. Çevresel Arazi Yükseklik Analizi (Open-Elevation API)
      // Yaklaşık 500 metre yarıçapındaki 5 nokta (Merkez, K, G, D, B)
      final double offset = 0.0045; // Yaklaşık 500 metre (enlem/boylam derecesi cinsinden)
      final locations = [
        {"latitude": point.latitude, "longitude": point.longitude}, // Merkez (Kalkış)
        {"latitude": point.latitude + offset, "longitude": point.longitude}, // Kuzey
        {"latitude": point.latitude - offset, "longitude": point.longitude}, // Güney
        {"latitude": point.latitude, "longitude": point.longitude + offset}, // Doğu
        {"latitude": point.latitude, "longitude": point.longitude - offset}, // Batı
      ];
      
      final elevUrl = Uri.parse('https://api.open-elevation.com/api/v1/lookup');
      final elevRes = await http.post(
        elevUrl,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({"locations": locations}),
      );

      double baseElevation = 0;
      double maxTerrainElevation = 0;

      if (elevRes.statusCode == 200) {
        final elevData = json.decode(elevRes.body);
        final results = elevData['results'] as List;
        
        if (results.isNotEmpty) {
          baseElevation = (results[0]['elevation'] as num).toDouble();
          maxTerrainElevation = baseElevation;
          
          for (var r in results) {
            double e = (r['elevation'] as num).toDouble();
            if (e > maxTerrainElevation) maxTerrainElevation = e;
          }
        }
        _yukseklikController.text = baseElevation.toStringAsFixed(1);
      }

      // 3. Bina ve Yapı Analizi (Overpass API)
      // 500m yarıçap içindeki bina (building) veya kule/direk (man_made=tower/mast) verilerini ara
      final overpassQuery = """
        [out:json][timeout:5];
        (
          way["building"](around:500, ${point.latitude}, ${point.longitude});
          node["man_made"="tower"](around:500, ${point.latitude}, ${point.longitude});
          node["man_made"="mast"](around:500, ${point.latitude}, ${point.longitude});
        );
        out tags;
      """;
      
      final overpassUrl = Uri.parse('https://overpass-api.de/api/interpreter');
      final overpassRes = await http.post(overpassUrl, body: overpassQuery);
      
      double maxBuildingHeight = 0;

      if (overpassRes.statusCode == 200) {
        final opData = json.decode(overpassRes.body);
        final elements = opData['elements'] as List;
        
        for (var el in elements) {
          final tags = el['tags'] ?? {};
          
          // Eğer spesifik height etiketi varsa
          if (tags.containsKey('height')) {
            double? h = double.tryParse(tags['height'].replaceAll(RegExp(r'[^0-9.]'), ''));
            if (h != null && h > maxBuildingHeight) maxBuildingHeight = h;
          } 
          // Eğer building:levels varsa (kat başına ortalama 3 metre)
          else if (tags.containsKey('building:levels')) {
            double? levels = double.tryParse(tags['building:levels']);
            if (levels != null) {
              double h = levels * 3.0;
              if (h > maxBuildingHeight) maxBuildingHeight = h;
            }
          }
        }
      }

      // 4. Güvenli İrtifa (RTH) Hesaplama
      // Arazi kot farkı (Çevredeki en yüksek tepe - Bizim kalkış noktamız)
      double terrainDiff = maxTerrainElevation - baseElevation;
      if (terrainDiff < 0) terrainDiff = 0;
      
      // Toplam potansiyel engel yüksekliği (Arazi kot farkı + Üstündeki en yüksek bina)
      double maxObstacleHeight = terrainDiff + maxBuildingHeight;
      
      // Yasal 120m sınırına kadar 30m güvenlik payı ekleyelim.
      // Eğer etrafta hiçbir engel yoksa (düz arazi), min 30 metre.
      double recommendedRTH = maxObstacleHeight + 30.0;
      if (recommendedRTH < 30) recommendedRTH = 30;
      if (recommendedRTH > 120) recommendedRTH = 120; // Yasal uyarı için 120'de kısıtla
      
      _irtifaController.text = recommendedRTH.toStringAsFixed(1);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Arazi, binalar ve adres başarıyla analiz edildi!', style: TextStyle(color: Colors.white)),
            backgroundColor: AppColors.success,
            duration: Duration(seconds: 2),
          ),
        );
      }

    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Analiz hatası: $e'), backgroundColor: AppColors.warning),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isAnalyzing = false);
      }
    }
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isLoading = true);

    try {
      final data = {
        'ad': _adController.text.trim(),
        'aciklama': _aciklamaController.text.trim(),
        'il': _ilController.text.trim(),
        'ilce': _ilceController.text.trim(),
        'mahalle': _mahalleController.text.trim(),
        'enlem': _selectedPos.latitude,
        'boylam': _selectedPos.longitude,
        'deniz_seviyesinden_yukseklik_m': double.tryParse(_yukseklikController.text.trim()),
        'varsayilan_guvenli_irtifa_m': double.tryParse(_irtifaController.text.trim()),
        'lokasyon_turu': _tur,
        'cekim_durumu': _durum,
        'favori': _favori,
      };

      if (widget.location == null) {
        await ref.read(locationRepositoryProvider).addLocation(data);
      } else {
        await ref.read(locationRepositoryProvider).updateLocation(widget.location!['id'], data);
      }

      ref.invalidate(locationListProvider);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: AppColors.danger));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.location != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: Text(isEditing ? 'Lokasyon Güncelle' : 'Yeni Lokasyon', style: const TextStyle(color: AppColors.primaryText)),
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
                    // HARİTA BÖLÜMÜ
                    const Text('HARİTA ÜZERİNDEN SEÇİM', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('Konumu seçmek için harita üzerinde bir noktaya dokunun. Sistem yapay zeka ile araziyi ve adresi analiz edecektir.', 
                      style: TextStyle(color: AppColors.secondaryText, fontSize: 12)),
                    const SizedBox(height: 12),
                    
                    Stack(
                      children: [
                        Container(
                          height: 250,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: AppColors.mutedText.withValues(alpha: 0.3)),
                          ),
                          clipBehavior: Clip.antiAlias,
                          child: FlutterMap(
                            mapController: _mapController,
                            options: MapOptions(
                              initialCenter: _selectedPos,
                              initialZoom: 12.0,
                              onTap: (tapPosition, point) => _analyzeLocation(point),
                            ),
                            children: [
                              TileLayer(
                                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                                userAgentPackageName: 'com.example.drone',
                              ),
                              MarkerLayer(
                                markers: [
                                  Marker(
                                    point: _selectedPos,
                                    width: 40,
                                    height: 40,
                                    child: const Icon(Icons.location_on, color: AppColors.primaryAccent, size: 40),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        if (_isAnalyzing)
                          Container(
                            height: 250,
                            decoration: BoxDecoration(
                              color: Colors.black.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: const Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  CircularProgressIndicator(color: AppColors.primaryAccent),
                                  SizedBox(height: 16),
                                  Text('Arazi ve Yapılar Analiz Ediliyor...', style: TextStyle(color: AppColors.primaryText, fontWeight: FontWeight.bold)),
                                ],
                              ),
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        const Icon(Icons.my_location, color: AppColors.mutedText, size: 16),
                        const SizedBox(width: 8),
                        Text('Enlem: ${_selectedPos.latitude.toStringAsFixed(4)} | Boylam: ${_selectedPos.longitude.toStringAsFixed(4)}', 
                             style: const TextStyle(color: AppColors.secondaryText, fontSize: 13)),
                      ],
                    ),
                    
                    const SizedBox(height: 32),
                    const Text('TEMEL BİLGİLER', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _buildTextField(_adController, 'Lokasyon Adı (Örn: Hazar Gölü)', Icons.place),
                    const SizedBox(height: 16),
                    _buildTextField(_aciklamaController, 'Açıklama / Notlar', Icons.notes, maxLines: 3),
                    
                    const SizedBox(height: 24),
                    const Text('ADRES BİLGİLERİ', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildTextField(_ilController, 'İl', Icons.location_city)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildTextField(_ilceController, 'İlçe', Icons.map)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildTextField(_mahalleController, 'Mahalle / Köy', Icons.signpost),
                    
                    const SizedBox(height: 24),
                    const Text('UÇUŞ PARAMETRELERİ', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildTextField(_yukseklikController, 'Deniz Seviyesi (m)', Icons.landscape, keyboardType: TextInputType.number)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildTextField(_irtifaController, 'Güvenli RTH İrtifa (m)', Icons.flight_takeoff, keyboardType: TextInputType.number)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDropdown(_turListesi, _tur, 'Tür', (val) { if(val != null) setState(() => _tur = val); }),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: _buildDropdown(_durumListesi, _durum, 'Çekim Durumu', (val) { if(val != null) setState(() => _durum = val); }),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text('Favori Lokasyon', style: TextStyle(color: AppColors.primaryText)),
                      activeTrackColor: Colors.amber,
                      value: _favori,
                      onChanged: (v) => setState(() => _favori = v),
                      secondary: Icon(Icons.star, color: _favori ? Colors.amber : AppColors.mutedText),
                    ),
                    
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _saveForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryAccent,
                        foregroundColor: AppColors.background,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(isEditing ? 'GÜNCELLE' : 'LOKASYONU KAYDET', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool required = false, TextInputType? keyboardType, int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: const TextStyle(color: AppColors.primaryText),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.secondaryText),
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
        prefixIcon: Icon(icon, color: AppColors.mutedText),
      ),
      validator: required ? (v) => v == null || v.isEmpty ? 'Gerekli' : null : null,
    );
  }

  Widget _buildDropdown(List<String> items, String value, String label, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      initialValue: value,
      dropdownColor: AppColors.elevatedCard,
      style: const TextStyle(color: AppColors.primaryText),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.secondaryText),
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
      ),
      items: items.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
      onChanged: onChanged,
    );
  }

  @override
  void dispose() {
    _adController.dispose();
    _aciklamaController.dispose();
    _ilController.dispose();
    _ilceController.dispose();
    _mahalleController.dispose();
    _yukseklikController.dispose();
    _irtifaController.dispose();
    super.dispose();
  }
}
