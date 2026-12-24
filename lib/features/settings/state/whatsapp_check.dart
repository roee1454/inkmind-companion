import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_error.dart';
import '../data/settings_models.dart';
import '../data/settings_repository.dart';
import 'settings_state.dart';

/// Where the live check of the WhatsApp line stands.
class WhatsAppCheckState {
  const WhatsAppCheckState({this.running = false, this.result, this.failure});

  final bool running;

  /// The line answered.
  final WhatsAppTestResult? result;
  final AppError? failure;

  /// Meta turned the line down. No answer from our own server says nothing about the line itself.
  bool get lineDown => failure != null && failure!.code == 'whatsapp_connection_failed';
}

/// The check that the page on a computer runs, kept while the settings are open so that the list beside the page says the
/// same as the page.
class WhatsAppCheck extends Notifier<WhatsAppCheckState> {
  @override
  WhatsAppCheckState build() => const WhatsAppCheckState();

  Future<void> run() async {
    state = const WhatsAppCheckState(running: true);
    try {
      final result = await ref.read(settingsRepositoryProvider).testWhatsapp();
      if (ref.mounted) state = WhatsAppCheckState(result: result);
    } on AppError catch (e) {
      if (!ref.mounted) return;
      state = WhatsAppCheckState(failure: e);
      // The server wrote the failure down: the page's list of errors shows it.
      if (state.lineDown) await ref.read(whatsappProvider.notifier).refresh();
    }
  }
}

final whatsappCheckProvider = NotifierProvider.autoDispose<WhatsAppCheck, WhatsAppCheckState>(WhatsAppCheck.new);
