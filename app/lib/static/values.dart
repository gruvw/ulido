// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:ulido/model/data/collection_type.dart";
import "package:ulido/model/data/orderings.dart";
import "package:ulido/static/build_options.dart";

abstract class CoreValues {
  static const databaseName = "ulido";
  static const exportVersion = "0.0.1";

  static const onlineServerDefault = "ulido.org";
  static const offlineServer = "offline";
}

abstract class Links {
  static const website = "https://ulido.org";
  static const sourceCode = "https://github.com/gruvw/ulido";
  static const license = "$sourceCode/blob/main/LICENSE";
  static const additionalTerms = "$sourceCode/blob/main/ADDITIONAL_TERMS.md";
}

abstract class UIValues {
  static const applicationTitle = BuildOptions.applicationName;

  /// Required as it is by ADDITIONAL_TERMS.md, never translate it.
  static const copyright = "Copyright © 2023 Ulido contributors, ${Links.website}";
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

abstract class AccountNameLimits {
  static const minLength = 2;
  static const maxLength = 20;
}

abstract class UIPlaceholders {
  static const email = "email@example.com";
  static const accountName = "my_account";
  static const password = "•••••••••••";
}
