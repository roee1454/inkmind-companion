import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';

/// "Send a new code", which waits out the server's resend limit first and counts the seconds down.
class ResendCodeButton extends StatefulWidget {
  const ResendCodeButton({super.key, required this.initialSeconds, required this.onResend, this.enabled = true});

  /// The wait the server asked for when it sent the code.
  final int initialSeconds;

  /// Asks for a new code. Returns the next wait, or null when it failed (the screen shows why).
  final Future<int?> Function() onResend;
  final bool enabled;

  @override
  State<ResendCodeButton> createState() => _ResendCodeButtonState();
}

class _ResendCodeButtonState extends State<ResendCodeButton> {
  late int _left = widget.initialSeconds;
  Timer? _timer;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_left > 0) setState(() => _left--);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _resend() async {
    setState(() => _sending = true);
    final next = await widget.onResend();
    if (!mounted) return;
    setState(() {
      _sending = false;
      if (next != null) _left = next;
    });
  }

  @override
  Widget build(BuildContext context) {
    final waiting = _left > 0;
    return AppButton(
      label: waiting ? 'שליחה חוזרת בעוד $_left שניות' : 'שליחת קוד חדש',
      style: AppButtonStyle.tertiary,
      size: AppButtonSize.small,
      loading: _sending,
      onPressed: widget.enabled && !waiting && !_sending ? _resend : null,
    );
  }
}
