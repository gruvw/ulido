import "package:material_ui/material_ui.dart";
import "package:ulido/static/layouts.dart";
import "package:ulido/static/styles/ui_colors.dart";
import "package:ulido/static/styles/ui_text.dart";

class MenuElement extends StatelessWidget {
  final String text;
  final IconData? icon;
  final Color color;

  const MenuElement({
    super.key,
    required this.text,
    this.icon,
    Color? color,
  }) : color = color ?? UIColors.primary;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (icon != null)
          Row(
            children: [
              Icon(icon, color: color),
              const SizedBox(width: UILayout.iconTextHorizontalSpacing),
            ],
          ),
        Flexible(
          child: Text(text, style: UITexts.normal.apply(color: color)),
        ),
      ],
    );
  }
}
