// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/utils/context_locale.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";
import "package:ulido/view/component/button/plain.dart";

class ConfirmButton extends StatelessWidget {
  final String? text;
  final bool danger;
  final bool enabled;
  final VoidCallback? onPressed;

  const ConfirmButton({
    super.key,
    required this.text,
    required this.danger,
    this.enabled = true,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final color = danger ? UIColors.danger : UIColors.primary;

    return PlainButton(
      onPressed: onPressed,
      enabled: enabled,
      foregroundColor: UIColors.secondary,
      backgroundColor: color,
      borderColor: color,
      child: Text(
        text ?? context.l10n.confirmButton,
        style: UITexts.normal.apply(color: UIColors.secondary),
      ),
    );
  }
}
