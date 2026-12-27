import 'app_glyph.dart';

/// The icon roles of the app, each mapped to a hand-drawn [AppGlyph]. Callers name the role (`AppIcons.trash`), so a
/// glyph can be redrawn or swapped here without touching them.
abstract final class AppIcons {
  static const AppGlyph alertCircle = AppGlyph.alertCircle;

  /// A serious warning about a person or a thing (a blacklisted customer), heavier than [alertCircle].
  static const AppGlyph warning = AppGlyph.warning;
  static const AppGlyph bell = AppGlyph.bell;
  static const AppGlyph fingerprint = AppGlyph.fingerprint;
  static const AppGlyph bolt = AppGlyph.bolt;
  static const AppGlyph plug = AppGlyph.plug;
  static const AppGlyph bot = AppGlyph.bot;
  static const AppGlyph calendar = AppGlyph.calendar;
  static const AppGlyph chat = AppGlyph.chat;
  static const AppGlyph check = AppGlyph.check;
  static const AppGlyph checkCircle = AppGlyph.checkCircle;
  static const AppGlyph checkDouble = AppGlyph.checkDouble;
  static const AppGlyph chevronDown = AppGlyph.chevronDown;
  static const AppGlyph chevronUp = AppGlyph.chevronUp;

  /// "Back" and "forward" chevrons. Both glyphs mirror themselves with the text direction, so never pick one by the
  /// layout direction: in Hebrew [back] is drawn pointing right and [forward] pointing left. Use [back] for back buttons
  /// and "previous", [forward] for rows that open something and "next".
  static const AppGlyph back = AppGlyph.chevronBack;
  static const AppGlyph forward = AppGlyph.chevronForward;
  static const AppGlyph clock = AppGlyph.clock;
  static const AppGlyph close = AppGlyph.close;
  static const AppGlyph copy = AppGlyph.copy;
  static const AppGlyph edit = AppGlyph.edit;
  static const AppGlyph eye = AppGlyph.eye;
  static const AppGlyph eyeOff = AppGlyph.eyeOff;
  static const AppGlyph fileText = AppGlyph.fileText;
  static const AppGlyph filter = AppGlyph.filter;
  static const AppGlyph folder = AppGlyph.projects;
  static const AppGlyph helpCircle = AppGlyph.helpCircle;
  static const AppGlyph image = AppGlyph.image;
  static const AppGlyph imageBroken = AppGlyph.imageBroken;
  static const AppGlyph camera = AppGlyph.camera;
  static const AppGlyph download = AppGlyph.download;
  static const AppGlyph file = AppGlyph.file;
  static const AppGlyph music = AppGlyph.music;
  static const AppGlyph home = AppGlyph.home;
  static const AppGlyph info = AppGlyph.info;
  static const AppGlyph link = AppGlyph.link;
  static const AppGlyph logout = AppGlyph.logout;
  static const AppGlyph mail = AppGlyph.mail;
  static const AppGlyph more = AppGlyph.more;
  static const AppGlyph settings = AppGlyph.settings;
  static const AppGlyph team = AppGlyph.team;
  static const AppGlyph closures = AppGlyph.closures;
  static const AppGlyph paperclip = AppGlyph.paperclip;
  static const AppGlyph phone = AppGlyph.phone;
  static const AppGlyph plus = AppGlyph.plus;
  static const AppGlyph refresh = AppGlyph.refresh;
  static const AppGlyph search = AppGlyph.search;
  static const AppGlyph send = AppGlyph.send;
  static const AppGlyph mic = AppGlyph.mic;
  static const AppGlyph lock = AppGlyph.lock;
  static const AppGlyph play = AppGlyph.play;
  static const AppGlyph pause = AppGlyph.pause;
  static const AppGlyph sun = AppGlyph.sun;
  static const AppGlyph share = AppGlyph.share;
  static const AppGlyph contacts = AppGlyph.contacts;
  static const AppGlyph sparkle = AppGlyph.sparkle;
  static const AppGlyph sliders = AppGlyph.sliders;
  static const AppGlyph trash = AppGlyph.trash;
  static const AppGlyph user = AppGlyph.user;
  static const AppGlyph userBlock = AppGlyph.userBlock;
  static const AppGlyph users = AppGlyph.customers;
  static const AppGlyph wallet = AppGlyph.payments;
  static const AppGlyph receipt = AppGlyph.receipt;
  static const AppGlyph trendUp = AppGlyph.trendUp;
  static const AppGlyph trendDown = AppGlyph.trendDown;
  static const AppGlyph price = AppGlyph.price;
  static const AppGlyph health = AppGlyph.health;
  static const AppGlyph star = AppGlyph.star;
  static const AppGlyph deposit = AppGlyph.deposit;
  static const AppGlyph decisions = AppGlyph.decisions;
  static const AppGlyph sort = AppGlyph.sort;
  static const AppGlyph shield = AppGlyph.shield;
  static const AppGlyph healthSigned = AppGlyph.shieldCheck;
  static const AppGlyph moon = AppGlyph.moon;
  static const AppGlyph addBox = AppGlyph.addBox;
  static const AppGlyph moreVertical = AppGlyph.moreVertical;
  static const AppGlyph installMobile = AppGlyph.installMobile;
  static const AppGlyph installDesktop = AppGlyph.installDesktop;
  static const AppGlyph pin = AppGlyph.pin;
  static const AppGlyph pinOff = AppGlyph.pinOff;
  static const AppGlyph archive = AppGlyph.archive;
  static const AppGlyph unarchive = AppGlyph.unarchive;
  static const AppGlyph reply = AppGlyph.reply;
  static const AppGlyph bellOff = AppGlyph.bellOff;
  static const AppGlyph markUnread = AppGlyph.markUnread;
  static const AppGlyph markRead = AppGlyph.markRead;
  static const AppGlyph smile = AppGlyph.smile;
}
