import "package:material_ui/material_ui.dart";
import "package:ulido/static/styles/icons/ui_icons.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/view/component/feedback/dialogs.dart";

class SearchButton extends StatelessWidget {
  const SearchButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: const Icon(
        UIIcons.search,
        color: UIColors.secondary,
      ),
      onPressed: () => NotImplementedDialog.show(context),
    );
  }
}
