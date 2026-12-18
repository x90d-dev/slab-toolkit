import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/history_store.dart';
import '../core/theme.dart';
import '../shared/widgets.dart';

class UnitConverterScreen extends StatefulWidget {
  const UnitConverterScreen({super.key});

  @override
  State<UnitConverterScreen> createState() => _UnitConverterScreenState();
}

class _UnitConverterScreenState extends State<UnitConverterScreen> {
  final TextEditingController _inputCtrl = TextEditingController(text: '100');
  String _category = 'Panjang';
  String _fromUnit = 'm';
  String _toUnit = 'cm';

  final Map<String, Map<String, double>> _factors = {
    'Panjang': {'mm': 0.001, 'cm': 0.01, 'm': 1.0, 'km': 1000.0, 'in': 0.0254, 'ft': 0.3048},
    'Luas': {'cm²': 0.0001, 'm²': 1.0, 'ha': 10000.0, 'km²': 1000000.0},
    'Massa': {'g': 0.001, 'kg': 1.0, 'ton': 1000.0, 'lb': 0.453592},
    'Tekanan': {'Pa': 1.0, 'kPa': 1000.0, 'MPa': 1000000.0, 'bar': 100000.0, 'psi': 6894.76},
  };

  double get _result {
    final val = double.tryParse(_inputCtrl.text.replaceAll(',', '.')) ?? 0.0;
    final map = _factors[_category]!;
    final base = val * map[_fromUnit]!;
    return base / map[_toUnit]!;
  }

  String _format(double v) {
    if (v == 0) return '0';
    if (v.abs() >= 100000 || v.abs() < 0.001) return v.toStringAsExponential(4);
    final s = v.toStringAsFixed(4);
    return s.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  void _selectCategory(String cat) {
    final keys = _factors[cat]!.keys.toList();
    setState(() {
      _category = cat;
      _fromUnit = keys[0];
      _toUnit = keys.length > 1 ? keys[1] : keys[0];
    });
  }

  void _swap() {
    setState(() {
      final tmp = _fromUnit;
      _fromUnit = _toUnit;
      _toUnit = tmp;
    });
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final units = _factors[_category]!.keys.toList();
    final formatted = _format(_result);
    return Scaffold(
      backgroundColor: SlabColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('KALKULATOR & UNIT', style: SlabTheme.mono(size: 9.5, color: SlabColors.inkSecondary)),
            Text('Konversi Satuan', style: SlabTheme.heading(size: 20, weight: FontWeight.w800)),
          ],
        ),
      ),
      body: ArchitecturalGrid(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: _factors.keys.map((cat) {
                      return Padding(
                        padding: const EdgeInsets.only(right: 8),
                        child: SlabChipOption(
                          label: cat,
                          selected: _category == cat,
                          onTap: () => _selectCategory(cat),
                        ),
                      );
                    }).toList(),
                  ),
                ),
                const SizedBox(height: 16),
                SlabSurfaceCard(
                  strongBorder: true,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('HASIL KONVERSI', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
                      const SizedBox(height: 6),
                      Text(
                        '$formatted $_toUnit',
                        style: SlabTheme.heading(size: 38, weight: FontWeight.w800, letterSpacing: -1.0),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${_inputCtrl.text} $_fromUnit  =  $formatted $_toUnit',
                        style: SlabTheme.mono(size: 11, color: SlabColors.inkSecondary),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          OutlinedButton.icon(
                            style: OutlinedButton.styleFrom(
                              foregroundColor: SlabColors.ink,
                              side: const BorderSide(color: SlabColors.hairlineStrong),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: _swap,
                            icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                            label: Text('TUKAR', style: SlabTheme.mono(size: 10.5, weight: FontWeight.w700)),
                          ),
                          const SizedBox(width: 8),
                          TextButton.icon(
                            style: TextButton.styleFrom(
                              backgroundColor: SlabColors.surfaceMuted,
                              foregroundColor: SlabColors.ink,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: '$formatted $_toUnit'));
                              HistoryStore.log('Konversi $_category', '${_inputCtrl.text} $_fromUnit → $formatted $_toUnit', 'UNIT');
                              showSlabToast(context, 'Hasil disalin ke clipboard');
                            },
                            icon: const Icon(Icons.copy_rounded, size: 15),
                            label: Text('SALIN', style: SlabTheme.mono(size: 10.5, weight: FontWeight.w700)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SlabSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('NILAI MASUKAN', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
                      TextField(
                        controller: _inputCtrl,
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        style: SlabTheme.mono(size: 20, weight: FontWeight.w700),
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(border: InputBorder.none),
                      ),
                      const Divider(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _fromUnit,
                              decoration: InputDecoration(
                                labelText: 'DARI',
                                labelStyle: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              items: units.map((u) => DropdownMenuItem(value: u, child: Text(u, style: SlabTheme.mono(size: 13)))).toList(),
                              onChanged: (v) => setState(() => _fromUnit = v!),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: DropdownButtonFormField<String>(
                              value: _toUnit,
                              decoration: InputDecoration(
                                labelText: 'KE',
                                labelStyle: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary),
                                border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                              ),
                              items: units.map((u) => DropdownMenuItem(value: u, child: Text(u, style: SlabTheme.mono(size: 13)))).toList(),
                              onChanged: (v) => setState(() => _toUnit = v!),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
