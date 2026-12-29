// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "dart:ffi";

/// The one the application was built for: another one can run it, such as a Mac with Rosetta.
String? get architecture => Abi.current().toString().split("_").last;
