import 'package:flutter/material.dart';
import 'package:flutter_system_font_list/android_font_list.dart';

void main() {
  runApp(const SystemFontsApp());
}

class SystemFontsApp extends StatelessWidget {
  const SystemFontsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'System Fonts Explorer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const AndroidFontList(),
    );
  }
}
