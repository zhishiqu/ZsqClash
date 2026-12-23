import 'dart:io';

import 'package:fl_clash/common/constant.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;

String _androidAttribute(String source, String element, String attribute) {
  final elementTag = RegExp('<$element\\b[^>]*>').firstMatch(source)!.group(0)!;
  return RegExp(
    'android:$attribute="([^"]+)"',
  ).firstMatch(elementTag)!.group(1)!;
}

void main() {
  const densities = {
    'mdpi': 1,
    'hdpi': 1.5,
    'xhdpi': 2,
    'xxhdpi': 3,
    'xxxhdpi': 4,
  };

  test('phone, TV and adaptive launcher icons have their required sizes', () {
    for (final MapEntry(key: density, value: scale) in densities.entries) {
      final phoneSize = (48 * scale).round();
      final adaptiveSize = (108 * scale).round();
      final tvSize = (80 * scale).round();
      for (final name in ['ic_launcher.png', 'ic_launcher_round.png']) {
        expect(_pngSize('$_res/mipmap-$density/$name'), (phoneSize, phoneSize));
      }
      expect(_pngSize('$_res/mipmap-$density/ic_launcher_foreground.png'), (
        adaptiveSize,
        adaptiveSize,
      ));
      expect(_pngSize('$_res/mipmap-$density/ic_launcher_background.png'), (
        adaptiveSize,
        adaptiveSize,
      ));
      expect(_pngSize('$_res/mipmap-television-$density/ic_launcher.png'), (
        tvSize,
        tvSize,
      ));
    }
  });

  test('phone and TV adaptive icons use the supplied portrait layers', () {
    for (final path in [
      'mipmap-anydpi-v26/ic_launcher',
      'mipmap-anydpi-v26/ic_launcher_round',
      'mipmap-television-anydpi-v26/ic_launcher',
    ]) {
      final adaptiveIcon = _resource(path);
      expect(
        _androidAttribute(adaptiveIcon, 'foreground', 'drawable'),
        '@mipmap/ic_launcher_foreground',
      );
      expect(
        _androidAttribute(adaptiveIcon, 'background', 'drawable'),
        '@mipmap/ic_launcher_background',
      );
    }
    expect(_pngSize('assets_source/images/icon/app_foreground.png'), (
      432,
      432,
    ));
    expect(_pngSize('assets_source/images/icon/app_background.png'), (
      432,
      432,
    ));
  });

  test('the Play Store, TV banner and splash use the portrait set', () {
    expect(_pngSize('android/app/src/main/ic_launcher-playstore.png'), (
      512,
      512,
    ));
    expect(_pngSize('$_res/mipmap-xhdpi/ic_banner.png'), (320, 180));
    expect(
      _resource('drawable/ic_splash'),
      contains('android:drawable="@mipmap/ic_launcher"'),
    );
  });

  test('launcher shortcuts sit on the default primary color', () {
    final color = RegExp(
      r'<color name="shortcut_background">#([0-9A-F]{6})</color>',
    ).firstMatch(_resource('values/colors'))![1]!;
    expect(int.parse('FF$color', radix: 16), defaultPrimaryColor);
    for (final action in ['start', 'stop', 'toggle']) {
      final circle = RegExp(
        r'<path\b[^>]*>',
      ).firstMatch(_resource('drawable/ic_shortcut_$action'))![0]!;
      expect(
        _androidAttribute(circle, 'path', 'fillColor'),
        '@color/shortcut_background',
        reason: action,
      );
    }
  });
}

const _res = 'android/app/src/main/res';

String _resource(String name) => File('$_res/$name.xml').readAsStringSync();

(int, int) _pngSize(String path) {
  final image = img.decodePng(File(path).readAsBytesSync());
  expect(image, isNotNull, reason: path);
  return (image!.width, image.height);
}
