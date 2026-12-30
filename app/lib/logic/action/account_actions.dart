// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:drift/drift.dart";
import "package:ulido/logic/action/data_action.dart";
import "package:ulido/logic/id.dart";
import "package:ulido/model/data/orderings.dart";
import "package:ulido/state/persistence/database/core/database.dart";
import "package:ulido/state/persistence/database/tables/account_table.drift.dart";
import "package:ulido/static/values.dart";

class CreateOfflineAccount extends DataAction {
  final String accountId;
  final String name;

  CreateOfflineAccount({required this.name}) : accountId = generateId();

  @override
  Future<void> apply(Database db) async {
    await db
        .into(db.accountTable)
        .insert(
          AccountTableCompanion.insert(
            id: accountId,
            name: name,
            server: CoreValues.offlineServer,
            listsOrdering: DefaultValues.listsOrdering,
            shouldReverseOrder: DefaultValues.shouldReverse,
          ),
        );
  }
}

class RenameAccount extends DataAction {
  final String accountId;
  final String name;

  const RenameAccount({required this.accountId, required this.name});

  @override
  Future<void> apply(Database db) {
    return _update(db, accountId, AccountTableCompanion(name: Value(name)));
  }
}

class SetListsOrdering extends DataAction {
  final String accountId;
  final ListsOrdering ordering;
  final bool shouldReverse;

  const SetListsOrdering({
    required this.accountId,
    required this.ordering,
    required this.shouldReverse,
  });

  @override
  Future<void> apply(Database db) {
    return _update(
      db,
      accountId,
      AccountTableCompanion(
        listsOrdering: Value(ordering),
        shouldReverseOrder: Value(shouldReverse),
      ),
    );
  }
}

class DeleteAccount extends DataAction {
  final String accountId;

  const DeleteAccount({required this.accountId});

  @override
  Future<void> apply(Database db) async {
    final listIds = db.selectOnly(db.listPropertiesTable)
      ..addColumns([db.listPropertiesTable.listId])
      ..where(db.listPropertiesTable.accountId.equals(accountId));

    await (db.delete(
      db.itemTable,
    )..where((i) => i.id.isInQuery(listIds))).go();

    await (db.delete(
      db.accountTable,
    )..where((a) => a.id.equals(accountId))).go();
  }
}

Future<void> _update(
  Database db,
  String accountId,
  AccountTableCompanion changes,
) async {
  await (db.update(
    db.accountTable,
  )..where((a) => a.id.equals(accountId))).write(changes);
}
