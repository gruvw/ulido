import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/l10n/gen-l10n/ulido_localizations.dart";
import "package:ulido/i18n/utils/context_locale.dart";
import "package:ulido/logic/action/item_actions.dart";
import "package:ulido/logic/action/list_actions.dart";
import "package:ulido/logic/validation.dart";
import "package:ulido/model/data/collection_type.dart";
import "package:ulido/model/data/item.dart";
import "package:ulido/model/data/orderings.dart";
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
import "package:ulido/view/component/dialog/ordering/list_ordering_dialog.dart";
import "package:ulido/view/component/dialog/text_dialog.dart";
import "package:ulido/view/component/feedback/empty.dart";
import "package:ulido/view/component/structure/menu_element.dart";
import "package:ulido/view/navigation/routes.dart";
import "package:ulido/view/page/collection/dialog/change_collection_type.dart";
import "package:ulido/view/page/collection/dialog/delete_collection.dart";
import "package:ulido/view/page/collection/dialog/edit_item_text.dart";
import "package:ulido/view/page/collection/dialog/edit_list_title.dart";
import "package:ulido/view/page/collection/item_text.dart";
import "package:ulido/view/page/collection/list_title.dart";
import "package:ulido/view/page/loading_page.dart";

enum CollectionMenuType { list, item, both }

enum CollectionPopupMenu {
  // List wide options
  orderBy(CollectionMenuType.both),
  stackDone(CollectionMenuType.both),

  collectionType(CollectionMenuType.both),

  editList(CollectionMenuType.list),
  deleteList(CollectionMenuType.list),

  editItem(CollectionMenuType.item),
  deleteItem(CollectionMenuType.item);

  final CollectionMenuType type;

  const CollectionPopupMenu(this.type);

  String label(AppLocalizations l10n) => switch (this) {
    orderBy => l10n.menuOrderBy,
    stackDone => l10n.menuStackDone,
    collectionType => l10n.menuCollectionType,
    editList => l10n.menuEditTitle,
    deleteList => l10n.menuDeleteList,
    editItem => l10n.menuEditText,
    deleteItem => l10n.menuDeleteItem,
  };
}

/// Displays the content of a top-level list or of an item.
class CollectionPage extends ConsumerWidget {
  final String accountId;
  final String listId;

  /// The displayed list (same as [listId]) or item.
  final String collectionId;

