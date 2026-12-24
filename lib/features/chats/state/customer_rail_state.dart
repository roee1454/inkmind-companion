import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../ui/ui.dart';

/// The conversation in which the customer's projects and money were opened, on a computer; null while they are closed.
/// Beside the conversation they stay open from one customer to the next; over it, only for the one they were opened in.
final customerRailProvider = NotifierProvider<CustomerRailController, String?>(CustomerRailController.new);

class CustomerRailController extends Notifier<String?> {
  @override
  String? build() => null;

  void open(String chatId) => state = chatId;
  void close() => state = null;
}

/// Where the customer's projects and money stand.
enum RailPlace {
  closed,

  /// Over the conversation, until they are closed: a narrow window has no room for both.
  over,
  beside,

  /// Beside every conversation, with no way to close them: a large window has the room.
  always;

  bool get stands => this == beside || this == always;

  /// From this width the conversation keeps enough room for a message and a decision with the projects beside it.
  static const double besideFrom = 1350;

  static RailPlace of(BuildContext context, {required String? openIn, required String? chatId}) {
    if (chatId == null) return closed;
    final width = MediaQuery.sizeOf(context).width;
    if (width >= DeskSizes.large) return always;
    if (openIn == null) return closed;
    if (width >= besideFrom) return beside;
    return openIn == chatId ? over : closed;
  }
}
