// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/utils/context_locale.dart";
import "package:ulido/logic/action/item_actions.dart";
import "package:ulido/model/data/item.dart";
import "package:ulido/state/providers.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/view/component/dialog/deletion_dialog.dart";

class DeleteCollectionDialog extends ConsumerWidget {
  static void deleteCollection(
    BuildContext context,
    WidgetRef ref,
    Item collection, {
    required bool isEmpty,
  }) {
    if (isEmpty) {
      ref.read(actionsProvider).run(DeleteItem(itemId: collection.id));
      return;
    }

    showDialog(
      useRootNavigator: false, // closed with the page
      barrierColor: UIColors.dimmed,
      context: context,
      builder: (_) => DeleteCollectionDialog(collection: collection),
    );
  }

  final Item collection;

  const DeleteCollectionDialog({
    super.key,
    required this.collection,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    return DeletionDialog(
      title: l10n.deleteCollectionTitle,
      content: l10n.deleteCollectionContent,
      target: collection.content,
      onDelete: () {
        ref.read(actionsProvider).run(DeleteItem(itemId: collection.id));
        return true;
      },
    );
  }
}
