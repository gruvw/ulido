// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/static/layouts.dart";

class ExtendedScrollView extends StatelessWidget {
  final Widget child;

  const ExtendedScrollView({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          child,
          const SizedBox(
            height: UILayout.scrollOff,
          ),
        ],
      ),
    );
  }
}
