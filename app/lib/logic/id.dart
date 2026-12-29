// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:uuid/uuid.dart";

/// Generated on the device, to create data offline. UUIDv7 are ordered by creation time, which
/// databases index efficiently.
String generateId() => const Uuid().v7();
