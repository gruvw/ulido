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

/// Runs the application on [db], use the actions to fill it with data beforehand.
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
