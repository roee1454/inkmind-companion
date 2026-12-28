import '../../core/routing/route_guard.dart';

/// Where each part of the settings lives. The list is `/settings`; its parts are pages under it, so each has its own web
/// address (and the setup checklist can point straight at one). Closures and the team keep the paths the navigation gives
/// them ([Paths.closures], [Paths.team]); the FAQ lives under the bot, beside the studio's own context: what the bot knows.
abstract final class SettingsPaths {
  static const home = Paths.settings;

  /// The studio setup on a computer, beside the list. On a phone it is a card at the top of the list.
  static const setup = '${Paths.settings}/setup';
  static const whatsapp = '${Paths.settings}/whatsapp';
  static const calendar = '${Paths.settings}/calendar';
  static const tracking = '${Paths.settings}/tracking';
  static const customerBot = '${Paths.settings}/customer-bot';
  static const botHours = '$customerBot/hours';
  static const botStaff = '$customerBot/staff';
  static const botMessages = '$customerBot/messages';
  static const botFaq = '$customerBot/faq';

  /// One WhatsApp template: the wording customers get, and a new wording on its way through Meta. The server's
  /// notifications about a wording link here.
  static String botTemplate(String key) => '$customerBot/templates/$key';

  /// What the studio tells the bot about itself, in its own words.
  static const botContext = '$customerBot/context';

  /// The step where the customer fills the health form and pays the deposit (step 4).
  static const botDeposit = '$customerBot/step/4';

  /// One step of the customer's way through the bot, 1 to 7.
  static String botStep(int n) => '$customerBot/step/$n';
  static const permissions = '${Paths.settings}/permissions';

  /// What the signed-in member is told about, and for owners and admins what each member of the team is told about.
  static const notificationChoices = '$permissions/notifications';

  /// How the app looks and moves on this device.
  static const display = '${Paths.settings}/display';

  /// The old address of the notifications page; it opens [permissions].
  static const notifications = '${Paths.settings}/notifications';
  static const ai = '${Paths.settings}/ai';

  /// Bringing in the studio's WhatsApp chats from before INKMIND, from a file. Owners and admins only.
  static const pastChats = '${Paths.settings}/past-chats';

  /// What the studio pays each month for Claude, WhatsApp messages and voice transcription. Owners and admins only.
  static const costs = '${Paths.settings}/costs';

  /// Every page that answers to a settings address.
  static const subPages = [
    setup,
    whatsapp,
    calendar,
    tracking,
    customerBot,
    botHours,
    botStaff,
    botMessages,
    botFaq,
    botContext,
    permissions,
    notificationChoices,
    notifications,
    display,
    ai,
    costs,
    pastChats,
  ];
}
