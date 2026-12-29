// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter_markdown_plus/flutter_markdown_plus.dart";
import "package:material_ui/material_ui.dart";
import "package:url_launcher/url_launcher.dart";

/// A text in Markdown, where the addresses are links too.
class LinkedText extends StatelessWidget {
  final String text;
  final TextStyle style;

  const LinkedText(
    this.text, {
    super.key,
    required this.style,
  });

  @override
  Widget build(BuildContext context) {
    return MarkdownBody(
      data: text,
      onTapLink: (_, address, _) {
        if (address != null) launchUrl(Uri.parse(address));
      },
      styleSheet: MarkdownStyleSheet(
        p: style,
        a: style.copyWith(decoration: TextDecoration.underline),
      ),
    );
  }
}
