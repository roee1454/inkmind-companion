import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../data/chat_models.dart';
import '../logic/chat_format.dart';
import '../logic/thread_view.dart';
import '../voice/voice_note_message.dart';

/// One inbox row.
class ChatRow extends StatelessWidget {
  const ChatRow({
    super.key,
    required this.chat,
    required this.now,
    this.cardWaiting = false,
    required this.onTap,
  });
  final ChatSummary chat;
  final DateTime now;

  /// A decision card of this conversation waits for staff.
  final bool cardWaiting;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final unread = chat.unreadCount > 0;
    final prefix = switch (chat.lastMessageSender) {
      MessageSender.bot => 'הבוט: ',
      MessageSender.staff => 'את/ה: ',
      _ => '',
    };
    return AppListRow(
      title: chat.customerName,
      subtitle: chat.needsStaff
          ? staffReasonLabel(chat.staffCallReason)
          : cardWaiting
          ? 'מחכה להחלטה שלכם'
          : chat.draftWaiting
          ? 'טיוטה לאישור: ${chat.lastMessagePreview}'
          : chat.blocked
          ? 'לקוח חסום'
          : chat.paused
          ? 'הבוט מושהה · $prefix${chat.lastMessagePreview}'
          : '$prefix${chat.lastMessagePreview}',
      unread: unread,
      onTap: onTap,
      leading: Stack(
        clipBehavior: Clip.none,
        children: [
          AppAvatar(initials: initialsOf(chat.customerName)),
          if (chat.needsStaff || chat.draftWaiting || cardWaiting)
            PositionedDirectional(
              top: -2,
              end: -2,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  // A draft or a card waits for staff: amber, not the red of a handover.
                  color: chat.needsStaff ? c.actionDanger : c.textWarning,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.bgSurface, width: 2),
                ),
              ),
            ),
        ],
      ),
      trailing: ConversationTrailing(
        time: inboxTime(chat.lastMessageAt, now),
        unreadCount: unread ? chat.unreadCount : null,
      ),
    );
  }
}

/// Top bar of a thread: back, who, status, more.
class ThreadHeader extends StatelessWidget {
  const ThreadHeader({
    super.key,
    required this.chat,
    required this.statusLabel,
    required this.tone,
    required this.onBack,
    required this.onMore,
  });
  final ChatSummary chat;
  final String statusLabel;
  final StatusTone tone;
  final VoidCallback onBack;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      height: 72,
      padding: const EdgeInsets.symmetric(horizontal: Space.sm),
      decoration: BoxDecoration(
        color: c.bgSurface,
        border: Border(bottom: BorderSide(color: c.borderDefault)),
      ),
      child: Row(
        children: [
          AppIconButton(
            icon: AppIcons.back,
            onPressed: onBack,
            semanticLabel: 'חזרה',
          ),
          const SizedBox(width: Space.xs),
          AppAvatar(
            initials: initialsOf(chat.customerName),
            size: AvatarSize.medium,
          ),
          const SizedBox(width: Space.md),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  chat.customerName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.labelLarge.copyWith(color: c.textPrimary),
                ),
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      chat.customerPhone,
                      style: AppText.caption.copyWith(color: c.textSecondary),
                    ),
                  ),
                ),
              ],
            ),
          ),
          StatusBadge(label: statusLabel, tone: tone),
          const SizedBox(width: Space.xs),
          AppIconButton(
            icon: AppIcons.more,
            onPressed: onMore,
            semanticLabel: 'עוד פעולות',
          ),
        ],
      ),
    );
  }
}

/// The "what needs you" card above the composer.
class ActionPanel extends StatelessWidget {
  const ActionPanel({
    super.key,
    required this.panel,
    required this.danger,
    required this.onAction,
    this.onShowReason,
    this.busy = false,
  });
  final ThreadPanel panel;
  final bool danger;
  final ValueChanged<PanelAction> onAction;

