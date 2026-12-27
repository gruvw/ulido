import "package:drift/drift.dart";
import "package:ulido/model/data/collection_type.dart";
import "package:ulido/model/data/item.dart";

/// All the items as a tree, the items without parent are the top-level lists.
/// Deleting an item deletes everything it contains.
@UseRowClass(Item)
@TableIndex(name: "item_parent_id", columns: {#parentId})
class ItemTable extends Table {
  @override
  String get tableName => "item";

  @override
  Set<Column> get primaryKey => {id};

  TextColumn get id => text()();
  TextColumn get parentId =>
      text().nullable().references(ItemTable, #id, onDelete: .cascade)();

  TextColumn get content => text()();
  TextColumn get type => textEnum<CollectionType>()();
  TextColumn get lexoRank => text()();

  BoolColumn get isDone => boolean()();
  DateTimeColumn get doneTime => dateTime()();
  DateTimeColumn get creationTime => dateTime()();
  DateTimeColumn get editionTime => dateTime()();
}
