// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter/widgets.dart";
import "package:flutter_test/flutter_test.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:ulido/i18n/l10n/gen-l10n/ulido_localizations_en.dart";
import "package:ulido/i18n/l10n/gen-l10n/ulido_localizations_fr.dart";
import "package:ulido/logic/action/account_actions.dart";
import "package:ulido/logic/action/action_service.dart";
import "package:ulido/logic/action/item_actions.dart";
import "package:ulido/logic/action/list_actions.dart";
import "package:ulido/model/data/collection_type.dart";
import "package:ulido/state/persistence/database/core/database.dart";
import "package:ulido/static/styles/icons/ui_icons.dart";
import "package:ulido/view/navigation/router.dart";
import "package:ulido/view/navigation/routes.dart";

import "../helpers/app_generator.dart";

void main() {
  final l10n = AppLocalizationsEn();

  late Database db;
  late ActionService actions;

  late CreateOfflineAccount account;
  late CreateList list;
  late CreateItem item;
  late CreateItem subitem;

  setUp(() async {
    db = createTestDatabase();
    actions = ActionService(db);

    account = CreateOfflineAccount(name: "first");
    list = CreateList(
      accountId: account.accountId,
      title: "My list",
      type: CollectionType.check,
    );
    item = CreateItem(parentId: list.listId, content: "My item");
    subitem = CreateItem(parentId: item.itemId, content: "My subitem");
  });

  Future<void> fill() async {
    for (final action in [account, list, item, subitem]) {
      await actions.run(action);
    }
  }

  String itemLocation(String itemId) =>
      AppRoutes.item.location(account.accountId, list.listId, itemId);

  String location(ProviderContainer container) => container.read(routerProvider).state.uri.path;

  Future<ProviderContainer> openSubitem(WidgetTester tester) async {
    await fill();
    final container = await pumpTestApp(tester, db);

    for (final content in ["My list", "My item", "My subitem"]) {
      await tester.tap(find.text(content).last);
      await tester.pumpAndSettle();
    }

    expect(
      location(container),
      itemLocation(subitem.itemId),
    );

    return container;
  }

  testWidgets("asks for an account on first launch", (tester) async {
    final container = await pumpTestApp(tester, db);
    expect(location(container), AppRoutes.authenticate.path);

    await tester.tap(find.text(l10n.createAccountConfirm));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.addButton));
    await tester.pumpAndSettle();

    final accountId = await db.queries.getHomeAccountId();
    expect(location(container), AppRoutes.lists.location(accountId!));
  });

  testWidgets("only shows the message of the dev version once", (tester) async {
    final accounts = [
      for (final name in ["first", "second"]) CreateOfflineAccount(name: name),
    ];
    for (final account in accounts) {
      await ActionService(db).run(account);
    }

    final container = await pumpTestApp(tester, db, withDevVersionMessage: true);
    expect(find.text(l10n.devVersionTitle), findsOneWidget);
    await tester.tap(find.text(l10n.devVersionConfirm));
    await tester.pumpAndSettle();

    for (final account in accounts) {
      container.read(routerProvider).go(AppRoutes.lists.location(account.accountId));
      await tester.pumpAndSettle();
      expect(find.text(l10n.devVersionTitle), findsNothing);
    }
  });

  Future<void> tapBack(WidgetTester tester) async {
    await tester.tap(find.byIcon(UIIcons.back));
    await tester.pumpAndSettle();
  }

  // same as the back button of Android
  Future<void> systemBack(WidgetTester tester) async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  for (final (name, goBack) in [("app", tapBack), ("system", systemBack)]) {
    testWidgets("$name back button follows the hierarchy", (tester) async {
      final container = await openSubitem(tester);

      await goBack(tester);
      expect(location(container), itemLocation(item.itemId));
      expect(find.text("My subitem"), findsOneWidget);

      await goBack(tester);
      expect(location(container), itemLocation(list.listId));

      await goBack(tester);
      expect(
        location(container),
        AppRoutes.lists.location(account.accountId),
      );
    });
  }

  testWidgets("system back button closes dialogs first", (tester) async {
    final container = await openSubitem(tester);
    await tester.tap(find.text("My subitem"));
    await tester.pumpAndSettle();

    await systemBack(tester);
    expect(find.text(l10n.editTextTitle), findsNothing);
    expect(location(container), itemLocation(subitem.itemId));
  });

  testWidgets("a direct link opens the item on top of its parents", (
    tester,
  ) async {
    await fill();
    final container = await pumpTestApp(tester, db);
    container.read(routerProvider).go(itemLocation(subitem.itemId));
    await tester.pumpAndSettle();
    expect(find.text("My subitem"), findsOneWidget);

    await tapBack(tester);
    expect(location(container), itemLocation(item.itemId));
  });

  testWidgets("invalid links open the closest valid page", (tester) async {
    await fill();
    final container = await pumpTestApp(tester, db);
    final lists = AppRoutes.lists.location(account.accountId);

    for (final (link, expected) in [
      (itemLocation("unknown"), itemLocation(list.listId)),
      ("$lists/unknown", lists),
      ("$lists/unknown/${item.itemId}", lists),
      // an item is not a list
      ("$lists/${item.itemId}", lists),
      ("/accounts/unknown", lists),
      ("/unknown/unknown", lists),
    ]) {
      container.read(routerProvider).go(link);
      await tester.pumpAndSettle();
      expect(location(container), expected, reason: link);
    }
  });

  testWidgets("skips the deleted parents of the opened item", (tester) async {
    final container = await openSubitem(tester);
    final deep = CreateItem(parentId: subitem.itemId, content: "Deep");
    await actions.run(deep);
    await tester.pumpAndSettle();
    await tester.tap(find.text("Deep"));
    await tester.pumpAndSettle();
    expect(location(container), itemLocation(deep.itemId));

    await actions.run(DeleteItem(itemId: subitem.itemId));
    await tester.pumpAndSettle();
    expect(location(container), itemLocation(item.itemId));
  });

  testWidgets("pops to the parent when the opened item is deleted", (
    tester,
  ) async {
    final container = await openSubitem(tester);

    await actions.run(DeleteItem(itemId: subitem.itemId));
    await tester.pumpAndSettle();

    expect(
      location(container),
      itemLocation(item.itemId),
    );
    expect(find.text(l10n.emptyItems), findsOneWidget);
  });

  testWidgets("pops to the lists when a parent list is deleted", (
    tester,
  ) async {
    final container = await openSubitem(tester);

    await actions.run(DeleteItem(itemId: list.listId));
    await tester.pumpAndSettle();

    expect(location(container), AppRoutes.lists.location(account.accountId));
    expect(find.text(l10n.emptyLists), findsOneWidget);
  });

  testWidgets("closes the dialogs of a deleted item", (tester) async {
    await openSubitem(tester);

    await tester.tap(find.text("My subitem"));
    await tester.pumpAndSettle();
    expect(find.text(l10n.editTextTitle), findsOneWidget);

    await actions.run(DeleteItem(itemId: subitem.itemId));
    await tester.pumpAndSettle();

    expect(find.text(l10n.editTextTitle), findsNothing);
    // the parent page can be used
    await tester.tap(find.byIcon(UIIcons.back));
    await tester.pumpAndSettle();
    expect(find.text("My item"), findsOneWidget);
  });

  testWidgets("deletes the opened collection from its menu", (tester) async {
    final container = await openSubitem(tester);

    await tester.tap(find.byIcon(UIIcons.back).last);
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip("Show menu").last);
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.menuDeleteItem));
    await tester.pumpAndSettle();
    // not empty, asks for a confirmation
    await tester.tap(find.text(l10n.deleteButton));
    await tester.pumpAndSettle();

    expect(
      location(container),
      itemLocation(list.listId),
    );
    expect(find.text("My item"), findsNothing);
  });

  testWidgets("leaves a deleted account", (tester) async {
    final other = CreateOfflineAccount(name: "second");
    await actions.run(other);
    await fill();

    final container = await pumpTestApp(tester, db);
    expect(location(container), AppRoutes.lists.location(account.accountId));

    await actions.run(DeleteAccount(accountId: account.accountId));
    await tester.pumpAndSettle();
    expect(location(container), AppRoutes.lists.location(other.accountId));

    await actions.run(DeleteAccount(accountId: other.accountId));
    await tester.pumpAndSettle();
    expect(location(container), AppRoutes.authenticate.path);
  });

  testWidgets("opens the last selected account", (tester) async {
    final other = CreateOfflineAccount(name: "second");
    await actions.run(other);
    await fill();

    final container = await pumpTestApp(tester, db);
    container.read(routerProvider).go(AppRoutes.lists.location(other.accountId));
    await tester.pumpAndSettle();

    container.read(routerProvider).go(AppRoutes.home.path);
    await tester.pumpAndSettle();
    expect(location(container), AppRoutes.lists.location(other.accountId));
  });

  testWidgets("uses the language of the device", (tester) async {
    tester.platformDispatcher.localesTestValue = [const Locale("fr", "CH")];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await pumpTestApp(tester, db);

    expect(
      find.text(AppLocalizationsFr().createAccountTitle),
      findsOneWidget,
    );
  });

  testWidgets("creates and checks items", (tester) async {
    await fill();
    await pumpTestApp(tester, db);
    await tester.tap(find.text("My list"));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(UIIcons.add).last);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(EditableText), "Another item");
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.createButton));
    await tester.pumpAndSettle();
    expect(find.text("Another item"), findsOneWidget);

    await tester.tap(find.byIcon(UIIcons.uncheckedBox).first);
    await tester.pumpAndSettle();
    expect(find.byIcon(UIIcons.checkedBox), findsOneWidget);
    // done items are stacked at the bottom
    expect(
      tester.getTopLeft(find.text("My item")).dy,
      greaterThan(tester.getTopLeft(find.text("Another item")).dy),
    );
  });
}
