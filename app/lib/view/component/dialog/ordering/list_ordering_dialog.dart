// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/utils/context_locale.dart";
import "package:ulido/logic/action/list_actions.dart";
import "package:ulido/model/data/orderings.dart";
import "package:ulido/state/persistence/providers.dart";
import "package:ulido/state/providers.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/view/component/dialog/ordering/ordering_button.dart";
import "package:ulido/view/component/feedback/empty.dart";

class ListOrderingDialog extends ConsumerWidget {
  final ListKey listKey;

  const ListOrderingDialog({
    super.key,
    required this.listKey,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final properties = ref.watch(listPropertiesProvider(listKey)).value;

    if (properties == null) return const Empty();

    final selectedOrdering = properties.itemsOrdering;
    final shouldReverse = properties.shouldReverseOrder;

    final orderings = ItemsOrdering.values.map(
      (o) => OrderingButton(
        label: o.label(context.l10n),
        selected: o == selectedOrdering,
        reversed: shouldReverse,
        onPressed: () => ref
            .read(actionsProvider)
            .run(
              SetItemsOrdering(
                accountId: listKey.accountId,
                listId: listKey.listId,
                ordering: o,
                // selecting the current ordering again changes its direction
                shouldReverse: o == selectedOrdering && !shouldReverse,
              ),
            ),
      ),
    );

    return Container(
      color: UIColors.background,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: orderings.toList(),
      ),
    );
  }
}
