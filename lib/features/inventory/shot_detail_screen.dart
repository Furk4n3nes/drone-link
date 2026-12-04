import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:drone/core/theme/app_theme.dart';
import 'package:drone/core/services/shot_list_provider.dart';

class ShotDetailScreen extends ConsumerStatefulWidget {
  final Map<String, dynamic> shotList;
  const ShotDetailScreen({super.key, required this.shotList});

  @override
  ConsumerState<ShotDetailScreen> createState() => _ShotDetailScreenState();
}

class _ShotDetailScreenState extends ConsumerState<ShotDetailScreen> {
  final _formKey = GlobalKey<FormState>();
  
  final _adController = TextEditingController();
  final _siraController = TextEditingController();
  final _irtifaController = TextEditingController();
  final _hizController = TextEditingController();
  final _gimbalController = TextEditingController();
  final _sureController = TextEditingController();
  
  String _cekimTuru = 'Orbit';
  final List<String> _cekimTurleri = ['Orbit', 'Hyperlapse', 'Tracking', 'Pan', 'Tilt', 'POI', 'Dolly', 'Statik'];

  void _showAddShotSheet() {
    _adController.clear();
    _siraController.text = '1';
    _irtifaController.clear();
    _hizController.clear();
    _gimbalController.clear();
    _sureController.clear();
    _cekimTuru = 'Orbit';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _buildBottomSheet(),
    );
  }

  Widget _buildBottomSheet() {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        top: 24,
        left: 20,
        right: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('Hızlı Sahne Ekle (MasterShot)', style: TextStyle(color: AppColors.primaryText, fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 20),
              Row(
                children: [
                  Expanded(
                    flex: 1,
                    child: _buildTextField('Sıra', _siraController, isNumber: true),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 3,
                    child: _buildTextField('Sahne Adı (Örn: SHOT 01)', _adController),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _cekimTuru,
                dropdownColor: AppColors.elevatedCard,
                style: const TextStyle(color: AppColors.primaryText),
                decoration: InputDecoration(
                  labelText: 'Çekim Türü',
                  labelStyle: const TextStyle(color: AppColors.secondaryText),
                  filled: true,
                  fillColor: AppColors.card,
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
                ),
                items: _cekimTurleri.map((t) => DropdownMenuItem(value: t, child: Text(t))).toList(),
                onChanged: (val) { if(val != null) setState(() => _cekimTuru = val); },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildTextField('İrtifa (m)', _irtifaController, isNumber: true)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildTextField('Hız (m/s)', _hizController, isNumber: true)),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(child: _buildTextField('Gimbal Açısı', _gimbalController, isNumber: true)),
                  const SizedBox(width: 12),
                  Expanded(child: _buildTextField('Süre (Sn)', _sureController, isNumber: true)),
                ],
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () async {
                  if (_formKey.currentState!.validate()) {
                    await ref.read(shotListRepositoryProvider).addShot({
                      'cekim_listesi_id': widget.shotList['id'],
                      'sira_no': int.tryParse(_siraController.text.trim()) ?? 1,
                      'ad': _adController.text.trim(),
                      'cekim_turu': _cekimTuru,
                      'baslangic_irtifasi_m': double.tryParse(_irtifaController.text.trim()),
                      'hiz_ms': double.tryParse(_hizController.text.trim()),
                      'gimbal_baslangic': double.tryParse(_gimbalController.text.trim()),
                      'sure_saniye': int.tryParse(_sureController.text.trim()),
                    });
                    ref.invalidate(shotsProvider);
                    if (!mounted) return;
                    Navigator.pop(context);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryAccent,
                  foregroundColor: AppColors.background,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                ),
                child: const Text('SAHNEYİ EKLE', style: TextStyle(fontWeight: FontWeight.bold)),
              )
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(String label, TextEditingController controller, {bool isNumber = false}) {
    return TextFormField(
      controller: controller,
      keyboardType: isNumber ? TextInputType.number : TextInputType.text,
      style: const TextStyle(color: AppColors.primaryText),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.secondaryText),
        filled: true,
        fillColor: AppColors.card,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(8), borderSide: BorderSide.none),
      ),
      validator: (val) => val == null || val.isEmpty ? '*' : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final listId = widget.shotList['id'];
    final asyncShots = ref.watch(shotsProvider(listId));

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.elevatedCard,
        title: Text(widget.shotList['ad'] ?? 'Çekim Listesi', style: const TextStyle(color: AppColors.primaryText, fontSize: 16)),
        leading: IconButton(icon: const Icon(Icons.arrow_back, color: AppColors.primaryAccent), onPressed: () => context.pop()),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showAddShotSheet,
        backgroundColor: AppColors.primaryAccent,
        foregroundColor: AppColors.background,
        child: const Icon(Icons.add_a_photo),
      ),
      body: asyncShots.when(
        loading: () => const Center(child: CircularProgressIndicator(color: AppColors.primaryAccent)),
        error: (err, stack) => Center(child: Text('Hata: $err')),
        data: (shots) {
          if (shots.isEmpty) {
            return const Center(
              child: Text('Bu projede henüz sahne yok. Eklemek için + butonuna basın.', style: TextStyle(color: AppColors.secondaryText), textAlign: TextAlign.center),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: shots.length,
            itemBuilder: (context, index) {
              final shot = shots[index];
              return _buildShotCard(shot);
            },
          );
        },
      ),
    );
  }

  Widget _buildShotCard(Map<String, dynamic> shot) {
    final bool isCompleted = shot['tamamlandi'] == true;
    final bool needsRetake = shot['tekrar_gerekli'] == true;
    
    Color statusColor = AppColors.secondaryText;
    if (isCompleted) statusColor = AppColors.success;
    if (needsRetake) statusColor = AppColors.warning;

    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: statusColor.withValues(alpha: 0.5), width: 1.5),
        boxShadow: [BoxShadow(color: statusColor.withValues(alpha: 0.1), blurRadius: 8)],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Başlık
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(10)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${shot['sira_no']}. ${shot['ad']}', 
                  style: TextStyle(color: statusColor, fontWeight: FontWeight.bold, fontSize: 16)
                ),
                Text(
                  shot['cekim_turu'] ?? 'Bilinmiyor', 
                  style: const TextStyle(color: AppColors.primaryText, fontWeight: FontWeight.bold)
                ),
              ],
            ),
          ),
          
          // Teknik Parametreler
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildTechParam('ALT', '${shot['baslangic_irtifasi_m'] ?? '-'}m'),
                _buildTechParam('SPD', '${shot['hiz_ms'] ?? '-'}m/s'),
                _buildTechParam('GIMBAL', '${shot['gimbal_baslangic'] ?? '-'}°'),
                _buildTechParam('DUR', '${shot['sure_saniye'] ?? '-'}s'),
              ],
            ),
          ),
          
          // Otonom Butonlar (Uygulama Adımları 95)
          const Divider(color: AppColors.elevatedCard, height: 1),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                TextButton.icon(
                  onPressed: () {}, // Gelecekte drone'a komut gönderecek alan
                  icon: const Icon(Icons.play_arrow, color: AppColors.primaryAccent, size: 18),
                  label: const Text('Başlat', style: TextStyle(color: AppColors.primaryAccent, fontSize: 13)),
                ),
                TextButton.icon(
                  onPressed: () async {
                    await ref.read(shotListRepositoryProvider).updateShotStatus(shot['id'], tamamlandi: true, tekrarGerekli: false);
                    ref.invalidate(shotsProvider);
                  },
                  icon: const Icon(Icons.check, color: AppColors.success, size: 18),
                  label: const Text('Tamamlandı', style: TextStyle(color: AppColors.success, fontSize: 13)),
                ),
                TextButton.icon(
                  onPressed: () async {
                    await ref.read(shotListRepositoryProvider).updateShotStatus(shot['id'], tamamlandi: false, tekrarGerekli: true);
                    ref.invalidate(shotsProvider);
                  },
                  icon: const Icon(Icons.replay, color: AppColors.warning, size: 18),
                  label: const Text('Tekrar Çek', style: TextStyle(color: AppColors.warning, fontSize: 13)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTechParam(String label, String val) {
    return Column(
      children: [
        Text(val, style: const TextStyle(color: AppColors.primaryText, fontWeight: FontWeight.bold, fontSize: 14)),
        Text(label, style: const TextStyle(color: AppColors.secondaryText, fontSize: 10)),
      ],
    );
  }
}
