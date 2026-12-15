import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';

/// Display colours for the colour names products are listed in, used for
/// swatches in pickers and filters.
abstract final class ColourSwatches {
  static const Map<String, Color> _byName = {
    'maroon': Color(0xFF722D36),
    'black': Color(0xFF292725),
    'red': Color(0xFFB0302C),
    'mustard': Color(0xFFD4A537),
    'indigo': Color(0xFF2F3E6E),
    'ivory': Color(0xFFF4EEDC),
    'green': Color(0xFF3F6B4A),
    'pink': Color(0xFFD9798B),
  };

  /// The swatch for [name], or beige when the name is not known.
  static Color forName(String name) =>
      _byName[name.toLowerCase()] ?? AppColors.beige;
}