  const CollectionPage({
    super.key,
    required this.accountId,
    required this.listId,
    required this.collectionId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    final actions = ref.watch(actionsProvider);

    final isList = collectionId == listId;
    final listKey = (accountId: accountId, listId: listId);

    final listProperties = ref.watch(listPropertiesProvider(listKey)).value;
    final list = ref.watch(itemProvider(listId)).value;
    final collection = ref.watch(itemProvider(collectionId)).value;
    final items = ref.watch(
      sortedChildrenProvider((listKey: listKey, parentId: collectionId)),
    );
    final itemsCustomOrder = ref.watch(childrenProvider(collectionId)).value;
    final nonEmptyItemIds = ref.watch(nonEmptyItemIdsProvider).value;

    // Display loading screen while loading, or while the page of a deleted collection is closing
    if (listProperties == null ||
        list == null ||
        collection == null ||
        items == null ||
        itemsCustomOrder == null ||
        nonEmptyItemIds == null) {
      return const LoadingPage();
    }

    void toggleDone(Item item) =>
        actions.run(SetItemDone(itemId: item.id, isDone: !item.isDone));

    void menuCallback(CollectionPopupMenu menu) => switch (menu) {
      CollectionPopupMenu.collectionType => ChangeCollectionTypeDialog.show(
        context,
        collectionId,
      ),
      CollectionPopupMenu.orderBy => showModalBottomSheet(
        context: context,
        builder: (context) => ListOrderingDialog(listKey: listKey),
      ),
      CollectionPopupMenu.stackDone => actions.run(
        SetStackDone(
          accountId: accountId,
          listId: listId,
          shouldStackDone: !listProperties.shouldStackDone,
        ),
      ),
      CollectionPopupMenu.editList => EditListTitleDialog.show(context, listId),
      CollectionPopupMenu.editItem => EditItemTextDialog.show(
        context,
        collectionId,
      ),
      CollectionPopupMenu.deleteList ||
      CollectionPopupMenu.deleteItem => DeleteCollectionDialog.deleteCollection(
        context,
        ref,
        collection,
        isEmpty: items.isEmpty,
      ),
    };

    final menu = CollectionPopupMenu.values
        .where(
          (m) => isList
              ? m.type != CollectionMenuType.item
              : m.type != CollectionMenuType.list,
        )
        .where(
          (m) =>
              m != CollectionPopupMenu.stackDone ||
              listProperties.itemsOrdering != ItemsOrdering.done,
        )
        .map((CollectionPopupMenu menu) {
          return PopupMenuItem(
            value: menu,
            child: MenuElement(
              text: menu.label(l10n),
              color: switch (menu) {
                CollectionPopupMenu.deleteList ||
                CollectionPopupMenu.deleteItem => UIColors.danger,
                _ => null,
              },
              icon: switch (menu) {
                CollectionPopupMenu.orderBy => UIIcons.order,
                CollectionPopupMenu.stackDone =>
                  listProperties.shouldStackDone
                      ? UIIcons.checkedBox
                      : UIIcons.uncheckedBox,
                CollectionPopupMenu.collectionType => collection.type.icon,
                CollectionPopupMenu.editList ||
                CollectionPopupMenu.editItem => UIIcons.edit,
                CollectionPopupMenu.deleteList ||
                CollectionPopupMenu.deleteItem => UIIcons.delete,
              },
            ),
          );
        })
        .toList();

    final uncheckedNb = items.where((i) => !i.isDone).length;
    // When using done ordering, done items stack at the top
    final dividerIndex = listProperties.itemsOrdering == ItemsOrdering.done
        ? items.length - uncheckedNb
        : uncheckedNb;
    final isCheckCollection = collection.type == CollectionType.check;

    final listsView = CollectionView(
      length: items.length,
      builder: (context, index) {
        final item = items[index];

        return CollectionEntry(
          key: ValueKey(item.id),
          index: index,
          groupTag: collectionId,
          isFat: nonEmptyItemIds.contains(item.id),
          leading: _iconFor(collection.type, item, itemsCustomOrder),
          reorderEnabled: listProperties.itemsOrdering == ItemsOrdering.custom,
          fatDividier:
              listProperties.stackDone &&
              isCheckCollection &&
              dividerIndex != 0 &&
              dividerIndex != items.length &&
              index == dividerIndex - 1,
          onDelete: () => DeleteCollectionDialog.deleteCollection(
            context,
            ref,
            item,
            isEmpty: !nonEmptyItemIds.contains(item.id),
          ),
          onClick: () => context.go(
            AppRoutes.item.location(accountId, listId, item.id),
          ),
          leadingOnClick: !isCheckCollection ? null : () => toggleDone(item),
          content: item.content,
        );
      },
    );

    final emptyView = Center(
      child: Text(l10n.emptyItems, style: UITexts.normal),
    );

    return Scaffold(
      backgroundColor: UIColors.background,
      floatingActionButton: AddButton(
        onPressed: () => showDialog(
          useRootNavigator: false,
          barrierDismissible: false,
          barrierColor: UIColors.dimmed,
          context: context,
          builder: (_) => TextDialog(
            title: l10n.newItemText,
            submitText: l10n.createButton,
            wrap: true,
            capitalization: TextCapitalization.sentences,
            placeholder: l10n.placeholderItemText,
            validation: validItemText(l10n),
            onSubmit: alwaysValid(
              (text) => actions.run(
                CreateItem(parentId: collectionId, content: text),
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
            IconButton(
              // the list is the first page of its navigator
              onPressed: () => isList ? context.pop() : Navigator.pop(context),
              icon: const Icon(
                UIIcons.back,
                color: UIColors.secondary,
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
      body: Column(
        children: [
          _divider,
          ListTitle(
            title: list.content,
            onTap: () => EditListTitleDialog.show(context, listId),
          ),
          if (!isList) _divider,
          if (!isList)
            _CollectionItemText(
              item: collection,
              onClick: () => EditItemTextDialog.show(context, collectionId),
              onToggleDone: () => toggleDone(collection),
            ),
          Expanded(child: items.isNotEmpty ? listsView : emptyView),
        ],
      ),
    );
  }

  static const _divider = Divider(
    color: UIColors.secondary,
    height: CollectionLayout.titleSectionDividerWidth,
    thickness: CollectionLayout.titleSectionDividerWidth,
  );
}

/// The text of the displayed item, as it appears in its parent.
class _CollectionItemText extends ConsumerWidget {
  final Item item;
  final VoidCallback onClick;
  final VoidCallback onToggleDone;

  const _CollectionItemText({
    required this.item,
    required this.onClick,
    required this.onToggleDone,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final parentId = item.parentId!;
    final parentType = ref.watch(itemProvider(parentId)).value?.type;
    final siblings = ref.watch(childrenProvider(parentId)).value;

    return ItemText(
      onClick: onClick,
      leadingOnClick: parentType == CollectionType.check ? onToggleDone : null,
      leading: parentType == null || siblings == null
          ? const Empty()
          : _iconFor(parentType, item, siblings, reversed: true),
      text: item.content,
    );
  }
}

Widget _iconFor(
  CollectionType parentType,
  Item item,
  List<Item> siblingsCustomOrder, {
  bool reversed = false,
}) {
  final color = reversed ? UIColors.secondary : UIColors.primary;

  return switch (parentType) {
    CollectionType.check => Icon(
      item.isDone ? UIIcons.checkedBox : UIIcons.uncheckedBox,
      color: color,
    ),
    CollectionType.unordered => Icon(
      UIIcons.bullet,
      color: color,
    ),
    CollectionType.ordered => Text(
      "${siblingsCustomOrder.indexWhere((i) => i.id == item.id) + 1}.",
      style: UITexts.normal.copyWith(color: color),
    ),
  };
}
