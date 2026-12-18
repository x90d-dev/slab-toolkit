import 'dart:math';
import 'package:flutter/material.dart';
import '../core/history_store.dart';
import '../core/theme.dart';
import '../shared/widgets.dart';

class ExtraToolsScreen extends StatefulWidget {
  const ExtraToolsScreen({super.key});

  @override
  State<ExtraToolsScreen> createState() => _ExtraToolsScreenState();
}

class _ExtraToolsScreenState extends State<ExtraToolsScreen> {
  int? _activeTool;

  // Keuangan: Diskon & Pajak
  final _priceCtrl = TextEditingController(text: '250000');
  final _discCtrl = TextEditingController(text: '20');
  final _taxCtrl = TextEditingController(text: '11');

  // Keuangan: Split Bill
  final _billCtrl = TextEditingController(text: '360000');
  double _people = 4;

  // Sipil: Volume Beton
  final _lenCtrl = TextEditingController(text: '10');
  final _widCtrl = TextEditingController(text: '4');
  final _thkCtrl = TextEditingController(text: '0.15');

  // Kesehatan: BMI
  final _wtCtrl = TextEditingController(text: '65');
  final _htCtrl = TextEditingController(text: '170');

  // Developer: Aspect Ratio & Screen DPI
  final _wPxCtrl = TextEditingController(text: '1920');
  final _hPxCtrl = TextEditingController(text: '1080');

  // Random: Dadu & Angka Acak
  int _dice = 6;
  int _randNum = 42;

  final List<Map<String, dynamic>> _menu = const [
    {'title': 'Diskon & PPN', 'desc': 'Hitung harga akhir setelah diskon & pajak PPN 11%', 'icon': Icons.percent_rounded, 'color': Color(0xFF1E6B52), 'bg': Color(0xFFF3FAF7)},
    {'title': 'Split Bill', 'desc': 'Bagi tagihan makan/patungan per orang dengan cepat', 'icon': Icons.groups_rounded, 'color': Color(0xFFB45309), 'bg': Color(0xFFFFF7ED)},
    {'title': 'Volume Beton & Bata', 'desc': 'Estimasi m³ beton & jumlah zak semen untuk proyek sipil', 'icon': Icons.architecture_rounded, 'color': Color(0xFF1E3A5F), 'bg': Color(0xFFF1F5F9)},
    {'title': 'Kalkulator BMI', 'desc': 'Cek indeks massa tubuh & kategori berat badan ideal', 'icon': Icons.monitor_weight_outlined, 'color': Color(0xFF6B21A8), 'bg': Color(0xFFFAF5FF)},
    {'title': 'Rasio Layar (Pixel)', 'desc': 'Hitung aspek rasio GCD dari resolusi layar/gambar', 'icon': Icons.aspect_ratio_rounded, 'color': Color(0xFF141414), 'bg': Color(0xFFECEAE3)},
    {'title': 'Dadu & Angka Acak', 'desc': 'Pengundi cepat: dadu 1-6 dan angka acak 1-100', 'icon': Icons.casino_outlined, 'color': Color(0xFF9A3412), 'bg': Color(0xFFFFF7ED)},
  ];

  @override
  void dispose() {
    _priceCtrl.dispose();
    _discCtrl.dispose();
    _taxCtrl.dispose();
    _billCtrl.dispose();
    _lenCtrl.dispose();
    _widCtrl.dispose();
    _thkCtrl.dispose();
    _wtCtrl.dispose();
    _htCtrl.dispose();
    _wPxCtrl.dispose();
    _hPxCtrl.dispose();
    super.dispose();
  }

