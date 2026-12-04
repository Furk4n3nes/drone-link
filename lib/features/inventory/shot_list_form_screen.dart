import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/shot_list_provider.dart';
import 'package:drone/core/services/location_provider.dart';

class ShotListFormScreen extends ConsumerStatefulWidget {
  const ShotListFormScreen({super.key});

  @override
  ConsumerState<ShotListFormScreen> createState() => _ShotListFormScreenState();
}

class _ShotListFormScreenState extends ConsumerState<ShotListFormScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _adController = TextEditingController();
  final _aciklamaController = TextEditingController();
  final _sureController = TextEditingController();
  
  String? _selectedLocationId;
  String _cekimTuru = 'Genel';
  bool _isLoading = false;
  bool _otonomYapayZeka = true; // AI Otonom varsayılan olarak açık
  
  final List<String> _cekimTurleri = ['Genel', 'Sinematik', 'Emlak', 'Haritalama', 'Etkinlik', 'Aksiyon'];

  Future<void> _saveForm() async {
    if (!_formKey.currentState!.validate()) return;
    
    setState(() => _isLoading = true);

    try {
      final data = {
        'ad': _adController.text.trim(),
        'aciklama': _aciklamaController.text.trim(),
        'lokasyon_id': _selectedLocationId,
        'hedef_sure_dakika': int.tryParse(_sureController.text.trim()) ?? 0,
        'cekim_turu': _cekimTuru,
        'durum': 'Taslak',
      };

      final listId = await ref.read(shotListRepositoryProvider).addShotList(data);

      if (_otonomYapayZeka && listId.isNotEmpty) {
        await _generateAutonomousShots(ref.read(shotListRepositoryProvider), listId, _cekimTuru);
      }

      ref.invalidate(shotListsProvider);
      if (mounted) context.pop();
    } catch (e) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Hata: $e'), backgroundColor: AppColors.danger));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _generateAutonomousShots(ShotListRepository repo, String listId, String cekimTuru) async {
    List<Map<String, dynamic>> aiShots = [];

    switch (cekimTuru) {
      case 'Sinematik':
        aiShots = [
          {'ad': 'Geniş Açı Kurulum', 'turu': 'Pan', 'alt': 25.0, 'spd': 1.5, 'gmb': -10.0, 'dur': 30},
          {'ad': 'Hedefe Yakınlaşma (Reveal)', 'turu': 'Dolly', 'alt': 15.0, 'spd': 2.0, 'gmb': 0.0, 'dur': 20},
          {'ad': 'Sinematik Hyperlapse', 'turu': 'Hyperlapse', 'alt': 50.0, 'spd': 0.5, 'gmb': -20.0, 'dur': 180},
          {'ad': 'Altın Oran Orbit', 'turu': 'Orbit', 'alt': 35.0, 'spd': 3.0, 'gmb': -25.0, 'dur': 60},
        ];
        break;
      case 'Haritalama':
        aiShots = [
          {'ad': 'Nadir (Dik) Izgara Uçuşu 1', 'turu': 'Statik', 'alt': 100.0, 'spd': 6.0, 'gmb': -90.0, 'dur': 300},
          {'ad': 'Nadir (Dik) Izgara Uçuşu 2', 'turu': 'Statik', 'alt': 100.0, 'spd': 6.0, 'gmb': -90.0, 'dur': 300},
          {'ad': 'Çevre Sınır Taraması (Eğimli)', 'turu': 'Orbit', 'alt': 80.0, 'spd': 5.0, 'gmb': -45.0, 'dur': 120},
        ];
        break;
      case 'Emlak':
        aiShots = [
          {'ad': 'Ön Cephe Yakınlaşma', 'turu': 'Tracking', 'alt': 10.0, 'spd': 1.0, 'gmb': 5.0, 'dur': 15},
          {'ad': 'Çatı Çevresi Dönüş', 'turu': 'Orbit', 'alt': 30.0, 'spd': 2.5, 'gmb': -35.0, 'dur': 45},
          {'ad': 'Arka Bahçe Uzaklaşma', 'turu': 'Dolly', 'alt': 15.0, 'spd': 3.0, 'gmb': -15.0, 'dur': 20},
          {'ad': 'Mahalle Kuşbakışı', 'turu': 'Pan', 'alt': 60.0, 'spd': 1.0, 'gmb': -20.0, 'dur': 25},
        ];
        break;
      case 'Aksiyon':
        aiShots = [
          {'ad': 'Yüksek Hızlı Takip', 'turu': 'Tracking', 'alt': 5.0, 'spd': 15.0, 'gmb': 0.0, 'dur': 30},
          {'ad': 'Dinamik Profil Takibi', 'turu': 'Tracking', 'alt': 4.0, 'spd': 12.0, 'gmb': 5.0, 'dur': 25},
          {'ad': 'Geçiş (Fly-by) Çekimi', 'turu': 'Tilt', 'alt': 8.0, 'spd': 18.0, 'gmb': -10.0, 'dur': 10},
        ];
        break;
      case 'Etkinlik':
        aiShots = [
          {'ad': 'Kalabalık Yavaş Tarama', 'turu': 'Pan', 'alt': 35.0, 'spd': 1.0, 'gmb': -30.0, 'dur': 40},
          {'ad': 'Sahne Arkası Orbit', 'turu': 'Orbit', 'alt': 25.0, 'spd': 2.0, 'gmb': -15.0, 'dur': 50},
          {'ad': 'Genel Atmosfer Statik', 'turu': 'Statik', 'alt': 50.0, 'spd': 0.0, 'gmb': -25.0, 'dur': 60},
        ];
        break;
      default: // Genel
        aiShots = [
          {'ad': 'Genel Çevre Keşfi', 'turu': 'Orbit', 'alt': 45.0, 'spd': 2.0, 'gmb': -30.0, 'dur': 60},
          {'ad': 'Detay / Nokta İlgi (POI)', 'turu': 'POI', 'alt': 20.0, 'spd': 1.5, 'gmb': -15.0, 'dur': 45},
          {'ad': 'Panoramik Çıkış', 'turu': 'Tracking', 'alt': 60.0, 'spd': 5.0, 'gmb': 0.0, 'dur': 30},
        ];
    }

    for (int i = 0; i < aiShots.length; i++) {
      final shot = aiShots[i];
      await repo.addShot({
        'cekim_listesi_id': listId,
        'sira_no': i + 1,
        'ad': 'AI SHOT 0${i + 1} - ${shot['ad']}',
        'cekim_turu': shot['turu'],
        'baslangic_irtifasi_m': shot['alt'],
        'hiz_ms': shot['spd'],
        'gimbal_baslangic': shot['gmb'],
        'sure_saniye': shot['dur'],
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final locationAsync = ref.watch(locationListProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: const Text('Yeni Çekim Listesi', style: TextStyle(color: AppColors.primaryText)),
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
                    _buildTextField('Proje / Çekim Adı', _adController, Icons.movie_creation),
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
                      error: (e, s) => const Text('Hata', style: TextStyle(color: AppColors.danger)),
                    ),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<String>(
                      initialValue: _cekimTuru,
                      dropdownColor: AppColors.elevatedCard,
                      style: const TextStyle(color: AppColors.primaryText),
                      decoration: InputDecoration(
                        labelText: 'Çekim Konsepti',
                        labelStyle: const TextStyle(color: AppColors.secondaryText),
                        filled: true,
                        fillColor: AppColors.card,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                      ),
                      items: _cekimTurleri.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                      onChanged: (val) { if(val != null) setState(() => _cekimTuru = val); },
                    ),
                    const SizedBox(height: 16),
                    _buildTextField('Hedef Süre (Dakika)', _sureController, Icons.timer, isNumber: true),
                    const SizedBox(height: 16),
                    _buildTextField('Açıklama / Senaryo', _aciklamaController, Icons.notes, maxLines: 3),
                    const SizedBox(height: 16),
                    
                    Container(
                      decoration: BoxDecoration(
                        color: AppColors.primaryAccent.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.primaryAccent.withValues(alpha: 0.3)),
                      ),
                      child: SwitchListTile(
                        title: const Text('Yapay Zeka ile Otonom Sahneler', style: TextStyle(color: AppColors.primaryAccent, fontWeight: FontWeight.bold)),
                        subtitle: const Text('Seçilen lokasyona ve formata uygun çekim listesini (Shot) otonom olarak üretir.', style: TextStyle(color: AppColors.secondaryText, fontSize: 12)),
                        value: _otonomYapayZeka,
                        activeTrackColor: AppColors.primaryAccent,
                        onChanged: (val) => setState(() => _otonomYapayZeka = val),
                        secondary: const Icon(Icons.auto_awesome, color: AppColors.primaryAccent),
                      ),
                    ),
                    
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
                      child: const Text('PROJEYİ OLUŞTUR', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
