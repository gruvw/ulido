// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/logic/event_notifier.dart";
import "package:ulido/state/persistence/providers.dart";
import "package:ulido/view/navigation/routes.dart";
import "package:ulido/view/page/about/about_page.dart";
import "package:ulido/view/page/authenticate/authenticate_page.dart";
import "package:ulido/view/page/collection/collection_navigator.dart";
import "package:ulido/view/page/lists/lists_page.dart";
import "package:ulido/view/page/loading_page.dart";

/// When what is displayed gets deleted, the routes redirect to what contained it: the pages must
/// not navigate after a deletion.
final routerProvider = Provider<GoRouter>((ref) {
  final queries = ref.watch(dbProvider).queries;

  final deletions = EventNotifier();
  final subscription = queries.watchDeletions().listen((_) => deletions.fire());

  Future<String?> redirectList(GoRouterState state) async {
    final accountId = _accountId(state);
    final exists = await queries.isListOf(
      accountId: accountId,
      listId: _listId(state),
    );

    return exists ? null : AppRoutes.lists.location(accountId);
  }

  // kept here, as the database does not know the parents of an item anymore once it is deleted
  var openedItemPath = <String>[];

  Future<String?> redirectItem(GoRouterState state) async {
    final accountId = _accountId(state);
    final listId = _listId(state);
    final itemId = _itemId(state)!;

    final itemPath = await queries.itemPath(itemId).get();
    if (itemPath.firstOrNull == listId) {
      openedItemPath = itemPath;
      return null;
    }

    if (openedItemPath.lastOrNull == itemId) {
      for (final parentId in openedItemPath.reversed.skip(1)) {
        if (await queries.getItem(parentId) != null) {
          return AppRoutes.item.location(accountId, listId, parentId);
        }
      }
    }

    return AppRoutes.list.location(accountId, listId);
  }

  final router = GoRouter(
    initialLocation: AppRoutes.home.path,
    refreshListenable: deletions,
    errorBuilder: (context, state) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(AppRoutes.home.path);
      });

      return const LoadingPage();
    },
    routes: [
      GoRoute(
        path: AppRoutes.home.path,
        redirect: (context, state) async {
          final accountId = await queries.getHomeAccountId();

          return accountId == null
              ? AppRoutes.authenticate.path
              : AppRoutes.lists.location(accountId);
        },
      ),
      GoRoute(
        path: AppRoutes.authenticate.path,
        builder: (context, state) => const AuthenticatePage(),
      ),
      GoRoute(
        path: AppRoutes.about.path,
        builder: (context, state) => const AboutPage(),
      ),
      GoRoute(
        path: AppRoutes.lists.path,
        redirect: (context, state) async {
          final exists = await queries.accountExists(_accountId(state));

          return exists ? null : AppRoutes.home.path;
        },
        builder: (context, state) {
          final accountId = _accountId(state);

          return ListsPage(key: ValueKey(accountId), accountId: accountId);
        },
        routes: [
          GoRoute(
            path: AppRoutes.list.path,
            redirect: (context, state) => redirectList(state),
            pageBuilder: _collectionPage,
          ),
          GoRoute(
            path: AppRoutes.item.path,
            redirect: (context, state) async =>
                await redirectList(state) ?? await redirectItem(state),
            pageBuilder: _collectionPage,
          ),
        ],
      ),
    ],
  );

  ref.onDispose(() {
    subscription.cancel();
    router.dispose();
    deletions.dispose();
  });

  return router;
});

String _accountId(GoRouterState state) => state.pathParameters[ListsRoute.pathParameter]!;

String _listId(GoRouterState state) => state.pathParameters[ListRoute.pathParameter]!;

String? _itemId(GoRouterState state) => state.pathParameters[ItemRoute.pathParameter];

/// The list and item routes share the same page, it holds the stack of opened items.
Page<void> _collectionPage(BuildContext context, GoRouterState state) {
  final listId = _listId(state);

  return MaterialPage(
    key: ValueKey(listId),
    child: CollectionNavigator(
      accountId: _accountId(state),
      listId: listId,
      itemId: _itemId(state) ?? listId,
    ),
  );
}
