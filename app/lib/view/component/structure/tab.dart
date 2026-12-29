// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";

class IconTab extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool isActive;

  const IconTab({
    super.key,
    required this.text,
    required this.isActive,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final color = isActive ? UIColors.secondary : UIColors.notSelected;

    return Tab(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color),
          const SizedBox(width: TabLayout.iconHorizontalSpacing),
          Text(text, style: UITexts.normal.copyWith(color: color)),
        ],
      ),
    );
  }
}
