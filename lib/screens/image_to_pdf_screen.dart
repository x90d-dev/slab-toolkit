import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import '../core/history_store.dart';
import '../core/permission_service.dart';
import '../core/theme.dart';
import '../shared/widgets.dart';

class ImageToPdfScreen extends StatefulWidget {
  const ImageToPdfScreen({super.key});

  @override
  State<ImageToPdfScreen> createState() => _ImageToPdfScreenState();
}

class _ImageToPdfScreenState extends State<ImageToPdfScreen> {
  int? _activeTool;

  // Gambar -> PDF (list kosong, isi murni dari Galeri / Kamera HP!)
  final TextEditingController _nameCtrl = TextEditingController(text: 'Dokumen_SLAB');
  String _paper = 'A4';
  String _orient = 'Portrait';
  double _margin = 16;
  bool _exporting = false;
  final List<File> _imageFiles = [];

  // Watermark PDF (buat dokumen PDF asli berwatermark)
  final TextEditingController _wmCtrl = TextEditingController(text: 'RAHASIA');
  final TextEditingController _wmBodyCtrl = TextEditingController(text: 'Dokumen resmi ini dibuat secara offline menggunakan SLAB.');
  double _wmOpacity = 0.22;

  final List<Map<String, dynamic>> _toolMenu = const [
    {
      'title': 'Gambar ke PDF (Asli)',
      'desc': 'Pilih foto dari Galeri/Kamera HP & ekspor menjadi file .pdf nyata',
      'icon': Icons.picture_as_pdf_rounded,
      'color': Color(0xFFB45309),
      'bg': Color(0xFFFFF7ED),
    },
    {
      'title': 'PDF Berwatermark',
      'desc': 'Buat dokumen PDF teks asli dengan watermark transparan diagonal',
      'icon': Icons.branding_watermark_rounded,
      'color': Color(0xFF1E3A5F),
      'bg': Color(0xFFF1F5F9),
    },
    {
      'title': 'Pilih & Bagikan PDF',
      'desc': 'Buka file PDF asli dari penyimpanan HP lalu bagikan atau cek ukuran',
      'icon': Icons.folder_open_rounded,
      'color': Color(0xFF1E6B52),
      'bg': Color(0xFFF3FAF7),
    },
  ];

