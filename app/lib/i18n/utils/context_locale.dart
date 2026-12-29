// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter/widgets.dart";
import "package:ulido/i18n/l10n/gen-l10n/ulido_localizations.dart";

extension ContextLocale on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
