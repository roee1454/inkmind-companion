import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import 'logo_mark.dart';

/// The dark panel beside the form on wide screens: the logo and the studio's tagline.
class BrandPanel extends StatelessWidget {
  const BrandPanel({super.key, this.width = 560});

  final double width;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final inked = DisplayScope.of(context).signIn.hasInk;
    return Container(
      width: width,
      color: c.bgInverse,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: Space.xl,
        children: [
          // The ink drips below the logo's own box: the words start under the longest drip.
          Padding(
            padding: EdgeInsets.only(bottom: inked ? 280 * LogoMark.spillBelow : 0),
            child: LogoMark(height: 280, color: c.textOnPrimary, inked: inked),
          ),
          Text('כל הסטודיו במקום אחד', style: AppText.titleLarge.copyWith(color: c.textOnPrimary)),
          Opacity(
            opacity: 0.8,
            child: Text('שיחות, יומן, לקוחות ותשלומים', style: AppText.bodyLarge.copyWith(color: c.textOnPrimary)),
          ),
        ],
      ),
    );
  }
}
