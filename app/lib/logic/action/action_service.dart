import "package:ulido/logic/action/data_action.dart";
import "package:ulido/state/persistence/database/core/database.dart";

/// Executes the actions on the local database, the UI then reacts to the changed data.
///
/// This is the entry point for the synchronization of online accounts:
/// - [run] will also add the action to the queue of changes to send to the
///   server, in the same transaction (never for offline accounts, their data
///   must stay on the device).
/// - changes received from the server will be applied without being queued.
class ActionService {
  final Database _db;

  const ActionService(this._db);

  Future<void> run(DataAction action) {
    return _db.transaction(() => action.apply(_db));
  }
}
