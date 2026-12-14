import 'package:material_ui/material_ui.dart';

import '../../core/widgets/brand.dart';

/// Blue rounded header with a title, used by the Learn/Practice/Updates tabs.
class TabHeader extends StatelessWidget {
  const TabHeader({super.key, required this.title, this.trailing, this.bottom});
  final String title;
  final Widget? trailing;
  final Widget? bottom;

  @override
  Widget build(BuildContext context) => BrandHeader(
    padding: const EdgeInsets.fromLTRB(20, 14, 12, 20),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            ?trailing,
          ],
        ),
        if (bottom != null) ...[const SizedBox(height: 14), bottom!],
      ],
    ),
  );
}
