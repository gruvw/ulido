// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/utils/context_locale.dart";
import "package:ulido/model/data/collection_type.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/view/component/button/outlined.dart";
import "package:ulido/view/component/button/solid.dart";
import "package:ulido/view/component/dialog/cancel_dialog.dart";

class CollectionTypeDialog extends HookWidget {
  final String title;
  final CollectionType initialType;
  final void Function(CollectionType type) onSelected;

  const CollectionTypeDialog({
    super.key,
    required this.title,
    required this.initialType,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final selectedType = useState(initialType);

    final types = CollectionType.values.map(
      (t) => Column(
        children: [
          _CollectionTypeButton(
            type: t,
            selected: selectedType.value == t,
            onPressed: () => selectedType.value = t,
          ),
          if (t != CollectionType.values[CollectionType.values.length - 1])
            const SizedBox(
              height: DialogLayout.buttonsContentSpacing,
            ),
        ],
      ),
    );

    return CancelDialog(
      title: title,
      confirmedText: l10n.selectButton,
      onConfirm: () {
        onSelected(selectedType.value);
        return true;
      },
      body: Center(
        child: Container(
          constraints: const BoxConstraints(
            maxWidth: DialogLayout.buttonsContentMaxWidth,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: types.toList(),
          ),
        ),
      ),
    );
  }
}

class _CollectionTypeButton extends StatelessWidget {
  final CollectionType type;
  final bool selected;
  final VoidCallback onPressed;

  const _CollectionTypeButton({
    required this.type,
    required this.selected,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;

    final content = Row(
      children: [
        Icon(type.icon),
        const SizedBox(width: ButtonLayout.leadingSpacing),
        Expanded(child: Text(type.label(l10n), textAlign: TextAlign.end)),
      ],
    );

    return selected
        ? SolidButtonPrimary(onPressed: onPressed, child: content)
        : OutlinedButtonPrimary(onPressed: onPressed, child: content);
  }
}
