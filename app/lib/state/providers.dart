// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:collection/collection.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:package_info_plus/package_info_plus.dart";
import "package:ulido/logic/action/action_service.dart";
import "package:ulido/logic/ordering.dart";
import "package:ulido/model/data/item.dart";
import "package:ulido/model/data/list_properties.dart";
import "package:ulido/state/persistence/providers.dart";

final packageInfoProvider = FutureProvider<PackageInfo>((ref) => PackageInfo.fromPlatform());

/// To only show it once each time the application is opened.
final devVersionMessageShownProvider = NotifierProvider<DevVersionMessageShown, bool>(
  DevVersionMessageShown.new,
);

class DevVersionMessageShown extends Notifier<bool> {
  @override
  bool build() => false;

  void set() => state = true;
}

final actionsProvider = Provider<ActionService>(
  (ref) => ActionService(ref.watch(dbProvider)),
);

/// `null` while loading, or if the account does not exist.
final sortedListsProvider = Provider.autoDispose.family<List<ListEntry>?, String>((ref, accountId) {
  final account = ref.watch(accountProvider(accountId)).value;
  final lists = ref.watch(listsProvider(accountId)).value;

  if (account == null || lists == null) return null;

  return lists.sorted(listsOrdering(account));
});

/// `null` while loading, or if the item does not exist.
final sortedChildrenProvider = Provider.autoDispose
    .family<List<Item>?, ({ListKey listKey, String parentId})>((ref, key) {
      final properties = ref.watch(listPropertiesProvider(key.listKey)).value;
      final parent = ref.watch(itemProvider(key.parentId)).value;
      final children = ref.watch(childrenProvider(key.parentId)).value;

      if (properties == null || parent == null || children == null) return null;

      return children.sorted(itemsOrdering(properties, parent.type));
    });
