// dart format width=80
// ignore_for_file: type=lint
import 'package:drift/drift.dart' as i0;
import 'package:ulido/model/data/list_properties.dart' as i1;
import 'package:ulido/model/data/orderings.dart' as i2;
import 'package:ulido/state/persistence/database/tables/list_properties_table.drift.dart'
    as i3;
import 'package:ulido/state/persistence/database/tables/list_properties_table.dart'
    as i4;

i0.Index get listPropertiesListId => i0.Index(
  'list_properties_list_id',
  'CREATE INDEX list_properties_list_id ON list_properties (list_id)',
);

class $ListPropertiesTableTable extends i4.ListPropertiesTable
    with i0.TableInfo<$ListPropertiesTableTable, i1.ListProperties> {
  @override
  final i0.GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ListPropertiesTableTable(this.attachedDatabase, [this._alias]);
  static const i0.VerificationMeta _accountIdMeta = const i0.VerificationMeta(
    'accountId',
  );
  @override
  late final i0.GeneratedColumn<String> accountId = i0.GeneratedColumn<String>(
    'account_id',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: i0.GeneratedColumn.constraintIsAlways(
      'REFERENCES account (id) ON DELETE CASCADE',
    ),
  );
  static const i0.VerificationMeta _listIdMeta = const i0.VerificationMeta(
    'listId',
  );
  @override
  late final i0.GeneratedColumn<String> listId = i0.GeneratedColumn<String>(
    'list_id',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: i0.GeneratedColumn.constraintIsAlways(
      'REFERENCES item (id) ON DELETE CASCADE',
    ),
  );
  static const i0.VerificationMeta _lexoRankMeta = const i0.VerificationMeta(
    'lexoRank',
  );
  @override
  late final i0.GeneratedColumn<String> lexoRank = i0.GeneratedColumn<String>(
    'lexo_rank',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final i0.GeneratedColumnWithTypeConverter<i2.ItemsOrdering, String>
  itemsOrdering =
      i0.GeneratedColumn<String>(
        'items_ordering',
        aliasedName,
        false,
        type: i0.DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<i2.ItemsOrdering>(
        i3.$ListPropertiesTableTable.$converteritemsOrdering,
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
  static const i0.VerificationMeta _shouldStackDoneMeta =
      const i0.VerificationMeta('shouldStackDone');
  @override
  late final i0.GeneratedColumn<bool> shouldStackDone =
      i0.GeneratedColumn<bool>(
        'should_stack_done',
        aliasedName,
        false,
        type: i0.DriftSqlType.bool,
        requiredDuringInsert: true,
        defaultConstraints: i0.GeneratedColumn.constraintIsAlways(
          'CHECK ("should_stack_done" IN (0, 1))',
        ),
      );
  @override
  List<i0.GeneratedColumn> get $columns => [
    accountId,
    listId,
    lexoRank,
    itemsOrdering,
    shouldReverseOrder,
    shouldStackDone,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'list_properties';
  @override
  i0.VerificationContext validateIntegrity(
    i0.Insertable<i1.ListProperties> instance, {
    bool isInserting = false,
  }) {
    final context = i0.VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('account_id')) {
      context.handle(
        _accountIdMeta,
        accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta),
      );
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('list_id')) {
      context.handle(
        _listIdMeta,
        listId.isAcceptableOrUnknown(data['list_id']!, _listIdMeta),
      );
    } else if (isInserting) {
      context.missing(_listIdMeta);
    }
    if (data.containsKey('lexo_rank')) {
      context.handle(
        _lexoRankMeta,
        lexoRank.isAcceptableOrUnknown(data['lexo_rank']!, _lexoRankMeta),
      );
    } else if (isInserting) {
      context.missing(_lexoRankMeta);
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
    if (data.containsKey('should_stack_done')) {
      context.handle(
        _shouldStackDoneMeta,
        shouldStackDone.isAcceptableOrUnknown(
          data['should_stack_done']!,
          _shouldStackDoneMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_shouldStackDoneMeta);
    }
    return context;
  }

  @override
  Set<i0.GeneratedColumn> get $primaryKey => {accountId, listId};
  @override
  i1.ListProperties map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return i1.ListProperties(
      accountId: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}account_id'],
      )!,
      listId: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}list_id'],
      )!,
      lexoRank: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}lexo_rank'],
      )!,
      itemsOrdering: i3.$ListPropertiesTableTable.$converteritemsOrdering
          .fromSql(
            attachedDatabase.typeMapping.read(
              i0.DriftSqlType.string,
              data['${effectivePrefix}items_ordering'],
            )!,
          ),
      shouldReverseOrder: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.bool,
        data['${effectivePrefix}should_reverse_order'],
      )!,
      shouldStackDone: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.bool,
        data['${effectivePrefix}should_stack_done'],
      )!,
    );
  }

  @override
  $ListPropertiesTableTable createAlias(String alias) {
    return $ListPropertiesTableTable(attachedDatabase, alias);
  }

  static i0.JsonTypeConverter2<i2.ItemsOrdering, String, String>
  $converteritemsOrdering = const i0.EnumNameConverter<i2.ItemsOrdering>(
    i2.ItemsOrdering.values,
  );
}

