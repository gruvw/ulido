// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:ulido/state/persistence/database/core/database.dart";

/// Holds everything that is not in the database, such as the generated ids and the current time: it
/// must always give the same result on the same data, on any device.
abstract class DataAction {
  const DataAction();

  /// Always called in a transaction. Must do nothing if the target does not exist anymore, it could
  /// have been deleted since the action was created.
  Future<void> apply(Database db);
}
