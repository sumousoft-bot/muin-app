import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:path_provider/path_provider.dart';

/// صفحات المصحف: تُقرأ من الأصول إن كانت مضمّنة، ثم من ذاكرة الجهاز،
/// وإلا تُنزَّل مرة واحدة وتُحفظ. الشكل نفسه في الحالات كلها.
class QuranStore {
  QuranStore._();
  static final QuranStore instance = QuranStore._();

  static const _base =
      'https://raw.githubusercontent.com/sumousoft-bot/halaqati-quran-pages/main/pages';

  final Map<int, Uint8List> _memory = {};
  Directory? _dir;

  String _name(int page) => page.toString().padLeft(3, '0');

  Future<Directory> _cacheDir() async {
    final cached = _dir;
    if (cached != null) return cached;
    final root = await getApplicationDocumentsDirectory();
    final dir = Directory('${root.path}/quran');
    if (!await dir.exists()) await dir.create(recursive: true);
    _dir = dir;
    return dir;
  }

  Future<Uint8List> bytes(int page) async {
    final inMemory = _memory[page];
    if (inMemory != null) return inMemory;
    final name = _name(page);

    try {
      final data = await rootBundle.load('assets/quran/$name.webp');
      final out = data.buffer.asUint8List();
      _memory[page] = out;
      return out;
    } catch (_) {
      // غير مضمّنة في هذه النسخة — نكمل.
    }

    final file = File('${(await _cacheDir()).path}/$name.webp');
    if (await file.exists()) {
      final out = await file.readAsBytes();
      _memory[page] = out;
      return out;
    }

    final client = HttpClient()..connectionTimeout = const Duration(seconds: 25);
    try {
      final request = await client.getUrl(Uri.parse('$_base/$name.webp'));
      final response = await request.close();
      if (response.statusCode != 200) {
        throw HttpException('HTTP ${response.statusCode}');
      }
      final builder = BytesBuilder(copy: false);
      await for (final chunk in response) {
        builder.add(chunk);
      }
      final out = builder.takeBytes();
      await file.writeAsBytes(out, flush: true);
      _memory[page] = out;
      return out;
    } finally {
      client.close(force: true);
    }
  }
}
