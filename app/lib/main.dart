// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "dart:async";

import "package:flutter/foundation.dart";
import "package:flutter_native_splash/flutter_native_splash.dart";
import "package:flutter_web_plugins/url_strategy.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/logic/licenses.dart";
import "package:ulido/utils/platform.dart";
import "package:ulido/view/application.dart";

void main() {
  // before Flutter adds its own licenses, as the first one is at the top of the list
  LicenseRegistry.addLicense(loadLicenses);

  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  // until the first page is known, see Application
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  usePathUrlStrategy();

  // otherwise, the address of the browser would ignore the pushed pages
  GoRouter.optionURLReflectsImperativeAPIs = true;

  unawaited(protectStorage());

  runApp(
    ProviderScope(
      child: const Application(),
    ),
  );
}
