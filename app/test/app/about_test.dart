// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter/foundation.dart";
import "package:flutter/services.dart";
import "package:flutter_test/flutter_test.dart";
import "package:ulido/i18n/l10n/gen-l10n/ulido_localizations_en.dart";
import "package:ulido/logic/action/account_actions.dart";
import "package:ulido/logic/action/action_service.dart";
import "package:ulido/logic/licenses.dart";
import "package:ulido/static/styles/icons/ui_icons.dart";
import "package:ulido/utils/platform.dart";
import "package:ulido/view/component/button/copy.dart";
import "package:ulido/view/navigation/router.dart";
import "package:ulido/view/navigation/routes.dart";

import "../helpers/app_generator.dart";

void main() {
  final l10n = AppLocalizationsEn();

  testWidgets("shows the version and the copyright notice, then goes back", (tester) async {
    final db = createTestDatabase();
    final account = CreateOfflineAccount(name: "first");
    await ActionService(db).run(account);
    final container = await pumpTestApp(tester, db);
    String location() => container.read(routerProvider).state.uri.path;

    await tester.tap(find.byIcon(UIIcons.menu));
    await tester.pumpAndSettle();
    await tester.tap(find.text(l10n.aboutTitle));
    await tester.pumpAndSettle();

    expect(location(), AppRoutes.about.path);
    expect(find.text(testVersion), findsOneWidget);
    expect(find.text("dev"), findsOneWidget);
    expect(find.text(architecture!), findsOneWidget);
    // written here too: ADDITIONAL_TERMS.md requires exactly this text
    expect(find.text("Copyright © 2023 Ulido contributors, https://ulido.org"), findsOneWidget);

    String? copied;
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(SystemChannels.platform, (
      call,
    ) async {
      if (call.method == "Clipboard.setData") {
        copied = (call.arguments as Map)["text"] as String;
      }
      return null;
    });
    final button = find.byType(CopyButton);
    final size = tester.getSize(button);
    await tester.tap(button);
    await tester.pumpAndSettle();
    expect(copied, startsWith("Ulido Dev\nVersion: $testVersion\nChannel: dev\nPlatform: "));
    expect(copied, contains("\nArchitecture: $architecture"));
    expect(find.text(l10n.copiedButton), findsOneWidget);
    expect(tester.getSize(button), size);

    await tester.pump(CopyButton.copiedDuration);
    expect(find.text(l10n.copiedButton), findsNothing);
    expect(find.text(l10n.copyButton), findsOneWidget);

    await tester.tap(find.byIcon(UIIcons.back));
    await tester.pumpAndSettle();
    expect(location(), AppRoutes.lists.location(account.accountId));
  });

  testWidgets("has the licenses that Flutter does not find by itself", (tester) async {
    final licenses = await tester.runAsync(() => loadLicenses().toList());
    String text(LicenseEntry license) => license.paragraphs.map((p) => p.text).join("\n");

    expect(licenses!.map((l) => l.packages.single), ["Ulido", "Inter", "Noto"]);
    expect(text(licenses.first), contains("GNU AFFERO GENERAL PUBLIC LICENSE"));
    expect(text(licenses.first), contains("Microsoft Visual C++ runtime"));
    for (final font in licenses.skip(1)) {
      expect(text(font), contains("SIL OPEN FONT LICENSE"));
    }

    final paragraphs = licenses.first.paragraphs.map((p) => p.text);
    expect(paragraphs, contains("Additional terms"));
    expect(paragraphs, contains("• clearly identify it as a modified version,"));
    expect(text(licenses.first), isNot(contains("](")));
  });
}
