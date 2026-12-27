import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/display_look.dart';
import '../theme/palette.dart';

/// The studio's own icons, in the "spilled ink" style: heavy solid shapes that drip, with a rough paint splash behind
/// them. Source SVGs are in `assets/icons/`, one file per name, on a 24px grid.
///
/// They are drawn by `tool/icons/build.js` (see the README there). To add one: describe it in that script, run it,
/// add the name here, and give it a role in [AppIcons]. In the file the ink is `currentColor` and the splash is
/// `#FF00FF`, the placeholder [AppGlyphIcon] swaps for the splash colour. Simple marks (chevrons, tick, plus) have no
/// splash.
class AppGlyph {
  const AppGlyph._(this.name, {this.mirrorsInRtl = false});

  final String name;

  /// Drawn pointing one way and flipped in right-to-left text, like the stock chevrons: "forward" points left in Hebrew.
  final bool mirrorsInRtl;

  String get asset => 'assets/icons/$name.svg';

  /// The stock line icon that stands for the same thing, for the icon set without ink ([IconLook.regular]).
  IconData get regular => _regular[name]!;

  static const _regular = <String, IconData>{
    'home': Icons.home_outlined,
    'chat': Icons.chat_bubble_outline_rounded,
    'calendar': Icons.calendar_today_outlined,
    'projects': Icons.folder_outlined,
    'more': Icons.more_horiz_rounded,
    'customers': Icons.group_outlined,
    'payments': Icons.account_balance_wallet_outlined,
    'bell': Icons.notifications_none_rounded,
    'settings': Icons.settings_outlined,
    'check': Icons.check_rounded,
    'checkDouble': Icons.done_all_rounded,
    'checkCircle': Icons.check_circle_outline_rounded,
    'close': Icons.close_rounded,
    'plus': Icons.add_rounded,
    'chevronForward': Icons.chevron_right_rounded,
    'chevronBack': Icons.chevron_left_rounded,
    'chevronDown': Icons.keyboard_arrow_down_rounded,
    'chevronUp': Icons.keyboard_arrow_up_rounded,
    'alertCircle': Icons.error_outline_rounded,
    'warning': Icons.warning_amber_rounded,
    'info': Icons.info_outline_rounded,
    'helpCircle': Icons.help_outline_rounded,
    'clock': Icons.schedule_rounded,
    'user': Icons.person_outline_rounded,
    'userBlock': Icons.block_rounded,
    'trash': Icons.delete_outline_rounded,
    'edit': Icons.edit_outlined,
    'refresh': Icons.refresh_rounded,
    'search': Icons.search_rounded,
    'send': Icons.send_rounded,
    'mic': Icons.mic_rounded,
    'link': Icons.link_rounded,
    'fileText': Icons.description_outlined,
    'file': Icons.insert_drive_file_outlined,
    'copy': Icons.content_copy_rounded,
    'sliders': Icons.tune_rounded,
    'filter': Icons.filter_list_rounded,
    'price': Icons.sell_outlined,
    'mail': Icons.mail_outline_rounded,
    'image': Icons.image_outlined,
    'imageBroken': Icons.broken_image_outlined,
    'camera': Icons.photo_camera_outlined,
    'phone': Icons.phone_outlined,
    'sparkle': Icons.auto_awesome_outlined,
    'star': Icons.star_border_rounded,
    'bolt': Icons.bolt_rounded,
    'play': Icons.play_arrow_rounded,
    'pause': Icons.pause_rounded,
    'lock': Icons.lock_outline_rounded,
    'fingerprint': Icons.fingerprint_rounded,
    'health': Icons.favorite_border_rounded,
    'receipt': Icons.receipt_long_outlined,
    'logout': Icons.logout_rounded,
    'download': Icons.download_rounded,
    'deposit': Icons.currency_exchange_rounded,
    'sun': Icons.light_mode_outlined,
    'share': Icons.ios_share_rounded,
    'plug': Icons.extension_outlined,
    'music': Icons.music_note_outlined,
    'paperclip': Icons.attach_file_rounded,
    'eye': Icons.visibility_outlined,
    'eyeOff': Icons.visibility_off_outlined,
    'trendUp': Icons.trending_up_rounded,
    'trendDown': Icons.trending_down_rounded,
    'bot': Icons.smart_toy_outlined,
    'team': Icons.badge_outlined,
    'closures': Icons.event_busy_outlined,
    'decisions': Icons.inbox_outlined,
    'contacts': Icons.contacts_outlined,
    'sort': Icons.swap_vert_rounded,
    'shield': Icons.shield_outlined,
    'shieldCheck': Icons.verified_user_outlined,
    'moon': Icons.dark_mode_outlined,
    'addBox': Icons.add_box_outlined,
    'moreVertical': Icons.more_vert_rounded,
    'installMobile': Icons.install_mobile_rounded,
    'installDesktop': Icons.install_desktop_rounded,
    'pin': Icons.push_pin_outlined,
    'pinOff': Icons.push_pin_rounded,
    'archive': Icons.archive_outlined,
    'unarchive': Icons.unarchive_outlined,
    'reply': Icons.reply_rounded,
    'bellOff': Icons.notifications_off_outlined,
    'markUnread': Icons.mark_chat_unread_outlined,
    'markRead': Icons.mark_chat_read_outlined,
    'smile': Icons.add_reaction_outlined,
  };