  /// Opens the sheet that says why the bot called the staff; the button shows only when the panel has a reason.
  final ValueChanged<StaffReason>? onShowReason;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = panel.primary;
    final s = panel.secondary;
    return Container(
      margin: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.sm),
      padding: const EdgeInsets.all(Space.lg),
      decoration: BoxDecoration(
        color: danger ? c.bgDangerSubtle : c.bgSurface,
        borderRadius: Radii.circular(Radii.lg),
        border: Border.all(
          color: danger
              ? c.actionDanger.withValues(alpha: 0.4)
              : c.borderDefault,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Icon(
                danger ? AppIcons.alertCircle : AppIcons.info,
                size: 20,
                color: danger ? c.textDanger : c.textBrand,
              ),
              const SizedBox(width: Space.sm),
              Expanded(
                child: Text(
                  panel.title,
                  style: AppText.labelLarge.copyWith(color: c.textPrimary),
                ),
              ),
            ],
          ),
          if (panel.description.isNotEmpty) ...[
            const SizedBox(height: Space.xs),
            Text(
              panel.description,
              style: AppText.bodySmall.copyWith(color: c.textSecondary),
            ),
          ],
          if (p != null || s != null) ...[
            const SizedBox(height: Space.md),
            Row(
              children: [
                if (p != null)
                  Expanded(
                    child: AppButton(
                      label: p.label,
                      loading: busy,
                      onPressed: busy ? null : () => onAction(p.action),
                      size: AppButtonSize.small,
                      expand: true,
                    ),
                  ),
                if (p != null && s != null) const SizedBox(width: Space.sm),
                if (s != null)
                  Expanded(
                    child: AppButton(
                      label: s.label,
                      onPressed: busy ? null : () => onAction(s.action),
                      style: AppButtonStyle.secondary,
                      size: AppButtonSize.small,
                      expand: true,
                    ),
                  ),
              ],
            ),
          ],
          if (panel.reason != null && onShowReason != null) ...[
            const SizedBox(height: Space.sm),
            AppButton(
              label: 'למה הבוט פנה אליכם?',
              onPressed: () => onShowReason!(panel.reason!),
              style: AppButtonStyle.tertiary,
              size: AppButtonSize.small,
              expand: true,
            ),
          ],
        ],
      ),
    );
  }
}

/// A message, with what a failed one needs: a red outline and "tap to retry".
class ChatBubble extends StatelessWidget {
  const ChatBubble({
    super.key,
    required this.message,
    this.onRetry,
    this.onOpenImage,
  });
  final ChatMessage message;
  final VoidCallback? onRetry;
  final VoidCallback? onOpenImage;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final text = message.isImage && message.body.isEmpty
        ? 'תמונה'
        : message.body;
    final bubble = message.isVoice
        ? VoiceNoteMessage(message: message)
        : message.isImage
        ? _ImageBubble(message: message, onTap: onOpenImage)
        : MessageBubble(
            text: text,
            sender: message.sender,
            time: clock(message.timestamp.toLocal()),
            delivered:
                message.status == DeliveryStatus.delivered ||
                message.status == DeliveryStatus.read,
            pending: message.sending,
            senderLabel: switch (message.sender) {
              MessageSender.bot => 'הבוט',
              MessageSender.staff => message.senderName ?? 'צוות',
              MessageSender.client => null,
            },
          );
    if (!message.failed) return bubble;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: Radii.circular(Radii.lg),
            border: Border.all(color: c.actionDanger),
          ),
          child: bubble,
        ),
        const SizedBox(height: Space.xs),
        Pressable(
          onTap: onRetry,
          borderRadius: Radii.sm,
          semanticLabel: 'שליחה מחדש',
          builder: (_, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(AppIcons.alertCircle, size: 14, color: c.textDanger),
              const SizedBox(width: Space.xs),
              Text(
                'לא נשלחה · נסו שוב',
                style: AppText.caption.copyWith(color: c.textDanger),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ImageBubble extends StatelessWidget {
  const _ImageBubble({required this.message, this.onTap});
  final ChatMessage message;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final client = message.sender == MessageSender.client;
    return Align(
      alignment: client
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: Pressable(
        onTap: onTap,
        borderRadius: Radii.lg,
        semanticLabel: 'פתיחת תמונה',
        builder: (_, _) => Container(
          width: 220,
          height: 160,
          decoration: BoxDecoration(
            color: c.bgSubtle,
            borderRadius: Radii.circular(Radii.lg),
            border: Border.all(color: c.borderDefault),
          ),
          clipBehavior: Clip.antiAlias,
          child:
              message.mediaUrl != null && message.mediaUrl!.startsWith('http')
              ? Image.network(
                  message.mediaUrl!,
                  fit: BoxFit.cover,
                  // The link stays the same for an hour (server BC-065), so the cache serves it; decode at the
                  // bubble's size, not the photo's, and keep the old frame while a new link loads.
                  cacheWidth: (220 * MediaQuery.devicePixelRatioOf(context)).round(),
                  gaplessPlayback: true,
                  errorBuilder: (_, _, _) =>
                      Icon(AppIcons.image, size: 40, color: c.iconSecondary),
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(AppIcons.image, size: 40, color: c.iconSecondary),
                    const SizedBox(height: Space.xs),
                    Text(
                      message.body.isEmpty ? 'תמונה' : message.body,
                      style: AppText.caption.copyWith(color: c.textSecondary),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
