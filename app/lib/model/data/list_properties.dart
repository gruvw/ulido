// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:ulido/model/data/item.dart";
import "package:ulido/model/data/orderings.dart";

typedef ListEntry = ({Item item, ListProperties properties});

class ListProperties {
  final String accountId;
  final String listId;

  final String lexoRank;

  final ItemsOrdering itemsOrdering;
  final bool shouldReverseOrder;
  final bool shouldStackDone;

  const ListProperties({
    required this.accountId,
    required this.listId,
    required this.lexoRank,
    required this.itemsOrdering,
    required this.shouldReverseOrder,
    required this.shouldStackDone,
  });

  bool get stackDone => shouldStackDone || itemsOrdering == ItemsOrdering.done;
}
