import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show GlobalMaterialLocalizations;
import 'package:intl/intl.dart' as intl;

import 'ulido_localizations_en.dart';
import 'ulido_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen-l10n/ulido_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('en'), Locale('fr')];

  /// Default button to confirm a dialog
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirmButton;

  /// Default button to cancel a dialog
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancelButton;

  /// Button to select an option
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get selectButton;

  /// Button to create a list, an item or an online account
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get createButton;

  /// Button to add an offline account
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addButton;

  /// Button to confirm an edition
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get editButton;

  /// Button to confirm a deletion
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get deleteButton;

  /// Button to copy the details of the application, to report an issue
  ///
  /// In en, this message translates to:
  /// **'Copy info'**
  String get copyButton;

  /// Replaces the text of the copy button once pressed
  ///
  /// In en, this message translates to:
  /// **'Copied'**
  String get copiedButton;

  /// Button to log in to an online account
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get loginButton;

  /// Title of the page to add an account
  ///
  /// In en, this message translates to:
  /// **'Add Account'**
  String get authenticateTitle;

  /// Tab to create an account, keep it short
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccountTab;

  /// Tab to log in to an existing account, keep it short
  ///
  /// In en, this message translates to:
  /// **'Log In'**
  String get loginTab;

  /// Tab to create an online account, keep it short
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get onlineAccountTab;

  /// Tab to create an offline account, keep it short
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offlineAccountTab;

  /// Label of the email field
  ///
  /// In en, this message translates to:
  /// **'Email address'**
  String get emailFieldLabel;

  /// Label of the username field for online accounts
  ///
  /// In en, this message translates to:
  /// **'Username'**
  String get usernameFieldLabel;

  /// Label of the name field for offline accounts
  ///
  /// In en, this message translates to:
  /// **'Account name'**
  String get accountFieldLabel;

  /// Label of the password field
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get passwordFieldLabel;

  /// Displayed when an account has no lists
  ///
  /// In en, this message translates to:
  /// **'Create new lists using the + button'**
  String get emptyLists;

  /// Displayed when a list or an item is empty
  ///
  /// In en, this message translates to:
  /// **'Create new items using the + button'**
  String get emptyItems;

  /// Menu entry to change the ordering
  ///
  /// In en, this message translates to:
  /// **'Order By'**
  String get menuOrderBy;

  /// Menu entry to group the done items together
  ///
  /// In en, this message translates to:
  /// **'Stack Done Items'**
  String get menuStackDone;

  /// Menu entry to change the type of a list or an item
  ///
  /// In en, this message translates to:
  /// **'Collection Type'**
  String get menuCollectionType;

  /// Menu entry to change the type of the new lists
  ///
  /// In en, this message translates to:
  /// **'Default List Type'**
  String get menuDefaultListType;

  /// Menu entry to edit the title of a list
  ///
  /// In en, this message translates to:
  /// **'Edit Title'**
  String get menuEditTitle;

  /// Menu entry to edit the text of an item
  ///
  /// In en, this message translates to:
  /// **'Edit Text'**
  String get menuEditText;

  /// Menu entry to delete a list
  ///
  /// In en, this message translates to:
  /// **'Delete List'**
  String get menuDeleteList;

  /// Menu entry to delete an item
  ///
  /// In en, this message translates to:
  /// **'Delete Item'**
  String get menuDeleteItem;

  /// Title of the accounts section
  ///
  /// In en, this message translates to:
  /// **'Accounts'**
  String get drawerAccounts;

  /// Drawer entry to add an account
  ///
  /// In en, this message translates to:
  /// **'Add account'**
  String get drawerAddAccount;

  /// Drawer entry to import data in the account
  ///
  /// In en, this message translates to:
  /// **'Import data'**
  String get drawerImport;

  /// Drawer entry to export the data of the account
  ///
  /// In en, this message translates to:
  /// **'Export data'**
  String get drawerExport;

  /// Drawer entry to rename the account
  ///
  /// In en, this message translates to:
  /// **'Rename account'**
  String get drawerRenameAccount;

  /// Drawer entry to delete the account
  ///
  /// In en, this message translates to:
  /// **'Delete account'**
  String get drawerDeleteAccount;

  /// Title of the page about the application, and drawer entry to open it
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get aboutTitle;

  /// Label of the version of the application
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get aboutVersion;

  /// Label of the channel: dev, beta or release
  ///
  /// In en, this message translates to:
  /// **'Channel'**
  String get aboutChannel;

  /// Label of the platform, such as Android or Linux
  ///
  /// In en, this message translates to:
  /// **'Platform'**
  String get aboutPlatform;

  /// Label of the processor type, such as arm64
  ///
  /// In en, this message translates to:
  /// **'Architecture'**
  String get aboutArchitecture;

  /// Label of the commit of the source code used for the build
  ///
  /// In en, this message translates to:
  /// **'Commit'**
  String get aboutCommit;

  /// Summary of the license, in Markdown
  ///
  /// In en, this message translates to:
  /// **'Ulido is open source, under the [GNU AGPL-3.0]({license}) with [additional terms]({additionalTerms}). You can share and change it under these terms. It comes without any warranty.'**
  String aboutLicense({required String license, required String additionalTerms});

  /// Button to open the website
  ///
  /// In en, this message translates to:
  /// **'Website'**
  String get aboutWebsite;

  /// Button to open the source code, on GitHub
  ///
  /// In en, this message translates to:
  /// **'Source code'**
  String get aboutSourceCode;

  /// Button to read the licenses of Ulido and of the packages it uses
  ///
  /// In en, this message translates to:
  /// **'Licenses'**
  String get aboutLicenses;

  /// Title of the welcome dialog
  ///
  /// In en, this message translates to:
  /// **'Account creation'**
  String get createAccountTitle;

  /// Button to close the welcome dialog
  ///
  /// In en, this message translates to:
  /// **'Let\'s go!'**
  String get createAccountConfirm;

  /// Content of the welcome dialog
  ///
  /// In en, this message translates to:
  /// **'Welcome to Ulido!\nYou can create an online account to benefit from the associated functionalities such as syncing and sharing, or use an offline account and access the application right away.'**
  String get createAccountMessage;

  /// Title of the warning displayed after the welcome dialog, only in a browser that refuses to save any data
  ///
  /// In en, this message translates to:
  /// **'Your lists will not be saved'**
  String get notSavedTitle;

  /// Content of the warning displayed in a browser that refuses to save any data, in Markdown
  ///
  /// In en, this message translates to:
  /// **'Your browser does not allow Ulido to save data on this device: **your lists will be lost when you close this page**.\nTo keep them, allow this website to save data in the settings of your browser, or use another browser.'**
  String get notSavedMessage;

  /// Button to close the warning displayed in a browser that refuses to save any data
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get notSavedConfirm;

  /// Title of the dialog to create a list
  ///
  /// In en, this message translates to:
  /// **'New List Title'**
  String get newListTitle;

  /// Title of the dialog to create an item
  ///
  /// In en, this message translates to:
  /// **'New Item Text'**
  String get newItemText;

  /// Title of the dialog to change the type of a list or an item
  ///
  /// In en, this message translates to:
  /// **'Change Collection Type'**
  String get collectionTypeTitle;

  /// Title of the dialog to edit an item
  ///
  /// In en, this message translates to:
  /// **'Edit Item Text'**
  String get editTextTitle;

  /// Title of the dialog to edit a list
  ///
  /// In en, this message translates to:
  /// **'Edit List Title'**
  String get editTitleTitle;

  /// Title of the dialog to delete a list or an item
  ///
  /// In en, this message translates to:
  /// **'Delete Collection'**
  String get deleteCollectionTitle;

  /// Content of the dialog to delete a list or an item, followed by its text
  ///
  /// In en, this message translates to:
  /// **'Do you really want to delete the following collection?'**
  String get deleteCollectionContent;

  /// Title of the dialog to delete an account
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccountTitle;

  /// Content of the dialog to delete an account, followed by its name
  ///
  /// In en, this message translates to:
  /// **'Do you really want to delete the following account?'**
  String get deleteAccountContent;

  /// Title of the dialog to rename an account
  ///
  /// In en, this message translates to:
  /// **'Edit Account Name'**
  String get editAccountTitle;

  /// Title of the dialog for missing functionalities
  ///
  /// In en, this message translates to:
  /// **'Not Implemented'**
  String get notImplementedTitle;

  /// Content of the dialog for missing functionalities
  ///
  /// In en, this message translates to:
  /// **'Sorry, this functionality is not yet implemented.'**
  String get notImplementedContent;

  /// Button to close the dialog for missing functionalities
  ///
  /// In en, this message translates to:
  /// **'Ok'**
  String get notImplementedConfirm;

  /// Title of the warning displayed when opening a build of the dev channel, which the users never have
  ///
  /// In en, this message translates to:
  /// **'Dev version'**
  String get devVersionTitle;

  /// Content of the warning displayed when opening a build of the dev channel, in Markdown
  ///
  /// In en, this message translates to:
  /// **'This is a dev version of the application.\n**Don\'t store valuable data and only use it for testing purposes.**'**
  String get devVersionMessage;

  /// Button to close the warning displayed when opening a build of the dev channel
  ///
  /// In en, this message translates to:
  /// **'I understand'**
  String get devVersionConfirm;

  /// Error for an empty account name
  ///
  /// In en, this message translates to:
  /// **'Account name is mandatory.'**
  String get validationAccountMissing;

  /// Error for an account name of invalid length
  ///
  /// In en, this message translates to:
  /// **'Account names must have between {min} and {max} characters.'**
  String validationAccountLength({required int min, required int max});

  /// Error for an account name with invalid characters
  ///
  /// In en, this message translates to:
  /// **'Account names must only contain alphanumeric characters or underscores.'**
  String get validationAccountContent;

  /// Error for an account name that is already used
  ///
  /// In en, this message translates to:
  /// **'Account name already exists.'**
  String get validationAccountExists;

  /// Error for an empty list title
  ///
  /// In en, this message translates to:
  /// **'List title is mandatory.'**
  String get validationTitleMissing;

  /// Error for an empty item text
  ///
  /// In en, this message translates to:
  /// **'Item text is mandatory.'**
  String get validationTextMissing;

  /// Placeholder of the list title field
  ///
  /// In en, this message translates to:
  /// **'My List'**
  String get placeholderListTitle;

  /// Placeholder of the item text field
  ///
  /// In en, this message translates to:
  /// **'My item'**
  String get placeholderItemText;

  /// Collection with items that can be done
  ///
  /// In en, this message translates to:
  /// **'Checklist'**
  String get collectionTypeCheck;

  /// Collection with bullet points
  ///
  /// In en, this message translates to:
  /// **'Unordered List'**
  String get collectionTypeUnordered;

  /// Collection with numbers
  ///
  /// In en, this message translates to:
  /// **'Ordered List'**
  String get collectionTypeOrdered;

  /// Ordering chosen by the user
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get orderingCustom;

  /// Alphabetical ordering
  ///
  /// In en, this message translates to:
  /// **'Alphabetical'**
  String get orderingAlphabetical;

  /// Ordering by creation time
  ///
  /// In en, this message translates to:
  /// **'Creation Time'**
  String get orderingCreation;

  /// Ordering by last edition time
  ///
  /// In en, this message translates to:
  /// **'Edition Time'**
  String get orderingEdition;

  /// Ordering by the time items were done
  ///
  /// In en, this message translates to:
  /// **'Done Time'**
  String get orderingDone;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
