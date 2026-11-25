import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/location_provider.dart';
import 'package:drone/core/services/takeoff_point_provider.dart';

class TakeoffPointFormScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? point;
  const TakeoffPointFormScreen({super.key, this.point});

  @override
  ConsumerState<TakeoffPointFormScreen> createState() => _TakeoffPointFormScreenState();
}

class _TakeoffPointFormScreenState extends ConsumerState<TakeoffPointFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  String? _selectedLocationId;
  LatLng _selectedPos = const LatLng(38.6810, 39.2264);
  final MapController _mapController = MapController();

  final _adController = TextEditingController();
  final _aciklamaController = TextEditingController();
  final _yukseklikController = TextEditingController();

  String _tur = 'Kalkış';
  final List<String> _turListesi = ['Kalkış', 'İniş', 'Acil İniş'];
  
  String _durum = 'Uygun';
  final List<String> _durumListesi = ['Uygun', 'Orta', 'Tehlikeli', 'Bilinmiyor'];

  bool _isLoading = false;
  XFile? _imageFile;
  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    if (widget.point != null) {
      final pt = widget.point!;
      _adController.text = pt['ad'] ?? '';
      _aciklamaController.text = pt['aciklama'] ?? '';
      _yukseklikController.text = pt['arazi_yuksekligi_m']?.toString() ?? '';
      _selectedLocationId = pt['lokasyon_id'];
      
      _tur = pt['nokta_turu'] ?? 'Kalkış';
      if (!_turListesi.contains(_tur)) _tur = 'Kalkış';
      
      _durum = pt['uygunluk_durumu'] ?? 'Uygun';
      if (!_durumListesi.contains(_durum)) _durum = 'Uygun';

      _selectedPos = LatLng(
        double.tryParse(pt['enlem']?.toString() ?? '38.6810') ?? 38.6810,
        double.tryParse(pt['boylam']?.toString() ?? '39.2264') ?? 39.2264,
      );
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final XFile? image = await _picker.pickImage(source: source, imageQuality: 70);
    if (image != null) {
      setState(() => _imageFile = image);
    }
  }

  Future<void> _fetchElevation(LatLng point) async {
    setState(() => _selectedPos = point);
    try {
      final elevUrl = Uri.parse('https://api.open-elevation.com/api/v1/lookup');
      final elevRes = await http.post(
        elevUrl,
        headers: {'Content-Type': 'application/json'},
        body: json.encode({"locations": [{"latitude": point.latitude, "longitude": point.longitude}]}),
      );

      if (elevRes.statusCode == 200) {
        final elevData = json.decode(elevRes.body);
        final results = elevData['results'] as List;
        if (results.isNotEmpty) {
          final elev = (results[0]['elevation'] as num).toDouble();
          _yukseklikController.text = elev.toStringAsFixed(1);
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Rakım otomatik hesaplandı: $elev m'), backgroundColor: AppColors.success, duration: const Duration(seconds: 1)),
            );
          }
        }
      }
    } catch (e) {
      // ignore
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
        setState(() => _selectedPos = newPos);
        _mapController.move(newPos, 16.0); // o lokasyona zoom yap
      }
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
        'ad': _adController.text.trim(),
        'aciklama': _aciklamaController.text.trim(),
        'lokasyon_id': _selectedLocationId,
        'nokta_turu': _tur,
        'uygunluk_durumu': _durum,
        'enlem': _selectedPos.latitude,
        'boylam': _selectedPos.longitude,
        'arazi_yuksekligi_m': double.tryParse(_yukseklikController.text.trim()),
      };

      if (widget.point == null) {
        await ref.read(takeoffPointRepositoryProvider).addPoint(data, _imageFile);
      } else {
        await ref.read(takeoffPointRepositoryProvider).updatePoint(widget.point!['id'], data, _imageFile);
      }

      ref.invalidate(takeoffPointListProvider);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: AppColors.danger));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.point != null;
    final locationListAsync = ref.watch(locationListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: Text(isEditing ? 'Nokta Güncelle' : 'Kalkış/İniş Noktası Ekle', style: const TextStyle(color: AppColors.primaryText)),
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
                            labelText: 'Bağlı Olduğu Lokasyon*',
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
                    
                    // HARİTA
                    Container(
                      height: 220,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.mutedText.withValues(alpha: 0.3)),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: FlutterMap(
                        mapController: _mapController,
                        options: MapOptions(
                          initialCenter: _selectedPos,
                          initialZoom: 16.0,
                          onTap: (tapPosition, point) => _fetchElevation(point),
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
                                child: const Icon(Icons.flight_takeoff, color: AppColors.primaryAccent, size: 40),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Padding(
                      padding: EdgeInsets.only(top: 8),
                      child: Text('Haritada dokunarak noktayı seçin. Arazi yüksekliği otomatik hesaplanacaktır.', style: TextStyle(color: AppColors.secondaryText, fontSize: 12)),
                    ),
                    
                    const SizedBox(height: 24),
                    TextFormField(
                      controller: _adController,
                      style: const TextStyle(color: AppColors.primaryText),
                      decoration: InputDecoration(
                        labelText: 'Nokta Adı (Örn: Doğu Kayalığı)*',
                        labelStyle: const TextStyle(color: AppColors.secondaryText),
                        filled: true,
                        fillColor: AppColors.card,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                      ),
                      validator: (v) => v == null || v.isEmpty ? 'Gerekli' : null,
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _tur,
                            dropdownColor: AppColors.elevatedCard,
                            style: const TextStyle(color: AppColors.primaryText),
                            decoration: InputDecoration(
                              labelText: 'Tür',
                              labelStyle: const TextStyle(color: AppColors.secondaryText),
                              filled: true,
                              fillColor: AppColors.card,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                            ),
                            items: _turListesi.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                            onChanged: (v) { if (v != null) setState(() => _tur = v); },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _durum,
                            dropdownColor: AppColors.elevatedCard,
                            style: const TextStyle(color: AppColors.primaryText),
                            decoration: InputDecoration(
                              labelText: 'Uygunluk',
                              labelStyle: const TextStyle(color: AppColors.secondaryText),
                              filled: true,
                              fillColor: AppColors.card,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                            ),
                            items: _durumListesi.map((i) => DropdownMenuItem(value: i, child: Text(i))).toList(),
                            onChanged: (v) { if (v != null) setState(() => _durum = v); },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _yukseklikController,
                      keyboardType: TextInputType.number,
                      style: const TextStyle(color: AppColors.primaryText),
                      decoration: InputDecoration(
                        labelText: 'Arazi Yüksekliği (m)',
                        labelStyle: const TextStyle(color: AppColors.secondaryText),
                        filled: true,
                        fillColor: AppColors.card,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _aciklamaController,
                      maxLines: 3,
                      style: const TextStyle(color: AppColors.primaryText),
                      decoration: InputDecoration(
                        labelText: 'Açıklama (Örn: Rüzgarlı, zemin eğimli vs.)',
                        labelStyle: const TextStyle(color: AppColors.secondaryText),
                        filled: true,
                        fillColor: AppColors.card,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                      ),
                    ),
                    
                    const SizedBox(height: 24),
                    const Text('BÖLGE FOTOĞRAFI', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    Container(
                      height: 150,
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.mutedText.withValues(alpha: 0.3)),
                      ),
                      child: _imageFile != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: Image.file(File(_imageFile!.path), fit: BoxFit.cover),
                            )
                          : (isEditing && widget.point!['fotograf_url'] != null && widget.point!['fotograf_url'].toString().isNotEmpty)
                              ? ClipRRect(
                                  borderRadius: BorderRadius.circular(16),
                                  child: Image.network(widget.point!['fotograf_url'], fit: BoxFit.cover),
                                )
                              : const Center(child: Icon(Icons.camera_alt, size: 40, color: AppColors.mutedText)),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        TextButton.icon(
                          onPressed: () => _pickImage(ImageSource.camera),
                          icon: const Icon(Icons.camera, color: AppColors.primaryAccent),
                          label: const Text('Kamera', style: TextStyle(color: AppColors.primaryAccent)),
                        ),
                        const SizedBox(width: 16),
                        TextButton.icon(
                          onPressed: () => _pickImage(ImageSource.gallery),
                          icon: const Icon(Icons.photo_library, color: AppColors.primaryAccent),
                          label: const Text('Galeri', style: TextStyle(color: AppColors.primaryAccent)),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _saveForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryAccent,
                        foregroundColor: AppColors.background,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: Text(isEditing ? 'GÜNCELLE' : 'NOKTAYI KAYDET', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }
}
