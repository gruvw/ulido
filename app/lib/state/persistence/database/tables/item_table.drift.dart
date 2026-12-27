// dart format width=80
// ignore_for_file: type=lint
import 'package:drift/drift.dart' as i0;
import 'package:ulido/model/data/item.dart' as i1;
import 'package:ulido/model/data/collection_type.dart' as i2;
import 'package:ulido/state/persistence/database/tables/item_table.drift.dart'
    as i3;
import 'package:ulido/state/persistence/database/tables/item_table.dart' as i4;

i0.Index get itemParentId => i0.Index(
  'item_parent_id',
  'CREATE INDEX item_parent_id ON item (parent_id)',
);

class $ItemTableTable extends i4.ItemTable
    with i0.TableInfo<$ItemTableTable, i1.Item> {
  @override
  final i0.GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemTableTable(this.attachedDatabase, [this._alias]);
  static const i0.VerificationMeta _idMeta = const i0.VerificationMeta('id');
  @override
  late final i0.GeneratedColumn<String> id = i0.GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const i0.VerificationMeta _parentIdMeta = const i0.VerificationMeta(
    'parentId',
  );
  @override
  late final i0.GeneratedColumn<String> parentId = i0.GeneratedColumn<String>(
    'parent_id',
    aliasedName,
    true,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: false,
    defaultConstraints: i0.GeneratedColumn.constraintIsAlways(
      'REFERENCES item (id) ON DELETE CASCADE',
    ),
  );
  static const i0.VerificationMeta _contentMeta = const i0.VerificationMeta(
    'content',
  );
  @override
  late final i0.GeneratedColumn<String> content = i0.GeneratedColumn<String>(
    'content',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final i0.GeneratedColumnWithTypeConverter<i2.CollectionType, String>
  type = i0.GeneratedColumn<String>(
    'type',
    aliasedName,
    false,
    type: i0.DriftSqlType.string,
    requiredDuringInsert: true,
  ).withConverter<i2.CollectionType>(i3.$ItemTableTable.$convertertype);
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
  static const i0.VerificationMeta _isDoneMeta = const i0.VerificationMeta(
    'isDone',
  );
  @override
  late final i0.GeneratedColumn<bool> isDone = i0.GeneratedColumn<bool>(
    'is_done',
    aliasedName,
    false,
    type: i0.DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: i0.GeneratedColumn.constraintIsAlways(
      'CHECK ("is_done" IN (0, 1))',
    ),
  );
  static const i0.VerificationMeta _doneTimeMeta = const i0.VerificationMeta(
    'doneTime',
  );
  @override
  late final i0.GeneratedColumn<DateTime> doneTime =
      i0.GeneratedColumn<DateTime>(
        'done_time',
        aliasedName,
        false,
        type: i0.DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const i0.VerificationMeta _creationTimeMeta =
      const i0.VerificationMeta('creationTime');
  @override
  late final i0.GeneratedColumn<DateTime> creationTime =
      i0.GeneratedColumn<DateTime>(
        'creation_time',
        aliasedName,
        false,
        type: i0.DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  static const i0.VerificationMeta _editionTimeMeta = const i0.VerificationMeta(
    'editionTime',
  );
  @override
  late final i0.GeneratedColumn<DateTime> editionTime =
      i0.GeneratedColumn<DateTime>(
        'edition_time',
        aliasedName,
        false,
        type: i0.DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<i0.GeneratedColumn> get $columns => [
    id,
    parentId,
    content,
    type,
    lexoRank,
    isDone,
    doneTime,
    creationTime,
    editionTime,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item';
  @override
  i0.VerificationContext validateIntegrity(
    i0.Insertable<i1.Item> instance, {
    bool isInserting = false,
  }) {
    final context = i0.VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('parent_id')) {
      context.handle(
        _parentIdMeta,
        parentId.isAcceptableOrUnknown(data['parent_id']!, _parentIdMeta),
      );
    }
    if (data.containsKey('content')) {
      context.handle(
        _contentMeta,
        content.isAcceptableOrUnknown(data['content']!, _contentMeta),
      );
    } else if (isInserting) {
      context.missing(_contentMeta);
    }
    if (data.containsKey('lexo_rank')) {
      context.handle(
        _lexoRankMeta,
        lexoRank.isAcceptableOrUnknown(data['lexo_rank']!, _lexoRankMeta),
      );
    } else if (isInserting) {
      context.missing(_lexoRankMeta);
    }
    if (data.containsKey('is_done')) {
      context.handle(
        _isDoneMeta,
        isDone.isAcceptableOrUnknown(data['is_done']!, _isDoneMeta),
      );
    } else if (isInserting) {
      context.missing(_isDoneMeta);
    }
    if (data.containsKey('done_time')) {
      context.handle(
        _doneTimeMeta,
        doneTime.isAcceptableOrUnknown(data['done_time']!, _doneTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_doneTimeMeta);
    }
    if (data.containsKey('creation_time')) {
      context.handle(
        _creationTimeMeta,
        creationTime.isAcceptableOrUnknown(
          data['creation_time']!,
          _creationTimeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_creationTimeMeta);
    }
    if (data.containsKey('edition_time')) {
      context.handle(
        _editionTimeMeta,
        editionTime.isAcceptableOrUnknown(
          data['edition_time']!,
          _editionTimeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_editionTimeMeta);
    }
    return context;
  }

  @override
  Set<i0.GeneratedColumn> get $primaryKey => {id};
  @override
  i1.Item map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return i1.Item(
      id: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      parentId: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}parent_id'],
      ),
      content: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}content'],
      )!,
      type: i3.$ItemTableTable.$convertertype.fromSql(
        attachedDatabase.typeMapping.read(
          i0.DriftSqlType.string,
          data['${effectivePrefix}type'],
        )!,
      ),
      lexoRank: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.string,
        data['${effectivePrefix}lexo_rank'],
      )!,
      isDone: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.bool,
        data['${effectivePrefix}is_done'],
      )!,
      doneTime: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.dateTime,
        data['${effectivePrefix}done_time'],
      )!,
      creationTime: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.dateTime,
        data['${effectivePrefix}creation_time'],
      )!,
      editionTime: attachedDatabase.typeMapping.read(
        i0.DriftSqlType.dateTime,
        data['${effectivePrefix}edition_time'],
      )!,
    );
  }

  @override
  $ItemTableTable createAlias(String alias) {
    return $ItemTableTable(attachedDatabase, alias);
  }

  static i0.JsonTypeConverter2<i2.CollectionType, String, String>
  $convertertype = const i0.EnumNameConverter<i2.CollectionType>(
    i2.CollectionType.values,
  );
}

