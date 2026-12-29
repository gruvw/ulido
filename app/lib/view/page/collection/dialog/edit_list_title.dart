// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/utils/context_locale.dart";
import "package:ulido/logic/action/item_actions.dart";
import "package:ulido/logic/validation.dart";
import "package:ulido/state/persistence/providers.dart";
import "package:ulido/state/providers.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/view/component/dialog/text_dialog.dart";
import "package:ulido/view/component/feedback/empty.dart";

class EditListTitleDialog extends ConsumerWidget {
  static void show(BuildContext context, String listId) {
    showDialog(
      useRootNavigator: false, // closed with the page
      barrierDismissible: false,
      barrierColor: UIColors.dimmed,
      context: context,
      builder: (_) => EditListTitleDialog(listId: listId),
    );
  }

  final String listId;

  const EditListTitleDialog({
    super.key,
    required this.listId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    final list = ref.watch(itemProvider(listId)).value;

    if (list == null) return const Empty();

    return TextDialog(
      title: l10n.editTitleTitle,
      submitText: l10n.editButton,
      capitalization: TextCapitalization.sentences,
      placeholder: l10n.placeholderListTitle,
      initialValue: list.content,
      validation: validListTitle(l10n),
      onSubmit: alwaysValid(
        (newTitle) =>
            ref.read(actionsProvider).run(EditItemContent(itemId: listId, content: newTitle)),
      ),
    );
  }
}
