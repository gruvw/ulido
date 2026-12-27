import "package:collection/collection.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:ulido/logic/action/action_service.dart";
import "package:ulido/logic/ordering.dart";
import "package:ulido/model/data/item.dart";
import "package:ulido/model/data/list_properties.dart";
import "package:ulido/state/persistence/providers.dart";

final actionsProvider = Provider<ActionService>(
  (ref) => ActionService(ref.watch(dbProvider)),
);

/// The lists of an account in the order chosen by the account.
/// `null` while loading or if the account does not exist.
final sortedListsProvider = Provider.autoDispose
    .family<List<ListEntry>?, String>((ref, accountId) {
      final account = ref.watch(accountProvider(accountId)).value;
      final lists = ref.watch(listsProvider(accountId)).value;

      if (account == null || lists == null) return null;

      return lists.sorted(listsOrdering(account));
    });

/// The children of an item in the order chosen for the list it belongs to.
/// `null` while loading or if the item does not exist.
final sortedChildrenProvider = Provider.autoDispose
    .family<List<Item>?, ({ListKey listKey, String parentId})>((ref, key) {
      final properties = ref.watch(listPropertiesProvider(key.listKey)).value;
      final parent = ref.watch(itemProvider(key.parentId)).value;
      final children = ref.watch(childrenProvider(key.parentId)).value;

      if (properties == null || parent == null || children == null) return null;

      return children.sorted(itemsOrdering(properties, parent.type));
    });