  static const home = AppGlyph._('home');
  static const chat = AppGlyph._('chat');
  static const calendar = AppGlyph._('calendar');
  static const projects = AppGlyph._('projects');
  static const more = AppGlyph._('more');
  static const customers = AppGlyph._('customers');
  static const payments = AppGlyph._('payments');
  static const bell = AppGlyph._('bell');
  static const settings = AppGlyph._('settings');
  static const check = AppGlyph._('check');
  static const checkDouble = AppGlyph._('checkDouble');
  static const checkCircle = AppGlyph._('checkCircle');
  static const close = AppGlyph._('close');
  static const plus = AppGlyph._('plus');
  static const chevronForward = AppGlyph._('chevronForward', mirrorsInRtl: true);
  static const chevronBack = AppGlyph._('chevronBack', mirrorsInRtl: true);
  static const chevronDown = AppGlyph._('chevronDown');
  static const chevronUp = AppGlyph._('chevronUp');
  static const alertCircle = AppGlyph._('alertCircle');
  static const warning = AppGlyph._('warning');
  static const info = AppGlyph._('info');
  static const helpCircle = AppGlyph._('helpCircle');
  static const clock = AppGlyph._('clock');
  static const user = AppGlyph._('user');
  static const userBlock = AppGlyph._('userBlock');
  static const trash = AppGlyph._('trash');
  static const edit = AppGlyph._('edit');
  static const refresh = AppGlyph._('refresh');
  static const search = AppGlyph._('search');
  static const send = AppGlyph._('send', mirrorsInRtl: true);
  static const mic = AppGlyph._('mic');
  static const link = AppGlyph._('link');
  static const fileText = AppGlyph._('fileText');
  static const file = AppGlyph._('file');
  static const copy = AppGlyph._('copy');
  static const sliders = AppGlyph._('sliders');
  static const filter = AppGlyph._('filter');
  static const price = AppGlyph._('price');
  static const mail = AppGlyph._('mail');
  static const image = AppGlyph._('image');
  static const imageBroken = AppGlyph._('imageBroken');
  static const camera = AppGlyph._('camera');
  static const phone = AppGlyph._('phone');
  static const sparkle = AppGlyph._('sparkle');
  static const star = AppGlyph._('star');
  static const bolt = AppGlyph._('bolt');
  static const play = AppGlyph._('play');
  static const pause = AppGlyph._('pause');
  static const lock = AppGlyph._('lock');
  static const fingerprint = AppGlyph._('fingerprint');
  static const health = AppGlyph._('health');
  static const receipt = AppGlyph._('receipt');
  static const logout = AppGlyph._('logout', mirrorsInRtl: true);
  static const download = AppGlyph._('download');
  static const deposit = AppGlyph._('deposit');
  static const sun = AppGlyph._('sun');
  static const share = AppGlyph._('share');
  static const plug = AppGlyph._('plug');
  static const music = AppGlyph._('music');
  static const paperclip = AppGlyph._('paperclip');
  static const eye = AppGlyph._('eye');
  static const eyeOff = AppGlyph._('eyeOff');
  static const trendUp = AppGlyph._('trendUp');
  static const trendDown = AppGlyph._('trendDown');
  static const bot = AppGlyph._('bot');
  static const team = AppGlyph._('team');
  static const closures = AppGlyph._('closures');
  static const decisions = AppGlyph._('decisions');
  static const contacts = AppGlyph._('contacts');
  static const sort = AppGlyph._('sort');
  static const shield = AppGlyph._('shield');
  static const shieldCheck = AppGlyph._('shieldCheck');
  static const moon = AppGlyph._('moon');
  static const addBox = AppGlyph._('addBox');
  static const moreVertical = AppGlyph._('moreVertical');
  static const installMobile = AppGlyph._('installMobile');
  static const installDesktop = AppGlyph._('installDesktop');
  static const pin = AppGlyph._('pin');
  static const pinOff = AppGlyph._('pinOff');
  static const archive = AppGlyph._('archive');
  static const unarchive = AppGlyph._('unarchive');
  static const reply = AppGlyph._('reply');
  static const bellOff = AppGlyph._('bellOff');
  static const markUnread = AppGlyph._('markUnread');
  static const markRead = AppGlyph._('markRead');
  static const smile = AppGlyph._('smile');

