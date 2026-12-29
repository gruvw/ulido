// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/view/component/button/plain.dart";

class PlainOutlinedButton extends PlainButton {
  const PlainOutlinedButton({
    super.key,
    required super.child,
    required super.foregroundColor,
    required super.backgroundColor,
    required super.borderColor,
    super.onPressed,
    super.leading,
    super.enabled,
  }) : super(
         horizontalPadding: ButtonLayout.outlinedHorizontalPadding,
       );
}

class OutlinedButtonPrimary extends PlainOutlinedButton {
  const OutlinedButtonPrimary({
    super.key,
    required super.child,
    super.onPressed,
    super.leading,
    super.enabled,
  }) : super(
         foregroundColor: UIColors.primary,
         backgroundColor: UIColors.background,
         borderColor: UIColors.primary,
       );
}

class OutlinedButtonSecondary extends PlainOutlinedButton {
  const OutlinedButtonSecondary({
    super.key,
    required super.child,
    super.onPressed,
    super.leading,
    super.enabled,
  }) : super(
         foregroundColor: UIColors.secondary,
         backgroundColor: UIColors.primary,
         borderColor: UIColors.secondary,
       );
}
