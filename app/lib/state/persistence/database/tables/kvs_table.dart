import "package:drift/drift.dart";

/// Key-value store for the settings of this device.
class KvsTable extends Table {
  @override
  String get tableName => "kvs";

  @override
  Set<Column> get primaryKey => {key};

  TextColumn get key => text()();
  TextColumn get value => text()();
}
