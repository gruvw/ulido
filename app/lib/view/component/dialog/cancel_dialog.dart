// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/utils/context_locale.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";
import "package:ulido/view/component/button/outlined.dart";
import "package:ulido/view/component/button/solid.dart";
import "package:ulido/view/component/dialog/plain_dialog.dart";

class CancelDialog extends StatelessWidget {
  final String title;
  final Widget body;
  final bool danger;
  final ModalCallback? onCancel;
  final ModalCallback? onConfirm;
  final String? confirmedText;
  final String? cancelText;
  final bool confirmEnabled;

  const CancelDialog({
    super.key,
    required this.title,
    required this.body,
    this.danger = false,
    bool? confirmEnabled,
    this.onCancel,
    this.onConfirm,
    this.confirmedText,
    this.cancelText,
  }) : confirmEnabled = confirmEnabled ?? true;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return PlainDialog(
      title: title,
      body: body,
      actions: OverflowBar(
        alignment: MainAxisAlignment.spaceBetween,
        spacing: DialogLayout.actionsSpacing,
        overflowSpacing: DialogLayout.actionsSpacing,
        children: [
          OutlinedButtonPrimary(
            onPressed: modalOnPressed(context, onCancel),
            child: Text(cancelText ?? l10n.cancelButton, style: UITexts.normal),
          ),
          if (danger)
            PlainOutlinedButton(
              onPressed: modalOnPressed(context, onConfirm),
              foregroundColor: UIColors.background,
              backgroundColor: UIColors.danger,
              borderColor: UIColors.none,
              child: Text(
                confirmedText ?? l10n.confirmButton,
                style: UITexts.normal.apply(color: UIColors.secondary),
              ),
            )
          else
            SolidButtonPrimary(
              onPressed: modalOnPressed(context, onConfirm),
              enabled: confirmEnabled,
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
