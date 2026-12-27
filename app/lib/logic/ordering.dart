import "package:ulido/model/data/account.dart";
import "package:ulido/model/data/collection_type.dart";
import "package:ulido/model/data/item.dart";
import "package:ulido/model/data/list_properties.dart";
import "package:ulido/model/data/orderings.dart";

/// Compares lists of the same [account].
Comparator<ListEntry> listsOrdering(Account account) {
  final direction = account.shouldReverseOrder ? -1 : 1;

  return (l1, l2) {
    final (i1, i2) = (l1.item, l2.item);

    return direction *
        switch (account.listsOrdering) {
          ListsOrdering.alphabetical => i1.content.compareTo(i2.content),
          ListsOrdering.creation => i1.creationTime.compareTo(i2.creationTime),
          ListsOrdering.edition => i1.editionTime.compareTo(i2.editionTime),
          ListsOrdering.custom => l1.properties.lexoRank.compareTo(
            l2.properties.lexoRank,
          ),
        };
  };
}

/// Compares items of the same parent (of type [parentType]), in a list with [properties].
Comparator<Item> itemsOrdering(
  ListProperties properties,
  CollectionType parentType,
) {
  final stackDone = parentType == CollectionType.check && properties.stackDone;
  // done items are stacked at the top when ordering by done time, at the bottom otherwise
  final doneFirst = properties.itemsOrdering == ItemsOrdering.done;
  final direction = properties.shouldReverseOrder ? -1 : 1;

  return (i1, i2) {
    if (stackDone && i1.isDone != i2.isDone) {
      return i1.isDone == doneFirst ? -1 : 1;
    }

    return direction *
        switch (properties.itemsOrdering) {
          ItemsOrdering.alphabetical => i1.content.toLowerCase().compareTo(
            i2.content.toLowerCase(),
          ),
          ItemsOrdering.custom => i1.lexoRank.compareTo(i2.lexoRank),
          ItemsOrdering.creation => i1.creationTime.compareTo(i2.creationTime),
          // most recent first
          ItemsOrdering.edition => i2.editionTime.compareTo(i1.editionTime),
          ItemsOrdering.done => i1.doneTime.compareTo(i2.doneTime),
        };
  };
}
