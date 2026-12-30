// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'ulido_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get confirmButton => 'Confirmer';

  @override
  String get cancelButton => 'Annuler';

  @override
  String get selectButton => 'Sélectionner';

  @override
  String get createButton => 'Créer';

  @override
  String get addButton => 'Ajouter';

  @override
  String get editButton => 'Modifier';

  @override
  String get deleteButton => 'Supprimer';

  @override
  String get copyButton => 'Copier les infos';

  @override
  String get copiedButton => 'Copié';

  @override
  String get loginButton => 'Se connecter';

  @override
  String get authenticateTitle => 'Ajouter un compte';

  @override
  String get createAccountTab => 'Créer un compte';

  @override
  String get loginTab => 'Se connecter';

  @override
  String get onlineAccountTab => 'En ligne';

  @override
  String get offlineAccountTab => 'Hors ligne';

  @override
  String get emailFieldLabel => 'Adresse e-mail';

  @override
  String get usernameFieldLabel => 'Nom d\'utilisateur';

  @override
  String get accountFieldLabel => 'Nom du compte';

  @override
  String get passwordFieldLabel => 'Mot de passe';

  @override
  String get emptyLists => 'Créez des listes avec le bouton +';

  @override
  String get emptyItems => 'Créez des éléments avec le bouton +';

  @override
  String get menuOrderBy => 'Trier par';

  @override
  String get menuStackDone => 'Regrouper les éléments cochés';

  @override
  String get menuCollectionType => 'Type de collection';

  @override
  String get menuDefaultListType => 'Type de liste par défaut';

  @override
  String get menuEditTitle => 'Modifier le titre';

  @override
  String get menuEditText => 'Modifier le texte';

  @override
  String get menuDeleteList => 'Supprimer la liste';

  @override
  String get menuDeleteItem => 'Supprimer l\'élément';

  @override
  String get drawerAccounts => 'Comptes';

  @override
  String get drawerAddAccount => 'Ajouter un compte';

  @override
  String get drawerImport => 'Importer des données';

  @override
  String get drawerExport => 'Exporter les données';

  @override
  String get drawerRenameAccount => 'Renommer le compte';

  @override
  String get drawerDeleteAccount => 'Supprimer le compte';

  @override
  String get aboutTitle => 'À propos';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutChannel => 'Canal';

  @override
  String get aboutPlatform => 'Plateforme';

  @override
  String get aboutArchitecture => 'Architecture';

  @override
  String get aboutCommit => 'Commit';

  @override
  String aboutLicense({required String license, required String additionalTerms}) {
    return 'Ulido est open source, sous licence [GNU AGPL-3.0]($license) avec des [conditions supplémentaires]($additionalTerms). Vous pouvez le partager et le modifier selon ces conditions. Il est fourni sans aucune garantie.';
  }

  @override
  String get aboutWebsite => 'Site web';

  @override
  String get aboutSourceCode => 'Code source';

  @override
  String get aboutLicenses => 'Licences';

  @override
  String get createAccountTitle => 'Création de compte';

  @override
  String get createAccountConfirm => 'C\'est parti !';

  @override
  String get createAccountMessage =>
      'Bienvenue sur Ulido !\nVous pouvez créer un compte en ligne pour profiter des fonctionnalités associées comme la synchronisation et le partage, ou utiliser un compte hors ligne et accéder immédiatement à l\'application.';

  @override
  String get notSavedTitle => 'Vos listes ne seront pas enregistrées';

  @override
  String get notSavedMessage =>
      'Votre navigateur n\'autorise pas Ulido à enregistrer des données sur cet appareil : **vos listes seront perdues quand vous fermerez cette page**.\nPour les garder, autorisez ce site à enregistrer des données dans les paramètres de votre navigateur, ou utilisez un autre navigateur.';

  @override
  String get notSavedConfirm => 'J\'ai compris';

  @override
  String get newListTitle => 'Titre de la nouvelle liste';

  @override
  String get newItemText => 'Texte du nouvel élément';

  @override
  String get collectionTypeTitle => 'Changer le type de collection';

  @override
  String get editTextTitle => 'Modifier le texte de l\'élément';

  @override
  String get editTitleTitle => 'Modifier le titre de la liste';

  @override
  String get deleteCollectionTitle => 'Supprimer la collection';

  @override
  String get deleteCollectionContent => 'Voulez-vous vraiment supprimer la collection suivante ?';

  @override
  String get deleteAccountTitle => 'Supprimer le compte';

  @override
  String get deleteAccountContent => 'Voulez-vous vraiment supprimer le compte suivant ?';

  @override
  String get editAccountTitle => 'Modifier le nom du compte';

  @override
  String get notImplementedTitle => 'Non disponible';

  @override
  String get notImplementedContent => 'Désolé, cette fonctionnalité n\'est pas encore disponible.';

  @override
  String get notImplementedConfirm => 'Ok';

  @override
  String get devVersionTitle => 'Version dev';

  @override
  String get devVersionMessage =>
      'Ceci est une version dev de l\'application.\n**N\'y stockez pas de données importantes et utilisez-la uniquement pour la tester.**';

  @override
  String get devVersionConfirm => 'J\'ai compris';

  @override
  String get validationAccountMissing => 'Le nom du compte est obligatoire.';

  @override
  String validationAccountLength({required int min, required int max}) {
    return 'Le nom du compte doit contenir entre $min et $max caractères.';
  }

  @override
  String get validationAccountContent =>
      'Le nom du compte ne peut contenir que des lettres sans accent, des chiffres et des tirets bas.';

  @override
  String get validationAccountExists => 'Ce nom de compte existe déjà.';

  @override
  String get validationTitleMissing => 'Le titre de la liste est obligatoire.';

  @override
  String get validationTextMissing => 'Le texte de l\'élément est obligatoire.';

  @override
  String get placeholderListTitle => 'Ma liste';

  @override
  String get placeholderItemText => 'Mon élément';

  @override
  String get collectionTypeCheck => 'Liste à cocher';

  @override
  String get collectionTypeUnordered => 'Liste à puces';

  @override
  String get collectionTypeOrdered => 'Liste numérotée';

  @override
  String get orderingCustom => 'Personnalisé';

  @override
  String get orderingAlphabetical => 'Alphabétique';

  @override
  String get orderingCreation => 'Date de création';

  @override
  String get orderingEdition => 'Date de modification';

  @override
  String get orderingDone => 'Date de réalisation';
}
