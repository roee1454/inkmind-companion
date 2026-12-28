/// What can go wrong, by the codes the engine sends (`Problem` in engine/chat_export_engine/errors.py). Each has a screen
/// that says what happened and what to do: see screens/problem_words.dart.
enum ExportProblem {
  noDriver('no_driver'),
  unplugged('unplugged'),
  notTrusted('not_trusted'),
  locked('locked'),
  cancelledOnPhone('cancelled_on_phone'),
  phoneRefused('phone_refused'),
  passwordNeeded('password_needed'),
  wrongPassword('wrong_password'),
  whatsappMissing('whatsapp_missing'),
  whatsappEncrypted('whatsapp_encrypted'),
  noChats('no_chats'),
  noSpace('no_space'),
  notABackup('not_a_backup'),
  noAccess('no_access'),
  unexpected('unexpected');

  const ExportProblem(this.code);

  final String code;

  static ExportProblem ofCode(Object? code) => values.firstWhere((p) => p.code == code, orElse: () => unexpected);
}
