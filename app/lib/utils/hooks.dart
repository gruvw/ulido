// Copyright © 2023 Ulido contributors, https://ulido.org
// Licensed under the GNU AGPL-3.0 with additional terms, see LICENSE and ADDITIONAL_TERMS.md

import "package:flutter/widgets.dart";
import "package:flutter_hooks/flutter_hooks.dart";

void useListener(VoidCallback listener, List<Listenable> listenables) {
  useEffect(() {
    final listenable = Listenable.merge(listenables);
    listenable.addListener(listener);

    return () => listenable.removeListener(listener);
  }, listenables);
}

/// Calls [callback] once, when the widget is displayed for the first time: nothing can be opened while
/// it is still being drawn.
void useOnceDisplayed(VoidCallback callback) {
  final context = useContext();

  useEffect(() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (context.mounted) callback();
    });

    return null;
  }, const []);
}
