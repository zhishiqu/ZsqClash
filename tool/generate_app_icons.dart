import 'dart:io';
import 'dart:typed_data';

import 'package:image/image.dart' as img;

import 'src/icons/ico.dart';

const _source = 'assets_source/images/icon/app.png';
const _foreground = 'assets_source/images/icon/app_foreground.png';
const _background = 'assets_source/images/icon/app_background.png';
const _res = 'android/app/src/main/res';
const _macIcon = 'macos/Runner/AppIcon.icon';
const _densities = {
  'mdpi': 1,
  'hdpi': 1.5,
  'xhdpi': 2,
  'xxhdpi': 3,
  'xxxhdpi': 4,
};

Future<void> main() async {
  final icon = _readPng(_source);
  final foreground = _readPng(_foreground);
  final background = _readPng(_background);
  if (icon.width != 1024 || icon.height != 1024) {
    throw StateError('$_source must be a 1024 by 1024 PNG');
  }
  for (final entry in [_foreground, _background]) {
    final layer = entry == _foreground ? foreground : background;
    if (layer.width != layer.height) {
      throw StateError('$entry must be square');
    }
  }

  File(_source).copySync('assets/images/icon.png');
  for (final name in ['art.png', 'art_dark.png']) {
    File(_source).copySync('$_macIcon/Assets/$name');
  }
  for (final name in ['plate.png', 'plate_dark.png']) {
    final file = File('$_macIcon/Assets/$name');
    if (file.existsSync()) file.deleteSync();
  }
  _writePng('site/icon.png', _resize(icon, 180));
  _writePng(
    'android/app/src/main/ic_launcher-playstore.png',
    _resize(icon, 512),
  );

  final ico = buildIco([
    for (final size in icoSizes)
      IcoEntry(size: size, png: _png(_resize(icon, size))),
  ]);
  for (final path in [
    'assets/images/icon.ico',
    'windows/runner/resources/app_icon.ico',
  ]) {
    _writeBytes(path, ico);
  }

  for (final MapEntry(key: density, value: scale) in _densities.entries) {
    final phoneSize = (48 * scale).round();
    final adaptiveSize = (108 * scale).round();
    final tvSize = (80 * scale).round();
    for (final name in ['ic_launcher.png', 'ic_launcher_round.png']) {
      _writePng('$_res/mipmap-$density/$name', _resize(icon, phoneSize));
    }
    _writePng(
      '$_res/mipmap-$density/ic_launcher_foreground.png',
      _resize(foreground, adaptiveSize),
    );
    _writePng(
      '$_res/mipmap-$density/ic_launcher_background.png',
      _resize(background, adaptiveSize),
    );
    _writePng(
      '$_res/mipmap-television-$density/ic_launcher.png',
      _resize(icon, tvSize),
    );
  }
  _writePng('$_res/mipmap-xhdpi/ic_banner.png', _banner(icon));
  stdout.writeln('Generated ZsqClash app icons for every platform.');
}

img.Image _readPng(String path) {
  final image = img.decodePng(File(path).readAsBytesSync());
  if (image == null) throw StateError('$path is not a PNG');
  return image;
}

img.Image _resize(img.Image source, int size) => img.copyResize(
  source,
  width: size,
  height: size,
  interpolation: img.Interpolation.cubic,
);

img.Image _banner(img.Image icon) {
  final banner = img.Image(width: 320, height: 180);
  img.fill(banner, color: img.ColorRgb8(253, 252, 252));
  img.compositeImage(banner, _resize(icon, 180));
  img.drawString(
    banner,
    'ZsqClash',
    font: img.arial24,
    x: 194,
    y: 78,
    color: img.ColorRgb8(38, 35, 44),
  );
  return banner;
}

Uint8List _png(img.Image image) => img.encodePng(image);

void _writePng(String path, img.Image image) => _writeBytes(path, _png(image));

void _writeBytes(String path, List<int> bytes) {
  final file = File(path)..parent.createSync(recursive: true);
  file.writeAsBytesSync(bytes);
}
