// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter_hooks/flutter_hooks.dart" hide useTabController;
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_hooks/material_hooks.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/l10n/gen-l10n/ulido_localizations.dart";
import "package:ulido/i18n/utils/context_locale.dart";
import "package:ulido/logic/action/account_actions.dart";
import "package:ulido/logic/validation.dart";
import "package:ulido/model/data/account.dart";
import "package:ulido/state/persistence/providers.dart";
import "package:ulido/state/providers.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/icons/ui_icons.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";
import "package:ulido/static/values.dart";
import "package:ulido/utils/hooks.dart";
import "package:ulido/view/component/button/solid.dart";
import "package:ulido/view/component/dialog/confirmation_dialog.dart";
import "package:ulido/view/component/feedback/dialogs.dart";
import "package:ulido/view/component/structure/extended_scroll_view.dart";
import "package:ulido/view/component/structure/tab.dart";
import "package:ulido/view/component/structure/text_input.dart";
import "package:ulido/view/navigation/routes.dart";
import "package:ulido/view/page/authenticate/server_selector.dart";
import "package:ulido/view/page/loading_page.dart";

enum Tabs {
  newOnlineAccount(0, 0),
  newOfflineAccount(0, 1),
  logIn(1, 0);

  static const primaryTabLength = 2;
  static const secondaryTabLength = 2;

  final int primaryTabIndex;
  final int secondaryTabIndex;

  const Tabs(
    this.primaryTabIndex,
    this.secondaryTabIndex,
  );

  factory Tabs.of(int primaryTabIndex, int secondaryTabIndex) {
    if (primaryTabIndex == 0) {
      return Tabs.values[secondaryTabIndex];
    }

    return Tabs.logIn;
  }

  String submitText(AppLocalizations l10n) => switch (this) {
    newOnlineAccount => l10n.createButton,
    newOfflineAccount => l10n.addButton,
    logIn => l10n.loginButton,
  };
}

class AuthenticatePage extends ConsumerWidget {
  const AuthenticatePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final accounts = ref.watch(accountsProvider).value;

    if (accounts == null) return const LoadingPage();

    return _AuthenticateForm(accounts: accounts);
  }
}

class _AuthenticateForm extends HookConsumerWidget {
  static const _initialTab = Tabs.newOfflineAccount;

  final List<Account> accounts;

  const _AuthenticateForm({required this.accounts});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    final cancellable = accounts.isNotEmpty;
    final welcomeShown = useState(false);

    final offlineNameError = useState<String?>(null);
    final emailController = useTextEditingController();
    final usernameController = useTextEditingController();
    final passwordController = useTextEditingController();
    final offlineNameController = useTextEditingController(
      text: !cancellable ? DefaultValues.offlineAccountName : null,
    );

    final validName = validOfflineAccountName(
      l10n,
      accounts.where((a) => a.isOffline).map((a) => a.name),
    );

    useListener(() {
      final validation = validName(offlineNameController.text);
      offlineNameError.value = validation.errorMessage;
    }, [offlineNameController]);

    final primaryTabController = useTabController(
      initialLength: Tabs.primaryTabLength,
      initialIndex: _initialTab.primaryTabIndex,
    );
    final secondaryTabController = useTabController(
      initialLength: Tabs.secondaryTabLength,
      initialIndex: _initialTab.secondaryTabIndex,
    );

    useListenable(primaryTabController);
    useListenable(secondaryTabController);
    final activeTab = Tabs.of(
      primaryTabController.index,
      secondaryTabController.index,
    );

    void updateActiveTab(Tabs tab) {
      primaryTabController.index = tab.primaryTabIndex;
      secondaryTabController.index = tab.secondaryTabIndex;
    }

    final createAccountSelected =
        activeTab == Tabs.newOfflineAccount || activeTab == Tabs.newOnlineAccount;
    final onlineSelected = activeTab == Tabs.newOnlineAccount || activeTab == Tabs.logIn;

    Future<void> onSubmit() async {
      // the online accounts do not exist yet
      if (activeTab != Tabs.newOfflineAccount) {
        updateActiveTab(_initialTab);

        // do not lose the name already typed
        if (usernameController.text.isNotEmpty) {
          offlineNameController.text = usernameController.text;
        }

        NotImplementedDialog.show(context);

        return;
      }

      final name = offlineNameController.text;
      final validation = validName(name);
      offlineNameError.value = validation.errorMessage;

      if (!validation.isValid) {
        return;
      }

      final action = CreateOfflineAccount(name: name);
      await ref.read(actionsProvider).run(action);

      if (context.mounted) {
        context.go(AppRoutes.lists.location(action.accountId));
      }
    }

