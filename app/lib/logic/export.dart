// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "dart:convert";
import "dart:typed_data";

import "package:collection/collection.dart";
import "package:ulido/logic/ordering.dart";
import "package:ulido/model/data/item.dart";
import "package:ulido/model/data/list_properties.dart";
import "package:ulido/state/persistence/database/core/database.dart";
import "package:ulido/static/fields.dart";
import "package:ulido/static/values.dart";

Future<Uint8List> exportAccount(Database db, String accountId) async {
  final (lists, descendants) = await db.transaction(
    () async => (
      await db.queries.lists(accountId).get(),
      await db.queries.getDescendants(accountId),
    ),
  );
  final childrenOf = descendants.groupListsBy((item) => item.parentId);

  final data = {
    ExportFields.version: CoreValues.exportVersion,
    ExportFields.lists: [
      for (final list in lists.sortedBy((l) => l.properties.lexoRank))
        _exportList(list, childrenOf),
    ],
  };

  return utf8.encode(jsonEncode(data));
}

Map<String, dynamic> _exportList(
  ListEntry list,
  Map<String?, List<Item>> childrenOf,
) {
  final (:item, :properties) = list;

  return {
    ListFields.title: item.content,
    ListFields.typeIndex: item.type.index,
    ListFields.orderIndex: properties.itemsOrdering.index,
    ListFields.shouldReverseOrder: properties.shouldReverseOrder,
    ListFields.shouldStackDone: properties.shouldStackDone,
    ListFields.positon: properties.lexoRank,
    CollectionFields.creationTime: item.creationTime.millisecondsSinceEpoch,
    CollectionFields.editionTime: item.editionTime.millisecondsSinceEpoch,
    ListFields.items: _exportChildren(item, properties, childrenOf),
  };
}

List<Map<String, dynamic>> _exportChildren(
  Item parent,
  ListProperties properties,
  Map<String?, List<Item>> childrenOf,
) {
  final children = childrenOf[parent.id] ?? const <Item>[];

  return [
    for (final item in children.sorted(itemsOrdering(properties, parent.type)))
      {
        ItemFields.text: item.content,
        ItemFields.isDone: item.isDone,
        ItemFields.position: item.lexoRank,
        CollectionFields.creationTime: item.creationTime.millisecondsSinceEpoch,
        CollectionFields.editionTime: item.editionTime.millisecondsSinceEpoch,
        ItemFields.doneTime: item.doneTime.millisecondsSinceEpoch,
        ItemFields.subitems: _exportChildren(item, properties, childrenOf),
      },
  ];
}
