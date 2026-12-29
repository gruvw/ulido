// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:drift/drift.dart";
import "package:drift_flutter/drift_flutter.dart";
import "package:path_provider/path_provider.dart";
import "package:ulido/logic/sample_data.dart";
import "package:ulido/state/persistence/database/core/database.drift.dart";
import "package:ulido/state/persistence/database/queries/queries.dart";
import "package:ulido/state/persistence/database/tables/account_table.dart";
import "package:ulido/state/persistence/database/tables/item_table.dart";
import "package:ulido/state/persistence/database/tables/kvs_table.dart";
import "package:ulido/state/persistence/database/tables/list_properties_table.dart";
import "package:ulido/static/build_options.dart";
import "package:ulido/static/values.dart";

@DriftDatabase(
  tables: [
    KvsTable,
    AccountTable,
    ItemTable,
    ListPropertiesTable,
  ],
)
class Database extends $Database {
  static QueryExecutor _nativeConnection() {
    return driftDatabase(
      name: CoreValues.databaseName,
      native: const DriftNativeOptions(
        // specific to the application, the default directory is shared on desktop
        databaseDirectory: getApplicationSupportDirectory,
      ),
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse("sqlite3.wasm"),
        driftWorker: Uri.parse("drift_worker.js"),
      ),
    );
  }

  late final queries = Queries(this);

  Database(super.executor);

  Database.native() : this(_nativeConnection());

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      beforeOpen: (details) async {
        if (BuildOptions.debugEraseDB) await erase();

        // SQLite ignores the foreign keys by default
        await customStatement("PRAGMA foreign_keys = ON");

        if (BuildOptions.debugSampleData) await createSampleData(this);
      },
    );
  }

  /// Also deletes the tables of older versions, which the code does not know anymore.
  Future<void> erase() async {
    await customStatement("PRAGMA foreign_keys = OFF");

    final tables = await customSelect(
      "SELECT name FROM sqlite_master WHERE type = 'table' AND name NOT LIKE 'sqlite_%'",
    ).map((row) => row.read<String>("name")).get();

    final migrator = createMigrator();
    for (final table in tables) {
      await migrator.deleteTable(table);
    }
    await migrator.createAll();
  }
}
