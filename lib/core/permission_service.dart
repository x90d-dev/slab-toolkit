import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:permission_handler/permission_handler.dart';

class SlabPermissionService {
  /// Meminta izin penyimpanan / media sesuai versi Android
  static Future<bool> requestStorageAndMedia() async {
    if (kIsWeb) return true;
    if (!Platform.isAndroid && !Platform.isIOS) return true;

    final statuses = await [
      Permission.photos,
      Permission.videos,
      Permission.storage,
    ].request();

    final photosOk = statuses[Permission.photos]?.isGranted == true ||
        statuses[Permission.photos]?.isLimited == true;
    final storageOk = statuses[Permission.storage]?.isGranted == true;

    return photosOk || storageOk;
  }

  /// Meminta izin kamera (untuk QR Scanner & foto langsung)
  static Future<bool> requestCamera() async {
    if (kIsWeb) return true;
    if (!Platform.isAndroid && !Platform.isIOS) return true;

    final status = await Permission.camera.request();
    return status.isGranted;
  }

  /// Meminta semua izin sekaligus (Storage/Media, Kamera, Lokasi)
  static Future<Map<String, bool>> requestAllPermissions() async {
    if (kIsWeb) {
      return {'Media & File': true, 'Kamera': true, 'Lokasi': true};
    }
    if (!Platform.isAndroid && !Platform.isIOS) {
      return {'Media & File': true, 'Kamera': true, 'Lokasi': true};
    }

    final statuses = await [
      Permission.photos,
      Permission.videos,
      Permission.storage,
      Permission.camera,
      Permission.locationWhenInUse,
    ].request();

    final mediaOk = statuses[Permission.photos]?.isGranted == true ||
        statuses[Permission.photos]?.isLimited == true ||
        statuses[Permission.storage]?.isGranted == true;

    return {
      'Media & File': mediaOk,
      'Kamera': statuses[Permission.camera]?.isGranted == true,
      'Lokasi': statuses[Permission.locationWhenInUse]?.isGranted == true,
    };
  }

  /// Buka halaman pengaturan aplikasi jika izin ditolak permanen
  static Future<bool> openSettings() => openAppSettings();
}
