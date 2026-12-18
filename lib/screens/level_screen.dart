import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:sensors_plus/sensors_plus.dart';
import '../core/permission_service.dart';
import '../core/theme.dart';
import '../shared/widgets.dart';

class LevelScreen extends StatefulWidget {
  const LevelScreen({super.key});

  @override
  State<LevelScreen> createState() => _LevelScreenState();
}

class _LevelScreenState extends State<LevelScreen> {
  StreamSubscription<AccelerometerEvent>? _accelSub;
  StreamSubscription<GyroscopeEvent>? _gyroSub;

  double _pitch = 0.0; // derajat kemiringan depan-belakang
  double _roll = 0.0;  // derajat kemiringan kiri-kanan
  double _gx = 0.0, _gy = 0.0, _gz = 0.0;
  bool _sensorActive = false;

  Position? _pos;
  bool _loadingGps = false;
  String _gpsStatus = 'Tekan tombol untuk membaca GPS asli';

  @override
  void initState() {
    super.initState();
    _startSensors();
  }

  void _startSensors() {
    _accelSub = accelerometerEventStream().listen(
      (e) {
        final pitch = atan2(-e.x, sqrt(e.y * e.y + e.z * e.z)) * 180 / pi;
        final roll = atan2(e.y, sqrt(e.x * e.x + e.z * e.z)) * 180 / pi;
        if (mounted) {
          setState(() {
            _pitch = pitch;
            _roll = roll;
            _sensorActive = true;
          });
        }
      },
      onError: (_) {
        if (mounted) setState(() => _sensorActive = false);
      },
    );

    _gyroSub = gyroscopeEventStream().listen((e) {
      if (mounted) {
        setState(() {
          _gx = e.x;
          _gy = e.y;
          _gz = e.z;
        });
      }
    });
  }

  Future<void> _fetchGps() async {
    setState(() {
      _loadingGps = true;
      _gpsStatus = 'Meminta izin lokasi & mengunci sinyal GPS...';
    });
    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _loadingGps = false;
          _gpsStatus = 'GPS HP belum aktif. Silakan nyalakan Lokasi di pengaturan.';
        });
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.denied || permission == LocationPermission.deniedForever) {
        await SlabPermissionService.requestAllPermissions();
        setState(() {
          _loadingGps = false;
          _gpsStatus = 'Izin lokasi ditolak. Aktifkan di Pengaturan Aplikasi.';
        });
        return;
      }

      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
      );
      if (mounted) {
        setState(() {
          _pos = pos;
          _loadingGps = false;
          _gpsStatus = 'Akurasi ±${pos.accuracy.toStringAsFixed(1)} m';
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _loadingGps = false;
          _gpsStatus = 'Gagal membaca GPS: $e';
        });
      }
    }
  }

  @override
  void dispose() {
    _accelSub?.cancel();
    _gyroSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isLevel = _pitch.abs() < 1.2 && _roll.abs() < 1.2;
    final bubbleX = (_roll / 35).clamp(-1.0, 1.0);
    final bubbleY = (_pitch / 35).clamp(-1.0, 1.0);

    return Scaffold(
      backgroundColor: SlabColors.canvas,
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('SENSOR FISIK PERANGKAT', style: SlabTheme.mono(size: 9.5, color: SlabColors.inkSecondary)),
            Text('Waterpass & GPS', style: SlabTheme.heading(size: 20, weight: FontWeight.w800)),
          ],
        ),
      ),
      body: ArchitecturalGrid(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 32),
              children: [
                SlabSurfaceCard(
                  strongBorder: true,
                  child: Column(
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('WATERPASS (ACCELEROMETER)', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
                          SlabTag(label: _sensorActive ? 'LIVE' : 'STANDBY', active: _sensorActive),
                        ],
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: 210,
                        height: 210,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: SlabColors.canvas,
                          border: Border.all(
                            color: isLevel ? SlabColors.signal : SlabColors.ink,
                            width: isLevel ? 3 : 2,
                          ),
                        ),
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Container(width: 72, height: 72, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: SlabColors.hairlineStrong))),
                            Container(width: 210, height: 1, color: SlabColors.hairline),
                            Container(width: 1, height: 210, color: SlabColors.hairline),
                            Align(
                              alignment: Alignment(bubbleX, bubbleY),
                              child: Container(
                                width: 34,
                                height: 34,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: isLevel ? SlabColors.signal : SlabColors.ink,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 18),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                Text('PITCH (X)', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
                                Text('${_pitch.toStringAsFixed(1)}°', style: SlabTheme.heading(size: 26, weight: FontWeight.w800)),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              children: [
                                Text('ROLL (Y)', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
                                Text('${_roll.toStringAsFixed(1)}°', style: SlabTheme.heading(size: 26, weight: FontWeight.w800)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        isLevel ? 'PERMUKAAN RATA (LEVEL)' : 'Miring — sesuaikan posisi perangkat',
                        style: SlabTheme.mono(size: 11, color: isLevel ? SlabColors.signal : SlabColors.inkSecondary, weight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 14),
                SlabSurfaceCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('GYROSCOPE (rad/s)', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          Expanded(child: Text('X: ${_gx.toStringAsFixed(2)}', style: SlabTheme.mono(size: 12, weight: FontWeight.w700))),
                          Expanded(child: Text('Y: ${_gy.toStringAsFixed(2)}', style: SlabTheme.mono(size: 12, weight: FontWeight.w700))),
                          Expanded(child: Text('Z: ${_gz.toStringAsFixed(2)}', style: SlabTheme.mono(size: 12, weight: FontWeight.w700))),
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
                      Text('KOORDINAT GPS LOKAL', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
                      const SizedBox(height: 8),
                      if (_pos != null) ...[
                        Text('Lat: ${_pos!.latitude.toStringAsFixed(6)}', style: SlabTheme.mono(size: 14, weight: FontWeight.w700)),
                        Text('Lng: ${_pos!.longitude.toStringAsFixed(6)}', style: SlabTheme.mono(size: 14, weight: FontWeight.w700)),
                        Text('Elevasi: ${_pos!.altitude.toStringAsFixed(1)} m dpl', style: SlabTheme.mono(size: 12, color: SlabColors.inkSecondary)),
                        const SizedBox(height: 4),
                      ],
                      Text(_gpsStatus, style: const TextStyle(fontSize: 12.5, color: SlabColors.inkSecondary)),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: SlabColors.ink,
                            foregroundColor: SlabColors.surface,
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          onPressed: _loadingGps ? null : _fetchGps,
                          icon: _loadingGps
                              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : const Icon(Icons.my_location_rounded, size: 18),
                          label: Text(_loadingGps ? 'MENGUNCI GPS...' : 'AMBIL KOORDINAT GPS ASLI', style: SlabTheme.mono(size: 11, color: SlabColors.surface, weight: FontWeight.w700)),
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
