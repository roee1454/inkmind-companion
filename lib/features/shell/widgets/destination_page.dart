import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../destinations.dart';

/// Stands in for a page that is not built yet: its name and the path that opens it.
class DestinationPage extends StatelessWidget {
  const DestinationPage({super.key, required this.destination, this.children = const []});

  final Destination destination;

  /// Extra content (the settings page puts sign-out here).
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(Space.xl),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: Space.lg,
                children: [
                  Center(
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(color: c.bgAccentSubtle, shape: BoxShape.circle),
                      child: navIcon(icon: destination.icon, glyph: destination.glyph, size: 32, color: c.textBrand),
                    ),
                  ),
                  Text(destination.label, textAlign: TextAlign.center, style: AppText.titleLarge.copyWith(color: c.textPrimary)),
                  Text('העמוד הזה ייבנה בהמשך.', textAlign: TextAlign.center, style: AppText.bodyMedium.copyWith(color: c.textSecondary)),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(destination.path, textAlign: TextAlign.center, style: AppText.caption.copyWith(color: c.textTertiary)),
                  ),
                  ...children,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
