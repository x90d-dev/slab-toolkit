import 'package:flutter/material.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../core/history_store.dart';
import '../core/theme.dart';
import '../shared/widgets.dart';

class QrScreen extends StatefulWidget {
  const QrScreen({super.key});

  @override
  State<QrScreen> createState() => _QrScreenState();
}

class _QrScreenState extends State<QrScreen> {
  final TextEditingController _ctrl = TextEditingController(text: 'https://corechiperlabs.my.id');

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final data = _ctrl.text.trim().isEmpty ? 'SLAB' : _ctrl.text.trim();
    return Scaffold(
      backgroundColor: SlabColors.canvas,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('GENERATOR ASLI', style: SlabTheme.mono(size: 9.5, color: SlabColors.inkSecondary)),
            Text('QR Code', style: SlabTheme.heading(size: 20, weight: FontWeight.w800)),
          ],
        ),
      ),
      body: ArchitecturalGrid(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 500),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
              children: [
                SlabSurfaceCard(
                  strongBorder: true,
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: SlabColors.hairline),
                        ),
                        child: QrImageView(
                          data: data,
                          version: QrVersions.auto,
                          size: 220,
                          backgroundColor: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _ctrl,
                        onChanged: (_) => setState(() {}),
                        decoration: const InputDecoration(
                          labelText: 'Teks / URL / Nomor WA',
                          border: OutlineInputBorder(),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(backgroundColor: SlabColors.ink, foregroundColor: SlabColors.surface, padding: const EdgeInsets.symmetric(vertical: 14)),
                          onPressed: () {
                            HistoryStore.log('QR Code', data, 'QR');
                            showSlabToast(context, 'QR Code asli siap dipindai');
                          },
                          icon: const Icon(Icons.qr_code_2_rounded),
                          label: Text('SIMPAN KE RIWAYAT', style: SlabTheme.mono(size: 11.5, color: SlabColors.surface, weight: FontWeight.w700)),
                        ),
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
