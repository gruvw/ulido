// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:collection/collection.dart";
import "package:file_saver/file_saver.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/utils/context_locale.dart";
import "package:ulido/logic/action/account_actions.dart";
import "package:ulido/logic/export.dart";
import "package:ulido/logic/validation.dart";
import "package:ulido/state/persistence/providers.dart";
import "package:ulido/state/providers.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/icons/ui_icons.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";
import "package:ulido/static/values.dart";
import "package:ulido/view/component/button/tile.dart";
import "package:ulido/view/component/dialog/deletion_dialog.dart";
import "package:ulido/view/component/dialog/text_dialog.dart";
import "package:ulido/view/component/feedback/dialogs.dart";
import "package:ulido/view/component/feedback/empty.dart";
import "package:ulido/view/navigation/routes.dart";
import "package:ulido/view/page/lists/drawer/account_tile.dart";
import "package:ulido/view/page/lists/drawer/drawer_section.dart";

class AccountsDrawer extends ConsumerWidget {
  final String selectedAccountId;

  const AccountsDrawer({
    super.key,
    required this.selectedAccountId,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    final accounts = ref.watch(accountsProvider).value ?? const [];
    final selectedAccount = accounts.firstWhereOrNull(
      (a) => a.id == selectedAccountId,
    );

    if (selectedAccount == null) return const Empty();

    final deletionDialog = DeletionDialog(
      title: l10n.deleteAccountTitle,
      content: l10n.deleteAccountContent,
      target: selectedAccount.name,
      onDelete: () {
        ref.read(actionsProvider).run(DeleteAccount(accountId: selectedAccountId));
        return true;
      },
    );

    final renameDialog = TextDialog(
      title: l10n.editAccountTitle,
      submitText: l10n.editButton,
      validation: validOfflineAccountName(
        l10n,
        accounts.where((a) => a.isOffline && a.id != selectedAccountId).map((a) => a.name),
      ),
      placeholder: UIPlaceholders.accountName,
      initialValue: selectedAccount.name,
      onSubmit: alwaysValid(
        (name) =>
            ref.read(actionsProvider).run(RenameAccount(accountId: selectedAccountId, name: name)),
      ),
    );

    Future<void> export() async {
      final bytes = await exportAccount(
        ref.read(dbProvider),
        selectedAccountId,
      );

      await FileSaver.instance.saveFile(
        name: "Ulido_export",
        fileExtension: "json",
        bytes: bytes,
        mimeType: MimeType.json,
      );
    }

    return SafeArea(
      child: Drawer(
        backgroundColor: UIColors.secondary,
        // otherwise, a border of the wrong color would appear
        shape: const RoundedRectangleBorder(side: BorderSide.none),
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    DrawerSection(
                      title: l10n.drawerAccounts,
                    ),
                    for (final account in accounts)
                      AccountTile(
                        account: account,
                        isActive: account.id == selectedAccountId,
                      ),
                    TileButton(
                      padding: _tilePadding,
                      leading: const Icon(
                        UIIcons.add,
                        color: UIColors.primary,
                      ),
                      content: Text(
                        l10n.drawerAddAccount,
                        style: UITexts.normal,
                      ),
                      onPressed: () => context.push(AppRoutes.authenticate.path),
                    ),
                    const SizedBox(
                      height: DrawerLayout.sectionSpacing,
                    ),
                    DrawerSection(
                      title: selectedAccount.name,
                      compact: true,
                    ),
                    TileButton(
                      padding: _tilePadding,
                      leading: const Icon(UIIcons.import, color: UIColors.primary),
                      content: Text(l10n.drawerImport, style: UITexts.normal),
                      onPressed: () => NotImplementedDialog.show(context),
                    ),
                    TileButton(
                      padding: _tilePadding,
                      leading: const Icon(UIIcons.export, color: UIColors.primary),
                      content: Text(l10n.drawerExport, style: UITexts.normal),
                      onPressed: export,
                    ),
                    _tileDivider,
                    TileButton(
                      padding: _tilePadding,
                      leading: const Icon(
                        UIIcons.rename,
                        color: UIColors.primary,
                      ),
                      content: Text(
                        l10n.drawerRenameAccount,
                        style: UITexts.normal,
                      ),
                      onPressed: () {
                        showDialog(
                          barrierDismissible: false,
                          barrierColor: UIColors.dimmed,
                          context: context,
                          builder: (_) => renameDialog,
                        );
                      },
                    ),
                    _tileDivider,
                    TileButton(
                      padding: _tilePadding,
                      leading: const Icon(UIIcons.delete, color: UIColors.danger),
                      content: Text(
                        l10n.drawerDeleteAccount,
                        style: UITexts.normal,
                      ),
                      onPressed: () {
                        showDialog(
                          barrierColor: UIColors.dimmed,
                          context: context,
                          builder: (_) => deletionDialog,
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
            _tileDivider,
            TileButton(
              padding: _tilePadding,
              leading: const Icon(UIIcons.about, color: UIColors.primary),
              content: Text(l10n.aboutTitle, style: UITexts.normal),
              onPressed: () => context.push(AppRoutes.about.path),
            ),
          ],
        ),
      ),
    );
  }

  static const _tilePadding = EdgeInsets.symmetric(
    vertical: DrawerLayout.tileVerticalPadding,
    horizontal: DrawerLayout.tileHorizontalPadding,
  );

  static const _tileDivider = Divider(
    color: UIColors.primary,
    height: DrawerLayout.tileDividerWidth,
    thickness: DrawerLayout.tileDividerWidth,
  );
}
