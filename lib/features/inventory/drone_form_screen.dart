import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/drone_provider.dart';

class DroneFormScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? drone;

  const DroneFormScreen({super.key, this.drone});

  @override
  ConsumerState<DroneFormScreen> createState() => _DroneFormScreenState();
}

class _DroneFormScreenState extends ConsumerState<DroneFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // Controllers
  final _markaController = TextEditingController();
  final _modelController = TextEditingController();
  final _seriNoController = TextEditingController();
  final _agirlikController = TextEditingController();
  final _ucusSuresiController = TextEditingController();
  final _yatayHizController = TextEditingController();
  final _ruzgarController = TextEditingController();
  final _kameraModeliController = TextEditingController();
  final _kameraCozunurluguController = TextEditingController();

  // Booleans
  bool _gimbalVar = true;
  bool _engelAlgilamaVar = false;
  bool _gpsVar = true;
  
  // Image
  File? _imageFile;
  String? _existingImageUrl;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.drone != null) {
      final d = widget.drone!;
      _markaController.text = d['marka'] ?? '';
      _modelController.text = d['model'] ?? '';
      _seriNoController.text = d['seri_numarasi'] ?? '';
      _agirlikController.text = d['agirlik_gram']?.toString() ?? '';
      _ucusSuresiController.text = d['maksimum_ucus_suresi_dakika']?.toString() ?? '';
      _yatayHizController.text = d['maksimum_yatay_hiz_ms']?.toString() ?? '';
      _ruzgarController.text = d['maksimum_ruzgara_dayanim_kmh']?.toString() ?? '';
      _kameraModeliController.text = d['kamera_modeli'] ?? '';
      _kameraCozunurluguController.text = d['kamera_cozunurlugu'] ?? '';
      
      _gimbalVar = d['gimbal_var'] ?? true;
      _engelAlgilamaVar = d['engel_algilama_var'] ?? false;
      _gpsVar = d['gps_var'] ?? true;
      
      _existingImageUrl = d['resim_url'];
    }
  }

  Future<void> _pickImage(ImageSource source) async {
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 70);
    
    if (pickedFile != null) {
      setState(() {
        _imageFile = File(pickedFile.path);
      });
    }
  }

  void _showImageSourceDialog() {
    showModalBottomSheet(
      context: context,
      backgroundColor: AppColors.elevatedCard,
      builder: (context) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt, color: AppColors.primaryAccent),
              title: const Text('Kamera ile Çek', style: TextStyle(color: AppColors.primaryText)),
              onTap: () {
                context.pop();
                _pickImage(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppColors.primaryAccent),
              title: const Text('Galeriden Seç', style: TextStyle(color: AppColors.primaryText)),
              onTap: () {
                context.pop();
                _pickImage(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final repo = ref.read(droneRepositoryProvider);
      String? finalImageUrl = _existingImageUrl;

      if (_imageFile != null) {
        final fileName = 'drone_${DateTime.now().millisecondsSinceEpoch}.jpg';
        finalImageUrl = await repo.uploadDroneImage(_imageFile!, fileName);
      }

      final data = {
        'marka': _markaController.text.trim(),
        'model': _modelController.text.trim(),
        'seri_numarasi': _seriNoController.text.trim(),
        'agirlik_gram': int.tryParse(_agirlikController.text.trim()),
        'maksimum_ucus_suresi_dakika': int.tryParse(_ucusSuresiController.text.trim()),
        'maksimum_yatay_hiz_ms': double.tryParse(_yatayHizController.text.trim()),
        'maksimum_ruzgara_dayanim_kmh': double.tryParse(_ruzgarController.text.trim()),
        'kamera_modeli': _kameraModeliController.text.trim(),
        'kamera_cozunurlugu': _kameraCozunurluguController.text.trim(),
        'gimbal_var': _gimbalVar,
        'engel_algilama_var': _engelAlgilamaVar,
        // ignore: use_null_aware_elements
        if (finalImageUrl != null) 'resim_url': finalImageUrl,
      };

      if (widget.drone == null) {
        await repo.addDrone(data);
      } else {
        await repo.updateDrone(widget.drone!['id'], data);
      }

      // Değişiklik oldu, listeyi yenile
      ref.invalidate(droneListProvider);
      
      if (mounted) {
        context.pop(); // Formu kapat
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Hata: $e'), backgroundColor: AppColors.danger),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.drone != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: Text(isEditing ? 'Drone Güncelle' : 'Yeni Drone Ekle', style: const TextStyle(color: AppColors.primaryText)),
        leading: IconButton(
          icon: const Icon(Icons.close, color: AppColors.primaryAccent),
          onPressed: () => context.pop(),
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Resim Seçici (Kamera/Galeri)
                    GestureDetector(
                      onTap: _showImageSourceDialog,
                      child: Container(
                        height: 200,
                        decoration: BoxDecoration(
                          color: AppColors.card,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: AppColors.mutedText.withValues(alpha: 0.3)),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: _imageFile != null
                            ? Image.file(_imageFile!, fit: BoxFit.cover)
                            : (_existingImageUrl != null && _existingImageUrl!.isNotEmpty)
                                ? Image.network(_existingImageUrl!, fit: BoxFit.cover)
                                : const Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.add_a_photo, size: 48, color: AppColors.primaryAccent),
                                      SizedBox(height: 8),
                                      Text('Fotoğraf Çek / Seç', style: TextStyle(color: AppColors.secondaryText)),
                                    ],
                                  ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    
                    const Text('TEMEL BİLGİLER', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _buildTextField(_markaController, 'Marka (Örn: DJI)*', Icons.branding_watermark, required: true),
                    const SizedBox(height: 16),
                    _buildTextField(_modelController, 'Model (Örn: Mavic 3)*', Icons.flight, required: true),
                    const SizedBox(height: 16),
                    _buildTextField(_seriNoController, 'Seri Numarası', Icons.tag),
                    
                    const SizedBox(height: 24),
                    const Text('TEKNİK BİLGİLER', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildTextField(_agirlikController, 'Ağırlık (gr)', Icons.scale, keyboardType: TextInputType.number)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildTextField(_ucusSuresiController, 'Uçuş Süresi (dk)', Icons.timer, keyboardType: TextInputType.number)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildTextField(_yatayHizController, 'Yatay Hız (m/s)', Icons.speed, keyboardType: TextInputType.number)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildTextField(_ruzgarController, 'Rüzgar Dayanımı (km/h)', Icons.air, keyboardType: TextInputType.number)),
                      ],
                    ),
                    
                    const SizedBox(height: 24),
                    const Text('DONANIM ÖZELLİKLERİ', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    _buildTextField(_kameraModeliController, 'Kamera Modeli', Icons.camera_alt),
                    const SizedBox(height: 16),
                    _buildTextField(_kameraCozunurluguController, 'Kamera Çözünürlüğü', Icons.hd),
                    const SizedBox(height: 16),
                    
                    SwitchListTile(
                      title: const Text('Gimbal Var Mı?', style: TextStyle(color: AppColors.primaryText)),
                      activeTrackColor: AppColors.primaryAccent,
                      value: _gimbalVar,
                      onChanged: (v) => setState(() => _gimbalVar = v),
                    ),
                    SwitchListTile(
                      title: const Text('Engel Algılama Sistemi', style: TextStyle(color: AppColors.primaryText)),
                      activeTrackColor: AppColors.primaryAccent,
                      value: _engelAlgilamaVar,
                      onChanged: (v) => setState(() => _engelAlgilamaVar = v),
                    ),
                    SwitchListTile(
                      title: const Text('GPS Modülü', style: TextStyle(color: AppColors.primaryText)),
                      activeTrackColor: AppColors.primaryAccent,
                      value: _gpsVar,
                      onChanged: (v) => setState(() => _gpsVar = v),
                    ),
                    
                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _saveForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryAccent,
                        foregroundColor: AppColors.background,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: Text(isEditing ? 'DEĞİŞİKLİKLERİ KAYDET' : 'DRONE EKLE', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool required = false, TextInputType? keyboardType}) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: AppColors.primaryText),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.secondaryText),
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
        prefixIcon: Icon(icon, color: AppColors.mutedText),
      ),
      validator: required ? (v) => v == null || v.isEmpty ? 'Bu alan zorunludur' : null : null,
    );
  }

  @override
  void dispose() {
    _markaController.dispose();
    _modelController.dispose();
    _seriNoController.dispose();
    _agirlikController.dispose();
    _ucusSuresiController.dispose();
    _yatayHizController.dispose();
    _ruzgarController.dispose();
    _kameraModeliController.dispose();
    _kameraCozunurluguController.dispose();
    super.dispose();
  }
}