  @override
  void dispose() {
    _nameCtrl.dispose();
    _wmCtrl.dispose();
    _wmBodyCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickImages() async {
    final ok = await SlabPermissionService.requestStorageAndMedia();
    if (!ok && mounted) {
      showSlabToast(context, 'Izin galeri/penyimpanan diperlukan.');
      return;
    }
    final picker = ImagePicker();
    final picked = await picker.pickMultiImage(imageQuality: 90);
    if (picked.isNotEmpty) {
      setState(() {
        for (final x in picked) {
          _imageFiles.add(File(x.path));
        }
      });
      if (mounted) showSlabToast(context, '${picked.length} foto ditambahkan dari HP');
    }
  }

  Future<void> _takePhoto() async {
    final ok = await SlabPermissionService.requestCamera();
    if (!ok && mounted) {
      showSlabToast(context, 'Izin kamera diperlukan.');
      return;
    }
    final picker = ImagePicker();
    final photo = await picker.pickImage(source: ImageSource.camera, imageQuality: 90);
    if (photo != null) {
      setState(() => _imageFiles.add(File(photo.path)));
      if (mounted) showSlabToast(context, 'Foto dari kamera ditambahkan');
    }
  }

  PdfPageFormat _getFormat() {
    final base = _paper == 'Letter'
        ? PdfPageFormat.letter
        : _paper == 'F4'
            ? const PdfPageFormat(21.5 * PdfPageFormat.cm, 33.0 * PdfPageFormat.cm)
            : PdfPageFormat.a4;
    return _orient == 'Landscape' ? base.landscape : base;
  }

  Future<void> _exportImagesToPdf() async {
    if (_imageFiles.isEmpty) {
      showSlabToast(context, 'Tambahkan minimal 1 foto dari HP terlebih dahulu.');
      return;
    }
    setState(() => _exporting = true);
    try {
      final doc = pw.Document();
      final fmt = _getFormat();

      for (final file in _imageFiles) {
        final bytes = await file.readAsBytes();
        final img = pw.MemoryImage(bytes);
        doc.addPage(
          pw.Page(
            pageFormat: fmt,
            margin: pw.EdgeInsets.all(_margin),
            build: (_) => pw.Center(child: pw.Image(img, fit: pw.BoxFit.contain)),
          ),
        );
      }

      final dir = await getApplicationDocumentsDirectory();
      final rawName = _nameCtrl.text.trim().isEmpty ? 'Dokumen_SLAB' : _nameCtrl.text.trim();
      final outPath = '${dir.path}/$rawName.pdf';
      final outFile = File(outPath);
      await outFile.writeAsBytes(await doc.save());

      HistoryStore.log('Gambar → PDF', '$rawName.pdf (${_imageFiles.length} hal • $_paper)', 'PDF');
      if (mounted) {
        showSlabToast(context, 'PDF asli tersimpan: $rawName.pdf');
      }
      await Share.shareXFiles([XFile(outPath)], text: 'Dokumen PDF dari SLAB: $rawName.pdf');
    } catch (e) {
      if (mounted) showSlabToast(context, 'Gagal ekspor PDF: $e');
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _exportWatermarkPdf() async {
    setState(() => _exporting = true);
    try {
      final doc = pw.Document();
      final wmText = _wmCtrl.text.trim().isEmpty ? 'SLAB' : _wmCtrl.text.trim();
      doc.addPage(
        pw.Page(
          pageFormat: PdfPageFormat.a4,
          build: (_) => pw.Stack(
            children: [
              pw.Center(
                child: pw.Transform.rotateBox(
                  angle: -0.5,
                  child: pw.Opacity(
                    opacity: _wmOpacity,
                    child: pw.Text(
                      wmText,
                      style: pw.TextStyle(fontSize: 64, fontWeight: pw.FontWeight.bold, color: PdfColors.grey700),
                    ),
                  ),
                ),
              ),
              pw.Padding(
                padding: const pw.EdgeInsets.all(24),
                child: pw.Text(_wmBodyCtrl.text, style: const pw.TextStyle(fontSize: 14, lineSpacing: 6)),
              ),
            ],
          ),
        ),
      );
      final dir = await getApplicationDocumentsDirectory();
      final outPath = '${dir.path}/Watermark_SLAB.pdf';
      await File(outPath).writeAsBytes(await doc.save());
      HistoryStore.log('Watermark PDF', 'Watermark_SLAB.pdf', 'PDF');
      if (mounted) showSlabToast(context, 'PDF berwatermark berhasil dibuat!');
      await Share.shareXFiles([XFile(outPath)], text: 'PDF Berwatermark dari SLAB');
    } catch (e) {
      if (mounted) showSlabToast(context, 'Gagal membuat PDF: $e');
    } finally {
      if (mounted) setState(() => _exporting = false);
    }
  }

  Future<void> _pickAndSharePdf() async {
    final ok = await SlabPermissionService.requestStorageAndMedia();
    if (!ok && mounted) {
      showSlabToast(context, 'Izin penyimpanan diperlukan.');
      return;
    }
    final res = await FilePicker.platform.pickFiles(type: FileType.custom, allowedExtensions: ['pdf']);
    if (res != null && res.files.single.path != null) {
      final f = res.files.single;
      HistoryStore.log('Buka PDF HP', '${f.name} (${(f.size / 1024).round()} KB)', 'PDF');
      await Share.shareXFiles([XFile(f.path!)], text: f.name);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isMenu = _activeTool == null;
    final title = isMenu ? 'Dokumen & PDF' : _toolMenu[_activeTool!]['title'] as String;

    return Scaffold(
      backgroundColor: SlabColors.canvas,
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => isMenu ? Navigator.pop(context) : setState(() => _activeTool = null),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(isMenu ? 'PILIH TOOL ASLI' : 'DOKUMEN & PDF', style: SlabTheme.mono(size: 9.5, color: SlabColors.inkSecondary)),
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
                if (isMenu) ..._toolMenu.asMap().entries.map((e) {
                  final idx = e.key;
                  final t = e.value;
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: SlabSurfaceCard(
                      onTap: idx == 2 ? _pickAndSharePdf : () => setState(() => _activeTool = idx),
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
                  if (_activeTool == 0) _buildImageToPdf(),
                  if (_activeTool == 1) _buildWatermarkPdf(),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildImageToPdf() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SlabSurfaceCard(
          strongBorder: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('PILIH FOTO DARI HP (${_imageFiles.length})', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
              const SizedBox(height: 10),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _pickImages,
                      icon: const Icon(Icons.photo_library_outlined, size: 18),
                      label: const Text('Galeri'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _takePhoto,
                      icon: const Icon(Icons.camera_alt_outlined, size: 18),
                      label: const Text('Kamera'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (_imageFiles.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 16),
                  child: Center(child: Text('Belum ada foto dipilih. Tekan Galeri atau Kamera.', style: TextStyle(fontSize: 12.5, color: SlabColors.inkSecondary))),
                )
              else
                ..._imageFiles.asMap().entries.map((entry) {
                  final i = entry.key;
                  final f = entry.value;
                  return ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.file(f, width: 42, height: 42, fit: BoxFit.cover),
                    ),
                    title: Text(f.path.split(Platform.pathSeparator).last, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                    trailing: IconButton(icon: const Icon(Icons.delete_outline_rounded), onPressed: () => setState(() => _imageFiles.removeAt(i))),
                  );
                }),
            ],
          ),
        ),
        const SizedBox(height: 14),
        SlabSurfaceCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextField(controller: _nameCtrl, decoration: const InputDecoration(labelText: 'Nama File PDF', border: OutlineInputBorder(), isDense: true)),
              const SizedBox(height: 12),
              Row(
                children: ['A4', 'Letter', 'F4'].map((p) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: SlabChipOption(label: p, selected: _paper == p, onTap: () => setState(() => _paper = p))))).toList(),
              ),
              const SizedBox(height: 8),
              Row(
                children: ['Portrait', 'Landscape'].map((o) => Expanded(child: Padding(padding: const EdgeInsets.symmetric(horizontal: 3), child: SlabChipOption(label: o, selected: _orient == o, onTap: () => setState(() => _orient = o))))).toList(),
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
          onPressed: _exporting ? null : _exportImagesToPdf,
          icon: _exporting ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white)) : const Icon(Icons.picture_as_pdf_rounded, size: 18),
          label: Text(_exporting ? 'MEMPROSES PDF...' : 'EKSPOR & BAGIKAN PDF ASLI', style: SlabTheme.mono(size: 11.5, color: SlabColors.surface, weight: FontWeight.w700)),
        ),
      ],
    );
  }

  Widget _buildWatermarkPdf() {
    return SlabSurfaceCard(
      strongBorder: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextField(controller: _wmCtrl, decoration: const InputDecoration(labelText: 'Teks Watermark', border: OutlineInputBorder(), isDense: true)),
          const SizedBox(height: 12),
          TextField(controller: _wmBodyCtrl, maxLines: 4, decoration: const InputDecoration(labelText: 'Isi Dokumen', border: OutlineInputBorder())),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('OPASITAS', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
              Text('${(_wmOpacity * 100).round()}%', style: SlabTheme.mono(size: 11, weight: FontWeight.w700)),
            ],
          ),
          Slider(value: _wmOpacity, min: 0.08, max: 0.65, activeColor: SlabColors.ink, onChanged: (v) => setState(() => _wmOpacity = v)),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(backgroundColor: SlabColors.ink, foregroundColor: SlabColors.surface, padding: const EdgeInsets.symmetric(vertical: 14)),
            onPressed: _exporting ? null : _exportWatermarkPdf,
            icon: const Icon(Icons.branding_watermark_rounded, size: 18),
            label: Text(_exporting ? 'MEMPROSES...' : 'BUAT & BAGIKAN PDF ASLI', style: SlabTheme.mono(size: 11.5, color: SlabColors.surface, weight: FontWeight.w700)),
          ),
        ],
      ),
    );
  }
}
