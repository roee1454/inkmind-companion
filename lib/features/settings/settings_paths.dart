import '../../core/routing/route_guard.dart';

/// Where each part of the settings lives. The list is `/settings`; its parts are pages under it, so each has its own web
/// address (and the setup checklist can point straight at one). Closures, FAQ and the team keep the paths the navigation
/// gives them ([Paths.closures], [Paths.faq], [Paths.team]).
abstract final class SettingsPaths {
  static const home = Paths.settings;
  static const studio = '${Paths.settings}/studio';
  static const whatsapp = '${Paths.settings}/whatsapp';
  static const calendar = '${Paths.settings}/calendar';
  static const payments = '${Paths.settings}/payments';
  static const policy = '${Paths.settings}/policy';
  static const projects = '${Paths.settings}/projects';
  static const bot = '${Paths.settings}/bot';
  static const customerBot = '${Paths.settings}/customer-bot';
  static const notifications = '${Paths.settings}/notifications';
  static const ai = '${Paths.settings}/ai';

  /// Every page that answers to a settings address.
  static const subPages = [
    studio,
    whatsapp,
    calendar,
    payments,
    policy,
    projects,
    bot,
    customerBot,
    notifications,
    ai,
  ];
}
