// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/icons/ui_icons.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";
import "package:ulido/utils/language.dart";

class TextInput extends HookWidget {
  final TextEditingController? controller;
  final String? label;
  final String? placeholder;
  final String? errorText;
  final bool? obscureText;
  final TextCapitalization? capitalization;
  final bool autoFocus;
  final bool wrap;
  final void Function(String value)? onChanged;

  const TextInput({
    super.key,
    this.label,
    this.placeholder,
    this.controller,
    this.errorText,
    this.obscureText,
    this.onChanged,
    this.capitalization,
    this.wrap = false,
    this.autoFocus = false,
  });

  @override
  Widget build(BuildContext context) {
    final textController = controller ?? useTextEditingController();
    final focus = useFocusNode();
    useListenable(focus);

    // the clear button appears and disappears with the text
    useListenable(textController);
    final isEmpty = textController.text.isEmpty;

    final obscured = useState(obscureText);
    final shouldObscure = obscured.value ?? false;

    // no error before the user has typed anything
    final hasError = errorText != null && !(focus.hasFocus && isEmpty);

    final clearButton = IconButton(
      onPressed: () {
        textController.clear();
        onChanged?.call(textController.text);
      },
      color: UIColors.primary,
      icon: const Icon(UIIcons.clear),
      visualDensity: VisualDensity.compact,
    );

    final visibilityButton = IconButton(
      onPressed: () {
        obscured.value = obscured.value?.nmap((v) => !v);
      },
      color: UIColors.primary,
      icon: Icon(shouldObscure ? UIIcons.hidden : UIIcons.visible),
      visualDensity: VisualDensity.compact,
    );

    return TextField(
      focusNode: focus,
      textCapitalization: capitalization ?? TextCapitalization.none,
      autofocus: autoFocus,
      controller: textController,
      obscureText: shouldObscure,
      enableSuggestions: !shouldObscure,
      autocorrect: !shouldObscure,
      style: UITexts.normal,
      cursorColor: UIColors.primary,
      onChanged: onChanged,
      maxLines: wrap ? null : 1,
      decoration: InputDecoration(
        contentPadding: const EdgeInsets.symmetric(
          vertical: TextInputLayout.contentVerticalPadding,
          horizontal: TextInputLayout.contentHorizontalPadding,
        ),
        errorMaxLines: TextInputLayout.errorMaxLines,
        hintText: placeholder,
        labelText: label,
        errorText: hasError ? errorText : null,
        enabledBorder: _border,
        focusedBorder: _border,
        errorBorder: _errorBorder,
        focusedErrorBorder: _errorBorder,
        focusColor: UIColors.primary,
        labelStyle: UITexts.normal.apply(
          color: UIColors.hintText,
        ),
        floatingLabelStyle: UITexts.normal.apply(
          color: hasError ? UIColors.danger : UIColors.primary,
        ),
        errorStyle: UITexts.sub.apply(
          color: UIColors.danger,
        ),
        hintStyle: UITexts.normal.apply(
          color: UIColors.hintText,
        ),
        suffixIcon: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (!isEmpty) clearButton,
            if (obscureText != null) visibilityButton,
          ],
        ),
      ),
    );
  }
}

const _border = OutlineInputBorder(
  borderSide: BorderSide(
    color: UIColors.primary,
    width: TextInputLayout.borderWidth,
  ),
);

const _errorBorder = OutlineInputBorder(
  borderSide: BorderSide(
    color: UIColors.danger,
    width: TextInputLayout.borderWidth,
  ),
);
