/// Import rules from docs/architecture.md, as a pure function so they can be
/// unit-tested and then applied to every file under lib/.
library;

/// Packages a domain layer may use: plain Dart value types only.
const domainAllowedPackages = {'equatable', 'meta', 'collection'};

/// Where a lib/ file sits in the architecture.
class SourceLocation {
  SourceLocation._(this.area, this.feature, this.layer);

  /// Parses a path relative to lib/, e.g. `features/home/domain/x.dart`.
  factory SourceLocation.parse(String libPath) {
    final parts = libPath.split('/');
    final area = parts.length > 1 ? parts.first : 'root';
    if (area == 'features' && parts.length > 2) {
      final layer = parts.length > 3 ? parts[2] : null;
      return SourceLocation._(area, parts[1], layer);
    }
    return SourceLocation._(area, null, null);
  }

  /// `app`, `core`, `features` or `root` (lib/main.dart).
  final String area;
  final String? feature;

  /// `data`, `domain` or `presentation` for feature files.
  final String? layer;
}

/// Returns why [fromPath] may not import [import], or null if it may.
///
/// [fromPath] is relative to lib/. [import] is either a lib/-relative path
/// (already resolved from a relative or `package:koshilc_user/` import) or
/// an external URI such as `package:dio/dio.dart` or `dart:async`.
String? layerViolation(String fromPath, String import) {
  final from = SourceLocation.parse(fromPath);

  if (import.startsWith('package:') || import.startsWith('dart:')) {
    if (from.layer == 'domain' && import.startsWith('package:')) {
      final package = import.substring('package:'.length).split('/').first;
      if (!domainAllowedPackages.contains(package)) {
        return 'domain must stay framework-free (imports $package)';
      }
    }
    return null;
  }

  final to = SourceLocation.parse(import);

  if (from.area == 'core' && (to.area == 'app' || to.area == 'features')) {
    return 'core must not depend on ${to.area}';
  }
  if (from.area != 'features') return null;

  if (to.area == 'app') return 'features must not depend on app';
  if (to.area != 'features') return null;

  if (to.feature != from.feature && to.layer != 'domain') {
    return 'features may only use another feature\'s domain layer '
        '(${from.feature} -> ${to.feature}/${to.layer})';
  }
  switch (from.layer) {
    case 'domain' when to.layer != 'domain':
      return 'domain must not depend on ${to.layer}';
    case 'data' when to.layer == 'presentation':
      return 'data must not depend on presentation';
    case 'presentation' when to.layer == 'data':
      return 'presentation must not depend on data; use the domain interface';
  }
  return null;
}
