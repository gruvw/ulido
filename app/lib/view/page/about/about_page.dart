// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter/services.dart";
import "package:go_router/go_router.dart";
import "package:hooks_riverpod/hooks_riverpod.dart";
import "package:material_ui/material_ui.dart";
import "package:ulido/i18n/l10n/gen-l10n/ulido_localizations.dart";
import "package:ulido/i18n/l10n/gen-l10n/ulido_localizations_en.dart";
import "package:ulido/i18n/utils/context_locale.dart";
import "package:ulido/state/providers.dart";
import "package:ulido/static/build_options.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/icons/ui_icons.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";
import "package:ulido/static/values.dart";
import "package:ulido/utils/platform.dart";
import "package:ulido/view/component/button/copy.dart";
import "package:ulido/view/component/structure/extended_scroll_view.dart";
import "package:ulido/view/component/structure/markdown_text.dart";
import "package:ulido/view/navigation/routes.dart";
import "package:ulido/view/page/about/about_link.dart";
import "package:ulido/view/page/loading_page.dart";
import "package:url_launcher/url_launcher.dart";

class AboutPage extends ConsumerWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;

    final version = ref.watch(packageInfoProvider).value?.version;
    if (version == null) return const LoadingPage();

    return Scaffold(
      backgroundColor: UIColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          onPressed: () => context.canPop() ? context.pop() : context.go(AppRoutes.home.path),
          icon: const Icon(
            UIIcons.back,
            color: UIColors.secondary,
          ),
        ),
        title: Text(
          l10n.aboutTitle,
          style: UITexts.title.apply(color: UIColors.secondary),
        ),
        backgroundColor: UIColors.primary,
      ),
      body: ExtendedScrollView(
        child: Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: AboutPageLayout.maxWidth),
            padding: const EdgeInsets.all(AboutPageLayout.padding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                OverflowBar(
                  alignment: MainAxisAlignment.spaceBetween,
                  overflowSpacing: AboutPageLayout.padding,
                  children: [
                    Text(UIValues.applicationTitle, style: UITexts.titleBold),
                    CopyButton(
                      // in English, to be understood in the issues
                      text: [
                        UIValues.applicationTitle,
                        for (final MapEntry(key: label, :value) in _details(
                          AppLocalizationsEn(),
                          version,
                        ).entries)
                          "$label: $value",
                      ].join("\n"),
                    ),
                  ],
                ),
                const SizedBox(height: AboutPageLayout.padding),
                for (final MapEntry(key: label, :value) in _details(l10n, version).entries)
                  _Detail(label: label, value: value),
                const SizedBox(height: AboutPageLayout.sectionSpacing),
                MarkdownText(UIValues.copyright, style: UITexts.sub),
                const SizedBox(height: AboutPageLayout.padding),
                MarkdownText(
                  l10n.aboutLicense(
                    license: Links.license,
                    additionalTerms: Links.additionalTerms,
                  ),
                  style: UITexts.normal,
                ),
                const SizedBox(height: AboutPageLayout.sectionSpacing),
                AboutLink(
                  icon: UIIcons.online,
                  text: l10n.aboutWebsite,
                  onPressed: () => launchUrl(Uri.parse(Links.website)),
                ),
                AboutLink(
                  icon: UIIcons.sourceCode,
                  text: l10n.aboutSourceCode,
                  onPressed: () => launchUrl(Uri.parse(Links.sourceCode)),
                ),
                AboutLink(
                  icon: UIIcons.licenses,
                  text: l10n.aboutLicenses,
                  onPressed: () => Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => SelectionArea(
                        child: LicensePage(
                          applicationName: UIValues.applicationTitle,
                          applicationVersion: version,
                          applicationLegalese: UIValues.copyright,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static Map<String, String> _details(AppLocalizations l10n, String version) => {
    l10n.aboutVersion: version,
    l10n.aboutChannel: BuildOptions.channel,
    l10n.aboutPlatform: platformName,
    l10n.aboutArchitecture: ?architecture,
    if (BuildOptions.commit.isNotEmpty) l10n.aboutCommit: BuildOptions.commit,
    "Flutter": ?FlutterVersion.version,
  };
}

class _Detail extends StatelessWidget {
  final String label;
  final String value;

  const _Detail({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AboutPageLayout.detailVerticalPadding),
      child: Row(
        children: [
          SizedBox(
            width: AboutPageLayout.detailLabelWidth,
            child: Text(label, style: UITexts.normal.apply(color: UIColors.hintText)),
          ),
          Expanded(child: Text(value, style: UITexts.normal)),
        ],
      ),
    );
  }
}
