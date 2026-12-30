// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter/services.dart";
import "package:flutter_test/flutter_test.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/l10n/gen-l10n/ulido_localizations.dart";
import "package:ulido/logic/action/account_actions.dart";
import "package:ulido/logic/action/action_service.dart";
import "package:ulido/logic/action/item_actions.dart";
import "package:ulido/logic/action/list_actions.dart";
import "package:ulido/model/data/collection_type.dart";
import "package:ulido/static/styles/icons/ui_icons.dart";
import "package:ulido/static/styles/ui_text.dart";
import "package:ulido/static/values.dart";
import "package:ulido/view/navigation/router.dart";
import "package:ulido/view/navigation/routes.dart";

import "../helpers/app_generator.dart";

/// The first iPhone SE, the smallest one with iOS 15, which is the oldest version supported.
const _smallPhone = Size(320, 568);

/// The iPhone 12, 13 and 14.
const _normalPhone = Size(390, 844);

/// Screens with the size of the text chosen in the system. The largest text is not tested on the small
/// phone: very few people have both, and it would constrain the design for everyone.
const _conditions = [
  (_smallPhone, 1.0),
  (_smallPhone, 1.3),
  (_normalPhone, 2.0),
];

/// Flutter makes a test fail when something does not fit on the screen: these ones only have to open
/// everything that has a text.
void main() {
  setUpAll(() async {
    // Flutter does not use the fonts of the application in the tests, but its own, which is much wider
    final font = FontLoader(UITexts.fontFamily);
    for (final weight in ["Regular", "SemiBold"]) {
      font.addFont(rootBundle.load("assets/fonts/inter/Inter-$weight.ttf"));
    }
    await font.load();
  });

  for (final locale in AppLocalizations.supportedLocales) {
    for (final (screen, textScale) in _conditions) {
      final conditions = "in $locale on ${screen.width.round()} px, with the text at $textScale";
      final l10n = lookupAppLocalizations(locale);

      void prepare(WidgetTester tester) {
        tester.platformDispatcher.localesTestValue = [locale];
        tester.platformDispatcher.textScaleFactorTestValue = textScale;
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = screen;
        addTearDown(tester.platformDispatcher.clearAllTestValues);
        addTearDown(tester.view.reset);
      }

      testWidgets("fits $conditions", (tester) async {
        prepare(tester);
        await _openEverything(tester, l10n);
      });

      testWidgets("the first messages fit $conditions", (tester) async {
        prepare(tester);
        await _openFirstMessages(tester, l10n);
      });
    }
  }
}

/// In a browser that refuses to save anything, to also have the warning.
Future<void> _openFirstMessages(WidgetTester tester, AppLocalizations l10n) async {
  await pumpTestApp(tester, createTestDatabase(isSaved: false), withDevVersionMessage: true);

  Future<void> close(String title, String button) async {
    expect(find.text(title), findsOneWidget);
    await tester.tap(find.text(button));
    await tester.pumpAndSettle();
    expect(find.text(title), findsNothing);
  }

  await close(l10n.createAccountTitle, l10n.createAccountConfirm);
  await close(l10n.notSavedTitle, l10n.notSavedConfirm);
  await tester.tap(find.text(l10n.addButton));
  await tester.pumpAndSettle();
  await close(l10n.devVersionTitle, l10n.devVersionConfirm);
}

/// Add each new page, menu and window here: nothing fails when one is missing.
Future<void> _openEverything(WidgetTester tester, AppLocalizations l10n) async {
  final db = createTestDatabase();
  final actions = ActionService(db);

  final longName = "a" * AccountNameLimits.maxLength;
  final account = CreateOfflineAccount(name: longName);
  await actions.run(account);
  for (final name in ["second", "third", "fourth"]) {
    await actions.run(CreateOfflineAccount(name: name));
  }
  final list = CreateList(
    accountId: account.accountId,
    title: "My list",
    type: CollectionType.check,
  );
  await actions.run(list);
  await actions.run(CreateItem(parentId: list.listId, content: "My item"));

  Future<void> tap(Finder finder) async {
    await tester.ensureVisible(finder.last);
    await tester.pumpAndSettle();
    await tester.tap(finder.last);
    await tester.pumpAndSettle();
  }

  Future<void> tapText(String text) => tap(find.text(text));

  Future<void> close() async {
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
  }

  final container = await pumpTestApp(tester, db);
  final router = container.read(routerProvider);

  Future<void> open(String location) async {
    router.go(location);
    await tester.pumpAndSettle();
  }

  Future<void> openMenu() => tap(find.byWidgetPredicate((widget) => widget is PopupMenuButton));

  await open(AppRoutes.lists.location(account.accountId));
  await openMenu();
  await tapText(l10n.menuOrderBy);
  await close();
  await openMenu();
  await tapText(l10n.menuDefaultListType);
  await close();
  await tap(find.byIcon(UIIcons.add));
  await close();

  await tap(find.byIcon(UIIcons.menu));
  await tapText(l10n.drawerRenameAccount);
  await close();
  await tapText(l10n.drawerDeleteAccount);
  await close();

  await open(AppRoutes.list.location(account.accountId, list.listId));
  await openMenu();
  await tapText(l10n.menuOrderBy);
  await close();
  await openMenu();
  await tapText(l10n.menuEditTitle);
  await close();
  await openMenu();
  await tapText(l10n.menuDeleteList);
  await close();

  await open(AppRoutes.authenticate.path);
  await tapText(l10n.onlineAccountTab);
  await tapText(l10n.loginTab);

  await open(AppRoutes.about.path);
  await tapText(l10n.copyButton);
  await tapText(l10n.aboutLicenses);
}
