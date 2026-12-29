// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:ulido/state/persistence/database/tables/kvs_table.drift.dart";
import "package:ulido/state/persistence/kvs/providers.dart";
import "package:ulido/state/persistence/providers.dart";
import "package:ulido/utils/language.dart";

typedef KvsNotifierProvider<T> = NotifierProvider<KvsNotifier<T>, AsyncValue<T>>;

class KvsNotifier<T> extends Notifier<AsyncValue<T>> {
  final String key;
  final T defaultValue;

  final String Function(T value) serialize;

  final T Function(String source) parse;

  KvsNotifier({
    required this.key,
    required this.defaultValue,
    required this.serialize,
    required this.parse,
  });

  @override
  AsyncValue<T> build() {
    final sourceAsync = ref.watch(kvsSourceProvider(key));

    return sourceAsync.whenData(
      (source) => source?.nmap(parse) ?? defaultValue,
    );
  }

  /// Only writes to the database, the notifier then follows its change.
  Future<void> set(T value) async {
    final db = ref.read(dbProvider);

    await db
        .into(db.kvsTable)
        .insertOnConflictUpdate(
          KvsTableCompanion.insert(
            key: key,
            value: serialize(value),
          ),
        );
  }
}
