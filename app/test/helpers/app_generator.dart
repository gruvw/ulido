// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:drift/drift.dart";
import "package:drift/native.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:ulido/state/persistence/database/core/database.dart";
import "package:ulido/state/persistence/providers.dart";
import "package:ulido/view/application.dart";

Database createTestDatabase() {
  final db = Database(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(db.close);

  return db;
}

/// To test with some data, first add it to [db] with the actions.
Future<ProviderContainer> pumpTestApp(WidgetTester tester, Database db) async {
  final container = ProviderContainer(
    overrides: [dbProvider.overrideWithValue(db)],
  );
  addTearDown(container.dispose);

  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const Application(),
    ),
  );
  await tester.pumpAndSettle();

  // the test version message is only shown once per execution
  final understand = find.text("I understand");
  if (understand.evaluate().isNotEmpty) {
    await tester.tap(understand);
    await tester.pumpAndSettle();
  }

  return container;
}
