// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/view/component/button/plain.dart";

class SolidButtonPrimary extends PlainButton {
  const SolidButtonPrimary({
    super.key,
    required super.child,
    required super.onPressed,
    super.enabled,
    super.leading,
  }) : super(
         foregroundColor: UIColors.secondary,
         backgroundColor: UIColors.primary,
         borderColor: UIColors.primary,
       );
}

class SolidButtonSecondary extends PlainButton {
  const SolidButtonSecondary({
    super.key,
    required super.child,
    required super.onPressed,
    super.enabled,
    super.leading,
  }) : super(
         foregroundColor: UIColors.primary,
         backgroundColor: UIColors.secondary,
         borderColor: UIColors.secondary,
       );
}
