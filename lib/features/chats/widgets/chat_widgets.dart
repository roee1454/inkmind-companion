import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/auth/session_controller.dart' show myStaffIdProvider;
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/state/customers_state.dart' show blacklistOfProvider;
import '../../customers/widgets/blacklist_widgets.dart';
import '../data/chat_models.dart';
import '../logic/chat_format.dart';
import '../logic/thread_view.dart';
import '../voice/voice_note_message.dart';

/// One inbox row. A blacklisted customer has the inked avatar and "מושחר" after the name.
class ChatRow extends ConsumerWidget {
  const ChatRow({
    super.key,
    required this.chat,
    required this.now,
    this.cardWaiting = false,
    this.selected = false,
    this.showDivider = true,
    this.closesGroup = false,
    this.tools,
    required this.onTap,
  });
  final ChatSummary chat;
  final DateTime now;

  /// Open beside the list (on a computer).
  final bool selected;

  /// A decision card of this conversation waits for staff.
  final bool cardWaiting;

  /// Off for the last row of a short list.
  final bool showDivider;

  /// The last of the pinned ones.
  final bool closesGroup;

  /// In place of the time, while the mouse is on the row.
  final Widget? tools;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final unread = chat.unread;
    final me = ref.watch(myStaffIdProvider);
    // The row's own flag, or a mark set a moment ago that the row has not caught up with.
    final blacklisted = chat.customerBlacklisted || ref.watch(blacklistOfProvider(chat.customerId)) != null;
    final prefix = switch (chat.lastMessageSender) {
      MessageSender.bot => 'הבוט: ',
      MessageSender.staff => 'את/ה: ',
      _ => '',
    };
    final waits = chat.needsStaff || chat.draftWaiting || cardWaiting || chat.openParkedQuestions > 0;
    // On a computer the line itself says who waits; a phone has the dot on the avatar.
    final desk = context.onDesk;
    return AppListRow(
      title: chat.customerName,
      subtitleStyle: desk && waits ? TextStyle(color: chat.needsStaff ? c.textDanger : c.textPrimary, fontWeight: FontWeight.w600) : null,
      subtitle: chat.needsStaff
          ? staffReasonLabel(chat.staffCallReason)
          : cardWaiting
          ? 'מחכה להחלטה שלכם'
          : chat.openParkedQuestions > 0
          ? 'שאלה מחכה לתשובה · $prefix${chat.lastMessagePreview}'
          : chat.draftWaiting
          ? 'טיוטה לאישור: ${chat.lastMessagePreview}'
          : chat.blocked
          ? 'לקוח חסום'
          : chat.paused
          ? 'הבוט מושהה · $prefix${chat.lastMessagePreview}'
          : '$prefix${chat.lastMessagePreview}',
      unread: unread,
      selected: selected,
      showDivider: showDivider,
      closesGroup: closesGroup,
      onTap: onTap,
      titleTrailing: blacklisted ? const BlacklistBadge() : null,
      leading: Stack(
        clipBehavior: Clip.none,
        children: [
          AppAvatar(initials: initialsOf(chat.customerName), colorKey: chat.customerId, blackened: blacklisted),
          if (waits && !desk)
            PositionedDirectional(
              top: -2,
              end: -2,
              child: Container(
                width: 14,
                height: 14,
                decoration: BoxDecoration(
                  // A draft, a card or a question waits for staff: amber, not the red of a handover.
                  color: chat.needsStaff ? c.actionDanger : c.textWarning,
                  shape: BoxShape.circle,
                  border: Border.all(color: c.bgSurface, width: 2),
                ),
              ),
            ),
        ],
      ),
      trailing:
          tools ??
          ConversationTrailing(
            time: inboxTime(chat.lastMessageAt, now),
            unreadCount: chat.unreadCount > 0 ? chat.unreadCount : null,
            unread: chat.markedUnread,
            pinned: chat.pinnedFor(me) && !chat.putAway,
            muted: chat.mutedFor(me),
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
    this.onBack,
    required this.onMore,
  });
  final ChatSummary chat;
  final String statusLabel;
  final StatusTone tone;

