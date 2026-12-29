// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

sealed class AppRoutes {
  static const home = HomeRoute._();
  static const authenticate = AuthenticateRoute._();
  static const about = AboutRoute._();
  static const lists = ListsRoute._();
  static const list = ListRoute._();
  static const item = ItemRoute._();
}

sealed class AppRoute {
  static const separator = "/";
  static const parameter = ":";

  String get path;
}

class HomeRoute implements AppRoute {
  @override
  final String path = AppRoute.separator;

  const HomeRoute._();
}

class AuthenticateRoute implements AppRoute {
  @override
  final String path = "${AppRoute.separator}authenticate";

  const AuthenticateRoute._();
}

class AboutRoute implements AppRoute {
  @override
  final String path = "${AppRoute.separator}about";

  const AboutRoute._();
}

class ListsRoute implements AppRoute {
  static const _prefix = "${AppRoute.separator}accounts";
  static const pathParameter = "account";

  @override
  final String path = "$_prefix${AppRoute.separator}${AppRoute.parameter}$pathParameter";

  const ListsRoute._();

  String location(String accountId) => "$_prefix${AppRoute.separator}$accountId";
}

class ListRoute implements AppRoute {
  static const pathParameter = "list";

  @override
  final String path = "${AppRoute.parameter}$pathParameter";

  const ListRoute._();

  String location(String accountId, String listId) =>
      "${AppRoutes.lists.location(accountId)}${AppRoute.separator}$listId";
}

/// Without the items between the list and the opened one, which could exceed the maximum length of
/// an address: they come from the database.
class ItemRoute implements AppRoute {
  static const pathParameter = "item";

  @override
  final String path =
      "${AppRoute.parameter}${ListRoute.pathParameter}${AppRoute.separator}${AppRoute.parameter}$pathParameter";

  const ItemRoute._();

  String location(String accountId, String listId, String itemId) {
    final listLocation = AppRoutes.list.location(accountId, listId);

    return itemId == listId ? listLocation : "$listLocation${AppRoute.separator}$itemId";
  }
}
