// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:ulido/i18n/l10n/gen-l10n/ulido_localizations.dart";

/// Persisted by name, renaming a value requires a database migration.
enum ListsOrdering {
  custom,
  alphabetical,
  creation,
  edition;

  String label(AppLocalizations l10n) => switch (this) {
    custom => l10n.orderingCustom,
    alphabetical => l10n.orderingAlphabetical,
    creation => l10n.orderingCreation,
    edition => l10n.orderingEdition,
  };
}

/// Persisted by name, renaming a value requires a database migration.
enum ItemsOrdering {
  custom,
  alphabetical,
  creation,
  edition,
  done;

  String label(AppLocalizations l10n) => switch (this) {
    custom => l10n.orderingCustom,
    alphabetical => l10n.orderingAlphabetical,
    creation => l10n.orderingCreation,
    edition => l10n.orderingEdition,
    done => l10n.orderingDone,
  };
}
