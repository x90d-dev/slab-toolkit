import 'package:flutter/material.dart';
import '../core/history_store.dart';
import '../core/theme.dart';
import '../shared/widgets.dart';

class ImageToolsScreen extends StatefulWidget {
  const ImageToolsScreen({super.key});

  @override
  State<ImageToolsScreen> createState() => _ImageToolsScreenState();
}

class _ImageToolsScreenState extends State<ImageToolsScreen> {
  // null = menu pilihan tool, 0..3 = masuk ke tool spesifik
  int? _activeTool;

  double _quality = 82;
  String _preset = 'HD (1280px)';

  String _ratio = '1:1';
  double get _ratioVal {
    switch (_ratio) {
      case '4:3': return 4 / 3;
      case '16:9': return 16 / 9;
      case '9:16': return 9 / 16;
      default: return 1.0;
    }
  }

  bool _grayscale = false;
  double _brightness = 1.0;

  String _format = 'WebP';

  final List<Map<String, dynamic>> _toolMenu = const [
    {
      'title': 'Kompres & Resize',
      'desc': 'Perkecil ukuran gambar & sesuaikan resolusi untuk web/sosmed',
      'icon': Icons.compress_rounded,
      'color': Color(0xFF1E6B52),
      'bg': Color(0xFFF3FAF7),
    },
    {
      'title': 'Crop & Rasio',
      'desc': 'Potong gambar presisi dengan rasio 1:1, 4:3, 16:9, atau 9:16',
      'icon': Icons.crop_rounded,
      'color': Color(0xFF1E3A5F),
      'bg': Color(0xFFF1F5F9),
    },
    {
      'title': 'Filter & Tone',
      'desc': 'Atur mode hitam putih (grayscale) dan kecerahan gambar',
      'icon': Icons.auto_fix_high_rounded,
      'color': Color(0xFF6B21A8),
      'bg': Color(0xFFFAF5FF),
    },
    {
      'title': 'Konversi Format',
      'desc': 'Ubah format gambar antar JPG, PNG, WebP, BMP, dan TIFF',
      'icon': Icons.transform_rounded,
      'color': Color(0xFFB45309),
      'bg': Color(0xFFFFF7ED),
    },
  ];

