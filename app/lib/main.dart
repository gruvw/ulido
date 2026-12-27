import "package:flutter_native_splash/flutter_native_splash.dart";
import "package:flutter_web_plugins/url_strategy.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/view/application.dart";

void main() {
  final widgetsBinding = WidgetsFlutterBinding.ensureInitialized();

  // preserve the splash screen for initialization
  FlutterNativeSplash.preserve(widgetsBinding: widgetsBinding);

  usePathUrlStrategy();

  // set browser URL when pushing routes
  GoRouter.optionURLReflectsImperativeAPIs = true;

  runApp(
    ProviderScope(
      child: const Application(),
    ),
  );
}
