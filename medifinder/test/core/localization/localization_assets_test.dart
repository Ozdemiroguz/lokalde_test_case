import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  group('localization assets', () {
    test('TR and EN translation files expose the same flattened key set', () {
      final en = _readJson('assets/translations/en.json');
      final tr = _readJson('assets/translations/tr.json');

      final enKeys = _flattenKeys(en);
      final trKeys = _flattenKeys(tr);

      expect(
        trKeys.difference(enKeys),
        isEmpty,
        reason: 'TR has keys EN does not.',
      );
      expect(
        enKeys.difference(trKeys),
        isEmpty,
        reason: 'EN has keys TR does not.',
      );
    });

    test('translation leaves contain non-empty strings or plural maps', () {
      for (final path in [
        'assets/translations/en.json',
        'assets/translations/tr.json',
      ]) {
        final json = _readJson(path);
        final badLeaves = <String>[];
        _visitLeaves(json, (key, value) {
          if (value is String && value.trim().isEmpty) badLeaves.add(key);
          if (value is Map<String, dynamic>) {
            final pluralKeys = value.keys.toSet();
            final looksPlural =
                pluralKeys.contains('one') || pluralKeys.contains('other');
            if (looksPlural && !pluralKeys.contains('other')) {
              badLeaves.add(key);
            }
          }
        });

        expect(
          badLeaves,
          isEmpty,
          reason: '$path contains empty or malformed translation leaves.',
        );
      }
    });
  });
}

Map<String, dynamic> _readJson(String path) {
  return jsonDecode(File(path).readAsStringSync()) as Map<String, dynamic>;
}

Set<String> _flattenKeys(Map<String, dynamic> json, {String prefix = ''}) {
  final keys = <String>{};
  for (final entry in json.entries) {
    final key = prefix.isEmpty ? entry.key : '$prefix.${entry.key}';
    final value = entry.value;
    if (value is Map<String, dynamic> && !_isPluralMap(value)) {
      keys.addAll(_flattenKeys(value, prefix: key));
    } else {
      keys.add(key);
    }
  }
  return keys;
}

bool _isPluralMap(Map<String, dynamic> value) {
  return value.keys.any(
    (key) =>
        key == 'zero' ||
        key == 'one' ||
        key == 'two' ||
        key == 'few' ||
        key == 'many' ||
        key == 'other',
  );
}

void _visitLeaves(
  Map<String, dynamic> json,
  void Function(String key, Object? value) visit, {
  String prefix = '',
}) {
  for (final entry in json.entries) {
    final key = prefix.isEmpty ? entry.key : '$prefix.${entry.key}';
    final value = entry.value;
    if (value is Map<String, dynamic> && !_isPluralMap(value)) {
      _visitLeaves(value, visit, prefix: key);
    } else {
      visit(key, value);
    }
  }
}
