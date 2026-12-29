// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/static/styles/icons/ui_icons.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";
import "package:ulido/static/values.dart";
import "package:ulido/view/component/button/outlined.dart";

class ServerSelector extends StatelessWidget {
  final VoidCallback? onPressed;

  const ServerSelector({
    super.key,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButtonPrimary(
      leading: const Icon(
        UIIcons.server,
        color: UIColors.primary,
      ),
      onPressed: onPressed,
      child: Text(
        CoreValues.onlineServerDefault,
        style: UITexts.normal.apply(color: UIColors.primary),
      ),
    );
  }
}
