# Contributing to Ulido

Please read the [README](README.md) first.

## Installation

You need [Flutter](https://docs.flutter.dev/get-started/install), in the version of [`.fvmrc`](.fvmrc): [FVM](https://fvm.app) uses it automatically.
Then run `flutter doctor`: it shows what is missing for the platforms you want to use, such as the Android SDK.

With [Nix](https://nixos.org) on Linux, running `nix develop` directly provides everything you need, including the Android SDK (see [`flake.nix`](flake.nix)).

## Application

The commands of this section are run from the `app` folder.

Run the development version:

```sh
flutter run
```

Or start it with sample lists, **which erases the ones it already has**:

```sh
flutter run --dart-define=DEBUG_ERASE_DB=true --dart-define=DEBUG_SAMPLE_DATA=true
```

The generated code is in the repository. Generate it again after changing the tables of the database, or the translations ([`lib/i18n/l10n/arb`](app/lib/i18n/l10n/arb)):

```sh
dart run build_runner build

# translations
flutter gen-l10n
```

### Update Flutter

Everyone uses the same version of Flutter: the workflows, FVM and Nix. To update it, in its own pull request:

1. Run `nix flake update`, then `nix develop`: it stops with an error, which shows the new version.
2. Write this version in [`.fvmrc`](.fvmrc).
3. Generate the [code of the application](#application) again as a new version can write it differently.
4. Run [the checks](#pull-requests) as their rules can change too.

Nix gets the new versions a few days late, wait for it to have the one you want.

## Rules

- **Never let an offline account or its lists leave the device**, whatever the feature. The code has to make it clear, so that it can not happen by accident.
- Never write the texts of the application directly in the code: add them to all the [`.arb` files](app/lib/i18n/l10n/arb), and use `context.l10n`.
- Add each new page, menu and window to [`layout_test.dart`](app/test/app/layout_test.dart): it checks that the texts fit on small screens and with a larger text, in all the languages.
- Give a name to the numbers that are not obvious, and write each value in a single place. If it also appears in a text, give it to the text (`{min}` in the `.arb` files).
- Only add a package if it is necessary, and if its license is compatible with [ours](LICENSE) and its [additional terms](ADDITIONAL_TERMS.md): MIT, BSD or Apache 2.0, but not GPL or AGPL.
- The scripts that only concern the application go in [`app/scripts`](app/scripts) (builds, launch tests, check of the web deployment), and the programs that concern more than the application in [`tools`](tools). A tool is a single Dart file that only uses the standard library.
- Use shell scripts to run commands one after the other, and Dart as soon as there is logic. Run without any option, a Dart program only shows how to use it. Do not add another language unnecessarily.
- Scripts and programs have to work from any folder. Write their usage from the root of the repository.

## Pull requests

Before opening a pull request, run these checks from the root of the repository:

```sh
dart format .
dart analyze tools

# add the license to the new files
dart tools/license.dart --add

cd app
flutter analyze
flutter test
```

They also run automatically on every pull request, with a few others, and the application is then built for all the platforms with CI/CD. There is no key or account to set up.

### License of your changes

By contributing, you agree to license your changes under the [license](LICENSE) of Ulido, including its [additional terms](ADDITIONAL_TERMS.md).

## Releases

Releases are **only made by the core maintainers** of the repository. Please do not change the version in your pull request.

Bump the version in [`app/pubspec.yaml`](app/pubspec.yaml) with a pull request (the number after the `+` must always increase, Android uses it to know which version is newer).
Once it is merged, start the "Draft release" workflow ([`draft-release.yaml`](.github/workflows/draft-release.yaml)) from the [Actions tab](https://github.com/gruvw/ulido/actions/workflows/draft-release.yaml). It creates a draft release on GitHub with the application built for all the platforms, to be reviewed and published.
