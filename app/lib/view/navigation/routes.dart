sealed class AppRoutes {
  static const home = HomeRoute._();
  static const authenticate = AuthenticateRoute._();
  static const lists = ListsRoute._();
  static const list = ListRoute._();
  static const item = ItemRoute._();
}

sealed class AppRoute {
  static const separator = "/";
  static const parameter = ":";

  String get path;
}

/// Redirects to the lists of the selected account.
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

/// The top-level lists of an account.
class ListsRoute implements AppRoute {
  static const _prefix = "${AppRoute.separator}accounts";
  static const pathParameter = "account";

  @override
  final String path =
      "$_prefix${AppRoute.separator}${AppRoute.parameter}$pathParameter";

  const ListsRoute._();

  String location(String accountId) =>
      "$_prefix${AppRoute.separator}$accountId";
}

/// The content of a top-level list, sub-route of [ListsRoute].
class ListRoute implements AppRoute {
  static const pathParameter = "list";

  @override
  final String path = "${AppRoute.parameter}$pathParameter";

  const ListRoute._();

  String location(String accountId, String listId) =>
      "${AppRoutes.lists.location(accountId)}${AppRoute.separator}$listId";
}

/// The content of an item at any depth in a list, sub-route of [ListsRoute].
///
/// The items between the list and the opened one are not part of the location,
/// they are always resolved from the database.
class ItemRoute implements AppRoute {
  static const pathParameter = "item";

  @override
  final String path =
      "${AppRoute.parameter}${ListRoute.pathParameter}${AppRoute.separator}${AppRoute.parameter}$pathParameter";

  const ItemRoute._();

  /// Gives the location of the list if [itemId] is the list itself.
  String location(String accountId, String listId, String itemId) {
    final listLocation = AppRoutes.list.location(accountId, listId);

    return itemId == listId
        ? listLocation
        : "$listLocation${AppRoute.separator}$itemId";
  }
}
