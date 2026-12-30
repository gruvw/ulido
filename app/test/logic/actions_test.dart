// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "dart:convert";

import "package:flutter_test/flutter_test.dart";
import "package:ulido/logic/action/account_actions.dart";
import "package:ulido/logic/action/action_service.dart";
import "package:ulido/logic/action/item_actions.dart";
import "package:ulido/logic/action/list_actions.dart";
import "package:ulido/logic/export.dart";
import "package:ulido/logic/sample_data.dart";
import "package:ulido/model/data/collection_type.dart";
import "package:ulido/state/persistence/database/core/database.dart";

import "../helpers/app_generator.dart";

void main() {
  late Database db;
  late ActionService actions;
  late String accountId;

  setUp(() async {
    db = createTestDatabase();
    actions = ActionService(db);

    final account = CreateOfflineAccount(name: "account");
    await actions.run(account);
    accountId = account.accountId;
  });

  Future<String> createList(
    String title, {
    CollectionType type = CollectionType.check,
    String? account,
  }) async {
    final action = CreateList(
      accountId: account ?? accountId,
      title: title,
      type: type,
    );
    await actions.run(action);
    return action.listId;
  }

  Future<String> createItem(String parentId, String content) async {
    final action = CreateItem(parentId: parentId, content: content);
    await actions.run(action);
    return action.itemId;
  }

  Future<int> count() async => (await db.select(db.itemTable).get()).length;

  test("items get the type of their parent and distinct ranks", () async {
    final listId = await createList("list", type: CollectionType.ordered);
    final first = await createItem(listId, "1");
    final second = await createItem(listId, "2");
    final third = await createItem(listId, "3");
    await actions.run(DeleteItem(itemId: first));
    final fourth = await createItem(listId, "4");

    final items = await db.queries.getDescendants(accountId);
    items.sort((a, b) => a.lexoRank.compareTo(b.lexoRank));

    expect(items.map((i) => i.id), [second, third, fourth]);
    expect(items.map((i) => i.lexoRank).toSet(), hasLength(3));
    expect(items.map((i) => i.type).toSet(), {CollectionType.ordered});
  });

  test("deleting an item deletes everything it contains", () async {
    final listId = await createList("list");
    final item = await createItem(listId, "item");
    final kept = await createItem(listId, "kept");
    await createItem(await createItem(item, "nested"), "deeply nested");

    await actions.run(DeleteItem(itemId: item));
    expect(
      (await db.queries.getDescendants(accountId)).map((i) => i.id),
      [kept],
    );

    await actions.run(DeleteItem(itemId: listId));
    expect(await count(), 0);
    expect(await db.select(db.listPropertiesTable).get(), isEmpty);
  });

  test("deleting an account only deletes its own lists", () async {
    final other = CreateOfflineAccount(name: "other");
    await actions.run(other);
    await createItem(await createList("deleted"), "deleted");
    final kept = await createList("kept", account: other.accountId);

    await actions.run(DeleteAccount(accountId: accountId));

    expect(await db.queries.accountExists(accountId), false);
    expect(await count(), 1);
    expect(
      (await db.queries.lists(other.accountId).getSingle()).item.id,
      kept,
    );
  });

  test("actions on deleted targets have no effect", () async {
    final listId = await createList("list");
    await actions.run(DeleteItem(itemId: listId));

    await actions.run(CreateItem(parentId: listId, content: "item"));
    await actions.run(EditItemContent(itemId: listId, content: "new"));
    await actions.run(SetItemDone(itemId: listId, isDone: true));
    await actions.run(
      CreateList(
        accountId: "unknown",
        title: "list",
        type: CollectionType.check,
      ),
    );

    expect(await count(), 0);
  });

  test("a failing action does not change anything", () async {
    final action = CreateList(
      accountId: accountId,
      title: "list",
      type: CollectionType.check,
    );
    await actions.run(action);

    // same ids
    await expectLater(actions.run(action), throwsA(anything));
    expect(await count(), 1);
  });

  test("erasing gives an empty and working database", () async {
    await db.customStatement("CREATE TABLE old_table (id TEXT)");
    await db.erase();
    expect(await db.queries.getHomeAccountId(), null);

    Future<List<String>> schema(Database db) => db
        .customSelect("SELECT name FROM sqlite_master ORDER BY name")
        .map((row) => row.read<String>("name"))
        .get();
    expect(await schema(db), await schema(createTestDatabase()));
  });

  test("sample data is only created without account", () async {
    await createSampleData(db);
    expect(await count(), 0);

    await db.erase();
    await createSampleData(db);
    final created = await count();
    expect(created, greaterThan(0));

    await createSampleData(db);
    expect(await count(), created);
  });

  test("exports nested items with any character", () async {
    final listId = await createList("Liste d'été 日本 🎉");
    final item = await createItem(listId, "item");
    await createItem(item, "nested");
    await actions.run(SetItemDone(itemId: item, isDone: true));

    final json = jsonDecode(
      utf8.decode(await exportAccount(db, accountId)),
    ) as Map<String, dynamic>;
    final list = (json["lists"] as List).single;

    expect(list["title"], "Liste d'été 日本 🎉");
    expect(list["items"].single["text"], "item");
    expect(list["items"].single["isDone"], true);
    expect(list["items"].single["subitems"].single["text"], "nested");
  });
}
