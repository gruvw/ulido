// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:ulido/logic/action/account_actions.dart";
import "package:ulido/logic/action/action_service.dart";
import "package:ulido/logic/action/item_actions.dart";
import "package:ulido/logic/action/list_actions.dart";
import "package:ulido/model/data/collection_type.dart";
import "package:ulido/state/persistence/database/core/database.dart";

Future<void> createSampleData(Database db) async {
  if (await db.queries.getHomeAccountId() != null) return;

  final actions = ActionService(db);

  final account = CreateOfflineAccount(name: "sample_account");
  await actions.run(account);

  Future<String> createList(String title, CollectionType type) async {
    final list = CreateList(
      accountId: account.accountId,
      title: title,
      type: type,
    );
    await actions.run(list);

    return list.listId;
  }

  Future<String> createItem(
    String parentId,
    String content, {
    bool isDone = false,
  }) async {
    final item = CreateItem(parentId: parentId, content: content);
    await actions.run(item);
    if (isDone) {
      await actions.run(SetItemDone(itemId: item.itemId, isDone: true));
    }

    return item.itemId;
  }

  final groceries = await createList("Groceries", CollectionType.check);
  final fruits = await createItem(groceries, "Fruits");
  await createItem(fruits, "Apples");
  await createItem(fruits, "Bananas", isDone: true);
  final berries = await createItem(fruits, "Berries");
  await createItem(berries, "Strawberries");
  await createItem(berries, "Blueberries");
  await createItem(groceries, "Bread", isDone: true);
  await createItem(groceries, "Milk");

  final recipe = await createList("Pancakes recipe", CollectionType.ordered);
  await createItem(recipe, "Mix the flour, the eggs and the milk");
  await createItem(recipe, "Let the dough rest for 30 minutes");
  await createItem(recipe, "Cook in a hot pan");

  final ideas = await createList("Ideas", CollectionType.unordered);
  await createItem(
    ideas,
    "An item with a very long text, to check how the application displays the items that do not fit on a single line",
  );

  await createList("Empty list", CollectionType.check);
}
