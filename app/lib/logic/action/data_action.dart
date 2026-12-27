import "package:ulido/state/persistence/database/core/database.dart";

/// A change requested on the user data, the only way to modify it.
///
/// Actions hold everything that is not already in the database (including
/// generated ids and the current time), so that applying the same action on the
/// same data always gives the same result, here or on another device.
abstract class DataAction {
  const DataAction();

  /// Applies the change to the local database, executed in a transaction.
  ///
  /// Must have no effect if the target does not exist (anymore), it could have
  /// been deleted between the request and the execution of the action.
  Future<void> apply(Database db);
}
