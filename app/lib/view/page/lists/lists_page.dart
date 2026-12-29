// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/l10n/gen-l10n/ulido_localizations.dart";
import "package:ulido/i18n/utils/context_locale.dart";
import "package:ulido/logic/action/list_actions.dart";
import "package:ulido/logic/validation.dart";
import "package:ulido/model/data/orderings.dart";
import "package:ulido/state/persistence/kvs/providers.dart";
import "package:ulido/state/persistence/providers.dart";
import "package:ulido/state/providers.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/icons/ui_icons.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";
import "package:ulido/view/component/collection/add_button.dart";
import "package:ulido/view/component/collection/collection_entry.dart";
import "package:ulido/view/component/collection/collection_view.dart";
import "package:ulido/view/component/collection/search_button.dart";
import "package:ulido/view/component/dialog/collection_type_dialog.dart";
import "package:ulido/view/component/dialog/confirmation_dialog.dart";
import "package:ulido/view/component/dialog/ordering/lists_ordering_dialog.dart";
import "package:ulido/view/component/dialog/text_dialog.dart";
import "package:ulido/view/component/structure/menu_element.dart";
import "package:ulido/view/navigation/routes.dart";
import "package:ulido/view/page/collection/dialog/change_collection_type.dart";
import "package:ulido/view/page/collection/dialog/delete_collection.dart";
import "package:ulido/view/page/lists/drawer/accounts_drawer.dart";
import "package:ulido/view/page/loading_page.dart";

enum ListsPopupMenu {
  orderBy,
  defaultListType;

  String label(AppLocalizations l10n) => switch (this) {
    orderBy => l10n.menuOrderBy,
    defaultListType => l10n.menuDefaultListType,
  };
}

class ListsPage extends HookConsumerWidget {
  // static, to only show it once each time the application is opened
  // TODO move to a global provider
  static bool _testingMessageShown = false;

  final String accountId;

  const ListsPage({
    super.key,
    required this.accountId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    final actions = ref.watch(actionsProvider);

    final defaultListType = ref.watch(kvsDefaultListTypeProvider).value;
    final account = ref.watch(accountProvider(accountId)).value;
    final lists = ref.watch(sortedListsProvider(accountId));
    final nonEmptyItemIds = ref.watch(nonEmptyItemIdsProvider).value;

    // the application opens on the last viewed account
    useEffect(() {
      ref.read(kvsSelectedAccountIdProvider.notifier).set(accountId);
      return null;
    }, [accountId]);

    // still loading, or deleted and the page is closing
    if (defaultListType == null || account == null || lists == null || nonEmptyItemIds == null) {
      return const LoadingPage();
    }

    if (!_testingMessageShown) {
      _testingMessageShown = true;
      Future.delayed(
        Duration.zero,
        () {
          if (!context.mounted) return;

          showDialog(
            barrierDismissible: false,
            barrierColor: UIColors.dimmed,
            context: context,
            builder: (_) => ConfirmationDialog(
              title: l10n.testVersionTitle,
              confirmedText: l10n.testVersionConfirm,
              body: Text(l10n.testVersionContent, style: UITexts.normal),
            ),
          );
        },
      );
    }

    void menuCallback(ListsPopupMenu item) => switch (item) {
      ListsPopupMenu.orderBy => showModalBottomSheet(
        context: context,
        builder: (context) => ListsOrderingDialog(accountId: accountId),
      ),
      ListsPopupMenu.defaultListType => showDialog(
        barrierColor: UIColors.dimmed,
        context: context,
        builder: (context) => CollectionTypeDialog(
          title: l10n.menuDefaultListType,
          initialType: defaultListType,
          onSelected: (newType) => ref.read(kvsDefaultListTypeProvider.notifier).set(newType),
        ),
      ),
    };

    final listsView = CollectionView(
      length: lists.length,
      builder: (context, index) {
        final list = lists[index].item;

        return CollectionEntry(
          key: ValueKey(list.id),
          index: index,
          groupTag: 0,
          reorderEnabled: account.listsOrdering == ListsOrdering.custom,
          leading: Icon(list.type.icon),
          onDelete: () => DeleteCollectionDialog.deleteCollection(
            context,
            ref,
            list,
            isEmpty: !nonEmptyItemIds.contains(list.id),
          ),
          onClick: () => context.go(AppRoutes.list.location(accountId, list.id)),
          leadingOnClick: () => ChangeCollectionTypeDialog.show(context, list.id),
          content: list.content,
        );
      },
    );

    final emptyView = Center(
      child: Text(
        l10n.emptyLists,
        style: UITexts.normal,
      ),
    );

    final menu = ListsPopupMenu.values.map((ListsPopupMenu menu) {
      return PopupMenuItem(
        value: menu,
        child: MenuElement(
          text: menu.label(l10n),
          icon: switch (menu) {
            ListsPopupMenu.orderBy => UIIcons.order,
            ListsPopupMenu.defaultListType => defaultListType.icon,
          },
        ),
      );
    }).toList();

    return Scaffold(
      backgroundColor: UIColors.background,
      drawer: AccountsDrawer(selectedAccountId: accountId),
      floatingActionButton: AddButton(
        onPressed: () => showDialog(
          barrierDismissible: false,
          barrierColor: UIColors.dimmed,
          context: context,
          builder: (_) => TextDialog(
            title: l10n.newListTitle,
            submitText: l10n.createButton,
            capitalization: TextCapitalization.sentences,
            placeholder: l10n.placeholderListTitle,
            validation: validListTitle(l10n),
            onSubmit: alwaysValid(
              (title) => actions.run(
                CreateList(
                  accountId: accountId,
                  title: title,
                  type: defaultListType,
                ),
              ),
            ),
          ),
        ),
      ),
      appBar: AppBar(
        backgroundColor: UIColors.primary,
        leadingWidth: UILayout.appBarLeadingWidth,
        leading: Row(
          children: [
            Builder(
              builder: (context) => IconButton(
                onPressed: () => Scaffold.of(context).openDrawer(),
                icon: const Icon(
                  UIIcons.menu,
                  color: UIColors.secondary,
                ),
              ),
            ),
            const SizedBox(
              width: UILayout.appBarLeadingSpacing,
            ),
            const Icon(
              UIIcons.offline,
              color: UIColors.secondary,
            ),
          ],
        ),
        actions: [
          const SearchButton(),
          PopupMenuButton(
            iconColor: UIColors.secondary,
            onSelected: menuCallback,
            itemBuilder: (BuildContext context) => menu,
          ),
        ],
      ),
      body: lists.isNotEmpty ? listsView : emptyView,
    );
  }
}
