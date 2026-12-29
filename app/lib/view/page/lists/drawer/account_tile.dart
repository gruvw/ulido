// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:go_router/go_router.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/model/data/account.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/icons/ui_icons.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";
import "package:ulido/view/navigation/routes.dart";
import "package:ulido/view/page/lists/drawer/tile_button.dart";

class AccountTile extends StatelessWidget {
  final Account account;
  final bool isActive;

  const AccountTile({
    super.key,
    required this.account,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    final contentColor = isActive ? UIColors.secondary : UIColors.primary;

    final display = Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          account.name,
          style: UITexts.normal.apply(
            color: contentColor,
          ),
        ),
        if (!account.isOffline)
          Text(
            account.server,
            style: UITexts.normal.apply(
              color: isActive ? UIColors.secondary : UIColors.hintText,
            ),
          )
        else
          Icon(
            UIIcons.offline,
            color: contentColor,
          ),
      ],
    );

    final onPressed = !isActive ? () => context.go(AppRoutes.lists.location(account.id)) : null;

    return Container(
      color: isActive ? UIColors.primary : UIColors.background,
      child: Column(
        children: [
          TileButton(
            padding: const EdgeInsets.symmetric(
              vertical: DrawerLayout.accountTileVerticalPadding,
              horizontal: DrawerLayout.accountTileHorizontalPadding,
            ),
            onPressed: onPressed,
            content: Expanded(
              child: display,
            ),
          ),
          const Divider(
            color: UIColors.primary,
            height: DrawerLayout.tileDividerWidth,
            thickness: DrawerLayout.tileDividerWidth,
          ),
        ],
      ),
    );
  }
}
