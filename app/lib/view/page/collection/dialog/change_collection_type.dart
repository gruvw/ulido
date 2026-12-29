// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/utils/context_locale.dart";
import "package:ulido/logic/action/item_actions.dart";
import "package:ulido/state/persistence/providers.dart";
import "package:ulido/state/providers.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/view/component/dialog/collection_type_dialog.dart";
import "package:ulido/view/component/feedback/empty.dart";

class ChangeCollectionTypeDialog extends ConsumerWidget {
  static void show(BuildContext context, String itemId) {
    showDialog(
      useRootNavigator: false, // closed with the page
      barrierDismissible: false,
      barrierColor: UIColors.dimmed,
      context: context,
      builder: (_) => ChangeCollectionTypeDialog(itemId: itemId),
    );
  }

  final String itemId;

  const ChangeCollectionTypeDialog({
    super.key,
    required this.itemId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    final item = ref.watch(itemProvider(itemId)).value;

    if (item == null) return const Empty();

    return CollectionTypeDialog(
      title: l10n.collectionTypeTitle,
      initialType: item.type,
      onSelected: (newType) =>
          ref.read(actionsProvider).run(SetItemType(itemId: itemId, type: newType)),
    );
  }
}
