// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:drift/drift.dart";
import "package:ulido/model/data/collection_type.dart";
import "package:ulido/model/data/item.dart";

@UseRowClass(Item)
@TableIndex(name: "item_parent_id", columns: {#parentId})
class ItemTable extends Table {
  @override
  String get tableName => "item";

  @override
  Set<Column> get primaryKey => {id};

  TextColumn get id => text()();
  TextColumn get parentId => text().nullable().references(ItemTable, #id, onDelete: .cascade)();

  TextColumn get content => text()();
  TextColumn get type => textEnum<CollectionType>()();
  TextColumn get lexoRank => text()();

  BoolColumn get isDone => boolean()();
  DateTimeColumn get doneTime => dateTime()();
  DateTimeColumn get creationTime => dateTime()();
  DateTimeColumn get editionTime => dateTime()();
}
