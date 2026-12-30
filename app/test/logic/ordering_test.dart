// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:collection/collection.dart";
import "package:flutter_test/flutter_test.dart";
import "package:ulido/logic/lexo_rank.dart";
import "package:ulido/logic/ordering.dart";
import "package:ulido/model/data/collection_type.dart";
import "package:ulido/model/data/item.dart";
import "package:ulido/model/data/list_properties.dart";
import "package:ulido/model/data/orderings.dart";

Item _item(String content, String rank, {int time = 0, bool isDone = false}) {
  final date = DateTime.fromMillisecondsSinceEpoch(time);

  return Item(
    id: content,
    parentId: "list",
    content: content,
    type: CollectionType.check,
    lexoRank: rank,
    isDone: isDone,
    doneTime: date,
    creationTime: date,
    editionTime: date,
  );
}

void main() {
  final items = [
    _item("b", "000000", time: 3, isDone: true),
    _item("C", "000001", time: 1),
    _item("a", "000002", time: 2),
  ];

  String sorted(
    ItemsOrdering ordering, {
    bool reverse = false,
    bool stackDone = false,
    CollectionType type = CollectionType.check,
  }) {
    final properties = ListProperties(
      accountId: "account",
      listId: "list",
      lexoRank: "000000",
      itemsOrdering: ordering,
      shouldReverseOrder: reverse,
      shouldStackDone: stackDone,
    );

    return items.sorted(itemsOrdering(properties, type)).map((i) => i.content).join();
  }

  test("items orderings", () {
    expect(sorted(ItemsOrdering.custom), "bCa");
    expect(sorted(ItemsOrdering.custom, reverse: true), "aCb");
    expect(sorted(ItemsOrdering.alphabetical), "abC");
    expect(sorted(ItemsOrdering.creation), "Cab");
    expect(sorted(ItemsOrdering.edition), "baC");
  });

  test("done items are stacked in checklists only", () {
    expect(sorted(ItemsOrdering.custom, stackDone: true), "Cab");
    expect(sorted(ItemsOrdering.custom, stackDone: true, reverse: true), "aCb");
    expect(sorted(ItemsOrdering.done), "bCa");
    expect(
      sorted(
        ItemsOrdering.custom,
        stackDone: true,
        type: CollectionType.unordered,
      ),
      "bCa",
    );
  });

  test("ranks are increasing and leave space for insertions", () {
    final ranks = [lexoRankAfter(null)];
    for (var i = 0; i < 2000; i++) {
      ranks.add(lexoRankAfter(ranks.last));
    }

    expect(ranks.isSorted((a, b) => a.compareTo(b)), true);
    expect(ranks.toSet(), hasLength(ranks.length));

    final between = "${ranks[0]}i";
    expect(between.compareTo(ranks[0]), greaterThan(0));
    expect(between.compareTo(ranks[1]), lessThan(0));
    expect(lexoRankAfter(between), ranks[1]);
  });
}
