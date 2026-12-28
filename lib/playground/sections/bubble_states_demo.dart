import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../theme/app_theme.dart';
import '../../ui/ui.dart';

/// A small conversation whose messages come, are sent, are read and fail at the press of a button.
class BubbleStatesDemo extends StatefulWidget {
  const BubbleStatesDemo({super.key, required this.picture});

  /// A small picture to send, 4 by 3.
  final String picture;

  @override
  State<BubbleStatesDemo> createState() => _BubbleStatesDemoState();
}

class _Message {
  _Message(this.id, this.sender, this.text, {this.status, this.arrival});

  final int id;
  final MessageSender sender;
  final String text;
  final MessageArrival? arrival;
  DeliveryStatus? status;

  /// How far the upload of a picture got; null for words, and once it is there.
  double? progress;
  bool picture = false;
}

class _BubbleStatesDemoState extends State<BubbleStatesDemo> {
  static const _gap = Space.sm;

  final _messages = [_Message(0, MessageSender.client, 'היי, אשמח לקעקוע קטן על פרק היד')];
  final Set<Timer> _timers = {};
  int _last = 0;
  bool _typing = false;

  void _later(int ms, VoidCallback change) {
    late final Timer timer;
    timer = Timer(Duration(milliseconds: ms), () {
      _timers.remove(timer);
      setState(change);
    });
    _timers.add(timer);
  }

  _Message _add(MessageSender sender, String text, {DeliveryStatus? status, MessageArrival arrival = const MessageArrival()}) {
    final m = _Message(++_last, sender, text, status: status, arrival: arrival);
    _messages.add(m);
    if (_messages.length > 4) _messages.removeAt(0);
    return m;
  }

  void _send({required bool fails}) => setState(() => _follow(_add(MessageSender.staff, 'בטח, אצייר לך כמה אפשרויות עד מחר', status: DeliveryStatus.sending), fails: fails));

  void _follow(_Message m, {required bool fails}) {
    if (fails) return _later(1100, () => m.status = DeliveryStatus.failed);
    _later(1100, () => m.status = DeliveryStatus.sent);
    _later(2000, () => m.status = DeliveryStatus.delivered);
    _later(3000, () => m.status = DeliveryStatus.read);
  }

  void _sendPicture() => setState(() {
    final m = _add(MessageSender.staff, '', status: DeliveryStatus.sending)
      ..picture = true
      ..progress = 0;
    for (var i = 1; i <= 10; i++) {
      _later(i * 220, () => m.progress = i / 10);
    }
    _later(2500, () {
      m
        ..progress = null
        ..status = DeliveryStatus.sent;
    });
  });

  void _again() {
    final failed = _messages.lastWhere((m) => m.status == DeliveryStatus.failed);
    setState(() => failed.status = DeliveryStatus.sending);
    _follow(failed, fails: false);
  }

  void _answer() {
    if (_typing) return;
    setState(() => _typing = true);
    _later(1500, () {
      final typed = TypingIndicator.sizeOf(context, MessageSender.bot);
      _typing = false;
      _add(MessageSender.bot, 'מעולה! יש מקום ביום רביעי ב-16:00, מתאים?', status: DeliveryStatus.sent, arrival: MessageArrival(from: typed, room: typed.height + _gap));
    });
  }

  @override
  void dispose() {
    for (final timer in _timers) {
      timer.cancel();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget row(Widget child) => Padding(padding: const EdgeInsets.only(top: _gap), child: child);
    Widget button(String label, VoidCallback? onPressed) => AppButton(label: label, onPressed: onPressed, style: AppButtonStyle.secondary, size: AppButtonSize.small);
    return InkStage(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            color: c.bgCanvas,
            height: 340,
            padding: const EdgeInsets.all(Space.md),
            child: ListView(
              reverse: true,
              children: [
                if (_typing)
                  MessageRoom(key: const ValueKey('typing'), arrival: const MessageArrival(), child: row(const TypingIndicator())),
                for (final m in _messages.reversed)
                  MessageRoom(
                    key: ValueKey(m.id),
                    arrival: m.arrival,
                    child: row(
                      m.picture
                          ? MediaImageBubble(url: widget.picture, pixelWidth: 160, pixelHeight: 120, sender: m.sender, time: '14:40', status: m.status, progress: m.progress)
                          : MessageBubble(text: m.text, sender: m.sender, time: '14:40', status: m.status),
                    ),
                  ),
              ],
            ),
          ),
          InkFloor(
            child: Padding(
              padding: const EdgeInsets.all(Space.md),
              child: Wrap(
                spacing: Space.sm,
                runSpacing: Space.sm,
                children: [
                  button('הלקוח כותב', () => setState(() => _add(MessageSender.client, 'אפשר גם עם ענף קטן ליד הציפור?'))),
                  button('הבוט עונה', _answer),
                  button('שליחה', () => _send(fails: false)),
                  button('שליחת תמונה', _sendPicture),
                  button('שליחה שנכשלת', () => _send(fails: true)),
                  button('ניסיון חוזר', _messages.any((m) => m.status == DeliveryStatus.failed) ? _again : null),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
