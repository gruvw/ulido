import "package:ulido/model/data/collection_type.dart";

/// A node in the tree of items, any item can contain other items.
///
/// An item without parent is a top-level list, it has additional attributes
/// stored in its `ListProperties`.
class Item {
  final String id;
  final String? parentId;

  final String content;
  final CollectionType type;

  /// Position among the items of the same parent.
  /// Not used by top-level lists, which are ranked by their `ListProperties`.
  final String lexoRank;

  final bool isDone;
  final DateTime doneTime;
  final DateTime creationTime;
  final DateTime editionTime;

  const Item({
    required this.id,
    required this.parentId,
    required this.content,
    required this.type,
    required this.lexoRank,
    required this.isDone,
    required this.doneTime,
    required this.creationTime,
    required this.editionTime,
  });
}
