import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/media_provider.dart';
import 'package:drone/core/services/location_provider.dart';
import 'package:drone/core/services/flight_log_provider.dart';

class MediaUploadScreen extends ConsumerStatefulWidget {
  const MediaUploadScreen({super.key});

  @override
  ConsumerState<MediaUploadScreen> createState() => _MediaUploadScreenState();
}

class _MediaUploadScreenState extends ConsumerState<MediaUploadScreen> {
  final _aciklamaController = TextEditingController();
  
  String? _selectedLocationId;
  String? _selectedUcusId;
  
  File? _selectedFile;
  String? _fileType; // 'image' veya 'video'
  bool _isLoading = false;

  final ImagePicker _picker = ImagePicker();

  Future<void> _pickMedia({required bool isVideo}) async {
    final XFile? picked;
    if (isVideo) {
      picked = await _picker.pickVideo(source: ImageSource.gallery);
    } else {
      picked = await _picker.pickImage(source: ImageSource.gallery);
    }

    if (picked != null) {
      setState(() {
        _selectedFile = File(picked!.path);
        _fileType = isVideo ? 'video/mp4' : 'image/jpeg';
      });
    }
  }

  Future<void> _upload() async {
    if (_selectedFile == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen bir dosya seçin')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      await ref.read(mediaRepositoryProvider).uploadMedia(
        _selectedFile!,
        _fileType!,
        lokasyonId: _selectedLocationId,
        ucusId: _selectedUcusId,
        aciklama: _aciklamaController.text.trim(),
      );
      
      ref.invalidate(mediaListProvider);
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Medya başarıyla yüklendi!'), backgroundColor: AppColors.success));
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: AppColors.danger));
      }
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationAsync = ref.watch(locationListProvider);
    final flightLogsAsync = ref.watch(flightLogListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: const Text('Medya Yükle', style: TextStyle(color: AppColors.primaryText)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.primaryAccent), onPressed: () => context.pop()),
      ),
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(color: AppColors.primaryAccent),
                  SizedBox(height: 16),
                  Text('Dosya sunucuya yükleniyor. Lütfen bekleyin...', style: TextStyle(color: AppColors.secondaryText)),
                ],
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // DOSYA SEÇİM ALANI
                  if (_selectedFile == null)
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.primaryAccent.withValues(alpha: 0.5), style: BorderStyle.solid),
                      ),
                      child: Column(
                        children: [
                          const Icon(Icons.cloud_upload, size: 64, color: AppColors.primaryAccent),
                          const SizedBox(height: 16),
                          const Text('Görsel veya Video Seçin', style: TextStyle(color: AppColors.primaryText, fontSize: 16)),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton.icon(
                                onPressed: () => _pickMedia(isVideo: false),
                                icon: const Icon(Icons.photo),
                                label: const Text('Fotoğraf'),
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.elevatedCard, foregroundColor: AppColors.primaryAccent),
                              ),
                              const SizedBox(width: 16),
                              ElevatedButton.icon(
                                onPressed: () => _pickMedia(isVideo: true),
                                icon: const Icon(Icons.videocam),
                                label: const Text('Video'),
                                style: ElevatedButton.styleFrom(backgroundColor: AppColors.elevatedCard, foregroundColor: AppColors.primaryAccent),
                              ),
                            ],
                          )
                        ],
                      ),
                    )
                  else
                    Container(
                      height: 200,
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(16),
                        image: _fileType == 'image/jpeg'
                            ? DecorationImage(image: FileImage(_selectedFile!), fit: BoxFit.cover)
                            : null,
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          if (_fileType == 'video/mp4')
                            const Icon(Icons.videocam, size: 64, color: AppColors.primaryAccent),
                          Positioned(
                            top: 8, right: 8,
                            child: IconButton(
                              icon: const Icon(Icons.cancel, color: AppColors.danger),
                              onPressed: () => setState(() => _selectedFile = null),
                            ),
                          )
                        ],
                      ),
                    ),
                  
                  const SizedBox(height: 24),
                  
                  // METADATA ALANI
                  const Text('Medya Bilgileri', style: TextStyle(color: AppColors.primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  
                  TextField(
                    controller: _aciklamaController,
                    maxLines: 3,
                    style: const TextStyle(color: AppColors.primaryText),
                    decoration: InputDecoration(
                      labelText: 'Açıklama / Hikaye',
                      labelStyle: const TextStyle(color: AppColors.secondaryText),
                      filled: true,
                      fillColor: AppColors.card,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                    ),
                  ),
                  const SizedBox(height: 16),
                  
                  locationAsync.when(
                    data: (locs) => DropdownButtonFormField<String>(
                      initialValue: _selectedLocationId,
                      dropdownColor: AppColors.elevatedCard,
                      style: const TextStyle(color: AppColors.primaryText),
                      decoration: InputDecoration(
                        labelText: 'Lokasyon (İsteğe Bağlı)',
                        labelStyle: const TextStyle(color: AppColors.secondaryText),
                        filled: true,
                        fillColor: AppColors.card,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                      ),
                      items: locs.map((l) => DropdownMenuItem(value: l['id'].toString(), child: Text(l['ad']))).toList(),
                      onChanged: (val) => setState(() => _selectedLocationId = val),
                    ),
                    loading: () => const LinearProgressIndicator(),
                    error: (e, s) => const SizedBox(),
                  ),
                  const SizedBox(height: 16),

                  flightLogsAsync.when(
                    data: (flights) => DropdownButtonFormField<String>(
                      initialValue: _selectedUcusId,
                      dropdownColor: AppColors.elevatedCard,
                      style: const TextStyle(color: AppColors.primaryText),
                      decoration: InputDecoration(
                        labelText: 'İlgili Uçuş Kaydı (İsteğe Bağlı)',
                        labelStyle: const TextStyle(color: AppColors.secondaryText),
                        filled: true,
                        fillColor: AppColors.card,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                      ),
                      items: flights.map((f) => DropdownMenuItem(value: f['id'].toString(), child: Text('${f['tarih']} - ${f['lokasyonlar']?['ad'] ?? 'Bilinmeyen'}'))).toList(),
                      onChanged: (val) => setState(() => _selectedUcusId = val),
                    ),
                    loading: () => const SizedBox(),
                    error: (e, s) => const SizedBox(),
                  ),

                  const SizedBox(height: 32),
                  
                  ElevatedButton(
                    onPressed: _selectedFile == null ? null : _upload,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryAccent,
                      foregroundColor: AppColors.background,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: const Text('MEDYAYI YÜKLE', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
                ],
              ),
            ),
    );
  }
}
