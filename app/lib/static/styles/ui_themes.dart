// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/static/styles/ui_colors.dart";

abstract class UIThemes {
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

  // otherwise, it would be the primary color of the scheme, which is the one of the background
  static const listTileTheme = ListTileThemeData(
    selectedColor: UIColors.primary,
  );

  static const textSelectionTheme = TextSelectionThemeData(
    cursorColor: UIColors.primary,
    selectionColor: UIColors.selection,
    selectionHandleColor: UIColors.primary,
  );
}
