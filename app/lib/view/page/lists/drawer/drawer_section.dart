// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";

class DrawerSection extends StatelessWidget {
  final String title;
  final bool compact;

  const DrawerSection({
    super.key,
    this.compact = false,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.symmetric(
            vertical: DrawerLayout.titleVerticalPadding,
          ),
          color: UIColors.primary,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                title,
                style: (compact ? UITexts.normal : UITexts.title).apply(
                  color: UIColors.secondary,
                ),
              ),
            ],
          ),
        ),
        const Divider(
          color: UIColors.background,
          height: DrawerLayout.titleDividerWidth,
          thickness: DrawerLayout.titleDividerWidth,
        ),
      ],
    );
  }
}
