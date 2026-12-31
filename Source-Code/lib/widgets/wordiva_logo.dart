import 'package:material_ui/material_ui.dart';

class WordivaLogo extends StatelessWidget {
  const WordivaLogo({
    super.key,
    this.size = 48,
    this.light = false,
  });

  final double size;
  final bool light;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final foreground = light ? Colors.white : colors.primary;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: light
            ? Colors.white.withValues(alpha: 0.16)
            : colors.primaryContainer,
        borderRadius: BorderRadius.circular(size * 0.3),
        border: light
            ? Border.all(color: Colors.white.withValues(alpha: 0.28))
            : null,
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          Icon(
            Icons.menu_book_rounded,
            color: foreground,
            size: size * 0.52,
          ),
          Positioned(
            top: size * 0.16,
            right: size * 0.16,
            child: Icon(
              Icons.auto_awesome_rounded,
              color: light ? const Color(0xFFFFD18B) : colors.tertiary,
              size: size * 0.23,
            ),
          ),
        ],
      ),
    );
  }
}
