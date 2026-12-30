// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter/widgets.dart";
import "package:ulido/i18n/l10n/gen-l10n/ulido_localizations.dart";
import "package:ulido/static/styles/icons/ui_icons.dart";

/// Persisted by name, renaming a value requires a database migration.
enum CollectionType {
  check(UIIcons.checklist),
  unordered(UIIcons.bulletList),
  ordered(UIIcons.numberedList);

  final IconData icon;

  const CollectionType(this.icon);

  String label(AppLocalizations l10n) => switch (this) {
    check => l10n.collectionTypeCheck,
    unordered => l10n.collectionTypeUnordered,
    ordered => l10n.collectionTypeOrdered,
  };
}
