// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/view/component/dialog/confirm_button.dart";
import "package:ulido/view/component/dialog/plain_dialog.dart";

class ConfirmationDialog extends StatelessWidget {
  final String title;
  final Widget body;
  final bool danger;
  final ModalCallback? onPressed;
  final String? confirmedText;

  const ConfirmationDialog({
    super.key,
    required this.title,
    required this.body,
    this.danger = false,
    this.onPressed,
    this.confirmedText,
  });

  @override
  Widget build(BuildContext context) {
    return PlainDialog(
      title: title,
      body: body,
      actions: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          ConfirmButton(
            text: confirmedText,
            danger: danger,
            onPressed: modalOnPressed(context, onPressed),
          ),
        ],
      ),
    );
  }
}
