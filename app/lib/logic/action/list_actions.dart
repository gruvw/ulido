// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:drift/drift.dart";
import "package:ulido/logic/action/data_action.dart";
import "package:ulido/logic/id.dart";
import "package:ulido/logic/lexo_rank.dart";
import "package:ulido/model/data/collection_type.dart";
import "package:ulido/model/data/orderings.dart";
import "package:ulido/state/persistence/database/core/database.dart";
import "package:ulido/state/persistence/database/tables/item_table.drift.dart";
import "package:ulido/state/persistence/database/tables/list_properties_table.drift.dart";
import "package:ulido/static/values.dart";

// a top-level list is also an item, see the item actions to edit or delete it

class CreateList extends DataAction {
  final String accountId;
  final String listId;
  final String title;
  final CollectionType type;
  final DateTime time;

  CreateList({
    required this.accountId,
    required this.title,
    required this.type,
  }) : listId = generateId(),
       time = DateTime.now();

  @override
  Future<void> apply(Database db) async {
    if (!await db.queries.accountExists(accountId)) return;

    await db
        .into(db.itemTable)
        .insert(
          ItemTableCompanion.insert(
            id: listId,
            content: title,
            type: type,
            lexoRank: lexoRankAfter(null),
            isDone: DefaultValues.isDone,
            doneTime: time,
            creationTime: time,
            editionTime: time,
          ),
        );

    final lastRank = await db.queries.getLastListRank(accountId);

    await db
        .into(db.listPropertiesTable)
        .insert(
          ListPropertiesTableCompanion.insert(
            accountId: accountId,
            listId: listId,
            lexoRank: lexoRankAfter(lastRank),
            itemsOrdering: DefaultValues.itemsOrdering,
            shouldReverseOrder: DefaultValues.shouldReverse,
            shouldStackDone: DefaultValues.shouldStackDone,
          ),
        );
  }
}

class SetItemsOrdering extends DataAction {
  final String accountId;
  final String listId;
  final ItemsOrdering ordering;
  final bool shouldReverse;

  const SetItemsOrdering({
    required this.accountId,
    required this.listId,
    required this.ordering,
    required this.shouldReverse,
  });

  @override
  Future<void> apply(Database db) {
    return _update(
      db,
      accountId,
      listId,
      ListPropertiesTableCompanion(
        itemsOrdering: Value(ordering),
        shouldReverseOrder: Value(shouldReverse),
      ),
    );
  }
}

class SetStackDone extends DataAction {
  final String accountId;
  final String listId;
  final bool shouldStackDone;

  const SetStackDone({
    required this.accountId,
    required this.listId,
    required this.shouldStackDone,
  });

  @override
  Future<void> apply(Database db) {
    return _update(
      db,
      accountId,
      listId,
      ListPropertiesTableCompanion(shouldStackDone: Value(shouldStackDone)),
    );
  }
}

Future<void> _update(
  Database db,
  String accountId,
  String listId,
  ListPropertiesTableCompanion changes,
) async {
  await (db.update(db.listPropertiesTable)..where(
        (p) => p.accountId.equals(accountId) & p.listId.equals(listId),
      ))
      .write(changes);
}
