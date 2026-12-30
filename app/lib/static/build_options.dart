// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter/foundation.dart";

/// Given when building or running, with `--dart-define=<option>=<value>`.
abstract class BuildOptions {
  /// Different for each channel, given by `app/scripts/build/`.
  static const applicationName = String.fromEnvironment(
    "ULIDO_NAME",
    defaultValue: "Ulido Dev",
  );

  static const channel = String.fromEnvironment(
    "ULIDO_CHANNEL",
    defaultValue: "dev",
  );

  static const isDev = channel == "dev";

  /// Empty when the application was not built by `app/scripts/build/`. Tells the betas apart, as they
  /// all have the same version.
  static const commit = String.fromEnvironment("ULIDO_COMMIT");

  /// On the web, reloading the page is not enough: the browser has to be restarted.
  static const debugEraseDB =
      bool.fromEnvironment(
        "DEBUG_ERASE_DB",
        defaultValue: false,
      ) &&
      kDebugMode;

  static const debugSampleData =
      bool.fromEnvironment(
        "DEBUG_SAMPLE_DATA",
        defaultValue: false,
      ) &&
      kDebugMode;
}
