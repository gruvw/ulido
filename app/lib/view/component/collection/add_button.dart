// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/icons/ui_icons.dart";
import "package:ulido/static/styles/ui_colors.dart";

class AddButton extends StatelessWidget {
  final VoidCallback? onPressed;

  const AddButton({
    super.key,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return FloatingActionButton(
      backgroundColor: UIColors.primary,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(
          Radius.circular(UILayout.floatingActionButtonRadius),
        ),
      ),
      onPressed: () => onPressed?.call(),
      child: const Icon(
        UIIcons.add,
        size: UILayout.floatingActionButtonSize,
        color: UIColors.secondary,
      ),
    );
  }
}
