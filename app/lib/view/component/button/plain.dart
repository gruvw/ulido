// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/ui_colors.dart";

class PlainButton extends StatelessWidget {
  final Widget child;
  final Widget? leading;
  final bool enabled;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color borderColor;
  final double horizontalPadding;

  const PlainButton({
    super.key,
    required this.child,
    required this.foregroundColor,
    required this.backgroundColor,
    required this.borderColor,
    this.leading,
    this.enabled = true,
    this.horizontalPadding = ButtonLayout.horizontalPadding,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      // Flutter shows a button without callback as disabled
      onPressed: enabled ? (onPressed ?? () {}) : null,
      style: OutlinedButton.styleFrom(
        foregroundColor: foregroundColor, // used for splash color
        padding: EdgeInsets.symmetric(
          vertical: ButtonLayout.verticalPadding,
          horizontal: horizontalPadding,
        ),
        backgroundColor: backgroundColor,
        disabledForegroundColor: foregroundColor.withValues(
          alpha: UIColors.disabledOpacity,
        ),
        disabledBackgroundColor: backgroundColor.withValues(
          alpha: UIColors.disabledOpacity,
        ),
        side: BorderSide(
          width: ButtonLayout.borderWidth,
          style: borderColor == backgroundColor ? BorderStyle.none : BorderStyle.solid,
          color: enabled ? borderColor : borderColor.withValues(alpha: UIColors.disabledOpacity),
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(
            Radius.circular(ButtonLayout.borderRadius),
          ),
        ),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null)
            Padding(
              padding: const EdgeInsets.only(
                right: ButtonLayout.leadingSpacing,
              ),
              child: leading!,
            ),
          Flexible(child: child),
        ],
      ),
    );
  }
}
