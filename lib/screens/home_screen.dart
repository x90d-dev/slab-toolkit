import 'package:flutter/material.dart';
import '../core/history_store.dart';
import '../core/theme.dart';
import '../shared/widgets.dart';
import 'image_to_pdf_screen.dart';
import 'image_tools_screen.dart';
import 'extra_tools_screen.dart';
import 'level_screen.dart';
import 'qr_screen.dart';
import 'security_screen.dart';
import 'text_tools_screen.dart';
import 'unit_converter_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _navIndex = 0;
  String _query = '';

  void _open(Widget page) {
    Navigator.push(context, MaterialPageRoute(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: SlabColors.canvas,
      body: ArchitecturalGrid(
        child: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: _navIndex == 0
                  ? _buildBeranda()
                  : _navIndex == 1
                      ? _buildRiwayat()
                      : _buildPengaturan(),
            ),
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: SlabColors.surface,
          border: Border(top: BorderSide(color: SlabColors.hairline, width: 1.0)),
        ),
        child: Center(
          heightFactor: 1,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: BottomNavigationBar(
              currentIndex: _navIndex,
              onTap: (i) => setState(() => _navIndex = i),
              backgroundColor: SlabColors.surface,
              selectedItemColor: SlabColors.ink,
              unselectedItemColor: SlabColors.inkSecondary,
              elevation: 0,
              selectedLabelStyle: SlabTheme.mono(size: 10.5, weight: FontWeight.w700),
              unselectedLabelStyle: SlabTheme.mono(size: 10.5, weight: FontWeight.w500),
              items: const [
                BottomNavigationBarItem(icon: Icon(Icons.grid_view_outlined), activeIcon: Icon(Icons.grid_view_rounded), label: 'Beranda'),
                BottomNavigationBarItem(icon: Icon(Icons.history_rounded), label: 'Riwayat'),
                BottomNavigationBarItem(icon: Icon(Icons.tune_rounded), label: 'Pengaturan'),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBeranda() {
    final modules = [
      _ModuleData('Dokumen & PDF', 'Aktif', 'Susun foto, ukuran kertas & ekspor PDF', Icons.description_outlined, () => _open(const ImageToPdfScreen())),
      _ModuleData('QR & Barcode', 'Aktif', 'Generator matriks QR & pindai cepat', Icons.qr_code_2_rounded, () => _open(const QrScreen())),
      _ModuleData('Sensor Lapangan', 'Aktif', 'Waterpass, pitch, roll & GPS lokal', Icons.explore_outlined, () => _open(const LevelScreen())),
      _ModuleData('Kalkulator & Unit', 'Aktif', 'Panjang, luas, massa & tekanan', Icons.straighten_rounded, () => _open(const UnitConverterScreen())),
      _ModuleData('Keamanan & Dev', 'Aktif', 'Password acak, Base64 & hash 64-bit', Icons.shield_outlined, () => _open(const SecurityScreen())),
      _ModuleData('Utilitas Teks', 'Aktif', 'Hitung kata, karakter & ubah huruf', Icons.text_fields_rounded, () => _open(const TextToolsScreen())),
      _ModuleData('Image Lab', '4 Tools', 'Kompres, crop rasio, filter & konversi', Icons.photo_library_outlined, () => _open(const ImageToolsScreen())),
      _ModuleData('Alat Praktis', '6 Tools', 'Diskon, Split Bill, Beton, BMI & acak', Icons.apps_rounded, () => _open(const ExtraToolsScreen())),
    ].where((m) {
      final q = _query.trim().toLowerCase();
      if (q.isEmpty) return true;
      return m.title.toLowerCase().contains(q) || m.subtitle.toLowerCase().contains(q);
    }).toList();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
      children: [
        Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: SlabColors.surface,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: SlabColors.hairline, width: 1.0),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(11),
                child: Image.asset('assets/images/logo.png', fit: BoxFit.cover),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SLAB', style: SlabTheme.heading(size: 24, weight: FontWeight.w800, letterSpacing: 1.2)),
                  Text('Utilitas Offline · v3.0', style: SlabTheme.mono(size: 10.5, color: SlabColors.inkSecondary)),
                ],
              ),
            ),
            const SlabTag(label: 'SIAP PAKAI', icon: Icons.circle, active: false),
          ],
        ),
        const SizedBox(height: 18),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 2),
          decoration: BoxDecoration(
            color: SlabColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: SlabColors.hairlineStrong, width: 1.1),
          ),
          child: Row(
            children: [
              const Icon(Icons.search_rounded, size: 20, color: SlabColors.inkSecondary),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  style: SlabTheme.heading(size: 14, weight: FontWeight.w500),
                  decoration: InputDecoration(
                    hintText: 'Cari alat siap pakai...',
                    hintStyle: SlabTheme.heading(size: 14, weight: FontWeight.w400, color: SlabColors.inkSecondary),
                    border: InputBorder.none,
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              if (_query.isNotEmpty)
                GestureDetector(
                  onTap: () => setState(() => _query = ''),
                  child: const Icon(Icons.close_rounded, size: 18, color: SlabColors.inkSecondary),
                )
              else
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                  decoration: BoxDecoration(
                    color: SlabColors.surfaceMuted,
                    borderRadius: BorderRadius.circular(5),
                  ),
                  child: Text('/', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
                ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('AKSES CEPAT', style: SlabTheme.mono(size: 10.5, weight: FontWeight.w700, color: SlabColors.inkSecondary, letterSpacing: 1.0)),
            Text('4 Pinned', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            _QuickPill(icon: Icons.picture_as_pdf_outlined, label: 'Ke PDF', onTap: () => _open(const ImageToPdfScreen())),
            const SizedBox(width: 8),
            _QuickPill(icon: Icons.qr_code_scanner_rounded, label: 'QR Code', onTap: () => _open(const QrScreen())),
            const SizedBox(width: 8),
            _QuickPill(icon: Icons.explore_outlined, label: 'Waterpass', onTap: () => _open(const LevelScreen())),
            const SizedBox(width: 8),
            _QuickPill(icon: Icons.swap_horiz_rounded, label: 'Konversi', onTap: () => _open(const UnitConverterScreen())),
          ],
        ),
        const SizedBox(height: 22),
        SlabSurfaceCard(
          strongBorder: true,
          onTap: () => _open(const ImageToPdfScreen()),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SlabTag(label: 'FITUR UTAMA', active: true),
                    const SizedBox(height: 10),
                    Text('Gambar ke PDF', style: SlabTheme.heading(size: 20, weight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    const Text(
                      'Tambah atau hapus halaman, atur nama file, kertas A4/Letter, margin, dan simpan ke Riwayat.',
                      style: TextStyle(fontSize: 12.5, color: SlabColors.inkSecondary, height: 1.35),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 14),
              Container(
                width: 58,
                height: 58,
                decoration: BoxDecoration(
                  color: SlabColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: SlabColors.hairline),
                ),
                child: const Icon(Icons.layers_outlined, size: 28, color: SlabColors.ink),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('SEMUA ALAT (${modules.length})', style: SlabTheme.mono(size: 10.5, weight: FontWeight.w700, color: SlabColors.inkSecondary, letterSpacing: 1.0)),
            Text('100% Aktif', style: SlabTheme.mono(size: 10, color: SlabColors.signal)),
          ],
        ),
        const SizedBox(height: 10),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          itemCount: modules.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.24,
          ),
          itemBuilder: (context, index) {
            final m = modules[index];
            return SlabSurfaceCard(
              padding: const EdgeInsets.all(14),
              onTap: m.onTap,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(
                          color: SlabColors.surfaceMuted,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Icon(m.icon, size: 19, color: SlabColors.ink),
                      ),
                      Text(m.status, style: SlabTheme.mono(size: 9.5, color: SlabColors.signal)),
                    ],
                  ),
                  const Spacer(),
                  Text(m.title, style: SlabTheme.heading(size: 14, weight: FontWeight.w700)),
                  const SizedBox(height: 3),
                  Text(
                    m.subtitle,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11, color: SlabColors.inkSecondary, height: 1.25),
                  ),
                ],
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildRiwayat() {
    return ValueListenableBuilder<List<HistoryEntry>>(
      valueListenable: HistoryStore.entries,
      builder: (context, list, _) {
        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Riwayat', style: SlabTheme.heading(size: 26, weight: FontWeight.w800)),
                    Text('${list.length} aktivitas tercatat lokal', style: SlabTheme.mono(size: 11, color: SlabColors.inkSecondary)),
                  ],
                ),
                if (list.isNotEmpty)
                  TextButton(
                    onPressed: () {
                      HistoryStore.clear();
                      showSlabToast(context, 'Riwayat dibersihkan');
                    },
                    child: Text('BERSIHKAN', style: SlabTheme.mono(size: 10.5, weight: FontWeight.w700)),
                  ),
              ],
            ),
            const SizedBox(height: 16),
            if (list.isEmpty)
              const SlabSurfaceCard(
                child: Text(
                  'Belum ada aktivitas. Gunakan salah satu alat untuk mencatat riwayat secara otomatis.',
                  style: TextStyle(fontSize: 13, color: SlabColors.inkSecondary),
                ),
              )
            else
              ...list.map(
                (item) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: SlabSurfaceCard(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                          decoration: BoxDecoration(
                            color: SlabColors.surfaceMuted,
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(item.module, style: SlabTheme.mono(size: 9, weight: FontWeight.w700)),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(item.title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13.5)),
                              const SizedBox(height: 2),
                              Text(item.subtitle, style: const TextStyle(fontSize: 11.5, color: SlabColors.inkSecondary)),
                            ],
                          ),
                        ),
                        Text(item.timeLabel, style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildPengaturan() {
    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: [
        Text('Pengaturan', style: SlabTheme.heading(size: 26, weight: FontWeight.w800)),
        const SizedBox(height: 18),
        SlabSurfaceCard(
          strongBorder: true,
          child: Row(
            children: [
              Container(
                width: 56,
                height: 56,
                decoration: BoxDecoration(
                  color: SlabColors.canvas,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: SlabColors.hairline),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(11),
                  child: Image.asset('assets/images/logo.png', fit: BoxFit.cover),
                ),
              ),
              const SizedBox(width: 14),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SLAB Utility Suite', style: SlabTheme.heading(size: 16, weight: FontWeight.w800)),
                  const SizedBox(height: 2),
                  Text('Versi 3.0.0 · CoreChiperLabs', style: SlabTheme.mono(size: 11, color: SlabColors.inkSecondary)),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 12),
        const SlabSurfaceCard(
          child: Column(
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Status Modul', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text('6 dari 6 alat aktif dan siap digunakan offline', style: TextStyle(fontSize: 12, color: SlabColors.inkSecondary)),
                trailing: Icon(Icons.check_circle_rounded, color: SlabColors.signal),
              ),
              Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Tipografi', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text('Space Grotesk + JetBrains Mono', style: TextStyle(fontSize: 12, color: SlabColors.inkSecondary)),
              ),
              Divider(height: 1),
              ListTile(
                contentPadding: EdgeInsets.zero,
                title: Text('Tema Visual', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                subtitle: Text('Architectural Light (High Contrast)', style: TextStyle(fontSize: 12, color: SlabColors.inkSecondary)),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _QuickPill extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  const _QuickPill({required this.icon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: SlabSurfaceCard(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        onTap: onTap,
        child: Column(
          children: [
            Icon(icon, size: 22, color: SlabColors.ink),
            const SizedBox(height: 7),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: SlabTheme.heading(size: 11, weight: FontWeight.w700),
            ),
          ],
        ),
      ),
    );
  }
}

class _ModuleData {
  final String title;
  final String status;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  _ModuleData(this.title, this.status, this.subtitle, this.icon, this.onTap);
}
