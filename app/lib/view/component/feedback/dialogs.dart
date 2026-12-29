// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/utils/context_locale.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";
import "package:ulido/view/component/dialog/confirmation_dialog.dart";

class NotImplementedDialog extends StatelessWidget {
  static void show(BuildContext context) {
    showDialog(
      barrierColor: UIColors.dimmed,
      context: context,
      builder: (_) => const NotImplementedDialog(),
    );
  }

  const NotImplementedDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ConfirmationDialog(
      title: l10n.notImplementedTitle,
      confirmedText: l10n.notImplementedConfirm,
      body: Text(
        l10n.notImplementedContent,
        style: UITexts.normal,
      ),
    );
  }
}
