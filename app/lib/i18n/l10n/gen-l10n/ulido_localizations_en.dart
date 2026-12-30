// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'ulido_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get confirmButton => 'Confirm';

  @override
  String get cancelButton => 'Cancel';

  @override
  String get selectButton => 'Select';

  @override
  String get createButton => 'Create';

  @override
  String get addButton => 'Add';

  @override
  String get editButton => 'Edit';

  @override
  String get deleteButton => 'Delete';

  @override
  String get copyButton => 'Copy info';

  @override
  String get copiedButton => 'Copied';

  @override
  String get loginButton => 'Log In';

  @override
  String get authenticateTitle => 'Add Account';

  @override
  String get createAccountTab => 'Create Account';

  @override
  String get loginTab => 'Log In';

  @override
  String get onlineAccountTab => 'Online';

  @override
  String get offlineAccountTab => 'Offline';

  @override
  String get emailFieldLabel => 'Email address';

  @override
  String get usernameFieldLabel => 'Username';

  @override
  String get accountFieldLabel => 'Account name';

  @override
  String get passwordFieldLabel => 'Password';

  @override
  String get emptyLists => 'Create new lists using the + button';

  @override
  String get emptyItems => 'Create new items using the + button';

  @override
  String get menuOrderBy => 'Order By';

  @override
  String get menuStackDone => 'Stack Done Items';

  @override
  String get menuCollectionType => 'Collection Type';

  @override
  String get menuDefaultListType => 'Default List Type';

  @override
  String get menuEditTitle => 'Edit Title';

  @override
  String get menuEditText => 'Edit Text';

  @override
  String get menuDeleteList => 'Delete List';

  @override
  String get menuDeleteItem => 'Delete Item';

  @override
  String get drawerAccounts => 'Accounts';

  @override
  String get drawerAddAccount => 'Add account';

  @override
  String get drawerImport => 'Import data';

  @override
  String get drawerExport => 'Export data';

  @override
  String get drawerRenameAccount => 'Rename account';

  @override
  String get drawerDeleteAccount => 'Delete account';

  @override
  String get aboutTitle => 'About';

  @override
  String get aboutVersion => 'Version';

  @override
  String get aboutChannel => 'Channel';

  @override
  String get aboutPlatform => 'Platform';

  @override
  String get aboutArchitecture => 'Architecture';

  @override
  String get aboutCommit => 'Commit';

  @override
  String aboutLicense({required String license, required String additionalTerms}) {
    return 'Ulido is open source, under the [GNU AGPL-3.0]($license) with [additional terms]($additionalTerms). You can share and change it under these terms. It comes without any warranty.';
  }

  @override
  String get aboutWebsite => 'Website';

  @override
  String get aboutSourceCode => 'Source code';

  @override
  String get aboutLicenses => 'Licenses';

  @override
  String get createAccountTitle => 'Account creation';

  @override
  String get createAccountConfirm => 'Let\'s go!';

  @override
  String get createAccountMessage =>
      'Welcome to Ulido!\nYou can create an online account to benefit from the associated functionalities such as syncing and sharing, or use an offline account and access the application right away.';

  @override
  String get notSavedTitle => 'Your lists will not be saved';

  @override
  String get notSavedMessage =>
      'Your browser does not allow Ulido to save data on this device: **your lists will be lost when you close this page**.\nTo keep them, allow this website to save data in the settings of your browser, or use another browser.';

  @override
  String get notSavedConfirm => 'I understand';

  @override
  String get newListTitle => 'New List Title';

  @override
  String get newItemText => 'New Item Text';

  @override
  String get collectionTypeTitle => 'Change Collection Type';

  @override
  String get editTextTitle => 'Edit Item Text';

  @override
  String get editTitleTitle => 'Edit List Title';

  @override
  String get deleteCollectionTitle => 'Delete Collection';

  @override
  String get deleteCollectionContent => 'Do you really want to delete the following collection?';

  @override
  String get deleteAccountTitle => 'Delete Account';

  @override
  String get deleteAccountContent => 'Do you really want to delete the following account?';

  @override
  String get editAccountTitle => 'Edit Account Name';

  @override
  String get notImplementedTitle => 'Not Implemented';

  @override
  String get notImplementedContent => 'Sorry, this functionality is not yet implemented.';

  @override
  String get notImplementedConfirm => 'Ok';

  @override
  String get devVersionTitle => 'Dev version';

  @override
  String get devVersionMessage =>
      'This is a dev version of the application.\n**Don\'t store valuable data and only use it for testing purposes.**';

  @override
  String get devVersionConfirm => 'I understand';

  @override
  String get validationAccountMissing => 'Account name is mandatory.';

  @override
  String validationAccountLength({required int min, required int max}) {
    return 'Account names must have between $min and $max characters.';
  }

  @override
  String get validationAccountContent =>
      'Account names must only contain alphanumeric characters or underscores.';

  @override
  String get validationAccountExists => 'Account name already exists.';

  @override
  String get validationTitleMissing => 'List title is mandatory.';

  @override
  String get validationTextMissing => 'Item text is mandatory.';

  @override
  String get placeholderListTitle => 'My List';

  @override
  String get placeholderItemText => 'My item';

  @override
  String get collectionTypeCheck => 'Checklist';

  @override
  String get collectionTypeUnordered => 'Unordered List';

  @override
  String get collectionTypeOrdered => 'Ordered List';

  @override
  String get orderingCustom => 'Custom';

  @override
  String get orderingAlphabetical => 'Alphabetical';

  @override
  String get orderingCreation => 'Creation Time';

  @override
  String get orderingEdition => 'Edition Time';

  @override
  String get orderingDone => 'Done Time';
}
