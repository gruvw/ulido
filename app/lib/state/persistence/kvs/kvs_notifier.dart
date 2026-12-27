import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:ulido/state/persistence/database/tables/kvs_table.drift.dart";
import "package:ulido/state/persistence/kvs/providers.dart";
import "package:ulido/state/persistence/providers.dart";
import "package:ulido/utils/language.dart";

typedef KvsNotifierProvider<T> =
    NotifierProvider<KvsNotifier<T>, AsyncValue<T>>;

class KvsNotifier<T> extends Notifier<AsyncValue<T>> {
  final String key;
  final T defaultValue;

  /// The serialization function used to convert the value to text for storage.
  /// Note - This function should be pure and idempotent.
  final String Function(T value) serialize;

  /// The parsing function used to convert the stored text to the (typed) value.
  /// Note - This function should be pure and idempotent.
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

  /// Assigns a new value to the key in the store, the notifier is updated by the store.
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