class ItemTableCompanion extends i0.UpdateCompanion<i1.Item> {
  final i0.Value<String> id;
  final i0.Value<String?> parentId;
  final i0.Value<String> content;
  final i0.Value<i2.CollectionType> type;
  final i0.Value<String> lexoRank;
  final i0.Value<bool> isDone;
  final i0.Value<DateTime> doneTime;
  final i0.Value<DateTime> creationTime;
  final i0.Value<DateTime> editionTime;
  final i0.Value<int> rowid;
  const ItemTableCompanion({
    this.id = const i0.Value.absent(),
    this.parentId = const i0.Value.absent(),
    this.content = const i0.Value.absent(),
    this.type = const i0.Value.absent(),
    this.lexoRank = const i0.Value.absent(),
    this.isDone = const i0.Value.absent(),
    this.doneTime = const i0.Value.absent(),
    this.creationTime = const i0.Value.absent(),
    this.editionTime = const i0.Value.absent(),
    this.rowid = const i0.Value.absent(),
  });
  ItemTableCompanion.insert({
    required String id,
    this.parentId = const i0.Value.absent(),
    required String content,
    required i2.CollectionType type,
    required String lexoRank,
    required bool isDone,
    required DateTime doneTime,
    required DateTime creationTime,
    required DateTime editionTime,
    this.rowid = const i0.Value.absent(),
  }) : id = i0.Value(id),
       content = i0.Value(content),
       type = i0.Value(type),
       lexoRank = i0.Value(lexoRank),
       isDone = i0.Value(isDone),
       doneTime = i0.Value(doneTime),
       creationTime = i0.Value(creationTime),
       editionTime = i0.Value(editionTime);
  static i0.Insertable<i1.Item> custom({
    i0.Expression<String>? id,
    i0.Expression<String>? parentId,
    i0.Expression<String>? content,
    i0.Expression<String>? type,
    i0.Expression<String>? lexoRank,
    i0.Expression<bool>? isDone,
    i0.Expression<DateTime>? doneTime,
    i0.Expression<DateTime>? creationTime,
    i0.Expression<DateTime>? editionTime,
    i0.Expression<int>? rowid,
  }) {
    return i0.RawValuesInsertable({
      if (id != null) 'id': id,
      if (parentId != null) 'parent_id': parentId,
      if (content != null) 'content': content,
      if (type != null) 'type': type,
      if (lexoRank != null) 'lexo_rank': lexoRank,
      if (isDone != null) 'is_done': isDone,
      if (doneTime != null) 'done_time': doneTime,
      if (creationTime != null) 'creation_time': creationTime,
      if (editionTime != null) 'edition_time': editionTime,
      if (rowid != null) 'rowid': rowid,
    });
  }

