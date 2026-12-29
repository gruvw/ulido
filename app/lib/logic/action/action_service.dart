// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:ulido/logic/action/data_action.dart";
import "package:ulido/state/persistence/database/core/database.dart";

class ActionService {
  final Database _db;

  const ActionService(this._db);

  Future<void> run(DataAction action) {
    return _db.transaction(() => action.apply(_db));
  }
}
