import 'package:material_ui/material_ui.dart';

/// Icon names of the Penpot icon set, mapped to the closest stock glyph.
/// Swap the values here (or move to an SVG icon set) without touching callers.
abstract final class AppIcons {
  static const IconData alertCircle = Icons.error_outline_rounded;
  static const IconData bell = Icons.notifications_none_rounded;
  static const IconData fingerprint = Icons.fingerprint_rounded;
  static const IconData bolt = Icons.bolt_rounded;
  static const IconData plug = Icons.extension_outlined;
  static const IconData bot = Icons.smart_toy_outlined;
  static const IconData calendar = Icons.calendar_today_outlined;
  static const IconData chat = Icons.chat_bubble_outline_rounded;
  static const IconData check = Icons.check_rounded;
  static const IconData checkCircle = Icons.check_circle_outline_rounded;
  static const IconData checkDouble = Icons.done_all_rounded;
  static const IconData chevronDown = Icons.keyboard_arrow_down_rounded;
  static const IconData chevronUp = Icons.keyboard_arrow_up_rounded;

  /// "Back" and "forward" chevrons. Both glyphs mirror themselves with the text direction (matchTextDirection), so
  /// never pick one by the layout direction: in Hebrew [back] is drawn pointing right and [forward] pointing left.
  /// Use [back] for back buttons and "previous", [forward] for rows that open something and "next".
  static const IconData back = Icons.chevron_left_rounded;
  static const IconData forward = Icons.chevron_right_rounded;
  static const IconData clock = Icons.schedule_rounded;
  static const IconData close = Icons.close_rounded;
  static const IconData copy = Icons.content_copy_rounded;
  static const IconData edit = Icons.edit_outlined;
  static const IconData eye = Icons.visibility_outlined;
  static const IconData eyeOff = Icons.visibility_off_outlined;
  static const IconData fileText = Icons.description_outlined;
  static const IconData filter = Icons.filter_list_rounded;
  static const IconData folder = Icons.folder_outlined;
  static const IconData helpCircle = Icons.help_outline_rounded;
  static const IconData image = Icons.image_outlined;
  static const IconData imageBroken = Icons.broken_image_outlined;
  static const IconData camera = Icons.photo_camera_outlined;
  static const IconData download = Icons.download_rounded;
  static const IconData file = Icons.insert_drive_file_outlined;
  static const IconData music = Icons.music_note_outlined;
  static const IconData home = Icons.home_outlined;
  static const IconData info = Icons.info_outline_rounded;
  static const IconData link = Icons.link_rounded;
  static const IconData logout = Icons.logout_rounded;
  static const IconData mail = Icons.mail_outline_rounded;
  static const IconData more = Icons.more_horiz_rounded;
  static const IconData settings = Icons.settings_outlined;
  static const IconData team = Icons.badge_outlined;
  static const IconData closures = Icons.event_busy_outlined;
  static const IconData paperclip = Icons.attach_file_rounded;
  static const IconData phone = Icons.phone_outlined;
  static const IconData plus = Icons.add_rounded;
  static const IconData refresh = Icons.refresh_rounded;
  static const IconData search = Icons.search_rounded;
  static const IconData send = Icons.send_rounded;
  /// Voice notes: record, the hands-free lock, and the player's play and pause.
  static const IconData mic = Icons.mic_rounded;
  static const IconData lock = Icons.lock_outline_rounded;
  static const IconData play = Icons.play_arrow_rounded;
  static const IconData pause = Icons.pause_rounded;
  static const IconData sun = Icons.light_mode_outlined;
  static const IconData share = Icons.ios_share_rounded;
  static const IconData contacts = Icons.contacts_outlined;
  static const IconData sparkle = Icons.auto_awesome_outlined;
  static const IconData sliders = Icons.tune_rounded;
  static const IconData trash = Icons.delete_outline_rounded;
  static const IconData user = Icons.person_outline_rounded;
  static const IconData userBlock = Icons.block_rounded;
  static const IconData users = Icons.group_outlined;
  static const IconData wallet = Icons.account_balance_wallet_outlined;
  static const IconData receipt = Icons.receipt_long_outlined;
  static const IconData trendUp = Icons.trending_up_rounded;
  static const IconData trendDown = Icons.trending_down_rounded;
  static const IconData price = Icons.sell_outlined;
  static const IconData health = Icons.favorite_border_rounded;
  static const IconData star = Icons.star_border_rounded;
  static const IconData deposit = Icons.currency_exchange_rounded;
  static const IconData decisions = Icons.inbox_outlined;
}
