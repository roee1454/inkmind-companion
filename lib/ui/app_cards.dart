import 'dart:ui' show FontFeature;
import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';
import 'app_avatar.dart';
import 'app_badge.dart';
import 'app_button.dart';
import 'app_controls.dart';
import 'app_feedback.dart';
import 'app_list.dart';
import 'app_pickers.dart';
import 'app_icons.dart';
import 'format.dart';
import 'pressable.dart';
import 'app_glyph.dart';
import 'app_desk.dart';
import 'app_segmented_control.dart';

/// Mirrors the server's appointment statuses.
enum AppointmentStatus { pending, confirmed, cancelled, completed, noShow }

(String, StatusTone) _appointmentBadge(AppointmentStatus s) => switch (s) {
  AppointmentStatus.pending => ('ממתין', StatusTone.warning),
  AppointmentStatus.confirmed => ('מאושר', StatusTone.success),
  AppointmentStatus.cancelled => ('בוטל', StatusTone.danger),
  AppointmentStatus.completed => ('הושלם', StatusTone.neutral),
  AppointmentStatus.noShow => ('לא הגיע', StatusTone.danger),
};

class AppointmentCard extends StatelessWidget {
  const AppointmentCard({
    super.key,
    required this.time,
    required this.clientName,
    required this.service,
    required this.status,
    this.deposit,
    this.initials,
    this.colorKey,
    this.onTap,
    this.statusLabel,
    this.blackened = false,
  });

  /// Replaces the badge text (the calendar uses the server's labels).
  final String? statusLabel;

  /// The customer is on the studio's blacklist: the avatar is inked black with a warning mark (see [AppAvatar.blackened]).
  final bool blackened;

  /// "14:30 – 16:00".
  final String time;
  final String clientName;

  /// Stable key (customer id) for the avatar colour.
  final String? colorKey;

  /// "קעקוע בינוני · יואב".
  final String service;
  final AppointmentStatus status;
  final int? deposit;
  final String? initials;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (badgeLabel, tone) = _appointmentBadge(status);
    final label = statusLabel ?? badgeLabel;
    final dim = status == AppointmentStatus.cancelled;
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.lg,
      wash: true,
      semanticLabel: '$clientName, $time',
      builder: (_, pressed) => Container(
        padding: const EdgeInsets.all(Space.lg),
        decoration: BoxDecoration(
          color: pressed ? c.bgSubtle : c.bgSurface,
          borderRadius: Radii.circular(Radii.lg),
          border: Border.all(color: c.borderDefault),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: Space.md,
          children: [
            Row(
              children: [
                Expanded(
                  child: Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Directionality(
                      textDirection: TextDirection.ltr,
                      child: Text(
                        time,
                        style: AppText.labelLarge.copyWith(
                          color: dim ? c.textTertiary : c.textPrimary,
                          decoration: dim ? TextDecoration.lineThrough : null,
                        ),
                      ),
                    ),
                  ),
                ),
                StatusBadge(label: label, tone: tone),
              ],
            ),
            Row(
              children: [
                AppAvatar(initials: initials ?? _initialsOf(clientName), colorKey: colorKey ?? clientName, blackened: blackened),
                const SizedBox(width: Space.md),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(clientName, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelLarge.copyWith(color: c.textPrimary, height: 1.375)),
                      Text(service, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.under.copyWith(color: c.textSecondary)),
                    ],
                  ),
                ),
                if (deposit != null) AmountDisplay(deposit!, size: AmountSize.small),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

String _initialsOf(String name) {
  final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
  if (parts.isEmpty) return '';
  return parts.length == 1 ? parts.first[0] : parts.first[0] + parts.last[0];
}

enum EventStatus { confirmed, pending, cancelled, closure }

/// Appointment or closure on the calendar. Time sits in its own leading column
/// (start large, end quiet), a tinted label carries the status and the card
/// itself stays a calm surface. Compact is one line shorter.
class EventBlock extends StatelessWidget {
  const EventBlock({
    super.key,
    required this.title,
    required this.time,
    required this.status,
    this.subtitle,
    this.statusLabel,
    this.compact = false,
    this.warning = false,
    this.onTap,
  });

  final String title;

  /// The event is about someone staff were warned about (a blacklisted customer): a warning sign before the title.
  final bool warning;

  /// "10:00" or "10:00 – 11:30" (or "כל היום").
  final String time;
  final EventStatus status;
  final String? subtitle;

  /// Small tinted label at the trailing edge (the calendar passes the server's label).
  final String? statusLabel;
  final bool compact;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (Color tint, Color ink) = switch (status) {
      EventStatus.confirmed => (c.bgSuccessSubtle, c.textSuccess),
      EventStatus.pending => (c.bgWarningSubtle, c.textWarning),
      EventStatus.cancelled => (c.bgSubtle, c.textTertiary),
      EventStatus.closure => (Colors.transparent, c.textSecondary),
    };
    final closure = status == EventStatus.closure;
    final cancelled = status == EventStatus.cancelled;
    final parts = time.split(RegExp(r'\s*[–-]\s*'));
    final start = parts.first;
    final end = parts.length > 1 ? parts.last : null;
    final titleStyle = AppText.labelLarge.copyWith(
      color: cancelled ? c.textTertiary : c.textPrimary,
      decoration: cancelled ? TextDecoration.lineThrough : null,
    );
    final timeColumn = SizedBox(
      width: 56,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(start, maxLines: 1, style: AppText.labelLarge.copyWith(color: cancelled ? c.textTertiary : c.textPrimary, fontFeatures: const [FontFeature.tabularFigures()])),
            if (end != null && !compact)
              Text(end, maxLines: 1, style: context.meta.copyWith(color: c.textTertiary, fontFeatures: const [FontFeature.tabularFigures()])),
          ],
        ),
      ),
    );
    return Pressable(
      onTap: onTap,
      borderRadius: Radii.md,
      wash: true,
      semanticLabel: '$title $time',
      builder: (_, pressed) => Container(
        decoration: BoxDecoration(
          color: pressed ? c.bgSubtle : c.bgSurface,
          borderRadius: Radii.circular(Radii.md),
          border: Border.all(color: closure ? c.borderStrong : c.borderDefault),
        ),
        constraints: BoxConstraints(minHeight: compact ? 52 : 68),
        padding: const EdgeInsets.symmetric(horizontal: Space.md, vertical: Space.sm + 2),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              timeColumn,
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (warning)
                      Row(
                        children: [
                          AppGlyphIcon(AppIcons.warning, size: 16, color: c.actionDanger, tintOpacity: 0),
                          const SizedBox(width: Space.xs),
                          Flexible(child: Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: titleStyle)),
                        ],
                      )
                    else
                      Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: titleStyle),
                    if (subtitle != null && subtitle!.isNotEmpty)
                      Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.under.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              if (statusLabel != null && !closure)
                Align(
                  alignment: Alignment.center,
                  child: Container(
                    margin: const EdgeInsetsDirectional.only(start: Space.sm),
                    padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: 2),
                    decoration: BoxDecoration(color: tint, borderRadius: Radii.circular(Radii.sm)),
                    child: Text(statusLabel!, style: AppText.caption.copyWith(color: ink, fontWeight: FontWeight.w600)),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

enum IntegrationStatus { notConnected, waiting, connected, failed }

/// A service's own logo (full-colour SVG) on a plain bordered tile, so the brand reads as itself and not as one of our icons.
/// [tint] colours a one-colour mark (Claude's).
class BrandTile extends StatelessWidget {
  const BrandTile({super.key, required this.asset, required this.label, this.tint, this.size = 52});

  final String asset;
  final String label;
  final Color? tint;
  final double size;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: Radii.circular(Radii.md),
        border: Border.all(color: c.borderDefault),
      ),
      child: SvgPicture.asset(
        asset,
        width: size * 0.62,
        height: size * 0.62,
        semanticsLabel: label,
        colorFilter: tint == null ? null : ColorFilter.mode(tint!, BlendMode.srcIn),
      ),
    );
  }
}

