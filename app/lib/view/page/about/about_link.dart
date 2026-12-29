// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";
import "package:ulido/view/component/button/tile.dart";

class AboutLink extends StatelessWidget {
  final IconData icon;
  final String text;
  final VoidCallback onPressed;

  const AboutLink({
    super.key,
    required this.icon,
    required this.text,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const Divider(
          color: UIColors.primary,
          height: DrawerLayout.tileDividerWidth,
          thickness: DrawerLayout.tileDividerWidth,
        ),
        TileButton(
          padding: const EdgeInsets.symmetric(
            vertical: DrawerLayout.tileVerticalPadding,
            horizontal: DrawerLayout.tileHorizontalPadding,
          ),
          leading: Icon(icon, color: UIColors.primary),
          content: Text(text, style: UITexts.normal),
          onPressed: onPressed,
        ),
      ],
    );
  }
}
