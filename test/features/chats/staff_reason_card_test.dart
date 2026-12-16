import 'package:companion/features/chats/data/chat_models.dart';
import 'package:companion/features/chats/logic/thread_view.dart';
import 'package:flutter_test/flutter_test.dart';

/// Every code the server can put in `staffCallReason` (staff-attention.rules.ts), plus the names the app used before.
const serverReasons = [
  'price_offering',
  'receipt_verification',
  'slot_conflict',
  'artist_assignment',
  'reschedule_request',
  'cancel_request',
  'complaint',
  'customer_asked_for_human',
  'foreign_language',
  'unhandled_query',
  'consultation_alert',
  'security_alert',
  'touch_up_request',
  'no_show',
  'system_whatsapp_error',
  'system_database_error',
  'system_model_error',
  'ai_error',
  'whatsapp_error',
];

ChatSummary chat(
  String? reason, {
  String? details,
  ChatStatus status = ChatStatus.escalated,
  ChatControl control = ChatControl.staff,
  DateTime? pausedUntil,
  bool draftWaiting = false,
}) => ChatSummary(
  id: 'c',
  customerId: 'u',
  customerName: 'לקוח',
  customerPhone: '+9990000001',
  status: status,
  control: control,
  pausedUntil: pausedUntil,
  draftWaiting: draftWaiting,
  lastMessagePreview: '',
  unreadCount: 0,
  staffCallReason: reason,
  staffCallDetails: details,
  windowExpiresAt: DateTime(2030),
);

void main() {
  group('staff card, every reason', () {
    for (final reason in [...serverReasons, null, 'something_new']) {
      test('$reason', () {
        final panel = staffReasonPanel(chat: chat(reason));
        final buttons = [
          panel.primary,
          panel.secondary,
        ].whereType<PanelButton>();

        expect(panel.title, isNotEmpty);
        expect(
          panel.primary,
          isNotNull,
          reason: 'a handover card always offers a way to act',
        );
        expect(
          panel.reason,
          isNotNull,
          reason: 'every handover card can say why',
        );
        expect(panel.reason!.explanation, isNotEmpty);
        expect(panel.reason!.label, staffReasonLabel(reason));
        for (final b in buttons) {
          expect(b.label, isNotEmpty);
        }
      });
    }
  });

  test('a medical or age question offers a reply only', () {
    final panel = staffReasonPanel(chat: chat('consultation_alert'));
    expect(panel.primary?.action, PanelAction.talkToCustomer);
    expect(panel.secondary, isNull);
  });

  test(
    'a price, a proof or a late cancellation sends staff to the decision cards',
    () {
      for (final reason in [
        'price_offering',
        'receipt_verification',
        'cancel_request',
        'slot_conflict',
      ]) {
        final panel = staffReasonPanel(chat: chat(reason));
        expect(panel.primary?.action, PanelAction.openBotCards, reason: reason);
        expect(
          panel.secondary?.action,
          PanelAction.talkToCustomer,
          reason: reason,
        );
      }
    },
  );

  test('a suspicious conversation offers to block the customer', () {
    expect(
      staffReasonPanel(chat: chat('security_alert')).secondary?.action,
      PanelAction.block,
    );
  });

  test('the server names for failures get the failure cards', () {
    expect(
      staffReasonPanel(chat: chat('system_model_error')).secondary?.action,
      PanelAction.retryBot,
    );
    expect(
      staffReasonPanel(chat: chat('system_whatsapp_error')).primary?.action,
      PanelAction.checkConnection,
    );
    expect(staffReasonLabel('system_database_error'), 'תקלת מערכת');
    expect(staffReasonLabel('foreign_language'), 'שפה זרה');
  });

  test('the sheet carries what the bot wrote and what the customer said', () {
    final panel = staffReasonPanel(
      chat: chat('consultation_alert', details: 'אדום, נפוח ויוצא מוגלה'),
      lastCustomerMessage: 'הקעקוע אדום ונפוח',
    );
    expect(panel.reason!.botNote, 'אדום, נפוח ויוצא מוגלה');
    expect(panel.reason!.lastCustomerMessage, 'הקעקוע אדום ונפוח');
  });

  test(
    'a conversation the bot called staff for gets its card from the reason',
    () {
      final view = deriveThreadView(
        chat: chat('consultation_alert'),
        messages: const [],
        now: DateTime(2026, 12, 13, 12),
      );
      expect(view.panel?.primary?.action, PanelAction.talkToCustomer);
      expect(view.panel?.reason, isNotNull);
    },
  );

  group('who answers (B-60, B-88)', () {
    final now = DateTime(2026, 12, 16, 12);

    test(
      'a paused conversation says until when, and offers the bot back now',
      () {
        final view = deriveThreadView(
          chat: chat(
            null,
            status: ChatStatus.staffHandling,
            control: ChatControl.paused,
            pausedUntil: DateTime(2026, 12, 20, 14),
          ),
          messages: const [],
          now: now,
        );
        expect(view.statusLabel, 'הבוט מושהה עד 20.12 14:00');
        expect(view.panel?.primary?.action, PanelAction.endPause);
        expect(view.footer, ThreadFooter.composer);
      },
    );

    test('a blocked customer: staff can still write, and the card offers to unblock', () {
      final view = deriveThreadView(
        chat: chat(
          null,
          status: ChatStatus.staffHandling,
          control: ChatControl.blocked,
        ),
        messages: const [],
        now: now,
      );
      expect(view.statusLabel, 'לקוח חסום');
      expect(view.panel?.primary?.action, PanelAction.unblock);
      expect(view.footer, ThreadFooter.composerOnly);
    });

    test('a draft waiting for staff shows in the header', () {
      final view = deriveThreadView(
        chat: chat(
          null,
          status: ChatStatus.botActive,
          control: ChatControl.bot,
          draftWaiting: true,
        ),
        messages: const [],
        now: now,
      );
      expect(view.statusLabel, 'טיוטה לאישור');
      expect(view.footer, ThreadFooter.botActive);
    });

    test(
      'a pause after a handover is shown as the pause, not the handover',
      () {
        final view = deriveThreadView(
          chat: chat(
            'complaint',
            control: ChatControl.paused,
            pausedUntil: DateTime(2026, 12, 20, 14),
          ),
          messages: const [],
          now: now,
        );
        expect(view.panel?.primary?.action, PanelAction.endPause);
      },
    );
  });
}
