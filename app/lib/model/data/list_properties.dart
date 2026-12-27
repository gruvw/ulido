import "package:ulido/model/data/item.dart";
import "package:ulido/model/data/orderings.dart";

/// A top-level list with its properties.
typedef ListEntry = ({Item item, ListProperties properties});

/// Additional attributes of a top-level list, as seen by an account.
class ListProperties {
  final String accountId;
  final String listId;

  /// Position among the lists of the account.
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

  /// Ordering by done time also stacks the done items.
  bool get stackDone => shouldStackDone || itemsOrdering == ItemsOrdering.done;
}
