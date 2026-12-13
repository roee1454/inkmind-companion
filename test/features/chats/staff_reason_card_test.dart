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

const priceActions = {PanelAction.sendPriceQuote, PanelAction.sendSketchApproval};

ChatSummary chat(String? reason, ChatState state, {String? details}) => ChatSummary(
  id: 'c',
  customerId: 'u',
  customerName: 'לקוח',
  customerPhone: '+9990000001',
  status: ChatStatus.escalated,
  state: state,
  lastMessagePreview: '',
  unreadCount: 0,
  staffCallReason: reason,
  staffCallDetails: details,
);

AppointmentBrief appt({bool sketch = false, bool receipt = false}) => AppointmentBrief(
  id: 'a',
  type: sketch ? 'sketch' : 'tattoo',
  when: 'יום ג׳ 10:00',
  staffName: 'רואי',
  deposit: 200,
  receiptUrl: receipt ? 'https://x/receipt.png' : null,
  health: const HealthDeclaration(signed: false),
);

void main() {
  group('staff card, every reason in every conversation state', () {
    for (final reason in [...serverReasons, null, 'something_new']) {
      for (final state in ChatState.values) {
        for (final appointment in [null, appt(), appt(sketch: true, receipt: true)]) {
          test('$reason / ${state.name} / ${appointment == null ? 'no appointment' : appointment.type}', () {
            final panel = staffReasonPanel(chat: chat(reason, state), appointment: appointment);
            final buttons = [panel.primary, panel.secondary].whereType<PanelButton>();

            expect(panel.title, isNotEmpty);
            expect(panel.primary, isNotNull, reason: 'a handover card always offers a way to act');
            expect(panel.reason, isNotNull, reason: 'every handover card can say why');
            expect(panel.reason!.explanation, isNotEmpty);
            expect(panel.reason!.label, staffReasonLabel(reason));
            for (final b in buttons) {
              expect(b.label, isNotEmpty);
            }
            if (reason != 'price_offering') {
              expect(buttons.map((b) => b.action).toSet().intersection(priceActions), isEmpty, reason: 'only a price request offers a price quote');
            }
          });
        }
      }
    }
  });

  test('a medical or age question offers a reply, not a price quote', () {
    final panel = staffReasonPanel(chat: chat('consultation_alert', ChatState.awaitPriceOffer), appointment: appt());
    expect(panel.primary?.action, PanelAction.talkToCustomer);
    expect(panel.secondary, isNull);
  });

  test('a price request in the pricing state offers the quote; a sketch offers its approval', () {
    expect(staffReasonPanel(chat: chat('price_offering', ChatState.awaitPriceOffer), appointment: appt()).primary?.action, PanelAction.sendPriceQuote);
    expect(staffReasonPanel(chat: chat('price_offering', ChatState.awaitPriceOffer), appointment: appt(sketch: true)).primary?.action, PanelAction.sendSketchApproval);
  });

  test('a receipt to verify offers the approval, with no receipt it offers to confirm without one', () {
    expect(staffReasonPanel(chat: chat('receipt_verification', ChatState.awaitPayment), appointment: appt(receipt: true)).primary?.action, PanelAction.reviewReceipt);
    final none = staffReasonPanel(chat: chat('receipt_verification', ChatState.awaitPayment), appointment: appt());
    expect(none.primary?.action, PanelAction.talkToCustomer);
    expect(none.secondary?.action, PanelAction.confirmDeposit);
  });

  test('the server names for failures get the failure cards', () {
    expect(staffReasonPanel(chat: chat('system_model_error', ChatState.newLead), appointment: null).secondary?.action, PanelAction.retryBot);
    expect(staffReasonPanel(chat: chat('system_whatsapp_error', ChatState.newLead), appointment: null).primary?.action, PanelAction.checkConnection);
    expect(staffReasonLabel('system_database_error'), 'תקלת מערכת');
  });

  test('the sheet carries what the bot wrote and what the customer said', () {
    final panel = staffReasonPanel(
      chat: chat('consultation_alert', ChatState.collectingInfo, details: 'אדום, נפוח ויוצא מוגלה'),
      appointment: null,
      lastCustomerMessage: 'הקעקוע אדום ונפוח',
    );
    expect(panel.reason!.botNote, 'אדום, נפוח ויוצא מוגלה');
    expect(panel.reason!.lastCustomerMessage, 'הקעקוע אדום ונפוח');
  });

  test('a conversation the bot called staff for gets its card from the reason, over the state card', () {
    final view = deriveThreadView(
      chat: chat('consultation_alert', ChatState.awaitPriceOffer),
      appointment: appt(),
      messages: const [],
      now: DateTime(2026, 12, 13, 12),
    );
    expect(view.panel?.primary?.action, PanelAction.talkToCustomer);
    expect(view.panel?.reason, isNotNull);
  });
}
