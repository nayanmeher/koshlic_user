import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'layer_rules.dart';

void main() {
  group('layerViolation', () {
    test('allows the dependencies the architecture expects', () {
      const allowed = [
        ('app/di/injection.dart', 'features/home/data/x.dart'),
        ('features/home/presentation/a.dart', 'features/home/domain/b.dart'),
        ('features/home/data/a.dart', 'features/home/domain/b.dart'),
        ('features/home/data/a.dart', 'core/error/failures.dart'),
        ('features/home/domain/a.dart', 'core/error/failures.dart'),
        (
          'features/splash/presentation/a.dart',
          'features/onboarding/domain/b.dart',
        ),
        ('features/home/presentation/a.dart', 'core/router/app_routes.dart'),
        ('features/home/domain/a.dart', 'package:equatable/equatable.dart'),
        ('features/home/data/a.dart', 'package:dio/dio.dart'),
      ];
      for (final (from, to) in allowed) {
        expect(layerViolation(from, to), isNull, reason: '$from -> $to');
      }
    });

    test('rejects dependencies that break the layer rules', () {
      const rejected = [
        ('core/widgets/a.dart', 'features/home/domain/b.dart'),
        ('core/widgets/a.dart', 'app/router/app_router.dart'),
        ('features/home/presentation/a.dart', 'app/router/app_router.dart'),
        ('features/home/domain/a.dart', 'features/home/data/b.dart'),
        ('features/home/domain/a.dart', 'package:flutter/widgets.dart'),
        ('features/home/domain/a.dart', 'package:dio/dio.dart'),
        ('features/home/data/a.dart', 'features/home/presentation/b.dart'),
        ('features/home/presentation/a.dart', 'features/home/data/b.dart'),
        (
          'features/home/presentation/a.dart',
          'features/cart/presentation/b.dart',
        ),
        ('features/home/domain/a.dart', 'features/cart/data/b.dart'),
      ];
      for (final (from, to) in rejected) {
        expect(layerViolation(from, to), isNotNull, reason: '$from -> $to');
      }
    });
  });

  test('every import under lib/ follows the layer rules', () {
    final libDir = Directory('lib');
    final files = libDir
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'))
        .toList();
    expect(files, isNotEmpty);

    final directive = RegExp(
      r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
      multiLine: true,
    );
    const ownPackage = 'package:koshilc_user/';
    final violations = <String>[];
    var checked = 0;

    for (final file in files) {
      final fromPath = file.path
          .replaceAll(r'\', '/')
          .substring(libDir.path.length + 1);
      for (final match in directive.allMatches(file.readAsStringSync())) {
        final uri = match.group(1)!;
        final target = uri.startsWith(ownPackage)
            ? uri.substring(ownPackage.length)
            : uri.contains(':')
            ? uri
            : resolveRelative(fromPath, uri);
        checked++;
        final reason = layerViolation(fromPath, target);
        if (reason != null) violations.add('$fromPath -> $target: $reason');
      }
    }

    expect(checked, greaterThan(50), reason: 'import scan found too little');
    expect(violations, isEmpty, reason: violations.join('\n'));
  });
}

/// Resolves a relative import [uri] written in [fromPath] (both lib/-relative).
String resolveRelative(String fromPath, String uri) {
  final segments = fromPath.split('/')..removeLast();
  for (final part in uri.split('/')) {
    if (part == '..') {
      segments.removeLast();
    } else if (part != '.') {
      segments.add(part);
    }
  }
  return segments.join('/');
}
