# Ulido

Offline-first Flutter application to manage nested lists. Currently fully offline, online accounts with collaboration and synchronization will come later.

## Structure

- `app`: the Flutter application. All the paths below are relative to it, and all the commands must be run from it, unless they start with `.github` or are at the root.
- `website`: the website of `ulido.org`, in plain HTML, CSS and JavaScript without any library, in `public`. Its download links use the names of the files built by the scripts of `app/scripts/build`. Never copy a file of the application or of `docs` into it, use a symbolic link (see `website/README.md`). Deployed by `website.yaml`, only once there is a release.
- `server`: the backend for the synchronization, will be added later.
- The root only contains what is common: documentation, GitHub workflows, `flake.nix`.

## Commands

`nix develop` provides Flutter and the Android SDK.

- `flutter pub run build_runner build`: generate the Drift code, after any change to the tables
- `flutter gen-l10n`: generate the translations, after any change to the `.arb` files
- `flutter run --dart-define=DEBUG_ERASE_DB=true --dart-define=DEBUG_SAMPLE_DATA=true`: start with a fresh database filled with sample data, see `BuildOptions`
- `assets/icons/launcher/generate.py`: draws the logo and generates its images, never edit the images or the platform icons by hand (the next commands to run are in the file)
- `flutter build web --release --no-web-resources-cdn`: always build the web version with this flag, otherwise it downloads its engine and a font from Google at startup
- `flutter build <apk|linux|windows> --release`: build the dev channel, or another one with `ULIDO_CHANNEL=<beta|release>` (see `README.md`)
- `flutter analyze` and `flutter test`: must pass before a change is done
- `dart format lib test`

## Architecture

Drift, Riverpod (without code generation), go_router and Flutter Hooks. Follow the structure and style of [helping-hand](https://github.com/gruvw/helping-hand/tree/main/app) and [numly](https://github.com/gruvw/numly):

- `lib/logic`: business logic, and the actions in `logic/action`
- `lib/model`: data classes
- `lib/state`: Drift database (`state/persistence`) and Riverpod providers
- `lib/i18n`: translations
- `lib/static`: constants, styles and build options
- `lib/view`: UI only (`component`, `navigation`, `page`)

## Rules

### Data

- The Drift database is the single source of truth. The UI only reacts to it through Riverpod providers, never keep a copy of the data elsewhere.
- Lists and items are in the same `item` table, a tree with `parent_id` (empty for the top-level lists). The additional attributes of the top-level lists are in `list_properties`.
- Ids are UUIDv7 generated on the device (`generateId`), the same id is used everywhere, including by the future server.
- No data migration for now, there are no real users: change the tables directly and keep `schemaVersion` at 1. Local databases created before the change must be erased with `DEBUG_ERASE_DB`.

### Logic

- Keep the UI code free of business logic, it belongs in `lib/logic`.
- Every change to the user data is a `DataAction`, executed by `ActionService.run`. Never write to the database from the UI (the settings of the device, in `kvs`, are the only exception).

### Web addresses

- `web.ulido.org` is the web version and `beta-web.ulido.org` its beta. Never change them: the browsers store the data by address, the users would lose their lists.
- They are hosted on Cloudflare Workers as static files (`cloudflare/wrangler.jsonc`, `web/_headers`), only deployed by the workflows (`app.yaml` and `beta.yaml`).
- `ulido.org` is reserved for the website, never host the application on it.

### Texts

- Never hardcode texts displayed to the user: add them to all the `.arb` files (English and French) and use `context.l10n`.

### Navigation

- The routes are based on the data: when what is displayed gets deleted, the router leaves it automatically for what contained it. Pages must not navigate by themselves after a deletion.
- The URL only contains the account, the list and the opened item (if any): `/accounts/<account>/<list>/<item>`. Never put the full path of items in it, it could exceed the maximum URL length. The items in between come from the database.

### GitHub workflows

- Three channels with different ids and data: `dev.yaml` builds dev for pull requests, `beta.yaml` builds beta on `main` and updates the `beta` pre-release, and `release.yaml` is started manually to create a draft release. They all use `check.yaml` and `build.yaml`, do not repeat their steps. The commands of each platform are in `app/scripts/build`, not in the workflow.
- The private keys are only used to sign finished APKs, in jobs that do not run any code of the project (no build, no test, no package). The same goes for the Cloudflare token.
- `dev.yaml` must always run and end with its `ready` job, the only check required to merge. Never filter it with `paths`, the pull requests would be stuck.
- `dev.yaml` must not use any secret. The beta key and the Cloudflare token are secrets of the repository, the release key is a secret of the protected `release` environment, never of the repository. The public certificates of the Android keys are in `android/keys`, never change them.
- Never use the `pull_request_target` trigger: it gives the secrets to the code of forks.

### Future synchronization

Not implemented, but the design must stay ready for it:

- Running an action will apply it locally right away and, in the same transaction, add it to a queue of changes to send to the server.
- A service running in parallel will send the queue to the server, and apply the answers to the local database.
- The server handles the conflict resolution.
- The server must not trust the ids it receives: only accept valid UUIDs, refuse to create an id that already exists, and check the permissions on every action (knowing an id never gives access).
- The data of offline accounts must never leave the device.
