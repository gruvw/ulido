// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter/foundation.dart";

export "architecture/web.dart" if (dart.library.io) "architecture/native.dart";
export "storage/web.dart" if (dart.library.io) "storage/native.dart";

String get platformName => kIsWeb
    ? "Web"
    : switch (defaultTargetPlatform) {
        TargetPlatform.android => "Android",
        TargetPlatform.fuchsia => "Fuchsia",
        TargetPlatform.iOS => "iOS",
        TargetPlatform.linux => "Linux",
        TargetPlatform.macOS => "macOS",
        TargetPlatform.windows => "Windows",
      };
