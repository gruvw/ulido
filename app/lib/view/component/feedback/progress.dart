import "package:material_ui/material_ui.dart";
import "package:ulido/static/styles/ui_colors.dart";

class InfiniteProgressFeedback extends StatelessWidget {
  const InfiniteProgressFeedback({super.key});

  @override
  Widget build(BuildContext context) {
    return const CircularProgressIndicator(
      color: UIColors.primary,
    );
  }
}
