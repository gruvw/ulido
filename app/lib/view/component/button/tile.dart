// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/ui_colors.dart";

class TileButton extends StatelessWidget {
  final Widget? leading;
  final Widget? content;
  final Widget? trailing;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onPressed;

  const TileButton({
    super.key,
    this.leading,
    this.content,
    this.trailing,
    this.padding,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: UIColors.primary,
        padding: padding,
        shape: const RoundedRectangleBorder(),
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Row(
        children: [
          if (leading != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                leading!,
                const SizedBox(width: DrawerLayout.tileButtonSpacing),
              ],
            ),
          if (content != null) Expanded(child: content!),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}
