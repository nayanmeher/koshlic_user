/// Naming and registration rules from docs/assets.md, kept free of I/O so
/// they can be unit-tested.
library;

/// Folders registered whole under `flutter: assets:`.
const registeredAssetFolders = [
  'assets/images/',
  'assets/icons/',
  'assets/patterns/',
];

/// Density folders Flutter resolves automatically inside an asset folder.
const densityFolders = {'2.0x', '3.0x'};

const allowedImageExtensions = {'png', 'jpg', 'jpeg', 'webp'};

/// Required file-name prefix per folder (empty: any context word).
const folderPrefixes = {
  'assets/images/': '',
  'assets/icons/': 'icon_',
  'assets/patterns/': 'pattern_',
};

final _snakeCaseStem = RegExp(r'^[a-z][a-z0-9]*(_[a-z0-9]+)*$');
final _fontFile = RegExp(r'^[A-Z][A-Za-z]*(-[A-Z][A-Za-z]*)*\.(ttf|otf)$');

/// Returns why [fileName] breaks the naming rules for [folder], or null.
String? imageNameViolation(String folder, String fileName) {
  final dot = fileName.lastIndexOf('.');
  if (dot <= 0) return 'has no file extension';
  final stem = fileName.substring(0, dot);
  final extension = fileName.substring(dot + 1);
  if (!allowedImageExtensions.contains(extension)) {
    return 'extension .$extension is not one of $allowedImageExtensions';
  }
  if (!_snakeCaseStem.hasMatch(stem)) {
    return 'name must be lowercase snake_case';
  }
  final prefix = folderPrefixes[folder] ?? '';
  if (prefix.isNotEmpty && !stem.startsWith(prefix)) {
    return 'files in $folder must start with "$prefix"';
  }
  return null;
}

/// Returns why [fileName] breaks the font naming rules, or null.
String? fontNameViolation(String fileName) {
  if (fileName.startsWith('OFL-') || fileName.startsWith('LICENSE-')) {
    return fileName.endsWith('.txt') ? null : 'licence files must be .txt';
  }
  return _fontFile.hasMatch(fileName)
      ? null
      : 'font files must be <Family>[-<Style>].ttf in PascalCase';
}

/// The font family a font file belongs to: `Inter-Variable.ttf` -> `Inter`.
String fontFamilyOf(String fileName) => fileName.split(RegExp(r'[-.]')).first;

/// Asset entries and font files declared in pubspec.yaml's `flutter:` section.
class PubspecAssets {
  const PubspecAssets({
    required this.assetEntries,
    required this.fontFiles,
    required this.fontFamilies,
  });

  /// Parses the parts of pubspec.yaml these rules need. A line-based reader
  /// is enough for the simple block style the pubspec uses and avoids adding
  /// a YAML dependency just for a test.
  factory PubspecAssets.parse(String pubspec) {
    final assetEntries = <String>[];
    final fontFiles = <String>[];
    final fontFamilies = <String>[];
    var section = '';
    for (final raw in pubspec.split('\n')) {
      final line = raw.replaceFirst(RegExp(r'\s+#.*$'), '');
      final trimmed = line.trim();
      if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
      final indent = line.length - line.trimLeft().length;
      if (indent <= 2 && trimmed.endsWith(':')) {
        section = trimmed.substring(0, trimmed.length - 1);
        continue;
      }
      if (indent == 0) section = '';
      if (section == 'assets' && trimmed.startsWith('- ')) {
        assetEntries.add(trimmed.substring(2).trim());
      } else if (section == 'fonts') {
        final family = RegExp(r'^- family:\s*(\S+)').firstMatch(trimmed);
        final asset = RegExp(r'^- asset:\s*(\S+)').firstMatch(trimmed);
        if (family != null) fontFamilies.add(family.group(1)!);
        if (asset != null) fontFiles.add(asset.group(1)!);
      }
    }
    return PubspecAssets(
      assetEntries: assetEntries,
      fontFiles: fontFiles,
      fontFamilies: fontFamilies,
    );
  }

  final List<String> assetEntries;
  final List<String> fontFiles;
  final List<String> fontFamilies;
}
