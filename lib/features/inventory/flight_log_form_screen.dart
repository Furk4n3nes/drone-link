import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/flight_log_provider.dart';
import 'package:drone/core/services/drone_provider.dart';
import 'package:drone/core/services/location_provider.dart';
import 'package:drone/core/services/battery_provider.dart';

class FlightLogFormScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic>? initialPlan;
  
  const FlightLogFormScreen({super.key, this.initialPlan});

  @override
  ConsumerState<FlightLogFormScreen> createState() => _FlightLogFormScreenState();
}

class _FlightLogFormScreenState extends ConsumerState<FlightLogFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  String? _selectedLocationId;
  String? _selectedDroneId;
  String? _selectedBataryaId;
  
  final _sureController = TextEditingController();
  final _irtifaController = TextEditingController();
  final _mesafeController = TextEditingController();
  final _basBataryaController = TextEditingController();
  final _bitBataryaController = TextEditingController();
  final _notlarController = TextEditingController();
  
  bool _basarili = true;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialPlan != null) {
      _selectedLocationId = widget.initialPlan!['lokasyon_id'];
      _selectedDroneId = widget.initialPlan!['drone_id'];
      _sureController.text = widget.initialPlan!['tahmini_ucus_suresi_dakika']?.toString() ?? '15';
      _irtifaController.text = widget.initialPlan!['maksimum_irtifa_m']?.toString() ?? '120';
    }
  }

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLocationId == null || _selectedDroneId == null) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Lokasyon ve Drone seçmek zorunludur')));
      return;
    }

    setState(() => _isLoading = true);

    try {
      final repo = ref.read(flightLogRepositoryProvider);
      
      final data = {
        'lokasyon_id': _selectedLocationId,
        'drone_id': _selectedDroneId,
        'batarya_id': _selectedBataryaId, // Eğer seçilirse DB'de döngüsü artırılacak
        'ucus_plani_id': widget.initialPlan?['id'],
        'tarih': DateTime.now().toIso8601String().split('T').first,
        'baslangic_zamani': DateTime.now().subtract(Duration(minutes: int.tryParse(_sureController.text) ?? 15)).toIso8601String(),
        'bitis_zamani': DateTime.now().toIso8601String(),
        'toplam_sure_dakika': int.tryParse(_sureController.text.trim()) ?? 0,
        'maksimum_irtifa_m': double.tryParse(_irtifaController.text.trim()) ?? 0,
        'toplam_mesafe_m': double.tryParse(_mesafeController.text.trim()) ?? 0,
        'baslangic_batarya_yuzde': double.tryParse(_basBataryaController.text.trim()) ?? 100,
        'bitis_batarya_yuzde': double.tryParse(_bitBataryaController.text.trim()) ?? 20,
        'kullanilan_batarya_sayisi': 1,
        'basarili': _basarili,
        'pilot_notlari': _notlarController.text.trim(),
        'durum': 'Tamamlandı',
      };

      await repo.addFlightLog(data);

      ref.invalidate(flightLogListProvider);
      ref.invalidate(flightStatisticsProvider);
      ref.invalidate(batteryListProvider); // Batarya döngüsü arttığı için listeyi yenile
      
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: AppColors.danger));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationAsync = ref.watch(locationListProvider);
    final droneAsync = ref.watch(droneListProvider);
    final bataryaAsync = ref.watch(batteryListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: const Text('Yeni Uçuş Kaydı', style: TextStyle(color: AppColors.primaryText)),
        leading: IconButton(icon: const Icon(Icons.close, color: AppColors.primaryAccent), onPressed: () => context.pop()),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('TEMEL BİLGİLER', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    locationAsync.when(
                      data: (locs) => DropdownButtonFormField<String>(
                        initialValue: _selectedLocationId,
                        dropdownColor: AppColors.elevatedCard,
                        style: const TextStyle(color: AppColors.primaryText),
                        decoration: InputDecoration(
                          labelText: 'Lokasyon',
                          labelStyle: const TextStyle(color: AppColors.secondaryText),
                          filled: true,
                          fillColor: AppColors.card,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                        ),
                        items: locs.map((l) => DropdownMenuItem(value: l['id'].toString(), child: Text(l['ad']))).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedLocationId = val;
                          });
                        },
                      ),
                      loading: () => const LinearProgressIndicator(),
                      error: (e, s) => const Text('Hata', style: TextStyle(color: AppColors.danger)),
                    ),
                    const SizedBox(height: 16),
                    droneAsync.when(
                      data: (drones) => DropdownButtonFormField<String>(
                        initialValue: _selectedDroneId,
                        dropdownColor: AppColors.elevatedCard,
                        style: const TextStyle(color: AppColors.primaryText),
                        decoration: InputDecoration(
                          labelText: 'Drone',
                          labelStyle: const TextStyle(color: AppColors.secondaryText),
                          filled: true,
                          fillColor: AppColors.card,
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                        ),
                        items: drones.map((d) => DropdownMenuItem(value: d['id'].toString(), child: Text('${d['marka']} ${d['model']}'))).toList(),
                        onChanged: (val) {
                          setState(() {
                            _selectedDroneId = val;
                            _selectedBataryaId = null; // Drone değiştiğinde bataryayı sıfırla
                          });
                        },
                      ),
                      loading: () => const LinearProgressIndicator(),
                      error: (e, s) => const Text('Hata', style: TextStyle(color: AppColors.danger)),
                    ),
                    const SizedBox(height: 16),
                    
                    // Drone seçiliyse o drone'a ait bataryaları göster
                    if (_selectedDroneId != null)
                      bataryaAsync.when(
                        data: (bataryalar) {
                          final droneBateries = bataryalar.where((b) => b['drone_id'] == _selectedDroneId).toList();
                          return DropdownButtonFormField<String>(
                            initialValue: _selectedBataryaId,
                            dropdownColor: AppColors.elevatedCard,
                            style: const TextStyle(color: AppColors.primaryText),
                            decoration: InputDecoration(
                              labelText: 'Kullanılan Batarya (Seçilirse Döngüsü +1 Artar)',
                              labelStyle: const TextStyle(color: AppColors.secondaryText),
                              filled: true,
                              fillColor: AppColors.card,
                              border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                            ),
                            items: droneBateries.map((b) => DropdownMenuItem(value: b['id'].toString(), child: Text('${b['batarya_adi']} (${b['seri_numarasi']})'))).toList(),
                            onChanged: (val) {
                              setState(() {
                                _selectedBataryaId = val;
                              });
                            },
                          );
                        },
                        loading: () => const LinearProgressIndicator(),
                        error: (e, s) => const SizedBox(),
                      ),
                      
                    const SizedBox(height: 32),
                    const Text('UÇUŞ İSTATİSTİKLERİ', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildTextField('Gerçekleşen Süre (Dk)', _sureController, Icons.timer, isNumber: true)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildTextField('Max İrtifa (m)', _irtifaController, Icons.height, isNumber: true)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    _buildTextField('Uçulan Toplam Mesafe (m)', _mesafeController, Icons.route, isNumber: true),
                    
                    const SizedBox(height: 32),
                    const Text('BATARYA PERFORMANSI', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(child: _buildTextField('Başlangıç %', _basBataryaController, Icons.battery_full, isNumber: true)),
                        const SizedBox(width: 16),
                        Expanded(child: _buildTextField('Bitiş %', _bitBataryaController, Icons.battery_1_bar, isNumber: true)),
                      ],
                    ),

                    const SizedBox(height: 32),
                    const Text('DEĞERLENDİRME', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 16),
                    SwitchListTile(
                      title: const Text('Uçuş Başarılı Mı?', style: TextStyle(color: AppColors.primaryText)),
                      subtitle: const Text('Sorunsuz tamamlandı', style: TextStyle(color: AppColors.secondaryText)),
                      value: _basarili,
                      activeTrackColor: AppColors.success,
                      onChanged: (val) => setState(() => _basarili = val),
                      tileColor: AppColors.card,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    const SizedBox(height: 16),
                    _buildTextField('Pilot Notları', _notlarController, Icons.notes, maxLines: 3),

                    const SizedBox(height: 32),
                    ElevatedButton(
                      onPressed: _saveForm,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryAccent,
                        foregroundColor: AppColors.background,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        minimumSize: const Size(double.infinity, 50),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      child: const Text('UÇUŞU KAYDET', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, IconData icon, {bool isNumber = false, int maxLines = 1}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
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
      validator: (val) => val == null || val.isEmpty ? 'Gerekli' : null,
    );
  }
}
