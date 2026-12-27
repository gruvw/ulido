import "package:ulido/model/data/collection_type.dart";
import "package:ulido/model/data/orderings.dart";

abstract class CoreValues {
  static const databaseName = "ulido";
  static const exportVersion = "0.0.1";

  static const onlineServerDefault = "ulido.org";
  static const offlineServer = "offline";
}

abstract class UIValues {
  static const applicationTitle = "Ulido";
}

abstract class DefaultValues {
  static const collectionType = CollectionType.check;
  static const listsOrdering = ListsOrdering.custom;
  static const itemsOrdering = ItemsOrdering.custom;
  static const shouldReverse = false;
  static const shouldStackDone = true;
  static const isDone = false;
  static const offlineAccountName = "offline_account";
}

abstract class UIPlaceholders {
  static const email = "email@example.com";
  static const accountName = "my_account";
  static const password = "•••••••••••";
}
