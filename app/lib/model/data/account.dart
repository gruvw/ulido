// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:ulido/model/data/orderings.dart";
import "package:ulido/static/values.dart";

class Account {
  final String id;
  final String name;
  final String server;

  final ListsOrdering listsOrdering;
  final bool shouldReverseOrder;

  const Account({
    required this.id,
    required this.name,
    required this.server,
    required this.listsOrdering,
    required this.shouldReverseOrder,
  });

  bool get isOffline => server == CoreValues.offlineServer;
}
