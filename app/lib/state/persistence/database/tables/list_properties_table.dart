// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:drift/drift.dart";
import "package:ulido/model/data/list_properties.dart";
import "package:ulido/model/data/orderings.dart";
import "package:ulido/state/persistence/database/tables/account_table.dart";
import "package:ulido/state/persistence/database/tables/item_table.dart";

/// The key includes the account, as a shared list has its own ordering and position for each one.
@UseRowClass(ListProperties)
@TableIndex(name: "list_properties_list_id", columns: {#listId})
class ListPropertiesTable extends Table {
  @override
  String get tableName => "list_properties";

  @override
  Set<Column> get primaryKey => {accountId, listId};

  TextColumn get accountId => text().references(AccountTable, #id, onDelete: .cascade)();
  TextColumn get listId => text().references(ItemTable, #id, onDelete: .cascade)();

  TextColumn get lexoRank => text()();
  TextColumn get itemsOrdering => textEnum<ItemsOrdering>()();
  BoolColumn get shouldReverseOrder => boolean()();
  BoolColumn get shouldStackDone => boolean()();
}
