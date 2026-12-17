import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('TileProvider.headers', () {
    test('may be constant', () {
      final tileProvider = NetworkTileProvider(
        headers: const {'X-Custom': 'value'},
      );
      addTearDown(tileProvider.dispose);

      TileLayer(
        urlTemplate: 'https://example.com/{z}/{x}/{y}.png',
        userAgentPackageName: 'com.example.app',
        tileProvider: tileProvider,
      );

      expect(tileProvider.headers, {
        'X-Custom': 'value',
        'User-Agent': 'flutter_map (com.example.app)',
      });
    });

    test('provided map is not modified', () {
      final headers = {'X-Custom': 'value'};
      final tileProvider = NetworkTileProvider(headers: headers);
      addTearDown(tileProvider.dispose);

      TileLayer(
        urlTemplate: 'https://example.com/{z}/{x}/{y}.png',
        tileProvider: tileProvider,
      );

      expect(headers, {'X-Custom': 'value'});
    });
  });
}
