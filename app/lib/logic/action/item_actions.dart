import "package:drift/drift.dart";
import "package:ulido/logic/action/data_action.dart";
import "package:ulido/logic/id.dart";
import "package:ulido/logic/lexo_rank.dart";
import "package:ulido/model/data/collection_type.dart";
import "package:ulido/state/persistence/database/core/database.dart";
import "package:ulido/state/persistence/database/tables/item_table.drift.dart";
import "package:ulido/static/values.dart";

/// Creates an item at the end of its parent, with the same type as its parent.
class CreateItem extends DataAction {
  final String itemId;
  final String parentId;
  final String content;
  final DateTime time;

  CreateItem({required this.parentId, required this.content})
    : itemId = generateId(),
      time = DateTime.now();

  @override
  Future<void> apply(Database db) async {
    final parent = await db.queries.getItem(parentId);
    if (parent == null) return;

    final lastRank = await db.queries.getLastItemRank(parentId);

    await db
        .into(db.itemTable)
        .insert(
          ItemTableCompanion.insert(
            id: itemId,
            parentId: Value(parentId),
            content: content,
            type: parent.type,
            lexoRank: lexoRankAfter(lastRank),
            isDone: DefaultValues.isDone,
            doneTime: time,
            creationTime: time,
            editionTime: time,
          ),
        );
  }
}

/// Edits the text of an item or the title of a top-level list.
class EditItemContent extends DataAction {
  final String itemId;
  final String content;
  final DateTime time;

  EditItemContent({required this.itemId, required this.content})
    : time = DateTime.now();

  @override
  Future<void> apply(Database db) {
    return _update(
      db,
      itemId,
      ItemTableCompanion(content: Value(content), editionTime: Value(time)),
    );
  }
}

class SetItemType extends DataAction {
  final String itemId;
  final CollectionType type;
  final DateTime time;

  SetItemType({required this.itemId, required this.type})
    : time = DateTime.now();

  @override
  Future<void> apply(Database db) {
    return _update(
      db,
      itemId,
      ItemTableCompanion(type: Value(type), editionTime: Value(time)),
    );
  }
}

class SetItemDone extends DataAction {
  final String itemId;
  final bool isDone;
  final DateTime time;

  SetItemDone({required this.itemId, required this.isDone})
    : time = DateTime.now();

  @override
  Future<void> apply(Database db) {
    return _update(
      db,
      itemId,
      ItemTableCompanion(
        isDone: Value(isDone),
        doneTime: Value(time),
        editionTime: Value(time),
      ),
    );
  }
}

/// Deletes an item or a top-level list, with everything it contains.
class DeleteItem extends DataAction {
  final String itemId;

  const DeleteItem({required this.itemId});

  @override
  Future<void> apply(Database db) async {
    await (db.delete(db.itemTable)..where((i) => i.id.equals(itemId))).go();
  }
}

Future<void> _update(
  Database db,
  String itemId,
  ItemTableCompanion changes,
) async {
  await (db.update(
    db.itemTable,
  )..where((i) => i.id.equals(itemId))).write(changes);
}
