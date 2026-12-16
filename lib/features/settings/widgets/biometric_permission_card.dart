import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/passkeys/passkey_repository.dart';
import '../../../core/auth/passkeys/passkey_service.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/api/problem_mapper.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../state/passkeys_state.dart';
import 'permission_card.dart';
import 'settings_frame.dart' show FormSkeleton;

/// What the sign-in method is called on this device: Face ID on an iPhone, a fingerprint on Android, otherwise the generic
/// name (a browser may use either).
String biometricName() {
  if (kIsWeb) return 'אימות ביומטרי';
  return switch (defaultTargetPlatform) {
    TargetPlatform.iOS => 'Face ID',
    TargetPlatform.android => 'טביעת אצבע',
    _ => 'אימות ביומטרי',
  };
}

/// Turns on signing in with Face ID, a fingerprint or the screen lock, and lists the devices that have it. The server keeps
/// only a public key per device; the biometric itself never leaves the phone.
class BiometricPermissionCard extends ConsumerStatefulWidget {
  const BiometricPermissionCard({super.key});

  @override
  ConsumerState<BiometricPermissionCard> createState() => _BiometricPermissionCardState();
}

class _BiometricPermissionCardState extends ConsumerState<BiometricPermissionCard> {
  bool _busy = false;

  Future<void> _enable() async {
    setState(() => _busy = true);
    try {
      await ref.read(passkeysProvider.notifier).enable();
      if (mounted) AppToast.show(context, 'הכניסה עם ${biometricName()} הופעלה', tone: FeedbackTone.success);
    } catch (error) {
      if (!isPasskeyCancelled(error) && mounted) {
        AppToast.show(context, appErrorFrom(error).message, tone: FeedbackTone.danger);
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _remove(Passkey passkey) async {
    try {
      await ref.read(passkeysProvider.notifier).remove(passkey);
      if (mounted) AppToast.show(context, 'המכשיר הוסר', tone: FeedbackTone.success);
    } on AppError catch (error) {
      if (mounted) AppToast.show(context, error.message, tone: FeedbackTone.danger);
    }
  }

  @override
  Widget build(BuildContext context) {
    final supported = ref.watch(passkeySupportedProvider);
    final name = biometricName();
    const intro = 'כניסה לאפליקציה בלי קוד במייל. הזיהוי נשאר במכשיר, אף גורם צד שלישי לא רואה את הפנים שלכם.';

    if (supported.value == false) {
      return const PermissionCard(
        icon: AppIcons.fingerprint,
        title: 'אימות ביומטרי',
        text: 'המכשיר או הדפדפן הזה לא תומכים בכניסה עם זיהוי ביומטרי. אפשר להפעיל אותה ממכשיר אחר, והכניסה בקוד במייל ממשיכה לעבוד.',
        badge: (label: 'לא נתמך', tone: StatusTone.neutral),
      );
    }

    final passkeys = ref.watch(passkeysProvider);
    final list = passkeys.value;
    if (list == null) {
      return PermissionCard(
        icon: AppIcons.fingerprint,
        title: 'אימות ביומטרי',
        text: passkeys.hasError ? 'לא הצלחנו לטעון את המכשירים. נסו שוב.' : intro,
        children: [
          if (passkeys.hasError)
            AppButton(
              label: 'נסו שוב',
              style: AppButtonStyle.secondary,
              expand: true,
              onPressed: () => ref.invalidate(passkeysProvider),
            )
          else
            const FormSkeleton(fields: 1),
        ],
      );
    }

    return PermissionCard(
      icon: AppIcons.fingerprint,
      title: 'אימות ביומטרי',
      text: list.isEmpty ? intro : '$intro כל מכשיר שהופעל בו מופיע כאן, ואפשר להסיר אותו.',
      badge: list.isEmpty ? (label: 'כבוי', tone: StatusTone.neutral) : (label: 'פעיל', tone: StatusTone.success),
      children: [
        for (final passkey in list) _DeviceRow(passkey: passkey, onRemove: () => _remove(passkey)),
        AppButton(
          label: list.isEmpty ? 'הפעלת $name' : 'הוספת המכשיר הזה',
          icon: list.isEmpty ? AppIcons.fingerprint : AppIcons.plus,
          style: list.isEmpty ? AppButtonStyle.primary : AppButtonStyle.secondary,
          expand: true,
          loading: _busy,
          onPressed: _enable,
        ),
      ],
    );
  }
}

class _DeviceRow extends StatelessWidget {
  const _DeviceRow({required this.passkey, required this.onRemove});

  final Passkey passkey;
  final VoidCallback onRemove;

  static String _date(DateTime d) => '${d.day}.${d.month}.${d.year}';

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final used = passkey.lastUsedAt;
    return Container(
      padding: const EdgeInsetsDirectional.only(start: Space.md, end: Space.xs),
      decoration: BoxDecoration(color: c.bgSubtle, borderRadius: BorderRadius.circular(Radii.md)),
      child: Row(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Space.sm),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(passkey.deviceName, style: AppText.labelMedium.copyWith(color: c.textPrimary)),
                  Text(
                    used == null ? 'הופעל ב-${_date(passkey.createdAt.toLocal())}' : 'בשימוש אחרון ב-${_date(used.toLocal())}',
                    style: AppText.bodySmall.copyWith(color: c.textSecondary),
                  ),
                ],
              ),
            ),
          ),
          IconButton(tooltip: 'הסרת המכשיר', onPressed: onRemove, icon: Icon(AppIcons.trash, color: c.iconSecondary)),
        ],
      ),
    );
  }
}
