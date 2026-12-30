// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter_hooks/flutter_hooks.dart";
import "package:flutter_native_splash/flutter_native_splash.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/l10n/gen-l10n/ulido_localizations.dart";
import "package:ulido/static/styles/ui_text.dart";
import "package:ulido/static/styles/ui_themes.dart";
import "package:ulido/static/values.dart";
import "package:ulido/view/component/structure/app_scroll_behavior.dart";
import "package:ulido/view/navigation/router.dart";

class Application extends HookConsumerWidget {
  const Application({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    // the first route is only known once the database has answered
    useEffect(() {
      final delegate = router.routerDelegate;
      delegate.addListener(FlutterNativeSplash.remove);

      return () => delegate.removeListener(FlutterNativeSplash.remove);
    }, [router]);

    return MaterialApp.router(
      title: UIValues.applicationTitle,
      debugShowCheckedModeBanner: false,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        ...GlobalMaterialLocalizations.delegates,
      ],
      supportedLocales: AppLocalizations.supportedLocales,
      theme: ThemeData(
        fontFamily: UITexts.fontFamily,
        colorScheme: UIThemes.colorScheme,
        listTileTheme: UIThemes.listTileTheme,
        textSelectionTheme: UIThemes.textSelectionTheme,
        visualDensity: VisualDensity.compact,
      ),
      scrollBehavior: AppScrollBehavior(),
      routerConfig: router,
    );
  }
}
