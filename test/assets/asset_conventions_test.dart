import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:koshilc_user/core/theme/app_typography.dart';

import 'asset_rules.dart';

void main() {
  group('imageNameViolation', () {
    test('accepts names that follow docs/assets.md', () {
      expect(
        imageNameViolation('assets/images/', 'onboarding_heritage.webp'),
        isNull,
      );
      expect(imageNameViolation('assets/icons/', 'icon_gi_tag.png'), isNull);
      expect(
        imageNameViolation('assets/patterns/', 'pattern_ikat_border.png'),
        isNull,
      );
    });

    test('rejects capitals, spaces, hyphens and unknown extensions', () {
      for (final name in [
        'Onboarding_Heritage.webp',
        'onboarding heritage.webp',
        'onboarding-heritage.webp',
        '_leading.png',
        'logo.svg',
        'logo',
      ]) {
        expect(
          imageNameViolation('assets/images/', name),
          isNotNull,
          reason: name,
        );
      }
    });

    test('requires the folder prefix for icons and patterns', () {
      expect(imageNameViolation('assets/icons/', 'handloom.png'), isNotNull);
      expect(imageNameViolation('assets/patterns/', 'ikat.png'), isNotNull);
    });
  });

  group('fontNameViolation', () {
    test('accepts upstream font names and licence files', () {
      expect(fontNameViolation('Inter-Variable.ttf'), isNull);
      expect(fontNameViolation('PlayfairDisplay-Italic-Variable.ttf'), isNull);
      expect(fontNameViolation('OFL-Inter.txt'), isNull);
    });

    test('rejects other names', () {
      expect(fontNameViolation('inter_variable.ttf'), isNotNull);
      expect(fontNameViolation('Inter Variable.ttf'), isNotNull);
      expect(fontNameViolation('OFL-Inter.pdf'), isNotNull);
    });
  });

  group('PubspecAssets.parse', () {
    test('reads asset folders, font files and families', () {
      final parsed = PubspecAssets.parse('''
flutter:
  uses-material-design: true
  # comment
  assets:
    - assets/images/ # trailing comment
  fonts:
    - family: Inter
      fonts:
        - asset: assets/fonts/Inter-Variable.ttf
''');
      expect(parsed.assetEntries, ['assets/images/']);
      expect(parsed.fontFamilies, ['Inter']);
      expect(parsed.fontFiles, ['assets/fonts/Inter-Variable.ttf']);
    });
  });

  group('project assets', () {
    final pubspec = PubspecAssets.parse(
      File('pubspec.yaml').readAsStringSync(),
    );

    test('the image, icon and pattern folders are registered and exist', () {
      expect(pubspec.assetEntries, containsAll(registeredAssetFolders));
      for (final entry in pubspec.assetEntries) {
        final exists = entry.endsWith('/')
            ? Directory(entry).existsSync()
            : File(entry).existsSync();
        expect(exists, isTrue, reason: '$entry is in pubspec.yaml but missing');
      }
    });

    test('files in asset folders follow the naming rules', () {
      final problems = <String>[];
      for (final folder in registeredAssetFolders) {
        for (final entity in Directory(folder).listSync()) {
          final name = entity.uri.pathSegments.lastWhere((s) => s.isNotEmpty);
          if (name == '.gitkeep') continue;
          if (entity is Directory) {
            if (!densityFolders.contains(name)) {
              problems.add('$folder$name/: only 2.0x/ and 3.0x/ are bundled');
              continue;
            }
            for (final variant in entity.listSync().whereType<File>()) {
              final file = variant.uri.pathSegments.last;
              final reason = imageNameViolation(folder, file);
              if (reason != null) problems.add('$folder$name/$file: $reason');
              if (!File('$folder$file').existsSync()) {
                problems.add('$folder$name/$file: no 1x $folder$file');
              }
            }
            continue;
          }
          final reason = imageNameViolation(folder, name);
          if (reason != null) problems.add('$folder$name: $reason');
        }
      }
      expect(problems, isEmpty);
    });

    test('every font file is named, registered and licensed', () {
      final fontFiles = Directory('assets/fonts')
          .listSync()
          .whereType<File>()
          .map((f) => f.uri.pathSegments.last)
          .where((name) => name != '.gitkeep')
          .toList();
      final problems = <String>[
        for (final name in fontFiles)
          if (fontNameViolation(name) case final reason?) '$name: $reason',
      ];

      final fonts = fontFiles.where((n) => !n.endsWith('.txt')).toSet();
      final registered = pubspec.fontFiles
          .map((path) => path.split('/').last)
          .toSet();
      expect(registered, fonts, reason: 'pubspec fonts vs assets/fonts');

      for (final family in fonts.map(fontFamilyOf).toSet()) {
        final licensed =
            fontFiles.contains('OFL-$family.txt') ||
            fontFiles.contains('LICENSE-$family.txt');
        if (!licensed) problems.add('$family has no licence file');
      }
      expect(problems, isEmpty);
    });

    test('the typography families are the ones bundled', () {
      expect(
        pubspec.fontFamilies,
        containsAll([AppTypography.displayFamily, AppTypography.bodyFamily]),
      );
    });
  });
}
