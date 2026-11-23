import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/battery_provider.dart';
import 'package:drone/core/services/drone_provider.dart';

class BatteryFormScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? battery;

  const BatteryFormScreen({super.key, this.battery});

  @override
  ConsumerState<BatteryFormScreen> createState() => _BatteryFormScreenState();
}

class _BatteryFormScreenState extends ConsumerState<BatteryFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _adController = TextEditingController();
  final _seriNoController = TextEditingController();
  final _donguController = TextEditingController();
  final _sarjController = TextEditingController();
  final _saglikController = TextEditingController();
  final _sureController = TextEditingController();
  final _notlarController = TextEditingController();

  String? _selectedDroneId;
  String _durum = 'Hazır';
  
  final List<String> _durumListesi = ['Hazır', 'Şarjda', 'Deşarj', 'Bakımda', 'Arızalı'];
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.battery != null) {
      final b = widget.battery!;
      _selectedDroneId = b['drone_id'];
      _adController.text = b['batarya_adi'] ?? '';
      _seriNoController.text = b['seri_numarasi'] ?? '';
      _donguController.text = b['toplam_dongu_sayisi']?.toString() ?? '0';
      _sarjController.text = b['mevcut_sarj_yuzdesi']?.toString() ?? '100';
      _saglikController.text = b['saglik_yuzdesi']?.toString() ?? '100';
      _sureController.text = b['ucus_suresi_dk']?.toString() ?? '30';
      _notlarController.text = b['notlar'] ?? '';
      _durum = b['durum'] ?? 'Hazır';
      if (!_durumListesi.contains(_durum)) _durum = 'Hazır';
    }
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDroneId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lütfen bir drone seçin')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repo = ref.read(batteryRepositoryProvider);
      
      final data = {
        'drone_id': _selectedDroneId,
        'batarya_adi': _adController.text.trim(),
        'seri_numarasi': _seriNoController.text.trim(),
        'toplam_dongu_sayisi': int.tryParse(_donguController.text.trim()) ?? 0,
        'mevcut_sarj_yuzdesi': double.tryParse(_sarjController.text.trim()) ?? 100.0,
        'saglik_yuzdesi': double.tryParse(_saglikController.text.trim()) ?? 100.0,
        'ucus_suresi_dk': double.tryParse(_sureController.text.trim()) ?? 30.0,
        'durum': _durum,
        'notlar': _notlarController.text.trim(),
      };

      if (widget.battery == null) {
        await repo.addBattery(data);
      } else {
        await repo.updateBattery(widget.battery!['id'], data);
      }

      ref.invalidate(batteryListProvider);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: AppColors.danger));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final droneListAsync = ref.watch(droneListProvider);
    final isEditing = widget.battery != null;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: Text(isEditing ? 'Batarya Güncelle' : 'Yeni Batarya Ekle', style: const TextStyle(color: AppColors.primaryText)),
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
                  const Text('BAĞLI OLDUĞU DRONE*', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  droneListAsync.when(
                    loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
                    error: (e, s) => Text('Drone listesi yüklenemedi: $e', style: const TextStyle(color: AppColors.danger)),
                    data: (drones) {
                      if (drones.isEmpty) {
                        return const Text('Henüz hiç drone eklemediniz. Lütfen önce menüden Drone ekleyin.', style: TextStyle(color: AppColors.warning));
                      }
                      return DropdownButtonFormField<String>(
                        initialValue: _selectedDroneId,
                        dropdownColor: AppColors.elevatedCard,
                        style: const TextStyle(color: AppColors.primaryText),
                        decoration: InputDecoration(
                          filled: true,
                          fillColor: AppColors.card,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                          prefixIcon: const Icon(Icons.flight, color: AppColors.mutedText),
                        ),
                        hint: const Text('Drone Seçin', style: TextStyle(color: AppColors.secondaryText)),
                        items: drones.map((d) {
                          return DropdownMenuItem<String>(
                            value: d['id'],
                            child: Text('${d['marka']} ${d['model']}'),
                          );
                        }).toList(),
                        onChanged: (val) => setState(() => _selectedDroneId = val),
                        validator: (v) => v == null ? 'Gerekli' : null,
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  
                  const Text('TEMEL BİLGİLER', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _buildTextField(_adController, 'Batarya Adı (Örn: Batarya 1)*', Icons.battery_std, required: true),
                  const SizedBox(height: 16),
                  _buildTextField(_seriNoController, 'Seri Numarası', Icons.tag),
                  
                  const SizedBox(height: 24),
                  const Text('SAĞLIK VE DURUM', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _buildTextField(_sarjController, 'Mevcut Şarj (%)', Icons.bolt, keyboardType: TextInputType.number)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildTextField(_saglikController, 'Sağlık (%)', Icons.favorite, keyboardType: TextInputType.number)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(child: _buildTextField(_sureController, 'Uçuş Süresi (Dk)', Icons.timer, keyboardType: TextInputType.number)),
                      const SizedBox(width: 16),
                      Expanded(child: _buildTextField(_donguController, 'Döngü Sayısı', Icons.loop, keyboardType: TextInputType.number)),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          initialValue: _durum,
                          dropdownColor: AppColors.elevatedCard,
                          style: const TextStyle(color: AppColors.primaryText),
                          decoration: InputDecoration(
                            labelText: 'Durum',
                            labelStyle: const TextStyle(color: AppColors.secondaryText),
                            filled: true,
                            fillColor: AppColors.card,
                            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                          ),
                          items: _durumListesi.map((d) => DropdownMenuItem(value: d, child: Text(d))).toList(),
                          onChanged: (val) { if(val != null) setState(() => _durum = val); },
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 24),
                  _buildTextField(_notlarController, 'Notlar', Icons.notes, maxLines: 3),
                  
                  const SizedBox(height: 32),
                  ElevatedButton(
                    onPressed: _saveForm,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primaryAccent,
                      foregroundColor: AppColors.background,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    child: Text(isEditing ? 'GÜNCELLE' : 'BATARYA EKLE', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  ),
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
}
