import 'dart:io';

import 'package:fl_clash/common/constant.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:yaml/yaml.dart';

String _read(String path) => File(path).readAsStringSync();

YamlMap _yaml(String path) => loadYaml(_read(path)) as YamlMap;

void main() {
  test('the display name changes without moving internal identifiers', () {
    expect(appName, 'FlClash');
    expect(appDisplayName, 'ZsqClash');
    final installer = _yaml('windows/packaging/exe/make_config.yaml');
    expect(
      installer['display_name'],
      appDisplayName,
      reason: 'the installer repoints the autostart Run value by this name',
    );
    expect(installer['executable_name'], '$appName.exe');
  });

  test('macOS names and labels the bundle as the app', () {
    expect(
      _read('macos/Runner/Configs/AppInfo.xcconfig'),
      contains('PRODUCT_NAME = $appDisplayName\n'),
    );
    expect(
      _read('macos/Runner/Configs/AppInfo.xcconfig'),
      contains('PRODUCT_BUNDLE_IDENTIFIER = $packageName\n'),
    );
    expect(
      'INFOPLIST_KEY_CFBundleDisplayName = $appDisplayName;'
          .allMatches(_read('macos/Runner.xcodeproj/project.pbxproj'))
          .length,
      3,
    );
    expect(
      'BuildableName = "$appDisplayName.app"'
          .allMatches(
            _read(
              'macos/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme',
            ),
          )
          .length,
      5,
    );
    expect(_yaml('build_config.yaml')['core_bundle_id'], '$packageName.core');
    final dmg = _yaml('macos/packaging/dmg/make_config.yaml');
    expect(dmg['title'], appDisplayName);
    expect(
      (dmg['contents'] as YamlList).map((item) => item['path']),
      contains('$appDisplayName.app'),
    );
  });

  test(
    'Windows names the installer and window without renaming the binary',
    () {
      const productDirectory = 'clash';
      const binary = appName;
      expect(
        _read('windows/CMakeLists.txt'),
        contains('set(BINARY_NAME "$binary")'),
      );
      final runner = _read('windows/runner/Runner.rc');
      expect(runner, contains('"FileDescription", "$appDisplayName"'));
      expect(runner, contains('"ProductName", "$productDirectory"'));
      expect(runner, contains('"OriginalFilename", "$binary.exe"'));
      expect(runner, contains('"InternalName", "clash"'));
      expect(
        _read('windows/runner/main.cpp'),
        contains('window.Create(L"$appDisplayName"'),
      );

      final installer = _yaml('windows/packaging/exe/make_config.yaml');
      expect(installer['app_name'], appDisplayName);
      expect(installer['display_name'], appDisplayName);
      expect(installer['executable_name'], '$binary.exe');
      expect(installer['app_id'], '728B3532-C74B-4870-9068-BE70FE12A3E6');
      expect(installer['install_dir_name'], isNull);
      expect(
        _read('windows/packaging/exe/inno_setup.iss'),
        contains(
          r'{userappdata}\com.follow\'
          '$productDirectory',
        ),
      );
    },
  );

  test('Linux labels the app without renaming its binary or package', () {
    expect(
      _read('linux/CMakeLists.txt'),
      contains('set(BINARY_NAME "$appName")'),
    );
    expect(
      _read('linux/CMakeLists.txt'),
      contains('set(APPLICATION_ID "$packageName")'),
    );
    expect(
      '"$appDisplayName"'
          .allMatches(_read('linux/runner/my_application.cc'))
          .length,
      2,
    );
    for (final format in ['deb', 'rpm', 'appimage']) {
      final config = _yaml('linux/packaging/$format/make_config.yaml');
      expect(config['display_name'], appDisplayName, reason: format);
      expect(config['generic_name'], appDisplayName, reason: format);
    }
    expect(
      _yaml('linux/packaging/deb/make_config.yaml')['package_name'],
      appName,
    );
    expect(
      _yaml('linux/packaging/rpm/make_config.yaml')['package_name'],
      isNull,
    );
  });

  test('Android installs and labels the launcher as the app', () {
    final strings = _read('android/common/src/main/res/values/strings.xml');
    expect(
      strings,
      contains('<string name="app_name">$appDisplayName</string>'),
    );
    expect(
      strings,
      contains(
        '<string name="service_channel_name">$appDisplayName Service</string>',
      ),
    );
    expect(
      _read('android/app/build.gradle.kts'),
      contains('applicationId = "$packageName"'),
    );
  });
}
