// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/utils/context_locale.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";
import "package:ulido/view/component/button/solid.dart";
import "package:ulido/view/component/dialog/plain_dialog.dart";

class ConfirmationDialog extends StatelessWidget {
  final String title;
  final Widget body;
  final ModalCallback? onPressed;
  final String? confirmedText;

  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.body,
    this.onPressed,
    this.confirmedText,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return PlainDialog(
      title: title,
      body: body,
      actions: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          SolidButtonPrimary(
            onPressed: modalOnPressed(context, onPressed),
            child: Text(
              confirmedText ?? l10n.confirmButton,
              style: UITexts.normal.apply(color: UIColors.secondary),
            ),
          ),
        ],
      ),
    );
  }
}
