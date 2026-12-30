// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/static/styles/ui_colors.dart";

abstract class UITexts {
  static const fontFamily = "Inter";

  static const TextStyle _base = TextStyle(
    fontFamily: fontFamily,
    color: UIColors.primary,
    fontWeight: FontWeight.w400,
    // instead of the one of Material, made for Roboto
    letterSpacing: 0,
  );

  static final TextStyle title = _base.copyWith(
    fontSize: 18,
  );

  static final TextStyle titleBold = title.copyWith(
    fontWeight: FontWeight.w600,
  );

  static final TextStyle normal = _base.copyWith(
    fontSize: 15,
  );
  static final TextStyle normalBold = normal.copyWith(
    fontWeight: FontWeight.w600,
  );

  static final TextStyle sub = _base.copyWith(
    fontSize: 13,
  );
}
