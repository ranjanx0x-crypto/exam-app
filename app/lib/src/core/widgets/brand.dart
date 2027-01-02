import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// "Chakiri" + "Sathi" wordmark with the book badge.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.size = 32, this.onDark = true});

  final double size;

  /// White "Chakiri" on blue backgrounds; blue on light ones.
  final bool onDark;

  @override
  Widget build(BuildContext context) {
    // Scales down where the full name does not fit the width.
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          BrandBadge(size: size * 1.3),
          SizedBox(width: size * .3),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: 'Chakiri ',
                  style: TextStyle(color: onDark ? Colors.white : Brand.blue),
                ),
                const TextSpan(
                  text: 'Sathi',
                  style: TextStyle(color: Brand.gold),
                ),
              ],
            ),
            style: TextStyle(
              fontSize: size,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: -.5,
              height: 1,
            ),
          ),
        ],
      ),
    );
  }
}

/// Gold rounded square with an open book (app icon look).
class BrandBadge extends StatelessWidget {
  const BrandBadge({super.key, this.size = 44});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      color: Brand.gold,
      borderRadius: BorderRadius.circular(size * .28),
    ),
    child: Icon(
      Icons.menu_book_rounded,
      color: Brand.blueDeep,
      size: size * .62,
    ),
  );
}

/// Royal-blue header with rounded bottom corners, used at the top of
/// branded screens.
class BrandHeader extends StatelessWidget {
  const BrandHeader({super.key, required this.child, this.padding});

  final Widget child;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Brand.blue, Brand.blueDeep],
      ),
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
    ),
    child: SafeArea(
      bottom: false,
      child: Padding(
        padding: padding ?? const EdgeInsets.fromLTRB(20, 12, 20, 24),
        child: DefaultTextStyle.merge(
          style: const TextStyle(color: Colors.white),
          child: IconTheme.merge(
            data: const IconThemeData(color: Colors.white),
            child: child,
          ),
        ),
      ),
    ),
  );
}

/// Rounded icon chip in a tile colour.
class TintIcon extends StatelessWidget {
  const TintIcon(this.icon, {super.key, this.tint = 0, this.size = 40});
  final IconData icon;
  final int tint;
  final double size;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = Brand.tiles[tint % Brand.tiles.length];
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(size * .3),
      ),
      child: Icon(icon, color: fg, size: size * .55),
    );
  }
}
