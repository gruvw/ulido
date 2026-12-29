// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/icons/ui_icons.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";

class OrderingButton extends StatelessWidget {
  final String label;
  final bool selected;
  final bool reversed;
  final VoidCallback onPressed;

  const OrderingButton({
    super.key,
    required this.label,
    required this.selected,
    required this.reversed,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final foregroundColor = selected ? UIColors.secondary : UIColors.primary;
    final backgroundColor = selected ? UIColors.primary : UIColors.secondary;

    final content = Row(
      mainAxisSize: MainAxisSize.max,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: UITexts.title.apply(color: foregroundColor),
        ),
        if (selected)
          Icon(
            reversed ? UIIcons.descending : UIIcons.ascending,
            color: foregroundColor,
          ),
      ],
    );

    return InkWell(
      onTap: onPressed,
      child: Container(
        color: backgroundColor,
        child: Column(
          children: [
            const Divider(
              height: DialogLayout.orderingDividerWidth,
              thickness: DialogLayout.orderingDividerWidth,
              color: UIColors.primary,
            ),
            Padding(
              padding: const EdgeInsets.symmetric(
                vertical: DialogLayout.orderingVerticalPadding,
                horizontal: DialogLayout.orderingHorizontalPadding,
              ),
              child: content,
            ),
          ],
        ),
      ),
    );
  }
}