  int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);

  @override
  Widget build(BuildContext context) {
    final isMenu = _activeTool == null;
    return Scaffold(
      backgroundColor: SlabColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            if (isMenu) {
              Navigator.pop(context);
            } else {
              setState(() => _activeTool = null);
            }
          },
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isMenu ? 'PILIH TOOL TAMBAHAN' : 'ALAT PRAKTIS', style: SlabTheme.mono(size: 9.5, color: SlabColors.inkSecondary)),
            Text(isMenu ? 'Kalkulator & Ekstra' : _menu[_activeTool!]['title'] as String, style: SlabTheme.heading(size: 20, weight: FontWeight.w800)),
          ],
        ),
      ),
      body: ArchitecturalGrid(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
              children: [
                if (isMenu) ..._menu.asMap().entries.map((e) {
                  final i = e.key;
                  final t = e.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SlabSurfaceCard(
                      onTap: () => setState(() => _activeTool = i),
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(color: t['bg'] as Color, borderRadius: BorderRadius.circular(12), border: Border.all(color: SlabColors.hairline)),
                            child: Icon(t['icon'] as IconData, color: t['color'] as Color, size: 24),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(t['title'] as String, style: SlabTheme.heading(size: 16, weight: FontWeight.w700)),
                                const SizedBox(height: 3),
                                Text(t['desc'] as String, style: const TextStyle(fontSize: 12.5, color: SlabColors.inkSecondary, height: 1.3)),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right_rounded, color: SlabColors.inkSecondary),
                        ],
                      ),
                    ),
                  );
                }) else ...[
                  if (_activeTool == 0) _buildDiscount(),
                  if (_activeTool == 1) _buildSplitBill(),
                  if (_activeTool == 2) _buildConcrete(),
                  if (_activeTool == 3) _buildBmi(),
                  if (_activeTool == 4) _buildAspect(),
                  if (_activeTool == 5) _buildRandom(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDiscount() {
    final price = double.tryParse(_priceCtrl.text) ?? 0;
    final disc = double.tryParse(_discCtrl.text) ?? 0;
    final tax = double.tryParse(_taxCtrl.text) ?? 0;
    final afterDisc = price * (1 - disc / 100);
    final finalPrice = afterDisc * (1 + tax / 100);
    return SlabSurfaceCard(
      strongBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(controller: _priceCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Harga Awal (Rp)', border: OutlineInputBorder(), isDense: true)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(child: TextField(controller: _discCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Diskon (%)', border: OutlineInputBorder(), isDense: true))),
              const SizedBox(width: 10),
              Expanded(child: TextField(controller: _taxCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Pajak / PPN (%)', border: OutlineInputBorder(), isDense: true))),
            ],
          ),
          const SizedBox(height: 18),
          Text('HARGA AKHIR', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
          Text('Rp ${finalPrice.round()}', style: SlabTheme.heading(size: 32, weight: FontWeight.w800)),
          Text('Hemat diskon: Rp ${(price - afterDisc).round()}', style: SlabTheme.mono(size: 11, color: SlabColors.signal)),
        ],
      ),
    );
  }

  Widget _buildSplitBill() {
    final bill = double.tryParse(_billCtrl.text) ?? 0;
    final perPerson = _people > 0 ? bill / _people : 0;
    return SlabSurfaceCard(
      strongBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(controller: _billCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Total Tagihan (Rp)', border: OutlineInputBorder(), isDense: true)),
          const SizedBox(height: 14),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('JUMLAH ORANG', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
              Text('${_people.round()} orang', style: SlabTheme.mono(size: 12, weight: FontWeight.w700)),
            ],
          ),
          Slider(value: _people, min: 2, max: 16, divisions: 14, activeColor: SlabColors.ink, onChanged: (v) => setState(() => _people = v)),
          const SizedBox(height: 8),
          Text('PER ORANG', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
          Text('Rp ${perPerson.round()}', style: SlabTheme.heading(size: 32, weight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _buildConcrete() {
    final l = double.tryParse(_lenCtrl.text) ?? 0;
    final w = double.tryParse(_widCtrl.text) ?? 0;
    final t = double.tryParse(_thkCtrl.text) ?? 0;
    final vol = l * w * t;
    final cementBags = (vol * 7.5).ceil(); // estimasi kasar mutu K-225 per m3
    return SlabSurfaceCard(
      strongBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: TextField(controller: _lenCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Panjang (m)', border: OutlineInputBorder(), isDense: true))),
              const SizedBox(width: 8),
              Expanded(child: TextField(controller: _widCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Lebar (m)', border: OutlineInputBorder(), isDense: true))),
              const SizedBox(width: 8),
              Expanded(child: TextField(controller: _thkCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Tebal (m)', border: OutlineInputBorder(), isDense: true))),
            ],
          ),
          const SizedBox(height: 18),
          Text('VOLUME BETON', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
          Text('${vol.toStringAsFixed(2)} m³', style: SlabTheme.heading(size: 32, weight: FontWeight.w800)),
          Text('Estimasi semen (50 kg): ~$cementBags zak', style: SlabTheme.mono(size: 11, color: SlabColors.signal)),
        ],
      ),
    );
  }

  Widget _buildBmi() {
    final w = double.tryParse(_wtCtrl.text) ?? 0;
    final h = (double.tryParse(_htCtrl.text) ?? 1) / 100;
    final bmi = h > 0 ? w / (h * h) : 0.0;
    final cat = bmi < 18.5 ? 'Kurus' : bmi < 25 ? 'Normal / Ideal' : bmi < 30 ? 'Berlebih' : 'Obesitas';
    return SlabSurfaceCard(
      strongBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: TextField(controller: _wtCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Berat (kg)', border: OutlineInputBorder(), isDense: true))),
              const SizedBox(width: 10),
              Expanded(child: TextField(controller: _htCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Tinggi (cm)', border: OutlineInputBorder(), isDense: true))),
            ],
          ),
          const SizedBox(height: 18),
          Text('INDEKS BMI', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
          Text(bmi.toStringAsFixed(1), style: SlabTheme.heading(size: 34, weight: FontWeight.w800)),
          Text('Kategori: $cat', style: SlabTheme.mono(size: 11.5, color: SlabColors.signal)),
        ],
      ),
    );
  }

  Widget _buildAspect() {
    final wp = int.tryParse(_wPxCtrl.text) ?? 1;
    final hp = int.tryParse(_hPxCtrl.text) ?? 1;
    final g = _gcd(wp.abs(), hp.abs()).clamp(1, 99999);
    return SlabSurfaceCard(
      strongBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(child: TextField(controller: _wPxCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Lebar (px)', border: OutlineInputBorder(), isDense: true))),
              const SizedBox(width: 10),
              Expanded(child: TextField(controller: _hPxCtrl, keyboardType: TextInputType.number, onChanged: (_) => setState(() {}), decoration: const InputDecoration(labelText: 'Tinggi (px)', border: OutlineInputBorder(), isDense: true))),
            ],
          ),
          const SizedBox(height: 18),
          Text('RASIO LAYAR', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
          Text('${wp ~/ g} : ${hp ~/ g}', style: SlabTheme.heading(size: 34, weight: FontWeight.w800)),
        ],
      ),
    );
  }

  Widget _buildRandom() {
    return SlabSurfaceCard(
      strongBorder: true,
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  children: [
                    Text('DADU', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
                    Text('$_dice', style: SlabTheme.heading(size: 46, weight: FontWeight.w800)),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  children: [
                    Text('ANGKA 1-100', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
                    Text('$_randNum', style: SlabTheme.heading(size: 46, weight: FontWeight.w800)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: SlabColors.ink, foregroundColor: SlabColors.surface, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              onPressed: () {
                final rng = Random();
                setState(() {
                  _dice = rng.nextInt(6) + 1;
                  _randNum = rng.nextInt(100) + 1;
                });
                HistoryStore.log('Acak Cepat', 'Dadu $_dice • Angka $_randNum', 'EXTRA');
              },
              icon: const Icon(Icons.casino_rounded),
              label: Text('KOCOK SEKARANG', style: SlabTheme.mono(size: 11.5, color: SlabColors.surface, weight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}
