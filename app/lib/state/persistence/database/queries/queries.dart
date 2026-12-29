// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:drift/drift.dart";
import "package:ulido/model/data/item.dart";
import "package:ulido/model/data/list_properties.dart";
import "package:ulido/state/persistence/database/core/database.dart";
import "package:ulido/static/fields.dart";

class Queries {
  final Database _db;

  Queries(this._db);

  Future<bool> accountExists(String accountId) async {
    final query = _db.select(_db.accountTable)..where((a) => a.id.equals(accountId));

    return await query.getSingleOrNull() != null;
  }

  Future<String?> getHomeAccountId() async {
    final selected = await (_db.select(
      _db.kvsTable,
    )..where((s) => s.key.equals(KvsFields.selectedAccountId))).getSingleOrNull();

    if (selected != null && await accountExists(selected.value)) {
      return selected.value;
    }

    final query = _db.select(_db.accountTable)
      ..orderBy([(a) => OrderingTerm.asc(a.name)])
      ..limit(1);

    return (await query.getSingleOrNull())?.id;
  }

  Future<Item?> getItem(String itemId) {
    return (_db.select(
      _db.itemTable,
    )..where((i) => i.id.equals(itemId))).getSingleOrNull();
  }

  Future<bool> isListOf({
    required String accountId,
    required String listId,
  }) async {
    final query = _db.select(_db.listPropertiesTable)
      ..where((p) => p.accountId.equals(accountId) & p.listId.equals(listId));

    return await query.getSingleOrNull() != null;
  }

  /// Starts with the top-level list and ends with the item itself.
  Selectable<String> itemPath(String itemId) {
    return _db
        .customSelect(
          """
          WITH RECURSIVE ancestor AS (
            SELECT id, parent_id, 0 AS height FROM item WHERE id = ?
            UNION ALL
            SELECT item.id, item.parent_id, height + 1 FROM item
            JOIN ancestor ON item.id = ancestor.parent_id
          )
          SELECT id FROM ancestor ORDER BY height DESC
          """,
          variables: [Variable.withString(itemId)],
          readsFrom: {_db.itemTable},
        )
        .map((row) => row.read<String>("id"));
  }

  Future<String?> getLastItemRank(String parentId) {
    final lastRank = _db.itemTable.lexoRank.max();
    final query = _db.selectOnly(_db.itemTable)
      ..addColumns([lastRank])
      ..where(_db.itemTable.parentId.equals(parentId));

    return query.map((row) => row.read(lastRank)).getSingle();
  }

  Future<String?> getLastListRank(String accountId) {
    final lastRank = _db.listPropertiesTable.lexoRank.max();
    final query = _db.selectOnly(_db.listPropertiesTable)
      ..addColumns([lastRank])
      ..where(_db.listPropertiesTable.accountId.equals(accountId));

    return query.map((row) => row.read(lastRank)).getSingle();
  }

  Selectable<ListEntry> lists(String accountId) {
    final query = _db.select(_db.listPropertiesTable).join([
      innerJoin(
        _db.itemTable,
        _db.itemTable.id.equalsExp(_db.listPropertiesTable.listId),
      ),
    ])..where(_db.listPropertiesTable.accountId.equals(accountId));

    return query.map(
      (row) => (
        item: row.readTable(_db.itemTable),
        properties: row.readTable(_db.listPropertiesTable),
      ),
    );
  }

  Future<List<Item>> getDescendants(String accountId) {
    return _db
        .customSelect(
          """
          WITH RECURSIVE descendant AS (
            SELECT item.* FROM item
            JOIN list_properties ON item.parent_id = list_properties.list_id
            WHERE list_properties.account_id = ?
            UNION ALL
            SELECT item.* FROM item
            JOIN descendant ON item.parent_id = descendant.id
          )
          SELECT * FROM descendant
          """,
          variables: [Variable.withString(accountId)],
          readsFrom: {_db.itemTable, _db.listPropertiesTable},
        )
        .asyncMap((row) => _db.itemTable.mapFromRow(row))
        .get();
  }

  Stream<void> watchDeletions() {
    return _db.tableUpdates(
      TableUpdateQuery.allOf([
        TableUpdateQuery.onTable(
          _db.accountTable,
          limitUpdateKind: UpdateKind.delete,
        ),
        TableUpdateQuery.onTable(
          _db.itemTable,
          limitUpdateKind: UpdateKind.delete,
        ),
      ]),
    );
  }
}