  i3.ItemTableCompanion copyWith({
    i0.Value<String>? id,
    i0.Value<String?>? parentId,
    i0.Value<String>? content,
    i0.Value<i2.CollectionType>? type,
    i0.Value<String>? lexoRank,
    i0.Value<bool>? isDone,
    i0.Value<DateTime>? doneTime,
    i0.Value<DateTime>? creationTime,
    i0.Value<DateTime>? editionTime,
    i0.Value<int>? rowid,
  }) {
    return i3.ItemTableCompanion(
      id: id ?? this.id,
      parentId: parentId ?? this.parentId,
      content: content ?? this.content,
      type: type ?? this.type,
      lexoRank: lexoRank ?? this.lexoRank,
      isDone: isDone ?? this.isDone,
      doneTime: doneTime ?? this.doneTime,
      creationTime: creationTime ?? this.creationTime,
      editionTime: editionTime ?? this.editionTime,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, i0.Expression> toColumns(bool nullToAbsent) {
    final map = <String, i0.Expression>{};
    if (id.present) {
      map['id'] = i0.Variable<String>(id.value);
    }
    if (parentId.present) {
      map['parent_id'] = i0.Variable<String>(parentId.value);
    }
    if (content.present) {
      map['content'] = i0.Variable<String>(content.value);
    }
    if (type.present) {
      map['type'] = i0.Variable<String>(
        i3.$ItemTableTable.$convertertype.toSql(type.value),
      );
    }
    if (lexoRank.present) {
      map['lexo_rank'] = i0.Variable<String>(lexoRank.value);
    }
    if (isDone.present) {
      map['is_done'] = i0.Variable<bool>(isDone.value);
    }
    if (doneTime.present) {
      map['done_time'] = i0.Variable<DateTime>(doneTime.value);
    }
    if (creationTime.present) {
      map['creation_time'] = i0.Variable<DateTime>(creationTime.value);
    }
    if (editionTime.present) {
      map['edition_time'] = i0.Variable<DateTime>(editionTime.value);
    }
    if (rowid.present) {
      map['rowid'] = i0.Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemTableCompanion(')
          ..write('id: $id, ')
          ..write('parentId: $parentId, ')
          ..write('content: $content, ')
          ..write('type: $type, ')
          ..write('lexoRank: $lexoRank, ')
          ..write('isDone: $isDone, ')
          ..write('doneTime: $doneTime, ')
          ..write('creationTime: $creationTime, ')
          ..write('editionTime: $editionTime, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}