  @override
  Widget build(BuildContext context) {
    final isMenu = _activeTool == null;
    final title = isMenu ? 'Image Lab' : _toolMenu[_activeTool!]['title'] as String;
    final subtitle = isMenu ? 'PILIH TOOL GAMBAR' : 'IMAGE LAB';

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
            Text(subtitle, style: SlabTheme.mono(size: 9.5, color: SlabColors.inkSecondary)),
            Text(title, style: SlabTheme.heading(size: 20, weight: FontWeight.w800)),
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
                if (isMenu) _buildHub() else ...[
                  if (_activeTool == 0) _buildCompressResize(),
                  if (_activeTool == 1) _buildCropRatio(),
                  if (_activeTool == 2) _buildFilter(),
                  if (_activeTool == 3) _buildConvert(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHub() {
    return Column(
      children: _toolMenu.asMap().entries.map((e) {
        final idx = e.key;
        final t = e.value;
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: SlabSurfaceCard(
            onTap: () => setState(() => _activeTool = idx),
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: t['bg'] as Color,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: SlabColors.hairline),
                  ),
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
      }).toList(),
    );
  }

  Widget _buildCompressResize() {
    final estKb = (2400 * (_quality / 100) * (_preset.contains('Web') ? 0.4 : _preset.contains('HD') ? 0.65 : 1.0)).round();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SlabSurfaceCard(
          strongBorder: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('ESTIMASI UKURAN FILE', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
              const SizedBox(height: 6),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('~${(estKb / 1000).toStringAsFixed(2)} MB', style: SlabTheme.heading(size: 30, weight: FontWeight.w800)),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 5),
                    child: Text('dari 2.40 MB', style: SlabTheme.mono(size: 10.5, color: SlabColors.signal)),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('KUALITAS KOMPRESI', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
                  Text('${_quality.round()}%', style: SlabTheme.mono(size: 11, weight: FontWeight.w700)),
                ],
              ),
              Slider(value: _quality, min: 20, max: 100, activeColor: SlabColors.ink, onChanged: (v) => setState(() => _quality = v)),
              const SizedBox(height: 8),
              Text('PRESET RESOLUSI', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: ['Asli', 'HD (1280px)', 'Web (800px)', 'IG Square'].map((p) {
                  return SlabChipOption(label: p, selected: _preset == p, onTap: () => setState(() => _preset = p));
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        ElevatedButton.icon(
          style: ElevatedButton.styleFrom(
            backgroundColor: SlabColors.ink,
            foregroundColor: SlabColors.surface,
            padding: const EdgeInsets.symmetric(vertical: 15),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
          onPressed: () {
            HistoryStore.log('Kompres Gambar', '$_preset • ${_quality.round()}%', 'IMAGE');
            showSlabToast(context, 'Gambar dikompres ke $_preset (~${(estKb / 1000).toStringAsFixed(2)} MB)');
          },
          icon: const Icon(Icons.compress_rounded, size: 18),
          label: Text('PROSES & SIMPAN GAMBAR', style: SlabTheme.mono(size: 11.5, color: SlabColors.surface, weight: FontWeight.w700)),
        ),
      ],
    );
  }

  Widget _buildCropRatio() {
    return Column(
      children: [
        SlabSurfaceCard(
          strongBorder: true,
          child: Column(
            children: [
              Text('PREVIEW RASIO ($_ratio)', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
              const SizedBox(height: 14),
              SizedBox(
                height: 200,
                child: Center(
                  child: AspectRatio(
                    aspectRatio: _ratioVal,
                    child: Container(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(colors: [Color(0xFFDBEAFE), Color(0xFFDCFCE7)], begin: Alignment.topLeft, end: Alignment.bottomRight),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: SlabColors.ink, width: 2),
                      ),
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.crop_rounded, size: 28, color: SlabColors.ink),
                            const SizedBox(height: 4),
                            Text(_ratio, style: SlabTheme.mono(size: 12, weight: FontWeight.w800)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: ['1:1', '4:3', '16:9', '9:16'].map((r) {
                  return Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: SlabChipOption(label: r, selected: _ratio == r, onTap: () => setState(() => _ratio = r))));
                }).toList(),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: SlabColors.ink, foregroundColor: SlabColors.surface, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
            onPressed: () {
              HistoryStore.log('Crop Gambar', 'Rasio $_ratio', 'IMAGE');
              showSlabToast(context, 'Gambar dipotong dengan rasio $_ratio');
            },
            icon: const Icon(Icons.check_rounded, size: 18),
            label: Text('TERAPKAN CROP', style: SlabTheme.mono(size: 11.5, color: SlabColors.surface, weight: FontWeight.w700)),
          ),
        ),
      ],
    );
  }

  Widget _buildFilter() {
    return SlabSurfaceCard(
      strongBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PENYESUAIAN WARNA & FILTER', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
          const SizedBox(height: 12),
          Container(
            height: 130,
            width: double.infinity,
            decoration: BoxDecoration(color: _grayscale ? Colors.grey.shade400 : const Color(0xFF93C5FD), borderRadius: BorderRadius.circular(12), border: Border.all(color: SlabColors.hairlineStrong)),
            child: Opacity(opacity: _brightness.clamp(0.35, 1.0), child: const Center(child: Icon(Icons.landscape_rounded, size: 64, color: Colors.white))),
          ),
          const SizedBox(height: 12),
          SwitchListTile(contentPadding: EdgeInsets.zero, activeColor: SlabColors.ink, title: const Text('Mode Hitam Putih (Grayscale)', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)), value: _grayscale, onChanged: (v) => setState(() => _grayscale = v)),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('KECERAHAN', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
              Text('${(_brightness * 100).round()}%', style: SlabTheme.mono(size: 11, weight: FontWeight.w700)),
            ],
          ),
          Slider(value: _brightness, min: 0.4, max: 1.0, activeColor: SlabColors.ink, onChanged: (v) => setState(() => _brightness = v)),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: SlabColors.ink, foregroundColor: SlabColors.surface, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              onPressed: () {
                HistoryStore.log('Filter Gambar', '${_grayscale ? "Grayscale" : "Color"} • ${(_brightness * 100).round()}%', 'IMAGE');
                showSlabToast(context, 'Filter berhasil diterapkan ke gambar');
              },
              icon: const Icon(Icons.auto_fix_high_rounded, size: 17),
              label: Text('SIMPAN HASIL FILTER', style: SlabTheme.mono(size: 11.5, color: SlabColors.surface, weight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConvert() {
    final formats = ['JPG', 'PNG', 'WebP', 'BMP', 'TIFF'];
    return SlabSurfaceCard(
      strongBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('PILIH FORMAT OUTPUT', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: formats.map((f) => SlabChipOption(label: f, selected: _format == f, onTap: () => setState(() => _format = f))).toList()),
          const SizedBox(height: 18),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(backgroundColor: SlabColors.ink, foregroundColor: SlabColors.surface, padding: const EdgeInsets.symmetric(vertical: 14), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))),
              onPressed: () {
                HistoryStore.log('Konversi Gambar', 'Ke format $_format', 'IMAGE');
                showSlabToast(context, 'Gambar berhasil dikonversi ke $_format');
              },
              icon: const Icon(Icons.transform_rounded, size: 18),
              label: Text('KONVERSI KE $_format', style: SlabTheme.mono(size: 11.5, color: SlabColors.surface, weight: FontWeight.w700)),
            ),
          ),
        ],
      ),
    );
  }
}
