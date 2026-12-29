// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";

class ListTitle extends StatelessWidget {
  final String title;
  final VoidCallback? onTap;

  const ListTitle({
    super.key,
    this.onTap,
    required this.title,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        color: UIColors.primary,
        padding: const EdgeInsets.symmetric(
          vertical: CollectionLayout.titleVerticalPadding,
          horizontal: CollectionLayout.titleHorizontalPadding,
        ),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: UITexts.title.copyWith(color: UIColors.secondary),
            ),
          ],
        ),
      ),
    );
  }
}
