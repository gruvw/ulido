# Ulido Roadmap

What is planned for Ulido, with no fixed dates or commitments. The order gives an idea of the priorities.

Do you miss something? [Open an issue](https://github.com/gruvw/ulido/issues) to talk about it.

You are welcome to [open a pull request](https://github.com/gruvw/ulido/pulls) for anything on this roadmap, but there is no guarantee that it will be merged. Before starting any large change, please first [open an issue](https://github.com/gruvw/ulido/issues) to discuss it.

## First release

- [x] Find a new name for the app, without open or free in it: Open-Items is now Ulido
- [x] Build a mono repo structure: application and website, later the server
- [x] Move the local data to SQLite, and the navigation to go_router
- [x] Write a basic website front page
- [x] Check, build and deploy workflows, with signed APKs and releases, and dev/beta/release channels
- [x] Add the AGPL-3.0 license
- [x] Rewrite the README, and replace the old specifications by this roadmap
- [x] Full build system for most targets and architectures + CI/CD
- [x] Basic launch test of the resulting builds
- [x] Repository tools and checks
- [x] Contributing documentation
- [x] About page, with the version of the app, the target build channel platform and architecture, and any other useful info
    - [x] Show the copyright notice: "Copyright © 2023 Ulido contributors, https://ulido.org"
    - [x] Show the license, with a link to the source code
- [ ] Write the full roadmap from notes and github issues
- [ ] Use the proper way to theme the app (not my custom way with workarounds and duplicated values), and check the whole light color theme: uniform colors
- [ ] Make (or check that) offline account names are only for display and are using an underlying unique id (maybe relax their requirements to allow for spaces and capitals for example) could also rename it to something else than "account" name if that is missleading, make it called username on the online accounts and start with an indicative prefix @
    - [ ] Could probably remove the welcome message pop up then.
- [ ] Check the new SQLite database and the go_router navigation

- [ ] Lexoranking: order the lists and items by hand
- [ ] Add an item at the top (or bottom, basically opposite of what it is by default) with a long press on the add button
- [ ] Import/Export schema and future proof system
- [ ] Import the exported data
- [ ] Import/Exports tests (with past schemas?)
- [ ] New first release
- [ ] Take down the old site on GitHub pages

## Application

- [ ] Treat the database as live: migrate the database at every change of the tables, with tests, instead of erasing it (and update the rule in `CLAUDE.md`)

- [ ] Rework the sidebar of the app to use standard components (other places also need standard components?)
- [ ] Easy deployments and distributions
- [ ] Dark theme?
- [ ] Move collections to another list
- [ ] Copy a collection as text, to paste it in a message or a document
- [ ] Submit with Enter, new line with Shift+Enter
- [ ] When deep in sublists, long press on back button should go to home page
- [ ] Information menu about a list or an item, such as its dates and other attributes
- [ ] Explain the icon of the offline accounts (icon hint/tooltip): "local only, not cloud sync, make backups using the export feature"
- [ ] Fixed width input text modals, with option to expand note for writing

- [ ] Check website SEO
- [ ] Add a bug report link to github issues on the app
- [ ] Have an expandable beta downloads section on the website (with a warning)
- [ ] Search items
    - [ ] Tolerant to typing mistakes (fuzzy finding?) bold excerpt
    - [ ] List/item scoped searches
    - [ ] Exclude list/item from search
    - [ ] Search filters and results sort (creation date, done/not done, etc)
- [ ] Select multiple items to perform bulk action
- [ ] Pin items to the top
- [ ] Archive lists that are not used anymore: out of the way in their own archived section
- [ ] Duplicate lists and items
- [ ] Formatting of the items with Markdown: bold, italics, links...
- [ ] Clickable links, phone numbers and email addresses in the items
- [ ] Transfer collections to another (offline) account

- [ ] Differentiate between user settings (scoped to user) from list settings (for the whole list) from item settings

- [ ] "A new update is available" menu indicator
- [ ] Restore what was recently deleted
- [ ] New update available message in the app
- [ ] Keyboard shortcuts for the whole application, vim-like, with a help page showing them

## Backend Server

Not started yet. It will bring online accounts, on top of the offline ones, which will always stay. It will allow for cloud sync with live updates, share lists, collaboration.

The server does not exist, but **every change to the application should be made as if it was coming next**. It is important to stay ready for it, and hard to go back once people have lists and schemas on their devices.

- [ ] Online accounts: create one, log in, recover a lost password
- [ ] Synchronization between all the devices of an account, still usable without a connection
- [ ] Share lists with other people and work on them together: invite by username, email or link, to be accepted by the other person
- [ ] Self-hosting: choose the server of each account, the official one or your own
- [ ] Two-factor authentication (2FA)
- [ ] End-to-end encryption (E2EE), so that the server can not read the lists
- [ ] Transfer a list from offline account to online account
- [ ] Transfer a list from online account to offline account
- [ ] Convert an account to online
- [ ] Convert an account to offline
- [ ] Offline lists in an online account?

What is considered for now: written in [Rust](https://www.rust-lang.org), with a versioned API, distributed with [Docker](https://www.docker.com) to be easy to self host. The official server also needs automatic backups, a page with its status, and a privacy policy.

On its side, the server will resolve the conflicts, and must not trust what it receives: it checks the permissions on every action, as knowing an id never gives access to anything.
End-to-end encryption has to be decided **before** designing the API, even if it comes later. A server that can not read the content can not search in it, nor use it to resolve conflicts.

## Deployment, Packaging and Distribution

- [x] Web (beta and release)
    - [x] Progressive Web App (PWA)
- [x] Android
    - [x] Unsigned APKs
    - [x] Signed Beta and Release APKs
    - [ ] Obtainium
    - [ ] F-Droid
    - [ ] IzzyOnDroid
    - [ ] Android developer verification?
    - [ ] Google Play Store ($25 one-time)
- [ ] Linux
    - [x] Portable Archive `.tar.gz`
    - [x] AppImage
    - [x] ARM64 version, in addition to x86_64
    - [x] Debian Package `.deb`
    - [x] RPM Package `.rpm`
    - [ ] Flatpak / Flathub
    - [ ] Snap / Snapcraft
    - [ ] NixOS package
    - [ ] Arch User Repository (AUR)
    - [ ] Official Debian & Ubuntu repositories
- [ ] iOS
    - [x] Unsigned `.ipa`
    - [ ] Signed `.ipa` ($99 per year)
    - [ ] TestFlight (Beta)
    - [ ] AltStore Classic
    - [ ] AltStore PAL
    - [ ] Apple App Store
- [ ] macOS
    - [x] Unsigned `.dmg`
    - [ ] Signed and Notarized `.dmg` ($99 per year)
    - [x] Universal Binary (ARM64 + x86_64)
    - [ ] Homebrew Cask
    - [ ] Mac App Store
- [ ] Windows
    - [x] Unsigned `.exe`
    - [ ] Signed `.exe`
    - [x] Portable ZIP
    - [ ] ARM64 version, in addition to x86_64 (can wait: x86_64 already runs through emulation, and native support in Flutter is very recent)
    - [ ] WinGet
    - [ ] Chocolatey
    - [ ] Microsoft Store (MSIX package)

- [ ] Prepare store page: texts, screenshots and icon
- [ ] Add a "Stores" section to the website

## Future Ideas

Nothing here is decided yet. These ideas could be nice to have, but may never happen. Each one needs careful thought and design first:

- Due dates, with a view of what is due today
- Calendar view of an account: due dates, but also when items were created, edited or completed
- Terminal user interface, vim-like, as another client
- Browser extension for Chromium, to use the lists as bookmarks shared between devices
