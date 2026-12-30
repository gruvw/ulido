// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/utils/context_locale.dart";
import "package:ulido/static/styles/ui_text.dart";
import "package:ulido/view/component/dialog/cancel_dialog.dart";
import "package:ulido/view/component/dialog/plain_dialog.dart";

class DeletionDialog extends StatelessWidget {
  final String title;
  final String content;
  final String? target;
  final ModalCallback? onDelete;

  const DeletionDialog({
    super.key,
    this.onDelete,
    this.target,
    required this.title,
    required this.content,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return CancelDialog(
      title: title,
      confirmedText: l10n.deleteButton,
      danger: true,
      body: Column(
        children: [
          Text(content, style: UITexts.normal),
          if (target != null)
            Text(
              target!,
              textAlign: TextAlign.center,
              style: UITexts.normalBold,
            ),
        ],
      ),
      onConfirm: onDelete,
    );
  }
}
