import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/passkeys/passkey_repository.dart';
import '../../../core/auth/passkeys/passkey_service.dart';
import '../../../core/errors/app_error.dart';
import '../../../core/api/problem_mapper.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../../core/platform/microphone_permission.dart';
import '../../../core/platform/notification_permission.dart';
import '../../notifications/permission/notification_permission_state.dart';
import '../../team/logic/team_format.dart' show fullDate;
import '../state/passkeys_state.dart';
import 'permission_row.dart';
import 'settings_frame.dart';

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

  /// One line on a computer, with the devices under it.
  Widget _line() {
    const title = 'אימות ביומטרי';
    const intro = 'כניסה בלי גוגל. הזיהוי נשאר במכשיר ואף אחד אחר לא רואה אותו.';
    if (ref.watch(passkeySupportedProvider).value == false) {
      return const SettingsLine(
        title: title,
        note: 'המכשיר או הדפדפן הזה לא תומכים בזיהוי ביומטרי. הכניסה עם גוגל ממשיכה לעבוד.',
        state: SettingsLineValue('לא נתמך'),
      );
    }
    final passkeys = ref.watch(passkeysProvider);
    final list = passkeys.value;
    if (list == null) {
      return passkeys.hasError && !passkeys.isLoading
          ? SettingsLine(
              title: title,
              note: 'לא הצלחנו לטעון את המכשירים.',
              wraps: true,
              control: AppButton(
                label: 'ניסיון חוזר',
                style: AppButtonStyle.secondary,
                size: AppButtonSize.small,
                onPressed: () => ref.invalidate(passkeysProvider),
              ),
            )
          : const SettingsLine(title: title, note: intro, control: AppSkeleton(width: 160, height: 36, radius: Radii.full));
    }
    // The filled button of the page is the first thing that is missing.
    final first =
        list.isEmpty &&
        ref.watch(notificationPermissionProvider).value != NotificationPermission.undecided &&
        ref.watch(microphonePermissionProvider).value != MicrophonePermission.undecided;
    return SettingsLine(
      title: title,
      note: list.isEmpty ? intro : 'המכשירים שהופעלו',
      state: SettingsLineValue(list.isEmpty ? 'כבוי' : 'פעיל'),
      wraps: true,
      control: AppButton(
        label: list.isEmpty ? 'הפעלת ${biometricName()}' : 'הוספת המכשיר הזה',
        icon: list.isEmpty ? AppIcons.fingerprint : AppIcons.plus,
        style: first ? AppButtonStyle.primary : AppButtonStyle.secondary,
        size: AppButtonSize.small,
        loading: _busy,
        onPressed: _enable,
      ),
      below: list.isEmpty
          ? null
          : Column(
              children: [
                for (final passkey in list) ...[
                  Container(height: 1, color: context.colors.borderHair),
                  _DeviceLine(passkey: passkey, onRemove: () => _remove(passkey)),
                ],
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (context.onCard) return _line();
    final supported = ref.watch(passkeySupportedProvider);
    final name = biometricName();
    const intro = 'כניסה לאפליקציה בלי קוד במייל. הזיהוי נשאר במכשיר ואף אחד אחר לא רואה אותו.';

    if (supported.value == false) {
      return const PermissionRow(
        icon: AppIcons.fingerprint,
        title: 'אימות ביומטרי',
        text: 'המכשיר או הדפדפן הזה לא תומכים בזיהוי ביומטרי. הכניסה בקוד במייל ממשיכה לעבוד.',
        state: (label: 'לא נתמך', tone: StatusTone.neutral),
      );
    }

    final passkeys = ref.watch(passkeysProvider);
    final list = passkeys.value;
    if (list == null) {
      return PermissionRow(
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
            const AppSkeleton(height: Sizes.controlMd, radius: Radii.md),
        ],
      );
    }

    return PermissionRow(
      icon: AppIcons.fingerprint,
      title: 'אימות ביומטרי',
      text: list.isEmpty ? intro : 'המכשירים שהופעלו מופיעים כאן, ואפשר להסיר כל אחד.',
      state: list.isEmpty ? (label: 'כבוי', tone: StatusTone.neutral) : (label: 'פעיל', tone: StatusTone.success),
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

/// A device that signs in this way, on a computer. The button waits while the server forgets the device.
class _DeviceLine extends StatefulWidget {
  const _DeviceLine({required this.passkey, required this.onRemove});

  final Passkey passkey;
  final Future<void> Function() onRemove;

  @override
  State<_DeviceLine> createState() => _DeviceLineState();
}

class _DeviceLineState extends State<_DeviceLine> {
  bool _busy = false;

  Future<void> _remove() async {
    setState(() => _busy = true);
    await widget.onRemove();
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final used = widget.passkey.lastUsedAt;
    return SettingsLine(
      title: widget.passkey.deviceName,
      note: used == null ? 'הופעל ב־${fullDate(widget.passkey.createdAt.toLocal())}' : 'בשימוש אחרון ב־${fullDate(used.toLocal())}',
      control: SettingsLineAction('הסרה', busy: _busy, onPressed: _remove),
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
          IconButton(tooltip: 'הסרת המכשיר', onPressed: onRemove, icon: AppGlyphIcon(AppIcons.trash, color: c.iconSecondary)),
        ],
      ),
    );
  }
}
