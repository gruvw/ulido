// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/utils/context_locale.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";
import "package:ulido/view/component/dialog/confirmation_dialog.dart";
import "package:ulido/view/component/structure/markdown_text.dart";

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

class NotSavedDialog extends StatelessWidget {
  static void show(BuildContext context) {
    showDialog(
      barrierDismissible: false,
      barrierColor: UIColors.dimmed,
      context: context,
      builder: (_) => const NotSavedDialog(),
    );
  }

  const NotSavedDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ConfirmationDialog(
      title: l10n.notSavedTitle,
      confirmedText: l10n.notSavedConfirm,
      danger: true,
      body: MarkdownText(
        l10n.notSavedMessage,
        style: UITexts.normal,
      ),
    );
  }
}

class WelcomeDialog extends StatelessWidget {
  static Future<void> show(BuildContext context) => showDialog(
    barrierDismissible: false,
    barrierColor: UIColors.dimmed,
    context: context,
    builder: (_) => const WelcomeDialog(),
  );

  const WelcomeDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ConfirmationDialog(
      title: l10n.createAccountTitle,
      confirmedText: l10n.createAccountConfirm,
      body: Text(
        l10n.createAccountMessage,
        style: UITexts.normal,
      ),
    );
  }
}

class DevVersionDialog extends StatelessWidget {
  static void show(BuildContext context) {
    showDialog(
      barrierDismissible: false,
      barrierColor: UIColors.dimmed,
      context: context,
      builder: (_) => const DevVersionDialog(),
    );
  }

  const DevVersionDialog({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    return ConfirmationDialog(
      title: l10n.devVersionTitle,
      confirmedText: l10n.devVersionConfirm,
      danger: true,
      body: MarkdownText(
        l10n.devVersionMessage,
        style: UITexts.normal,
      ),
    );
  }
}
