import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'motion/ink_squiggle.dart';
import 'pressable.dart';

/// "Sign in with Google", drawn the way Google's branding rules ask: the four-colour G on a white button with a grey
/// border (a dark one in dark mode), the same height and corners as [AppButton].
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key, required this.onPressed, this.label = 'התחברות עם Google', this.loading = false});

  final VoidCallback? onPressed;
  final String label;
  final bool loading;

  static const _logo =
      '<svg viewBox="0 0 48 48"><path fill="#EA4335" d="M24 9.5c3.54 0 6.71 1.22 9.21 3.6l6.85-6.85C35.9 2.38 30.47 0 24 0 14.62 0 6.51 5.38 2.56 13.22l7.98 6.19C12.43 13.72 17.74 9.5 24 9.5z"/><path fill="#4285F4" d="M46.98 24.55c0-1.57-.15-3.09-.38-4.55H24v9.02h12.94c-.58 2.96-2.26 5.48-4.78 7.18l7.73 6c4.51-4.18 7.09-10.36 7.09-17.65z"/><path fill="#FBBC05" d="M10.53 28.59c-.48-1.45-.76-2.99-.76-4.59s.27-3.14.76-4.59l-7.98-6.19C.92 16.46 0 20.12 0 24c0 3.88.92 7.54 2.56 10.78l7.97-6.19z"/><path fill="#34A853" d="M24 48c6.48 0 11.93-2.13 15.89-5.81l-7.73-6c-2.15 1.45-4.92 2.3-8.16 2.3-6.26 0-11.57-4.22-13.47-9.91l-7.98 6.19C6.51 42.62 14.62 48 24 48z"/></svg>';

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final enabled = onPressed != null && !loading;
    // Google's own colours for the button: light #FFFFFF / #747775 / #1F1F1F, dark #131314 / #8E918F / #E3E3E3.
    final bg = dark ? const Color(0xFF131314) : Colors.white;
    final border = dark ? const Color(0xFF8E918F) : const Color(0xFF747775);
    final fg = dark ? const Color(0xFFE3E3E3) : const Color(0xFF1F1F1F);
    return Pressable(
      onTap: enabled ? onPressed : null,
      semanticLabel: label,
      builder: (context, pressed) => AnimatedOpacity(
        duration: const Duration(milliseconds: 120),
        opacity: enabled ? (pressed ? 0.85 : 1) : 0.6,
        child: Container(
          height: Sizes.controlMd,
          padding: const EdgeInsets.symmetric(horizontal: Space.xl),
          decoration: BoxDecoration(
            color: bg,
            border: Border.all(color: border, width: Strokes.thin),
            borderRadius: Radii.circular(Radii.md),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (loading)
                InkSquiggle(width: 26, strokeWidth: 2, color: fg, plateColor: fg.withValues(alpha: 0.3))
              else
                SvgPicture.string(_logo, width: 20, height: 20),
              const SizedBox(width: Space.md),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.labelLarge.copyWith(color: fg, fontWeight: FontWeight.w500),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
