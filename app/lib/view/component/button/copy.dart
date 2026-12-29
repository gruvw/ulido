// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "dart:async";

import "package:flutter/services.dart";
import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/utils/context_locale.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/icons/ui_icons.dart";
import "package:ulido/static/styles/ui_text.dart";
import "package:ulido/view/component/button/outlined.dart";

class CopyButton extends HookWidget {
  static const _copiedDuration = Duration(seconds: 2);

  final String text;

  const CopyButton({
    super.key,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final isCopied = useState(false);
    final timer = useRef<Timer?>(null);
    useEffect(
      () =>
          () => timer.value?.cancel(),
      const [],
    );

    return OutlinedButtonPrimary(
      onPressed: () async {
        await Clipboard.setData(ClipboardData(text: text));
        if (!context.mounted) return;

        isCopied.value = true;
        timer.value?.cancel();
        timer.value = Timer(_copiedDuration, () => isCopied.value = false);
      },
      // has the size of the largest one, so that the button keeps the same size
      child: IndexedStack(
        alignment: Alignment.center,
        index: isCopied.value ? 1 : 0,
        children: [
          _Label(icon: UIIcons.copy, text: l10n.copyButton),
          _Label(icon: UIIcons.copied, text: l10n.copiedButton),
        ],
      ),
    );
  }
}

class _Label extends StatelessWidget {
  final IconData icon;
  final String text;

  const _Label({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon),
        const SizedBox(width: ButtonLayout.leadingSpacing),
        Flexible(child: Text(text, style: UITexts.normal)),
      ],
    );
  }
}
