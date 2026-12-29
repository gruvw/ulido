// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:drift/drift.dart";
import "package:drift/native.dart";
import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:package_info_plus/package_info_plus.dart";
import "package:ulido/i18n/l10n/gen-l10n/ulido_localizations.dart";
import "package:ulido/state/persistence/database/core/database.dart";
import "package:ulido/state/persistence/providers.dart";
import "package:ulido/state/providers.dart";
import "package:ulido/view/application.dart";

const testVersion = "1.2.3";

final _understandTexts = {
  for (final locale in AppLocalizations.supportedLocales)
    lookupAppLocalizations(locale).testVersionConfirm,
};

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
    overrides: [
      dbProvider.overrideWithValue(db),
      packageInfoProvider.overrideWith(
        (ref) => PackageInfo(
          appName: "Ulido",
          packageName: "org.ulido.dev",
          version: testVersion,
          buildNumber: "1",
        ),
      ),
    ],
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
  final understand = find.byWidgetPredicate(
    (widget) => widget is Text && _understandTexts.contains(widget.data),
  );
  if (understand.evaluate().isNotEmpty) {
    await tester.tap(understand);
    await tester.pumpAndSettle();
  }

  return container;
}
