// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:drift/drift.dart";
import "package:ulido/model/data/account.dart";
import "package:ulido/model/data/orderings.dart";

@UseRowClass(Account)
class AccountTable extends Table {
  @override
  String get tableName => "account";

  @override
  Set<Column> get primaryKey => {id};

  TextColumn get id => text()();
  TextColumn get name => text()();
  TextColumn get server => text()();

  TextColumn get listsOrdering => textEnum<ListsOrdering>()();
  BoolColumn get shouldReverseOrder => boolean()();
}