  /// Null beside the inbox on a computer: the list is right there, so there is no back.
  final VoidCallback? onBack;
  final VoidCallback onMore;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final phone = context.onPhone;
    return Container(
      height: phone ? 68 : 72,
      padding: const EdgeInsets.symmetric(horizontal: Space.sm),
      decoration: BoxDecoration(
        color: c.bgSurface,
        border: phone ? null : Border(bottom: BorderSide(color: c.borderDefault)),
      ),
      child: Row(
        children: [
          if (onBack != null) ...[
            AppBackButton(onPressed: onBack),
            const SizedBox(width: Space.md),
          ] else
            const SizedBox(width: Space.sm),
          CustomerAvatar(customerId: chat.customerId, initials: initialsOf(chat.customerName), blacklisted: chat.customerBlacklisted),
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
                // On a phone the one line under the name is who answers now; the number is in the customer's card.
                if (phone)
                  _StatusLine(label: statusLabel, tone: tone)
                else
                Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Directionality(
                    textDirection: TextDirection.ltr,
                    child: Text(
                      chat.customerPhone,
                      style: context.meta.copyWith(color: c.textSecondary),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (!phone) ...[StatusBadge(label: statusLabel, tone: tone), const SizedBox(width: Space.xs)],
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

/// Who answers in the conversation now, under the customer's name on a phone.
class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.label, required this.tone});

  final String label;
  final StatusTone tone;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final (dot, ink) = switch (tone) {
      StatusTone.success => (c.textSuccess, c.textSecondary),
      StatusTone.warning => (c.textWarning, c.textWarning),
      StatusTone.danger => (c.actionDanger, c.textDanger),
      _ => (c.iconSecondary, c.textSecondary),
    };
    return Row(
      spacing: 6,
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: dot, shape: BoxShape.circle)),
        Flexible(
          child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.under.copyWith(color: ink)),
        ),
      ],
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
    final description = context.onPhone ? panel.brief ?? '' : panel.description;
    return Container(
      margin: const EdgeInsets.fromLTRB(Space.lg, Space.sm, Space.lg, Space.sm),
      padding: const EdgeInsets.all(Space.lg),
      decoration: cardFrame(context, border: danger ? c.actionDanger.withValues(alpha: 0.4) : null)
          .copyWith(color: danger ? c.bgDangerSubtle : null),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              AppGlyphIcon(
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
          if (description.isNotEmpty) ...[
            const SizedBox(height: Space.xs),
            Text(
              description,
              style: context.under.copyWith(color: c.textSecondary),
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
    this.onOpenLink,
  });
  final ChatMessage message;
  final VoidCallback? onRetry;
  final VoidCallback? onOpenImage;

  /// Opens a file's link outside the app: to look at it, or, with its download link, to save it.
  final ValueChanged<String>? onOpenLink;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final time = clock(message.timestamp.toLocal());
    final delivered = message.status == DeliveryStatus.delivered || message.status == DeliveryStatus.read;
    final senderLabel = switch (message.sender) {
      MessageSender.bot => 'הבוט',
      MessageSender.staff => message.senderName ?? 'צוות',
      MessageSender.client => null,
    };
    final media = message.media;
    final local = message.attachment;
    final Widget bubble;
    if (message.isVoice) {
      bubble = VoiceNoteMessage(message: message);
    } else if (message.isImage) {
      bubble = MediaImageBubble(
        sender: message.sender,
        time: time,
        url: media?.url,
        bytes: local?.bytes,
        pixelWidth: media?.width ?? local?.width,
        pixelHeight: media?.height ?? local?.height,
        caption: message.body,
        senderLabel: senderLabel,
        delivered: delivered,
        pending: message.sending,
        progress: message.sending ? message.progress : null,
        onTap: media != null ? onOpenImage : null,
      );
    } else if (message.isFile || local != null) {
      final name = media?.name ?? local?.name ?? (message.type == 'video' ? 'סרטון' : 'קובץ');
      bubble = MediaFileBubble(
        sender: message.sender,
        time: time,
        name: name,
        mime: media?.mime ?? local?.mime,
        bytes: media?.bytes ?? local?.bytes.length,
        caption: message.body,
        senderLabel: senderLabel,
        delivered: delivered,
        pending: message.sending,
        progress: message.sending ? message.progress : null,
        onOpen: media == null || onOpenLink == null ? null : () => onOpenLink!(media.url),
        onDownload: media?.downloadUrl == null || onOpenLink == null ? null : () => onOpenLink!(media!.downloadUrl!),
      );
    } else {
      bubble = MessageBubble(
        text: message.body,
        sender: message.sender,
        time: time,
        delivered: delivered,
        pending: message.sending,
        senderLabel: senderLabel,
      );
    }
    if (!message.failed) return bubble;
    if (context.onDesk) return _failed(context, bubble);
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
              AppGlyphIcon(AppIcons.alertCircle, size: 14, color: c.textDanger),
              const SizedBox(width: Space.xs),
              Text(
                'לא נשלחה · נסו שוב',
                style: AppText.caption.copyWith(color: c.textDanger),
              ),
            ],
          ),
        ),
        // Why this device's send failed, as the server said it; a message the server marked failed shows its own.
        if (message.local && (message.errorDetail ?? '').isNotEmpty)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 280),
            child: Text(
              message.errorDetail!,
              textAlign: TextAlign.end,
              style: AppText.caption.copyWith(color: c.textDanger),
            ),
          ),
      ],
    );
  }

  Widget _failed(BuildContext context, Widget bubble) {
    final c = context.colors;
    // Why this device's send failed, as the server said it; a message the server marked failed shows its own.
    final why = message.local ? message.errorDetail ?? '' : '';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        FailedMessage(child: bubble),
        const SizedBox(height: Space.xs),
        Pressable(
          onTap: onRetry,
          borderRadius: Radii.sm,
          motion: PressMotion.none,
          semanticLabel: 'שליחה מחדש',
          builder: (_, _) => Padding(
            padding: const EdgeInsets.all(Space.xs),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 6,
              children: [
                AppGlyphIcon(AppIcons.alertCircle, size: 16, color: c.textDanger),
                Text('לא נשלחה · נסו שוב', style: AppText.bodySmall.copyWith(color: c.textDanger, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ),
        if (why.isNotEmpty)
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: DeskBubble.maxWidth),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: Space.xs),
              child: Text(why, textAlign: TextAlign.end, style: AppText.caption.copyWith(color: c.textDanger)),
            ),
          ),
      ],
    );
  }
}

/// The pictures of one album (see `groupAlbums`) as one bubble. A tap opens the tapped picture in the viewer.
class AlbumBubble extends StatelessWidget {
  const AlbumBubble({super.key, required this.messages, required this.onOpenImage});

  final List<ChatMessage> messages;
  final ValueChanged<ChatMessage> onOpenImage;

  @override
  Widget build(BuildContext context) {
    final last = messages.last;
    // WhatsApp lets each picture of an album carry its own caption; the bubble shows them one under the other.
    final caption = [for (final m in messages) if (m.body.trim().isNotEmpty) m.body.trim()].join('\n');
    final delivered = last.status == DeliveryStatus.delivered || last.status == DeliveryStatus.read;
    return MediaAlbumBubble(
      sender: last.sender,
      time: clock(last.timestamp.toLocal()),
      pictures: [
        for (final m in messages)
          AlbumPicture(url: m.media!.url, width: m.media!.width, height: m.media!.height),
      ],
      caption: caption,
      delivered: delivered,
      onOpen: (i) => onOpenImage(messages[i]),
    );
  }
}
