// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:ulido/model/data/collection_type.dart";

/// An item without parent is a top-level list, with more attributes in its `ListProperties`.
class Item {
  final String id;
  final String? parentId;

  final String content;
  final CollectionType type;

  /// Not used by the top-level lists, which are ranked by their `ListProperties`.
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
