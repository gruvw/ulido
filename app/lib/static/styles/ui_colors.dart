// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";

abstract class UIColors {
  // the same colors as the website (style.css) and the logo (tools/generate_icons.dart)
  static const _grey100 = Color(0xFFF5F5F5);
  static const _grey700 = Color(0xFF616161);
  static const _grey900 = Color(0xFF212121);

  static const primary = _grey900;
  static const secondary = _grey100;

  static const none = Colors.transparent;
  static const danger = Colors.red;
  static final notSelected = secondary.withValues(alpha: 0.6);

  static const background = _grey100;
  static const dimmed = Color(0x77000000);
  static const selection = Color(0x44000000);

  static const hintText = _grey700;

  static const disabledOpacity = 0.4;
}
