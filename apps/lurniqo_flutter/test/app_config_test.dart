import 'package:flutter_test/flutter_test.dart';
import 'package:lurniqo_flutter/app/config/app_config.dart';

void main() {
  group('AppConfig', () {
    test('accepts an http URL and adds a trailing slash', () {
      final config = AppConfig.fromUrl('http://127.0.0.1:8006');

      expect(config.apiBaseUrl.toString(), 'http://127.0.0.1:8006/');
    });

    test('preserves an existing path and trailing slash', () {
      final config = AppConfig.fromUrl('https://lurniqo.example.test/api/');

      expect(config.apiBaseUrl.toString(), 'https://lurniqo.example.test/api/');
    });

    test('rejects relative values', () {
      expect(() => AppConfig.fromUrl('/api'), throwsA(isA<ArgumentError>()));
    });

    test('rejects non-HTTP schemes', () {
      expect(
        () => AppConfig.fromUrl('ftp://example.test'),
        throwsA(isA<ArgumentError>()),
      );
    });

    test('rejects malformed values', () {
      expect(
        () => AppConfig.fromUrl('not a url'),
        throwsA(isA<ArgumentError>()),
      );
    });
  });
}
