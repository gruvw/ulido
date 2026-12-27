import "package:uuid/uuid.dart";

/// Generates a unique id on the device, so that data can be created offline.
///
/// UUIDv7 are ordered by creation time, which is efficient to index in databases.
String generateId() => const Uuid().v7();
