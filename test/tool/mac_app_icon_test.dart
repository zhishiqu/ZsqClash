import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

void main() {
  const sourcePath = 'assets_source/images/icon/app.png';
  const macIcon = 'macos/Runner/AppIcon.icon';

  test('the committed portrait is the only app icon source', () {
    final source = img.decodePng(File(sourcePath).readAsBytesSync())!;
    expect((source.width, source.height), (1024, 1024));
    expect(File('assets_source/images/icon/app.svg').existsSync(), isFalse);
    expect(
      File('assets/images/icon.png').readAsBytesSync(),
      File(sourcePath).readAsBytesSync(),
    );
  });

  test('the macOS icon uses the same full-bleed art in light and dark', () {
    final document =
        jsonDecode(File('$macIcon/icon.json').readAsStringSync())
            as Map<String, dynamic>;
    final groups = document['groups'] as List;
    expect(groups, hasLength(1));
    final layers = (groups.single as Map)['layers'] as List;
    expect(layers, hasLength(1));
    final layer = layers.single as Map;
    expect(layer['name'], 'art');
    expect(layer['image-name-specializations'], [
      {'value': 'art.png'},
      {'appearance': 'dark', 'value': 'art_dark.png'},
    ]);

    for (final name in ['art.png', 'art_dark.png']) {
      expect(
        File('$macIcon/Assets/$name').readAsBytesSync(),
        File(sourcePath).readAsBytesSync(),
        reason: name,
      );
    }
    for (final name in ['plate.png', 'plate_dark.png']) {
      expect(File('$macIcon/Assets/$name').existsSync(), isFalse);
    }
  });

  test('Windows and site icons are generated from the same art', () {
    final windows = File('windows/runner/resources/app_icon.ico');
    expect(
      windows.readAsBytesSync(),
      File('assets/images/icon.ico').readAsBytesSync(),
    );
    expect(windows.readAsBytesSync().take(4), [0, 0, 1, 0]);
    final touch = img.decodePng(File('site/icon.png').readAsBytesSync())!;
    expect((touch.width, touch.height), (180, 180));
  });
}
