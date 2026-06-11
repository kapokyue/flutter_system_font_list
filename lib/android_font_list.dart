import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class AndroidFontList extends StatefulWidget {
  const AndroidFontList({super.key});

  @override
  State<AndroidFontList> createState() => _AndroidFontListState();
}

class _AndroidFontListState extends State<AndroidFontList> {
  List<String> _fontFamilies = [];
  bool _isLoading = true;
  String _statusText = "Scanning /system/fonts...";

  @override
  void initState() {
    super.initState();
    _loadSystemFonts();
  }

  Future<void> _loadSystemFonts() async {
    // 1. Guard check: Ensure we are on Android
    if (!Platform.isAndroid) {
      setState(() {
        _isLoading = false;
        _statusText = "This directory path is only valid on Android.";
      });
      return;
    }

    final dir = Directory('/system/fonts');
    if (!await dir.exists()) {
      setState(() {
        _isLoading = false;
        _statusText = "Directory /system/fonts does not exist on this device.";
      });
      return;
    }

    List<String> successfullyLoadedFonts = [];

    try {
      // 2. List all files in the system fonts directory
      final files = dir.listSync();

      for (var entity in files) {
        if (entity is File) {
          final path = entity.path.toLowerCase();

          // 3. Filter for TrueType and OpenType fonts
          if (path.endsWith('.ttf') || path.endsWith('.otf')) {
            try {
              // Extract a clean name from the file path
              final fileName = entity.uri.pathSegments.last;
              final fontName = fileName.substring(0, fileName.lastIndexOf('.'));

              // 4. Read the file into bytes
              final bytes = await entity.readAsBytes();
              final byteData = ByteData.view(bytes.buffer);

              // 5. Inject the font into the Flutter Engine dynamically
              final fontLoader = FontLoader(fontName);
              fontLoader.addFont(Future.value(byteData));
              await fontLoader.load();

              successfullyLoadedFonts.add(fontName);

              // Update the UI every 10 fonts so it doesn't look frozen
              if (successfullyLoadedFonts.length % 10 == 0) {
                setState(() {
                  _fontFamilies = List.from(successfullyLoadedFonts);
                  _statusText =
                      "Loaded ${successfullyLoadedFonts.length} fonts...";
                });
              }
            } catch (e) {
              // Some system fonts might be corrupted or lack read permissions
              debugPrint("Failed to load font at $entity: $e");
            }
          }
        }
      }
    } catch (e) {
      debugPrint("Error reading directory: $e");
    }

    // 6. Final UI update when finished
    setState(() {
      _fontFamilies = successfullyLoadedFonts;
      _isLoading = false;
      if (_fontFamilies.isEmpty) {
        _statusText = "Found no readable fonts.";
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('System Fonts Explorer'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: _isLoading && _fontFamilies.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 16),
                  Text(_statusText),
                ],
              ),
            )
          : _fontFamilies.isEmpty
          ? Center(child: Text(_statusText))
          : ListView.separated(
              itemCount: _fontFamilies.length,
              separatorBuilder: (context, index) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final fontName = _fontFamilies[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16.0,
                    vertical: 8.0,
                  ),
                  title: Text(
                    'abc 重要通知',
                    style: TextStyle(
                      fontFamily: fontName,
                      fontSize:
                          32, // Large font size to clearly see the typeface
                    ),
                  ),
                  subtitle: Text('File: $fontName'),
                  trailing: _isLoading && index == _fontFamilies.length - 1
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : null,
                );
              },
            ),
    );
  }
}
