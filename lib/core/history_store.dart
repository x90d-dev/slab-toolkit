import 'package:flutter/foundation.dart';

class HistoryEntry {
  final String title;
  final String subtitle;
  final String module;
  final String timeLabel;

  HistoryEntry({
    required this.title,
    required this.subtitle,
    required this.module,
    required this.timeLabel,
  });
}

class HistoryStore {
  static final ValueNotifier<List<HistoryEntry>> entries = ValueNotifier<List<HistoryEntry>>([
    HistoryEntry(
      title: 'Lampiran_Survey.pdf',
      subtitle: '3 gambar · A4 Potret · 10mm',
      module: 'DOKUMEN',
      timeLabel: 'Default',
    ),
    HistoryEntry(
      title: 'Kalibrasi Waterpass',
      subtitle: '0.0° · 0.0% slope',
      module: 'SENSOR',
      timeLabel: 'Default',
    ),
  ]);

  static void log(String title, String subtitle, String module) {
    final now = DateTime.now();
    final hh = now.hour.toString().padLeft(2, '0');
    final mm = now.minute.toString().padLeft(2, '0');
    final list = List<HistoryEntry>.from(entries.value);
    list.insert(
      0,
      HistoryEntry(
        title: title,
        subtitle: subtitle,
        module: module,
        timeLabel: '$hh:$mm',
      ),
    );
    if (list.length > 30) list.removeLast();
    entries.value = list;
  }

  static void clear() {
    entries.value = [];
  }
}
