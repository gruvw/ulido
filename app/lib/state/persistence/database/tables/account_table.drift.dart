// dart format width=80
// ignore_for_file: type=lint
import 'package:drift/drift.dart' as i0;
import 'package:ulido/model/data/account.dart' as i1;
import 'package:ulido/model/data/orderings.dart' as i2;
import 'package:ulido/state/persistence/database/tables/account_table.drift.dart'
    as i3;
import 'package:ulido/state/persistence/database/tables/account_table.dart'
    as i4;

class $AccountTableTable extends i4.AccountTable
    with i0.TableInfo<$AccountTableTable, i1.Account> {
  @override
  final i0.GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountTableTable(this.attachedDatabase, [this._alias]);
  static const i0.VerificationMeta _idMeta = const i0.VerificationMeta('id');
  @override
  late final i0.GeneratedColumn<String> id = i0.GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const i0.VerificationMeta _nameMeta = const i0.VerificationMeta(
    'name',
  );
  @override
  late final i0.GeneratedColumn<String> name = i0.GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const i0.VerificationMeta _serverMeta = const i0.VerificationMeta(
    'server',
  );
  @override
  late final i0.GeneratedColumn<String> server = i0.GeneratedColumn<String>(
    'server',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final i0.GeneratedColumnWithTypeConverter<i2.ListsOrdering, String>
  listsOrdering =
      i0.GeneratedColumn<String>(
        'lists_ordering',
        aliasedName,
        false,
        type: i0.DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<i2.ListsOrdering>(
        i3.$AccountTableTable.$converterlistsOrdering,
      );
  static const i0.VerificationMeta _shouldReverseOrderMeta =
      const i0.VerificationMeta('shouldReverseOrder');
  @override
  late final i0.GeneratedColumn<bool> shouldReverseOrder =
      i0.GeneratedColumn<bool>(
        'should_reverse_order',
        aliasedName,
        false,
        type: i0.DriftSqlType.bool,
        requiredDuringInsert: true,
        defaultConstraints: i0.GeneratedColumn.constraintIsAlways(
          'CHECK ("should_reverse_order" IN (0, 1))',
        ),
      );
  @override
  List<i0.GeneratedColumn> get $columns => [
    id,
    name,
    server,
    listsOrdering,
    shouldReverseOrder,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'account';
  @override
  i0.VerificationContext validateIntegrity(
    i0.Insertable<i1.Account> instance, {
    bool isInserting = false,
  }) {
    final context = i0.VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('server')) {
      context.handle(
        _serverMeta,
        server.isAcceptableOrUnknown(data['server']!, _serverMeta),
      );
    } else if (isInserting) {
      context.missing(_serverMeta);
    }
    if (data.containsKey('should_reverse_order')) {
      context.handle(
        _shouldReverseOrderMeta,
        shouldReverseOrder.isAcceptableOrUnknown(
          data['should_reverse_order']!,
          _shouldReverseOrderMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_shouldReverseOrderMeta);
    }
    return context;
  }

  @override
  Set<i0.GeneratedColumn> get $primaryKey => {id};
  @override
  i1.Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return i1.Account(
      id: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      server: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}server'],
      )!,
      listsOrdering: i3.$AccountTableTable.$converterlistsOrdering.fromSql(
        attachedDatabase.typeMapping.read(
          i0.DriftSqlType.string,
          data['${effectivePrefix}lists_ordering'],
        )!,
      ),
      shouldReverseOrder: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.bool,
        data['${effectivePrefix}should_reverse_order'],
      )!,
    );
  }

  @override
  $AccountTableTable createAlias(String alias) {
    return $AccountTableTable(attachedDatabase, alias);
  }

  static i0.JsonTypeConverter2<i2.ListsOrdering, String, String>
  $converterlistsOrdering = const i0.EnumNameConverter<i2.ListsOrdering>(
    i2.ListsOrdering.values,
  );
}

class AccountTableCompanion extends i0.UpdateCompanion<i1.Account> {
  final i0.Value<String> id;
  final i0.Value<String> name;
  final i0.Value<String> server;
  final i0.Value<i2.ListsOrdering> listsOrdering;
  final i0.Value<bool> shouldReverseOrder;
  final i0.Value<int> rowid;
  const AccountTableCompanion({
    this.id = const i0.Value.absent(),
    this.name = const i0.Value.absent(),
    this.server = const i0.Value.absent(),
    this.listsOrdering = const i0.Value.absent(),
    this.shouldReverseOrder = const i0.Value.absent(),
    this.rowid = const i0.Value.absent(),
  });
  AccountTableCompanion.insert({
    required String id,
    required String name,
    required String server,
    required i2.ListsOrdering listsOrdering,
    required bool shouldReverseOrder,
    this.rowid = const i0.Value.absent(),
  }) : id = i0.Value(id),
       name = i0.Value(name),
       server = i0.Value(server),
       listsOrdering = i0.Value(listsOrdering),
       shouldReverseOrder = i0.Value(shouldReverseOrder);
  static i0.Insertable<i1.Account> custom({
    i0.Expression<String>? id,
    i0.Expression<String>? name,
    i0.Expression<String>? server,
    i0.Expression<String>? listsOrdering,
    i0.Expression<bool>? shouldReverseOrder,
    i0.Expression<int>? rowid,
  }) {
    return i0.RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (server != null) 'server': server,
      if (listsOrdering != null) 'lists_ordering': listsOrdering,
      if (shouldReverseOrder != null)
        'should_reverse_order': shouldReverseOrder,
      if (rowid != null) 'rowid': rowid,
    });
  }

  i3.AccountTableCompanion copyWith({
    i0.Value<String>? id,
    i0.Value<String>? name,
    i0.Value<String>? server,
    i0.Value<i2.ListsOrdering>? listsOrdering,
    i0.Value<bool>? shouldReverseOrder,
    i0.Value<int>? rowid,
  }) {
    return i3.AccountTableCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      server: server ?? this.server,
      listsOrdering: listsOrdering ?? this.listsOrdering,
      shouldReverseOrder: shouldReverseOrder ?? this.shouldReverseOrder,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    final map = <String, i0.Expression>{};
    if (id.present) {
      map['id'] = i0.Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = i0.Variable<String>(name.value);
    }
    if (server.present) {
      map['server'] = i0.Variable<String>(server.value);
    }
    if (listsOrdering.present) {
      map['lists_ordering'] = i0.Variable<String>(
        i3.$AccountTableTable.$converterlistsOrdering.toSql(
          listsOrdering.value,
        ),
      );
    }
    if (shouldReverseOrder.present) {
      map['should_reverse_order'] = i0.Variable<bool>(shouldReverseOrder.value);
    }
    if (rowid.present) {
      map['rowid'] = i0.Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountTableCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('server: $server, ')
          ..write('listsOrdering: $listsOrdering, ')
          ..write('shouldReverseOrder: $shouldReverseOrder, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}