    if (!cancellable && !welcomeShown.value) {
      welcomeShown.value = true;
      Future.delayed(
        Duration.zero,
        () {
          if (!context.mounted) return;

          showDialog(
            barrierDismissible: false,
            barrierColor: UIColors.dimmed,
            context: context,
            builder: (_) => ConfirmationDialog(
              title: l10n.createAccountTitle,
              confirmedText: l10n.createAccountConfirm,
              body: Text(
                l10n.createAccountMessage,
                style: UITexts.normal,
              ),
            ),
          );
        },
      );
    }

    final tabBars = Container(
      color: UIColors.primary,
      child: Column(
        children: [
          TabBar(
            controller: primaryTabController,
            labelStyle: UITexts.normal,
            indicatorColor: UIColors.secondary,
            unselectedLabelColor: UIColors.hintText,
            indicatorWeight: AuthenticationPageLayout.primaryTabIndicatorWeight,
            tabs: [
              IconTab(
                text: l10n.createAccountTab,
                icon: UIIcons.account,
                isActive: createAccountSelected,
              ),
              IconTab(
                text: l10n.loginTab,
                icon: UIIcons.login,
                isActive: !createAccountSelected,
              ),
            ],
          ),
          if (createAccountSelected)
            TabBar(
              dividerColor: UIColors.primary,
              controller: secondaryTabController,
              labelStyle: UITexts.normal,
              indicatorColor: UIColors.secondary,
              unselectedLabelColor: UIColors.hintText,
              indicatorSize: TabBarIndicatorSize.label,
              tabs: [
                IconTab(
                  text: l10n.onlineAccountTab,
                  icon: UIIcons.online,
                  isActive: activeTab == Tabs.newOnlineAccount,
                ),
                IconTab(
                  text: l10n.offlineAccountTab,
                  icon: UIIcons.offline,
                  isActive: activeTab == Tabs.newOfflineAccount,
                ),
              ],
            ),
          const Divider(
            color: UIColors.primary,
            height: AuthenticationPageLayout.appBarBottomPadding,
            thickness: AuthenticationPageLayout.appBarBottomPadding,
          ),
        ],
      ),
    );

    final form = Container(
      constraints: const BoxConstraints(
        maxWidth: AuthenticationPageLayout.formMaxWidth,
      ),
      child: Wrap(
        runSpacing: AuthenticationPageLayout.formVerticalSpacing,
        children: [
          if (activeTab == Tabs.newOnlineAccount)
            TextInput(
              key: const ValueKey("email"),
              controller: emailController,
              label: l10n.emailFieldLabel,
              placeholder: UIPlaceholders.email,
            ),
          if (onlineSelected)
            TextInput(
              key: const ValueKey("username"),
              controller: usernameController,
              label: l10n.usernameFieldLabel,
              placeholder: UIPlaceholders.accountName,
            ),
          if (activeTab == Tabs.newOfflineAccount)
            TextInput(
              key: const ValueKey("offlineName"),
              controller: offlineNameController,
              placeholder: UIPlaceholders.accountName,
              label: l10n.accountFieldLabel,
              errorText: offlineNameError.value,
            ),
          if (onlineSelected)
            TextInput(
              key: const ValueKey("password"),
              controller: passwordController,
              label: l10n.passwordFieldLabel,
              placeholder: UIPlaceholders.password,
              obscureText: true,
            ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (onlineSelected) const ServerSelector(),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SolidButtonPrimary(
                    onPressed: onSubmit,
                    enabled: activeTab != Tabs.newOfflineAccount || offlineNameError.value == null,
                    child: Text(
                      activeTab.submitText(l10n),
                      style: UITexts.normal.apply(color: UIColors.secondary),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );

    return Scaffold(
      backgroundColor: UIColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: cancellable
            ? IconButton(
                onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.home.path),
                icon: const Icon(
                  UIIcons.back,
                  color: UIColors.secondary,
                ),
              )
            : null,
        title: Text(
          l10n.authenticateTitle,
          style: UITexts.title.apply(
            color: UIColors.secondary,
          ),
        ),
        backgroundColor: UIColors.primary,
      ),
      body: ExtendedScrollView(
        child: Column(
          children: [
            tabBars,
            Padding(
              padding: const EdgeInsets.only(
                top: AuthenticationPageLayout.formTopMargin,
                left: AuthenticationPageLayout.formHorizontalMargin,
                right: AuthenticationPageLayout.formHorizontalMargin,
              ),
              child: form,
            ),
          ],
        ),
      ),
    );
  }
}
