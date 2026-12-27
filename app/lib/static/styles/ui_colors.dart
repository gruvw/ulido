import "package:material_ui/material_ui.dart";

abstract class UIColors {
  // Palette: Material grey, the same as the website (style.css) and the logo (generate.py)
  static const _grey100 = Color(0xFFF5F5F5);
  static const _grey700 = Color(0xFF616161);
  static const _grey900 = Color(0xFF212121);

  // Named colors
  static const primary = _grey900;
  static const secondary = _grey100;

  // Semantic colors
  static const none = Colors.transparent;
  static const danger = Colors.red;
  static final notSelected = secondary.withValues(alpha: 0.6);

  // Specific colors
  static const background = _grey100;
  static const dimmed = Color(0x77000000);
  static const selection = Color(0x44000000);

  // Text colors
  static const hintText = _grey700;

  // Others
  static const disabledOpacity = 0.4;
}
