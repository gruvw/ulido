// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter_hooks/flutter_hooks.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/logic/validation.dart";
import "package:ulido/utils/hooks.dart";
import "package:ulido/view/component/dialog/cancel_dialog.dart";
import "package:ulido/view/component/dialog/plain_dialog.dart";
import "package:ulido/view/component/structure/text_input.dart";

class TextDialog extends HookWidget {
  final String title;
  final String? placeholder;
  final String? initialValue;
  final ValidationFunction<String>? validation;
  final ModalCallback? onCancel;
  final ValidationFunction<String>? onSubmit;
  final String? inputLabel;
  final String? submitText;
  final String? cancelText;
  final TextCapitalization? capitalization;
  final bool wrap;

  const TextDialog({
    super.key,
    required this.title,
    this.placeholder,
    this.initialValue,
    this.validation,
    this.onCancel,
    this.onSubmit,
    this.inputLabel,
    this.submitText,
    this.cancelText,
    this.capitalization,
    this.wrap = false,
  });

  @override
  Widget build(BuildContext context) {
    final offlineNameController = useTextEditingController(
      text: initialValue,
    );

    final validationError = useState<ValidationResult?>(null);
    useListener(() {
      validationError.value = validation?.call(offlineNameController.text);
    }, [offlineNameController]);

    return CancelDialog(
      title: title,
      cancelText: cancelText,
      confirmedText: submitText,
      confirmEnabled: validationError.value?.isValid,
      onCancel: onCancel,
      onConfirm: () {
        // the text is already valid, but onSubmit can still refuse it
        validationError.value = onSubmit?.call(offlineNameController.text);
        return validationError.value?.isValid;
      },
      body: TextInput(
        autoFocus: true,
        wrap: wrap,
        controller: offlineNameController,
        placeholder: placeholder,
        label: inputLabel,
        errorText: validationError.value?.errorMessage,
        capitalization: capitalization,
      ),
    );
  }
}