/// A connected service (Google Calendar, WhatsApp) with its state and action.
class IntegrationCard extends StatelessWidget {
  const IntegrationCard({
    super.key,
    this.icon,
    this.brandAsset,
    required this.title,
    this.description,
    this.detail,
    required this.status,
    this.benefits = const [],
    this.errorMessage,
    this.onAction,
    this.showAction = true,
  });

  /// A line icon on a tinted disc, for a service without a brand mark.
  final AppGlyph? icon;

  /// The service's own logo (an SVG asset), shown at full colour on a plain tile.
  final String? brandAsset;
  final String title;

  /// One quiet line under the title; left out when the title and status already say it.
  final String? description;

  /// Extra content under the title, e.g. the linked account.
  final Widget? detail;
  final IntegrationStatus status;

  /// False for a service the app can only report on (WhatsApp is connected on the server): no connect or disconnect button.
  final bool showAction;

  /// Reasons to connect, listed while not connected.
  final List<String> benefits;
  final String? errorMessage;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (String statusLabel, StatusTone tone) = switch (status) {
      IntegrationStatus.notConnected => ('לא מחובר', StatusTone.neutral),
      IntegrationStatus.waiting => ('ממתין לאישור', StatusTone.warning),
      IntegrationStatus.connected => ('מחובר', StatusTone.success),
      IntegrationStatus.failed => ('החיבור נכשל', StatusTone.danger),
    };
    final (String actionLabel, AppButtonStyle actionStyle) = switch (status) {
      IntegrationStatus.notConnected => ('חיבור $title', AppButtonStyle.primary),
      IntegrationStatus.waiting => ('בדיקת החיבור', AppButtonStyle.secondary),
      IntegrationStatus.connected => ('ניתוק', AppButtonStyle.tertiary),
      IntegrationStatus.failed => ('ניסיון חוזר', AppButtonStyle.primary),
    };
    return Container(
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(
        color: c.bgSurface,
        borderRadius: Radii.circular(Radii.lg),
        border: Border.all(color: c.borderDefault),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Space.lg,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (brandAsset != null)
                BrandTile(asset: brandAsset!, label: title)
              else
                Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(color: c.bgAccentSubtle, shape: BoxShape.circle),
                  child: icon == null ? null : AppGlyphIcon(icon!, color: c.textBrand),
                ),
              const SizedBox(width: Space.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: AppText.labelLarge.copyWith(color: c.textPrimary, height: 1.375)),
                    if (description != null)
                      Text(description!, style: context.under.copyWith(color: c.textSecondary)),
                    if (detail != null) detail!,
                  ],
                ),
              ),
              const SizedBox(width: Space.sm),
              StatusBadge(label: statusLabel, tone: tone, dot: false),
            ],
          ),
          if (status == IntegrationStatus.notConnected)
            for (final b in benefits)
              Row(
                children: [
                  AppGlyphIcon(AppIcons.check, size: 20, color: c.textSuccess),
                  const SizedBox(width: Space.sm),
                  Expanded(child: Text(b, style: AppText.bodySmall.copyWith(color: c.textPrimary))),
                ],
              ),
          if (status == IntegrationStatus.failed && errorMessage != null)
            AppBanner(message: errorMessage!, tone: FeedbackTone.danger),
          if (showAction) AppButton(label: actionLabel, onPressed: onAction, style: actionStyle, expand: true),
        ],
      ),
    );
  }
}

