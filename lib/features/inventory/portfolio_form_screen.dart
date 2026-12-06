import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/portfolio_provider.dart';
import 'package:drone/core/services/media_provider.dart';

class PortfolioFormScreen extends ConsumerStatefulWidget {
  const PortfolioFormScreen({super.key});

  @override
  ConsumerState<PortfolioFormScreen> createState() => _PortfolioFormScreenState();
}

class _PortfolioFormScreenState extends ConsumerState<PortfolioFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _baslikController = TextEditingController();
  final _aciklamaController = TextEditingController();
  
  String? _selectedMediaUrl;
  bool _yayinda = false;
  bool _isLoading = false;

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);

    try {
      final data = {
        'baslik': _baslikController.text.trim(),
        'aciklama': _aciklamaController.text.trim(),
        'slug': 'portfoy-${DateTime.now().millisecondsSinceEpoch}',
        'kapak_fotografi_url': _selectedMediaUrl,
        'herkese_acik': _yayinda,
      };

      await ref.read(portfolioRepositoryProvider).addPortfolio(data);
      ref.invalidate(portfolioListProvider);
      
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e (Slug benzersiz olmalı)'), backgroundColor: AppColors.danger));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: const Text('Yeni Portföy Albümü', style: TextStyle(color: AppColors.primaryText)),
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
                    _buildTextField('Albüm Başlığı (Örn: Hazar Gölü)', _baslikController, Icons.title),
                    const SizedBox(height: 16),
                    _buildTextField('Açıklama', _aciklamaController, Icons.notes, maxLines: 3),
                    const SizedBox(height: 16),
                    
                    Consumer(
                      builder: (context, ref, child) {
                        final mediaAsync = ref.watch(mediaListProvider);
                        
                        return mediaAsync.when(
                          loading: () => const LinearProgressIndicator(),
                          error: (e, s) => Text('Medya yüklenemedi: $e'),
                          data: (mediaList) {
                            if (mediaList.isEmpty) return const Text('Kapak görseli için önce Medya Galerisi\'ne fotoğraf/video yükleyin.', style: TextStyle(color: AppColors.secondaryText));
                            
                            return DropdownButtonFormField<String>(
                              value: _selectedMediaUrl,
                              isExpanded: true,
                              dropdownColor: AppColors.elevatedCard,
                              style: const TextStyle(color: AppColors.primaryText),
                              decoration: InputDecoration(
                                labelText: 'Kapak Görseli Seç (İsteğe Bağlı)',
                                labelStyle: const TextStyle(color: AppColors.secondaryText),
                                filled: true,
                                fillColor: AppColors.card,
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                              ),
                              items: mediaList.map((m) {
                                final isVideo = m['dosya_turu']?.contains('video') ?? false;
                                return DropdownMenuItem<String>(
                                  value: m['dosya_url'].toString(),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40, height: 40,
                                        decoration: BoxDecoration(
                                          color: AppColors.background,
                                          borderRadius: BorderRadius.circular(4),
                                        ),
                                        clipBehavior: Clip.antiAlias,
                                        child: isVideo 
                                          ? const Icon(Icons.videocam, color: AppColors.primaryAccent) 
                                          : Image.network(m['dosya_url'], fit: BoxFit.cover, errorBuilder: (c, e, s) => const Icon(Icons.broken_image)),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          m['lokasyonlar']?['ad'] ?? 'Bilinmeyen Medya', 
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) => setState(() => _selectedMediaUrl = val),
                            );
                          }
                        );
                      }
                    ),
                    const SizedBox(height: 24),
                    
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.card,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: SwitchListTile(
                        title: const Text('Herkese Açık Yayınla', style: TextStyle(color: AppColors.primaryText, fontWeight: FontWeight.bold)),
                        subtitle: const Text('Açıksa oluşturduğunuz slug linkinden herkes erişebilir.', style: TextStyle(color: AppColors.secondaryText, fontSize: 12)),
                        value: _yayinda,
                        activeTrackColor: AppColors.success,
                        onChanged: (val) => setState(() => _yayinda = val),
                        secondary: Icon(_yayinda ? Icons.public : Icons.public_off, color: _yayinda ? AppColors.success : AppColors.secondaryText),
                      ),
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
                      child: const Text('PORTFÖYÜ OLUŞTUR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, {int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      style: const TextStyle(color: AppColors.primaryText),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.secondaryText),
        prefixIcon: Icon(icon, color: AppColors.secondaryText),
        filled: true,
        fillColor: AppColors.card,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
      ),
      validator: (val) => val == null || val.isEmpty ? 'Gerekli alan' : null,
    );
  }
}
