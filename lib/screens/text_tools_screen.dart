import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/history_store.dart';
import '../core/theme.dart';
import '../shared/widgets.dart';

class TextToolsScreen extends StatefulWidget {
  const TextToolsScreen({super.key});

  @override
  State<TextToolsScreen> createState() => _TextToolsScreenState();
}

class _TextToolsScreenState extends State<TextToolsScreen> {
  final TextEditingController _ctrl = TextEditingController(
    text: 'SLAB memproses seluruh teks secara offline di perangkat Anda.',
  );

  int get _chars => _ctrl.text.length;
  int get _words {
    final t = _ctrl.text.trim();
    if (t.isEmpty) return 0;
    return t.split(RegExp(r'\s+')).length;
  }
  int get _lines => _ctrl.text.isEmpty ? 0 : _ctrl.text.split('\n').length;

  void _transform(String mode) {
    final txt = _ctrl.text;
    String next = txt;
    if (mode == 'UPPER') next = txt.toUpperCase();
    if (mode == 'lower') next = txt.toLowerCase();
    if (mode == 'Title') {
      next = txt.split(' ').map((w) {
        if (w.isEmpty) return w;
        return w[0].toUpperCase() + w.substring(1).toLowerCase();
      }).join(' ');
    }
    if (mode == 'Trim') next = txt.trim().replaceAll(RegExp(r'\s+'), ' ');
    setState(() => _ctrl.text = next);
    HistoryStore.log('Format Teks ($mode)', '$_words kata · $_chars karakter', 'TEKS');
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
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
            Text('TEKS & MEDIA', style: SlabTheme.mono(size: 9.5, color: SlabColors.inkSecondary)),
            Text('Utilitas Teks', style: SlabTheme.heading(size: 20, weight: FontWeight.w800)),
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
                Row(
                  children: [
                    Expanded(child: _StatCard(label: 'KATA', value: '$_words')),
                    const SizedBox(width: 8),
                    Expanded(child: _StatCard(label: 'KARAKTER', value: '$_chars')),
                    const SizedBox(width: 8),
                    Expanded(child: _StatCard(label: 'BARIS', value: '$_lines')),
                  ],
                ),
                const SizedBox(height: 14),
                SlabSurfaceCard(
                  strongBorder: true,
                  child: TextField(
                    controller: _ctrl,
                    maxLines: 8,
                    onChanged: (_) => setState(() {}),
                    style: const TextStyle(fontSize: 14, height: 1.45),
                    decoration: const InputDecoration(
                      hintText: 'Tempel atau ketik teks di sini...',
                      border: InputBorder.none,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(child: SlabChipOption(label: 'UPPER', selected: false, onTap: () => _transform('UPPER'))),
                    const SizedBox(width: 6),
                    Expanded(child: SlabChipOption(label: 'lower', selected: false, onTap: () => _transform('lower'))),
                    const SizedBox(width: 6),
                    Expanded(child: SlabChipOption(label: 'Title', selected: false, onTap: () => _transform('Title'))),
                    const SizedBox(width: 6),
                    Expanded(child: SlabChipOption(label: 'Rapikan', selected: false, onTap: () => _transform('Trim'))),
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: SlabColors.ink,
                          foregroundColor: SlabColors.surface,
                          elevation: 0,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                        ),
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: _ctrl.text));
                          showSlabToast(context, 'Teks disalin ke clipboard');
                        },
                        icon: const Icon(Icons.copy_rounded, size: 17),
                        label: Text('SALIN TEKS', style: SlabTheme.mono(size: 11.5, color: SlabColors.surface, weight: FontWeight.w700)),
                      ),
                    ),
                    const SizedBox(width: 10),
                    OutlinedButton(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: SlabColors.ink,
                        side: const BorderSide(color: SlabColors.hairlineStrong),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      onPressed: () => setState(() => _ctrl.clear()),
                      child: Text('HAPUS', style: SlabTheme.mono(size: 11.5, weight: FontWeight.w700)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  const _StatCard({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return SlabSurfaceCard(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
      child: Column(
        children: [
          Text(label, style: SlabTheme.mono(size: 9.5, color: SlabColors.inkSecondary)),
          const SizedBox(height: 4),
          Text(value, style: SlabTheme.heading(size: 22, weight: FontWeight.w800)),
        ],
      ),
    );
  }
}
