import "package:drift/drift.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:ulido/model/data/account.dart";
import "package:ulido/model/data/item.dart";
import "package:ulido/model/data/list_properties.dart";
import "package:ulido/state/persistence/database/core/database.dart";

final dbProvider = Provider<Database>((ref) {
  final db = Database.native();
  ref.onDispose(db.close);

  return db;
});

final accountsProvider = StreamProvider<List<Account>>((ref) {
  final db = ref.watch(dbProvider);

  return (db.select(
    db.accountTable,
  )..orderBy([(a) => OrderingTerm.asc(a.name)])).watch();
});

final accountProvider = StreamProvider.autoDispose.family<Account?, String>((
  ref,
  accountId,
) {
  final db = ref.watch(dbProvider);

  return (db.select(
    db.accountTable,
  )..where((a) => a.id.equals(accountId))).watchSingleOrNull();
});

/// The top-level lists of an account, unordered.
final listsProvider = StreamProvider.autoDispose
    .family<List<ListEntry>, String>((ref, accountId) {
      return ref.watch(dbProvider).queries.lists(accountId).watch();
    });

typedef ListKey = ({String accountId, String listId});

final listPropertiesProvider = StreamProvider.autoDispose
    .family<ListProperties?, ListKey>((ref, key) {
      final db = ref.watch(dbProvider);

      return (db.select(db.listPropertiesTable)..where(
            (p) =>
                p.accountId.equals(key.accountId) & p.listId.equals(key.listId),
          ))
          .watchSingleOrNull();
    });

/// An item or a top-level list.
final itemProvider = StreamProvider.autoDispose.family<Item?, String>((
  ref,
  itemId,
) {
  final db = ref.watch(dbProvider);

  return (db.select(
    db.itemTable,
  )..where((i) => i.id.equals(itemId))).watchSingleOrNull();
});

/// The ids from the top-level list to the item (both included), empty if it does not exist.
final itemPathProvider = StreamProvider.autoDispose
    .family<List<String>, String>((ref, itemId) {
      return ref.watch(dbProvider).queries.itemPath(itemId).watch();
    });

/// The direct children of an item, in their custom order.
final childrenProvider = StreamProvider.autoDispose.family<List<Item>, String>((
  ref,
  parentId,
) {
  final db = ref.watch(dbProvider);

  return (db.select(db.itemTable)
        ..where((i) => i.parentId.equals(parentId))
        ..orderBy([(i) => OrderingTerm.asc(i.lexoRank)]))
      .watch();
});

/// The ids of all the items (and top-level lists) that contain other items.
final nonEmptyItemIdsProvider = StreamProvider<Set<String>>((ref) {
  final db = ref.watch(dbProvider);
  final parentId = db.itemTable.parentId;

  final query = db.selectOnly(db.itemTable, distinct: true)
    ..addColumns([parentId])
    ..where(parentId.isNotNull());

  return query
      .map((row) => row.read(parentId)!)
      .watch()
      .map((ids) => ids.toSet());
});
