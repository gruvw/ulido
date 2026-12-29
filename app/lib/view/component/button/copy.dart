// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter/services.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/utils/context_locale.dart";
import "package:ulido/static/styles/icons/ui_icons.dart";
import "package:ulido/static/styles/ui_text.dart";
import "package:ulido/view/component/button/outlined.dart";

class CopyButton extends HookWidget {
  final String text;

  const CopyButton({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final isCopied = useState(false);

    return OutlinedButtonPrimary(
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: text));
        if (context.mounted) isCopied.value = true;
      },
      leading: Icon(isCopied.value ? UIIcons.copied : UIIcons.copy),
      child: Text(
        isCopied.value ? l10n.copiedButton : l10n.copyButton,
        style: UITexts.normal,
      ),
    );
  }
}
