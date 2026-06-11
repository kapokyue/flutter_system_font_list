import 'package:flutter/material.dart';
import 'package:flutter_system_font_list/android_font_list.dart';

void main() {
  runApp(
    MaterialApp(
      title: 'System Fonts Explorer',
      // theme: theme,
      home: const AndroidFontList(),
    ),
  );
}
