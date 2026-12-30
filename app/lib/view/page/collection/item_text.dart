// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/view/component/collection/collection_entry.dart";

class ItemText extends StatelessWidget {
  final Widget leading;
  final String text;
  final VoidCallback? onClick;
  final VoidCallback? leadingOnClick;

  const ItemText({
    super.key,
    this.onClick,
    this.leadingOnClick,
    required this.leading,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: UIColors.primary,
      padding: const EdgeInsets.symmetric(
        vertical: CollectionLayout.itemTextVerticalPadding,
      ),
      child: CollectionEntry(
        index: 0,
        reorderEnabled: false,
        divider: false,
        slidable: false,
        reversed: true,
        wrap: true,
        content: text,
        leading: leading,
        onClick: onClick,
        leadingOnClick: leadingOnClick,
      ),
    );
  }
}