  static const all = [
    home,
    chat,
    calendar,
    projects,
    more,
    customers,
    payments,
    bell,
    settings,
    check,
    checkDouble,
    checkCircle,
    close,
    plus,
    chevronForward,
    chevronBack,
    chevronDown,
    chevronUp,
    alertCircle,
    warning,
    info,
    helpCircle,
    clock,
    user,
    userBlock,
    trash,
    edit,
    refresh,
    search,
    send,
    mic,
    link,
    fileText,
    file,
    copy,
    sliders,
    filter,
    price,
    mail,
    image,
    imageBroken,
    camera,
    phone,
    sparkle,
    star,
    bolt,
    play,
    pause,
    lock,
    fingerprint,
    health,
    receipt,
    logout,
    download,
    deposit,
    sun,
    share,
    plug,
    music,
    paperclip,
    eye,
    eyeOff,
    trendUp,
    trendDown,
    bot,
    team,
    closures,
    decisions,
    contacts,
    sort,
    shield,
    shieldCheck,
    moon,
    addBox,
    moreVertical,
    installMobile,
    installDesktop,
    pin,
    pinOff,
    archive,
    unarchive,
    reply,
    bellOff,
    markUnread,
    markRead,
    smile,
  ];
}

class _TintMapper extends ColorMapper {
  const _TintMapper(this.tint);

  static const _placeholder = Color(0xFFFF00FF);
  final Color tint;

  @override
  Color substitute(String? id, String elementName, String attributeName, Color color) => color == _placeholder ? tint : color;

  @override
  bool operator ==(Object other) => other is _TintMapper && other.tint == tint;

  @override
  int get hashCode => tint.hashCode;
}

/// Draws an [AppGlyph] the way [Icon] draws a font icon: size and colour come from the surrounding [IconTheme] unless
/// given. With the icon set without ink chosen on the display page ([DisplayLook.icons]) it draws [AppGlyph.regular]
/// instead.
///
/// [tintOffset] and [tintOpacity] move the paint splash away from where it is drawn and fade it, for motion that
/// slides it into place (the selected tab, see [InkNavGlyph]).
class AppGlyphIcon extends StatelessWidget {
  const AppGlyphIcon(this.glyph, {super.key, this.size, this.color, this.semanticLabel, this.tintOffset, this.tintOpacity = 1});

  final AppGlyph glyph;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  /// Where the splash sits, in the glyph's 24 grid; null keeps it where it is drawn.
  final Offset? tintOffset;

  /// 0 to 1.
  final double tintOpacity;

  /// Where the splash is drawn in the file, in the units of [tintOffset].
  static const tintRest = Offset(1.1, 1.1);
  static const _transparent = Color(0x00000000);

  /// The paint splash behind a glyph drawn in [ink]: light blue under dark ink and deep blue under light ink, so it
  /// shows on the page and on a filled button alike. Under a signal colour (the red of a delete action, the green of
  /// success) it is a soft tint of that colour instead.
  static Color splashFor(Color ink) {
    final hsl = HSLColor.fromColor(ink);
    final signal = hsl.saturation >= 0.35 && (hsl.hue < 190 || hsl.hue > 260);
    if (signal) return ink.withValues(alpha: ink.a * 0.3);
    final blue = ink.computeLuminance() < 0.4 ? Palette.azure300 : Palette.azure600;
    return blue.withValues(alpha: ink.a);
  }

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final s = size ?? theme.size ?? 24;
    final c = color ?? theme.color ?? const Color(0xFF000000);
    if (DisplayScope.of(context).icons == IconLook.regular) {
      return Icon(glyph.regular, size: s, color: c, semanticLabel: semanticLabel);
    }
    final splash = splashFor(c);
    final tint = splash.withValues(alpha: splash.a * tintOpacity.clamp(0, 1));
    Widget layer({required Color ink, required Color plate, bool label = false}) => SvgPicture.asset(
      glyph.asset,
      width: s,
      height: s,
      theme: SvgTheme(currentColor: ink),
      colorMapper: _TintMapper(plate),
      semanticsLabel: label ? semanticLabel : null,
      excludeFromSemantics: !label || semanticLabel == null,
    );
    final offset = tintOffset;
    Widget icon;
    if (offset == null || offset == tintRest) {
      icon = layer(ink: c, plate: tint, label: true);
    } else {
      // The splash on its own layer, moved; the ink on top without it.
      icon = Stack(
        clipBehavior: Clip.none,
        children: [
          Transform.translate(
            offset: (offset - tintRest) * (s / 24),
            child: layer(ink: _transparent, plate: tint),
          ),
          layer(ink: c, plate: _transparent, label: true),
        ],
      );
    }
    if (glyph.mirrorsInRtl && Directionality.of(context) == TextDirection.rtl) {
      icon = Transform.flip(flipX: true, child: icon);
    }
    // Like [Icon]: a parent that forces a bigger box (a 40 px circle) gets the glyph centred at its own size, not
    // stretched to fill it.
    return SizedBox.square(dimension: s, child: Center(child: icon));
  }
}
