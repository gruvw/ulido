import "package:flutter/foundation.dart";

/// Centralized build option parser
/// Set build option using `--dart-define=<BUILD_OPTION>=true`
abstract class BuildOptions {
  /// Delete and create a fresh DB on each start in debug mode if true
  /// On the web, reloading the page is not enough: the browser has to be restarted
  static const debugEraseDB =
      bool.fromEnvironment(
        "DEBUG_ERASE_DB",
        defaultValue: false,
      ) &&
      kDebugMode;

  /// Fill the DB with sample data if it has no account in debug mode if true
  static const debugSampleData =
      bool.fromEnvironment(
        "DEBUG_SAMPLE_DATA",
        defaultValue: false,
      ) &&
      kDebugMode;
}
