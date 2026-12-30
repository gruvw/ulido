// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:material_ui/material_ui.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";

/// Returns whether to close the dialog, `null` also closes it.
typedef ModalCallback = bool? Function();

VoidCallback modalOnPressed(BuildContext context, ModalCallback? onPressed) {
  return () {
    final shouldPop = onPressed?.call() ?? true;
    if (shouldPop) {
      Navigator.pop(context);
    }
  };
}

class PlainDialog extends StatelessWidget {
  final String title;
  final Widget body;
  final Widget actions;

  const PlainDialog({
    super.key,
    required this.title,
    required this.body,
    required this.actions,
  });

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: const RoundedRectangleBorder(
        side: BorderSide(
          width: DialogLayout.borderWidth,
          color: UIColors.primary,
        ),
        borderRadius: BorderRadius.all(
          Radius.circular(DialogLayout.borderRadius),
        ),
      ),
      insetPadding: const EdgeInsets.symmetric(
        horizontal: DialogLayout.outerHorizontalMargin,
      ),
      child: Container(
        constraints: const BoxConstraints(maxWidth: DialogLayout.maxWidth),
        padding: const EdgeInsets.all(DialogLayout.padding),
        child: IntrinsicWidth(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: UITexts.titleBold),
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    vertical: DialogLayout.bodyVerticalPadding,
                  ),
                  child: body,
                ),
              ),
              actions,
            ],
          ),
        ),
      ),
    );
  }
}