class ListPropertiesTableCompanion
    extends i0.UpdateCompanion<i1.ListProperties> {
  final i0.Value<String> accountId;
  final i0.Value<String> listId;
  final i0.Value<String> lexoRank;
  final i0.Value<i2.ItemsOrdering> itemsOrdering;
  final i0.Value<bool> shouldReverseOrder;
  final i0.Value<bool> shouldStackDone;
  final i0.Value<int> rowid;
  const ListPropertiesTableCompanion({
    this.accountId = const i0.Value.absent(),
    this.listId = const i0.Value.absent(),
    this.lexoRank = const i0.Value.absent(),
    this.itemsOrdering = const i0.Value.absent(),
    this.shouldReverseOrder = const i0.Value.absent(),
    this.shouldStackDone = const i0.Value.absent(),
    this.rowid = const i0.Value.absent(),
  });
  ListPropertiesTableCompanion.insert({
    required String accountId,
    required String listId,
    required String lexoRank,
    required i2.ItemsOrdering itemsOrdering,
    required bool shouldReverseOrder,
    required bool shouldStackDone,
    this.rowid = const i0.Value.absent(),
  }) : accountId = i0.Value(accountId),
       listId = i0.Value(listId),
       lexoRank = i0.Value(lexoRank),
       itemsOrdering = i0.Value(itemsOrdering),
       shouldReverseOrder = i0.Value(shouldReverseOrder),
       shouldStackDone = i0.Value(shouldStackDone);
  static i0.Insertable<i1.ListProperties> custom({
    i0.Expression<String>? accountId,
    i0.Expression<String>? listId,
    i0.Expression<String>? lexoRank,
    i0.Expression<String>? itemsOrdering,
    i0.Expression<bool>? shouldReverseOrder,
    i0.Expression<bool>? shouldStackDone,
    i0.Expression<int>? rowid,
  }) {
    return i0.RawValuesInsertable({
      if (accountId != null) 'account_id': accountId,
      if (listId != null) 'list_id': listId,
      if (lexoRank != null) 'lexo_rank': lexoRank,
      if (itemsOrdering != null) 'items_ordering': itemsOrdering,
      if (shouldReverseOrder != null)
        'should_reverse_order': shouldReverseOrder,
      if (shouldStackDone != null) 'should_stack_done': shouldStackDone,
      if (rowid != null) 'rowid': rowid,
    });
  }

  i3.ListPropertiesTableCompanion copyWith({
    i0.Value<String>? accountId,
    i0.Value<String>? listId,
    i0.Value<String>? lexoRank,
    i0.Value<i2.ItemsOrdering>? itemsOrdering,
    i0.Value<bool>? shouldReverseOrder,
    i0.Value<bool>? shouldStackDone,
    i0.Value<int>? rowid,
  }) {
    return i3.ListPropertiesTableCompanion(
      accountId: accountId ?? this.accountId,
      listId: listId ?? this.listId,
      lexoRank: lexoRank ?? this.lexoRank,
      itemsOrdering: itemsOrdering ?? this.itemsOrdering,
      shouldReverseOrder: shouldReverseOrder ?? this.shouldReverseOrder,
      shouldStackDone: shouldStackDone ?? this.shouldStackDone,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    final map = <String, i0.Expression>{};
    if (accountId.present) {
      map['account_id'] = i0.Variable<String>(accountId.value);
    }
    if (listId.present) {
      map['list_id'] = i0.Variable<String>(listId.value);
    }
    if (lexoRank.present) {
      map['lexo_rank'] = i0.Variable<String>(lexoRank.value);
    }
    if (itemsOrdering.present) {
      map['items_ordering'] = i0.Variable<String>(
        i3.$ListPropertiesTableTable.$converteritemsOrdering.toSql(
          itemsOrdering.value,
        ),
      );
    }
    if (shouldReverseOrder.present) {
      map['should_reverse_order'] = i0.Variable<bool>(shouldReverseOrder.value);
    }
    if (shouldStackDone.present) {
      map['should_stack_done'] = i0.Variable<bool>(shouldStackDone.value);
    }
    if (rowid.present) {
      map['rowid'] = i0.Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ListPropertiesTableCompanion(')
          ..write('accountId: $accountId, ')
          ..write('listId: $listId, ')
          ..write('lexoRank: $lexoRank, ')
          ..write('itemsOrdering: $itemsOrdering, ')
          ..write('shouldReverseOrder: $shouldReverseOrder, ')
          ..write('shouldStackDone: $shouldStackDone, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}
