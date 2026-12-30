// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:ulido/model/data/collection_type.dart";
import "package:ulido/state/persistence/kvs/kvs_notifier.dart";
import "package:ulido/state/persistence/providers.dart";
import "package:ulido/static/fields.dart";
import "package:ulido/static/values.dart";

final kvsSourceProvider = StreamProvider.family<String?, String>(
  (ref, key) {
    final db = ref.watch(dbProvider);

    final query = (db.select(
      db.kvsTable,
    )..where((s) => s.key.equals(key))).map((row) => row.value);

    return query.watchSingleOrNull().distinct();
  },
);

/// This account may not exist anymore.
final kvsSelectedAccountIdProvider = KvsNotifierProvider<String>(
  () => KvsNotifier(
    key: KvsFields.selectedAccountId,
    defaultValue: "",
    serialize: (accountId) => accountId,
    parse: (source) => source,
  ),
);

final kvsDefaultListTypeProvider = KvsNotifierProvider<CollectionType>(
  () => KvsNotifier(
    key: KvsFields.defaultListType,
    defaultValue: DefaultValues.collectionType,
    serialize: (type) => type.name,
    parse: CollectionType.values.byName,
  ),
);
