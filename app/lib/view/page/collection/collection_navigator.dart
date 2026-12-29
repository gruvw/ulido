// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter_hooks/flutter_hooks.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/state/persistence/providers.dart";
import "package:ulido/view/navigation/routes.dart";
import "package:ulido/view/page/collection/collection_page.dart";
import "package:ulido/view/page/loading_page.dart";

/// The stack of pages is the path of the item in the database, so going back always leads to its
/// parent, no matter how it was opened.
class CollectionNavigator extends HookConsumerWidget {
  final String accountId;
  final String listId;

  /// The same as [listId] when the list itself is opened.
  final String itemId;

  const CollectionNavigator({
    super.key,
    required this.accountId,
    required this.listId,
    required this.itemId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final navigatorKey = useMemoized(GlobalKey<NavigatorState>.new);

    // keep the previous pages while loading, or until the router leaves a deleted item
    final pagesRef = useRef(const <String>[]);
    final itemPath = ref.watch(itemPathProvider(itemId)).value ?? const [];
    if (itemPath.isNotEmpty) pagesRef.value = itemPath;
    final pages = pagesRef.value;

    if (pages.isEmpty) return const LoadingPage();

    // only called when the user goes back, not when the location changes
    void onDidRemovePage(Page<Object?> page) {
      final index = pages.indexWhere((id) => ValueKey(id) == page.key);
      if (index > 0) {
        context.go(
          AppRoutes.item.location(accountId, listId, pages[index - 1]),
        );
      }
    }

    return NavigatorPopHandler(
      onPopWithResult: (_) => navigatorKey.currentState?.maybePop(),
      child: Navigator(
        key: navigatorKey,
        pages: [
          for (final id in pages)
            MaterialPage(
              key: ValueKey(id),
              child: CollectionPage(
                accountId: accountId,
                listId: listId,
                collectionId: id,
              ),
            ),
        ],
        onDidRemovePage: onDidRemovePage,
      ),
    );
  }
}
