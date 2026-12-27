// dart format width=80
// ignore_for_file: type=lint
import 'package:drift/drift.dart' as i0;
import 'package:ulido/state/persistence/database/tables/kvs_table.drift.dart'
    as i1;
import 'package:ulido/state/persistence/database/tables/account_table.drift.dart'
    as i2;
import 'package:ulido/state/persistence/database/tables/item_table.drift.dart'
    as i3;
import 'package:ulido/state/persistence/database/tables/list_properties_table.drift.dart'
    as i4;

abstract class $Database extends i0.GeneratedDatabase {
  $Database(i0.QueryExecutor e) : super(e);
  late final i1.$KvsTableTable kvsTable = i1.$KvsTableTable(this);
  late final i2.$AccountTableTable accountTable = i2.$AccountTableTable(this);
  late final i3.$ItemTableTable itemTable = i3.$ItemTableTable(this);
  late final i4.$ListPropertiesTableTable listPropertiesTable = i4
      .$ListPropertiesTableTable(this);
  @override
  Iterable<i0.TableInfo<i0.Table, Object?>> get allTables =>
      allSchemaEntities.whereType<i0.TableInfo<i0.Table, Object?>>();
  @override
  List<i0.DatabaseSchemaEntity> get allSchemaEntities => [
    kvsTable,
    accountTable,
    itemTable,
    listPropertiesTable,
    i3.itemParentId,
    i4.listPropertiesListId,
  ];
  @override
  i0.StreamQueryUpdateRules get streamUpdateRules =>
      const i0.StreamQueryUpdateRules([
        i0.WritePropagation(
          on: i0.TableUpdateQuery.onTableName(
            'item',
            limitUpdateKind: i0.UpdateKind.delete,
          ),
          result: [i0.TableUpdate('item', kind: i0.UpdateKind.delete)],
        ),
        i0.WritePropagation(
          on: i0.TableUpdateQuery.onTableName(
            'account',
            limitUpdateKind: i0.UpdateKind.delete,
          ),
          result: [
            i0.TableUpdate('list_properties', kind: i0.UpdateKind.delete),
          ],
        ),
        i0.WritePropagation(
          on: i0.TableUpdateQuery.onTableName(
            'item',
            limitUpdateKind: i0.UpdateKind.delete,
          ),
          result: [
            i0.TableUpdate('list_properties', kind: i0.UpdateKind.delete),
          ],
        ),
      ]);
  @override
  i0.DriftDatabaseOptions get options =>
      const i0.DriftDatabaseOptions(storeDateTimeAsText: true);
}