/// Pill with a preset sum.
class AmountChip extends StatelessWidget {
  const AmountChip({super.key, required this.amount, required this.selected, required this.onTap});

  final int amount;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final fg = selected ? c.textOnPrimary : c.textPrimary;
    final symbolColor = selected ? c.textOnPrimary : c.textSecondary;
    // A pill on a phone; on a computer (no chips there) a square-cornered button like the time slots.
    final radius = AppMotion.isWide(context) ? Radii.md : Radii.full;
    return Pressable(
      onTap: onTap,
      borderRadius: radius,
      semanticLabel: '${formatAmount(amount)} ₪',
      builder: (_, pressed) => AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        height: 44,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? (pressed ? c.actionPrimaryPressed : c.actionPrimary) : (pressed ? c.bgSubtle : c.bgSurface),
          borderRadius: Radii.circular(radius),
          border: selected ? null : Border.all(color: c.borderStrong),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Directionality(
              textDirection: TextDirection.ltr,
              child: Text(formatAmount(amount), style: AppText.amountPresetNumber.copyWith(color: fg)),
            ),
            const SizedBox(width: Space.xxs),
            Text('₪', style: AppText.amountLargeSymbol.copyWith(color: symbolColor)),
          ],
        ),
      ),
    );
  }
}

/// Row of [AmountChip]s next to an amount field (deposit quick picks).
class AmountPresets extends StatelessWidget {
  const AmountPresets({super.key, required this.values, required this.selected, required this.onSelected});

  final List<int> values;
  final int? selected;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    if (context.onDesk) {
      return AppSegmentedControl(
        options: [for (final v in values) '₪${formatAmount(v)}'],
        selectedIndex: selected == null ? -1 : values.indexOf(selected!),
        onChanged: (i) => onSelected(values[i]),
      );
    }
    return Row(
      children: [
        for (var i = 0; i < values.length; i++) ...[
          if (i > 0) const SizedBox(width: Space.sm),
          Expanded(
            child: AmountChip(amount: values[i], selected: values[i] == selected, onTap: () => onSelected(values[i])),
          ),
        ],
      ],
    );
  }
}

/// Opening hours of one weekday: switch, one from–to field (opens the time range picker), add a second window.
class DayHoursRow extends StatelessWidget {
  const DayHoursRow({
    super.key,
    required this.day,
    required this.active,
    required this.onToggle,
    required this.from,
    required this.to,
    required this.onRangeChanged,
    this.onAddWindow,
    this.enabled = true,
  });

  final String day;
  final bool active;
  final ValueChanged<bool> onToggle;
  final TimeOfDay from;
  final TimeOfDay to;
  final void Function(TimeOfDay from, TimeOfDay to) onRangeChanged;
  final VoidCallback? onAddWindow;

  /// False while the week is being saved.
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.sm),
      child: Row(
        children: [
          SizedBox(width: 56, child: Text(day, style: AppText.labelLarge.copyWith(color: c.textPrimary))),
          const SizedBox(width: Space.sm),
          AppSwitch(value: active, onChanged: enabled ? onToggle : null, semanticLabel: day),
          const SizedBox(width: Space.md),
          Expanded(
            child: active
                ? Row(
                    children: [
                      AppTimeRangeField(from: from, to: to, onChanged: onRangeChanged, title: day, enabled: enabled),
                      const Spacer(),
                      if (onAddWindow != null)
                        AppIconButton(icon: AppIcons.plus, onPressed: onAddWindow, semanticLabel: 'הוספת חלון שעות'),
                    ],
                  )
                : Text('סגור', style: AppText.bodyMedium.copyWith(color: c.textTertiary)),
          ),
        ],
      ),
    );
  }
}
