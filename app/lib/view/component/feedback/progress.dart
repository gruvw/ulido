// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/static/styles/ui_colors.dart";

class InfiniteProgressFeedback extends StatelessWidget {
  const InfiniteProgressFeedback({super.key});

  @override
  Widget build(BuildContext context) {
    return const CircularProgressIndicator(
      color: UIColors.primary,
    );
  }
}
