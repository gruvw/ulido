// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter_slidable/flutter_slidable.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/static/layouts.dart";

class CollectionView extends StatelessWidget {
  final int length;
  final Widget Function(BuildContext context, int index) builder;

  const CollectionView({
    super.key,
    required this.length,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return SlidableAutoCloseBehavior(
      child: ReorderableListView.builder(
        footer: const SizedBox(height: CollectionLayout.listViewScrollOff),
        itemCount: length,
        buildDefaultDragHandles: false,
        // TODO save the new order, see "Lexoranking" in docs/roadmap.md
        onReorderItem: (oldIndex, newIndex) {},
        itemBuilder: builder,
      ),
    );
  }
}
