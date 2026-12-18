import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'screens/splash_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SlabApp());
}

class SlabApp extends StatelessWidget {
  const SlabApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SLAB',
      debugShowCheckedModeBanner: false,
      theme: SlabTheme.light,
      home: const SplashScreen(),
    );
  }
}
