// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

// these functions must be fast, they often run on every key press

import "package:ulido/i18n/l10n/gen-l10n/ulido_localizations.dart";
import "package:ulido/static/values.dart";
import "package:ulido/utils/compare.dart";

typedef ValidationFunction<T> = ValidationResult Function(T input);

ValidationFunction<T> alwaysValid<T>(void Function(T input) callback) {
  return (input) {
    callback(input);
    return ValidResult();
  };
}

sealed class ValidationResult {
  String? get errorMessage => switch (this) {
    ValidResult() => null,
    InvalidResult(errorMessage: final m) => m,
  };

  bool get isValid => this is ValidResult;
}

class ValidResult extends ValidationResult {}

class InvalidResult extends ValidationResult {
  @override
  final String? errorMessage;

  InvalidResult({required this.errorMessage});
}

final _offlineNamePattern = RegExp(r"^\w*$");

/// [usedNames] are the names of the other offline accounts.
ValidationFunction<String> validOfflineAccountName(
  AppLocalizations l10n,
  Iterable<String> usedNames,
) {
  return (name) {
    if (name.isEmpty) {
      return InvalidResult(errorMessage: l10n.validationAccountMissing);
    }

    if (name.length < AccountNameLimits.minLength || name.length > AccountNameLimits.maxLength) {
      return InvalidResult(
        errorMessage: l10n.validationAccountLength(
          min: AccountNameLimits.minLength,
          max: AccountNameLimits.maxLength,
        ),
      );
    }

    if (!_offlineNamePattern.hasMatch(name)) {
      return InvalidResult(errorMessage: l10n.validationAccountContent);
    }

    if (usedNames.any((usedName) => relaxedTextEqual(name, usedName))) {
      return InvalidResult(errorMessage: l10n.validationAccountExists);
    }

    return ValidResult();
  };
}

ValidationFunction<String> validListTitle(AppLocalizations l10n) {
  return (title) {
    if (title.isEmpty) {
      return InvalidResult(errorMessage: l10n.validationTitleMissing);
    }

    return ValidResult();
  };
}

ValidationFunction<String> validItemText(AppLocalizations l10n) {
  return (text) {
    if (text.isEmpty) {
      return InvalidResult(errorMessage: l10n.validationTextMissing);
    }

    return ValidResult();
  };
}
