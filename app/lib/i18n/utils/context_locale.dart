import "package:flutter/widgets.dart";
import "package:ulido/i18n/l10n/gen-l10n/ulido_localizations.dart";

extension ContextLocale on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
