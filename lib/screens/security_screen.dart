import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../core/history_store.dart';
import '../core/theme.dart';
import '../shared/widgets.dart';

class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  int _tab = 0;
  double _length = 16;
  bool _symbols = true;
  bool _numbers = true;
  String _password = '';

  final TextEditingController _inputCtrl = TextEditingController(text: 'CoreChiperLabs');
  String _output = '';

  @override
  void initState() {
    super.initState();
    _genPassword();
    _encodeBase64();
  }

  void _genPassword() {
    const letters = 'abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ';
    const nums = '23456789';
    const syms = '!@#\$%&*-_=+?';
    String pool = letters;
    if (_numbers) pool += nums;
    if (_symbols) pool += syms;
    final rng = Random.secure();
    final pass = List.generate(_length.round(), (_) => pool[rng.nextInt(pool.length)]).join();
    setState(() => _password = pass);
  }

  void _encodeBase64() {
    final encoded = base64Encode(utf8.encode(_inputCtrl.text));
    setState(() => _output = encoded);
  }

  void _decodeBase64() {
    try {
      final decoded = utf8.decode(base64Decode(_inputCtrl.text.trim()));
      setState(() => _output = decoded);
    } catch (_) {
      showSlabToast(context, 'Input bukan format Base64 yang valid');
    }
  }

  void _fnvHash() {
    final bytes = utf8.encode(_inputCtrl.text);
    BigInt hash = BigInt.parse('cbf29ce484222325', radix: 16);
    final BigInt prime = BigInt.parse('100000001b3', radix: 16);
    final BigInt mask = BigInt.parse('7fffffffffffffff', radix: 16);
    for (final b in bytes) {
      hash ^= BigInt.from(b);
      hash = (hash * prime) & mask;
    }
    setState(() => _output = hash.toRadixString(16).toUpperCase().padLeft(16, '0'));
  }

  @override
  void dispose() {
    _inputCtrl.dispose();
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
            Text('KEAMANAN & DEV', style: SlabTheme.mono(size: 9.5, color: SlabColors.inkSecondary)),
            Text('Password & Encoding', style: SlabTheme.heading(size: 20, weight: FontWeight.w800)),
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
                    Expanded(child: SlabChipOption(label: 'Password', selected: _tab == 0, onTap: () => setState(() => _tab = 0))),
                    const SizedBox(width: 8),
                    Expanded(child: SlabChipOption(label: 'Base64 / Hash', selected: _tab == 1, onTap: () => setState(() => _tab = 1))),
                  ],
                ),
                const SizedBox(height: 16),
                if (_tab == 0) ...[
                  SlabSurfaceCard(
                    strongBorder: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('HASIL PASSWORD ACAK', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
                        const SizedBox(height: 10),
                        SelectableText(_password, style: SlabTheme.mono(size: 18, weight: FontWeight.w700)),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: SlabColors.ink,
                                  foregroundColor: SlabColors.surface,
                                  elevation: 0,
                                  padding: const EdgeInsets.symmetric(vertical: 13),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                ),
                                onPressed: () {
                                  _genPassword();
                                  HistoryStore.log('Buat Password', '${_length.round()} karakter', 'KEAMANAN');
                                },
                                child: Text('ACAK ULANG', style: SlabTheme.mono(size: 11.5, color: SlabColors.surface, weight: FontWeight.w700)),
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: SlabColors.ink,
                                side: const BorderSide(color: SlabColors.hairlineStrong),
                                padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 13),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                              ),
                              onPressed: () {
                                Clipboard.setData(ClipboardData(text: _password));
                                showSlabToast(context, 'Password disalin ke clipboard');
                              },
                              child: Text('SALIN', style: SlabTheme.mono(size: 11.5, weight: FontWeight.w700)),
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
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text('PANJANG KARAKTER', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
                            Text('${_length.round()}', style: SlabTheme.mono(size: 12, weight: FontWeight.w700)),
                          ],
                        ),
                        Slider(
                          value: _length,
                          min: 8,
                          max: 32,
                          divisions: 24,
                          activeColor: SlabColors.ink,
                          inactiveColor: SlabColors.hairline,
                          onChanged: (v) {
                            setState(() => _length = v);
                            _genPassword();
                          },
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeColor: SlabColors.ink,
                          title: const Text('Sertakan Angka (2-9)', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                          value: _numbers,
                          onChanged: (v) {
                            setState(() => _numbers = v);
                            _genPassword();
                          },
                        ),
                        SwitchListTile(
                          contentPadding: EdgeInsets.zero,
                          activeColor: SlabColors.ink,
                          title: const Text('Sertakan Simbol (!@#\$%)', style: TextStyle(fontSize: 13.5, fontWeight: FontWeight.w600)),
                          value: _symbols,
                          onChanged: (v) {
                            setState(() => _symbols = v);
                            _genPassword();
                          },
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  SlabSurfaceCard(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    child: TextField(
                      controller: _inputCtrl,
                      maxLines: 3,
                      style: SlabTheme.mono(size: 12.5),
                      decoration: InputDecoration(
                        labelText: 'TEKS MASUKAN',
                        labelStyle: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: SlabChipOption(label: 'Encode B64', selected: false, onTap: _encodeBase64)),
                      const SizedBox(width: 8),
                      Expanded(child: SlabChipOption(label: 'Decode B64', selected: false, onTap: _decodeBase64)),
                      const SizedBox(width: 8),
                      Expanded(child: SlabChipOption(label: 'Hash 64-bit', selected: false, onTap: _fnvHash)),
                    ],
                  ),
                  const SizedBox(height: 14),
                  SlabSurfaceCard(
                    strongBorder: true,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('OUTPUT', style: SlabTheme.mono(size: 10, color: SlabColors.inkSecondary)),
                        const SizedBox(height: 8),
                        SelectableText(_output, style: SlabTheme.mono(size: 13, weight: FontWeight.w700)),
                        const SizedBox(height: 10),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            style: TextButton.styleFrom(
                              backgroundColor: SlabColors.surfaceMuted,
                              foregroundColor: SlabColors.ink,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                            onPressed: () {
                              Clipboard.setData(ClipboardData(text: _output));
                              HistoryStore.log('Encoding / Hash', _output.length > 24 ? '${_output.substring(0, 24)}...' : _output, 'DEV');
                              showSlabToast(context, 'Output disalin');
                            },
                            icon: const Icon(Icons.copy_rounded, size: 15),
                            label: Text('SALIN', style: SlabTheme.mono(size: 10.5, weight: FontWeight.w700)),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
