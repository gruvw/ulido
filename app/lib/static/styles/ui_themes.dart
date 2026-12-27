import "package:material_ui/material_ui.dart";
import "package:ulido/static/styles/ui_colors.dart";

abstract class UIThemes {
  // Material 3 color scheme
  static const colorScheme = ColorScheme(
    brightness: Brightness.light,
    primary: UIColors.background,
    onPrimary: UIColors.primary,
    secondary: UIColors.background,
    onSecondary: UIColors.primary,
    error: UIColors.danger,
    onError: UIColors.secondary,
    surface: UIColors.background,
    onSurface: UIColors.primary,
    surfaceTint: UIColors.none,
    surfaceContainerHighest: UIColors.none,
  );

  static const textSelectionTheme = TextSelectionThemeData(
    cursorColor: UIColors.primary,
    selectionColor: UIColors.selection,
    selectionHandleColor: UIColors.primary,
  );
}
