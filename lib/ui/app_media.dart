import 'dart:typed_data';

import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'app_phone.dart';
import 'app_bubble.dart';
import 'app_desk.dart';
import 'app_feedback.dart';
import 'app_icons.dart';
import 'app_messaging.dart';
import 'pressable.dart';
import 'app_glyph.dart';

/// A picture from a link or from bytes this device holds. It fades in once decoded and says so when it cannot load.
///
/// On the web a link whose server does not allow the app's origin (CORS) falls back to a plain `<img>`, so a
/// picture still shows when storage is misconfigured, only without being drawn into the canvas.
class AppImage extends StatelessWidget {
  const AppImage({super.key, this.url, this.bytes, this.fit = BoxFit.cover, this.decodeWidth, this.semanticLabel})
    : assert(url != null || bytes != null);

  final String? url;
  final Uint8List? bytes;
  final BoxFit fit;

  /// Logical width the picture is shown at; it is decoded at that size times the screen density, not at full size.
  final double? decodeWidth;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final cacheWidth = decodeWidth == null ? null : (decodeWidth! * MediaQuery.devicePixelRatioOf(context)).round();
    Widget frame(BuildContext context, Widget child, int? frame, bool sync) => sync
        ? child
        : AnimatedOpacity(
            opacity: frame == null ? 0 : 1,
            duration: const Duration(milliseconds: 180),
            curve: AppMotion.curve,
            child: child,
          );
    Widget broken(BuildContext context, Object _, StackTrace? _) => const _BrokenImage();
    // A data: link (a picture this app made itself, e.g. in the demo data) is drawn from memory: only the web can
    // load one through the network path.
    final b = bytes ?? (url!.startsWith('data:') ? UriData.parse(url!).contentAsBytes() : null);
    if (b != null) {
      return Image.memory(
        b,
        fit: fit,
        cacheWidth: cacheWidth,
        gaplessPlayback: true,
        frameBuilder: frame,
        errorBuilder: broken,
        semanticLabel: semanticLabel,
      );
    }
    return Image.network(
      url!,
      fit: fit,
      cacheWidth: cacheWidth,
      gaplessPlayback: true,
      frameBuilder: frame,
      errorBuilder: broken,
      semanticLabel: semanticLabel,
      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
    );
  }
}

class _BrokenImage extends StatelessWidget {
  const _BrokenImage();

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return ColoredBox(
      color: c.bgSubtle,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: Space.xs,
          children: [
            AppGlyphIcon(AppIcons.imageBroken, size: 28, color: c.iconSecondary),
            Text('התמונה לא נטענה', style: context.meta.copyWith(color: c.textSecondary)),
          ],
        ),
      ),
    );
  }
}

/// Colors of a message bubble by who sent it, shared by text, picture and file bubbles.
({Color bg, Color fg, Color meta, bool border}) bubbleColors(AppColors c, MessageSender sender) => switch (sender) {
  MessageSender.client => (bg: c.bgSurface, fg: c.textPrimary, meta: c.textTertiary, border: true),
  MessageSender.bot => (bg: c.bgAccentSubtle, fg: c.textPrimary, meta: c.textSecondary, border: false),
  MessageSender.staff => (
    bg: c.actionPrimary,
    fg: c.textOnPrimary,
    meta: c.textOnPrimary.withValues(alpha: 0.72),
    border: false,
  ),
};

/// Time and delivery of a bubble: the clock while sending, the double check once delivered.
class BubbleMeta extends StatelessWidget {
  const BubbleMeta({
    super.key,
    required this.time,
    required this.color,
    required this.sender,
    this.delivered = false,
    this.pending = false,
  });

  final String time;
  final Color color;
  final MessageSender sender;
  final bool delivered;
  final bool pending;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(time, style: AppText.caption.copyWith(color: color)),
      if (pending && sender != MessageSender.client) ...[
        const SizedBox(width: Space.xs),
        AppGlyphIcon(AppIcons.clock, size: 14, color: color, semanticLabel: 'נשלחת'),
      ] else if (delivered && sender != MessageSender.client) ...[
        const SizedBox(width: Space.xs),
        AppGlyphIcon(AppIcons.checkDouble, size: 14, color: color),
      ],
    ],
  );
}

/// A picture in the conversation, at the picture's own shape (within limits) so the thread does not jump while it
/// loads. A caption sits under it inside the bubble; without one the time sits on the picture.
class MediaImageBubble extends StatelessWidget {
  const MediaImageBubble({
    super.key,
    required this.sender,
    required this.time,
    this.url,
    this.bytes,
    this.pixelWidth,
    this.pixelHeight,
    this.caption = '',
    this.senderLabel,
    this.delivered = false,
    this.pending = false,
    this.progress,
    this.onTap,
  });

  final MessageSender sender;
  final String time;
  final String? url;

  /// The file this device is sending, shown until the server's copy replaces it.
  final Uint8List? bytes;
  final int? pixelWidth;
  final int? pixelHeight;
  final String caption;
  final String? senderLabel;
  final bool delivered;
  final bool pending;

  /// 0 to 1 while the file uploads; null otherwise.
  final double? progress;
  final VoidCallback? onTap;

  static const double width = 248;
  static const double _inset = 3;

  /// Wide pictures keep their shape up to 16:9, tall ones are cropped at 3:4; unknown shapes get 4:3.
  double get aspect {
    final w = pixelWidth, h = pixelHeight;
    if (w == null || h == null || w <= 0 || h <= 0) return 4 / 3;
    return (w / h).clamp(0.75, 16 / 9);
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = bubbleColors(c, sender);
    final hasCaption = caption.trim().isNotEmpty;
    final desk = context.onDesk;
    const inner = Radii.lg - _inset;
    final picture = ClipRRect(
      borderRadius: Radii.circular(desk ? Radii.inner : inner),
      child: AspectRatio(
        aspectRatio: aspect,
        child: Stack(
          fit: StackFit.expand,
          children: [
            ColoredBox(color: sender == MessageSender.staff ? c.actionPrimaryPressed : desk ? c.bgSurface : c.bgSubtle),
            if (url != null || bytes != null)
              AppImage(url: url, bytes: bytes, decodeWidth: width, semanticLabel: hasCaption ? caption : 'תמונה'),
            if (progress != null) ...[
              ColoredBox(color: Palette.night950.withValues(alpha: 0.28)),
              PositionedDirectional(
                start: Space.md,
                end: Space.md,
                bottom: Space.md,
                child: AppProgressBar(value: progress!),
              ),
            ],
            if (!hasCaption && !desk)
              PositionedDirectional(
                end: Space.sm,
                bottom: Space.sm,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xxs),
                  decoration: BoxDecoration(
                    color: Palette.night950.withValues(alpha: 0.5),
                    borderRadius: Radii.circular(Radii.full),
                  ),
                  child: BubbleMeta(
                    time: time,
                    color: Palette.white,
                    sender: sender,
                    delivered: delivered,
                    pending: pending,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (desk) {
      return DeskBubble.media(
        sender: sender,
        time: time,
        senderLabel: senderLabel,
        delivered: delivered,
        pending: pending,
        width: 260,
        caption: caption,
        child: Pressable(
          onTap: onTap,
          borderRadius: Radii.inner,
          motion: PressMotion.none,
          semanticLabel: 'פתיחת התמונה',
          builder: (_, _) => picture,
        ),
      );
    }
    return Align(
      alignment: sender == MessageSender.client ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
      child: Pressable(
        onTap: onTap,
        borderRadius: Radii.lg,
        semanticLabel: 'פתיחת התמונה',
        builder: (_, pressed) => AnimatedScale(
          scale: pressed ? 0.985 : 1,
          duration: const Duration(milliseconds: 120),
          child: Container(
            width: width,
            padding: const EdgeInsets.all(_inset),
            decoration: BoxDecoration(
              color: s.bg,
              borderRadius: Radii.circular(Radii.lg),
              border: s.border ? Border.all(color: c.borderDefault) : null,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (senderLabel != null)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(11, 5, 11, 5),
                    child: Text(
                      senderLabel!,
                      style: AppText.caption.copyWith(color: s.meta, fontWeight: FontWeight.w600),
                    ),
                  ),
                picture,
                if (hasCaption)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(11, Space.sm, 11, 5),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: Space.xs,
                      children: [
                        Text(caption, style: AppText.bodyMedium.copyWith(color: s.fg)),
                        BubbleMeta(time: time, color: s.meta, sender: sender, delivered: delivered, pending: pending),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// One picture of a [MediaAlbumBubble].
class AlbumPicture {
  const AlbumPicture({required this.url, this.width, this.height});
  final String url;
  final int? width;
  final int? height;
}

/// Pictures that were sent together (a WhatsApp album) as one bubble: two to four tiles in a grid, and "+N" on the
/// last tile when there are more. A tap opens the picture it lands on. A caption sits under the grid; without one
/// the time sits on the grid.
class MediaAlbumBubble extends StatelessWidget {
  const MediaAlbumBubble({
    super.key,
    required this.sender,
    required this.time,
    required this.pictures,
    this.caption = '',
    this.senderLabel,
    this.delivered = false,
    this.onOpen,
  }) : assert(pictures.length >= 2);

  final MessageSender sender;
  final String time;
  final List<AlbumPicture> pictures;
  final String caption;
  final String? senderLabel;
  final bool delivered;

  /// Called with the index in [pictures] of the tile that was tapped.
  final ValueChanged<int>? onOpen;

  static const double _gap = 2;
  static const int _shown = 4;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = bubbleColors(c, sender);
    final hasCaption = caption.trim().isNotEmpty;
    final desk = context.onDesk;
    const inner = Radii.lg - 3;
    final shown = pictures.take(_shown).toList();
    final extra = pictures.length - shown.length;

    Widget tile(int i) => Pressable(
      onTap: onOpen == null ? null : () => onOpen!(i),
      borderRadius: 0,
      semanticLabel: 'פתיחת תמונה ${i + 1} מתוך ${pictures.length}',
      builder: (_, _) => Stack(
        fit: StackFit.expand,
        children: [
          ColoredBox(color: c.bgSubtle),
          AppImage(url: pictures[i].url, decodeWidth: MediaImageBubble.width, semanticLabel: 'תמונה ${i + 1}'),
          if (extra > 0 && i == shown.length - 1)
            ColoredBox(
              color: Palette.night950.withValues(alpha: 0.5),
              child: Center(
                child: Text('+$extra', style: AppText.titleMedium.copyWith(color: Palette.white)),
              ),
            ),
        ],
      ),
    );

    // Two tiles side by side; three: one wide over two; four or more: a 2x2 grid.
    final Widget grid = switch (shown.length) {
      2 => Row(
        children: [
          Expanded(child: tile(0)),
          const SizedBox(width: _gap),
          Expanded(child: tile(1)),
        ],
      ),
      3 => Column(
        children: [
          Expanded(flex: 3, child: tile(0)),
          const SizedBox(height: _gap),
          Expanded(
            flex: 2,
            child: Row(
              children: [
                Expanded(child: tile(1)),
                const SizedBox(width: _gap),
                Expanded(child: tile(2)),
              ],
            ),
          ),
        ],
      ),
      _ => Column(
        children: [
          for (var r = 0; r < 2; r++) ...[
            if (r == 1) const SizedBox(height: _gap),
            Expanded(
              child: Row(
                children: [
                  Expanded(child: tile(r * 2)),
                  const SizedBox(width: _gap),
                  Expanded(child: tile(r * 2 + 1)),
                ],
              ),
            ),
          ],
        ],
      ),
    };
    final aspect = shown.length == 2 ? 2 / 1.5 : 1.0;
    final picture = ClipRRect(
      borderRadius: Radii.circular(desk ? Radii.inner : inner),
      child: AspectRatio(
        aspectRatio: aspect,
        child: Stack(
          fit: StackFit.expand,
          children: [
            grid,
            if (!hasCaption && !desk)
              PositionedDirectional(
                end: Space.sm,
                bottom: Space.sm,
                child: IgnorePointer(
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: Space.sm, vertical: Space.xxs),
                    decoration: BoxDecoration(
                      color: Palette.night950.withValues(alpha: 0.5),
                      borderRadius: Radii.circular(Radii.full),
                    ),
                    child: BubbleMeta(time: time, color: Palette.white, sender: sender, delivered: delivered),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (desk) {
      return DeskBubble.media(sender: sender, time: time, senderLabel: senderLabel, delivered: delivered, width: 300, caption: caption, child: picture);
    }
    return Align(
      alignment: sender == MessageSender.client ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
      child: Container(
        width: MediaImageBubble.width,
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(
          color: s.bg,
          borderRadius: Radii.circular(Radii.lg),
          border: s.border ? Border.all(color: c.borderDefault) : null,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (senderLabel != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(11, 5, 11, 5),
                child: Text(
                  senderLabel!,
                  style: AppText.caption.copyWith(color: s.meta, fontWeight: FontWeight.w600),
                ),
              ),
            picture,
            if (hasCaption)
              Padding(
                padding: const EdgeInsets.fromLTRB(11, Space.sm, 11, 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Space.xs,
                  children: [
                    Text(caption, style: AppText.bodyMedium.copyWith(color: s.fg)),
                    BubbleMeta(time: time, color: s.meta, sender: sender, delivered: delivered),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// What kind of file a [MediaFileBubble] or an [AttachmentTile] shows.
enum MediaFileKind {
  pdf(AppIcons.fileText),
  video(AppIcons.play),
  audio(AppIcons.music),
  image(AppIcons.image),
  other(AppIcons.file);

  const MediaFileKind(this.icon);
  final AppGlyph icon;

  static MediaFileKind of(String? mime) {
    final m = mime ?? '';
    if (m == 'application/pdf') return MediaFileKind.pdf;
    if (m.startsWith('video/')) return MediaFileKind.video;
    if (m.startsWith('audio/')) return MediaFileKind.audio;
    if (m.startsWith('image/')) return MediaFileKind.image;
    return MediaFileKind.other;
  }
}

/// "PDF · 1.2 MB": the file's type from its name or content type, and its size when known.
String fileMeta({String? name, String? mime, int? bytes}) {
  final ext = (name != null && name.contains('.')) ? name.split('.').last.toUpperCase() : null;
  final type = (ext != null && ext.length <= 5)
      ? ext
      : switch (MediaFileKind.of(mime)) {
          MediaFileKind.pdf => 'PDF',
          MediaFileKind.video => 'סרטון',
          MediaFileKind.audio => 'שמע',
          MediaFileKind.image => 'תמונה',
          MediaFileKind.other => 'קובץ',
        };
  return bytes == null ? type : '$type · ${fileSize(bytes)}';
}

/// Bytes as people read them: 820 KB, 1.4 MB.
String fileSize(int bytes) {
  if (bytes < 1024) return '$bytes B';
  if (bytes < 1024 * 1024) return '${(bytes / 1024).round()} KB';
  final mb = bytes / (1024 * 1024);
  return '${mb < 10 ? mb.toStringAsFixed(1) : mb.round()} MB';
}

/// A file in the conversation (a PDF, a video, anything that is not a picture): its kind, name and size, opened
/// with a tap and saved with the download button.
class MediaFileBubble extends StatelessWidget {
  const MediaFileBubble({
    super.key,
    required this.sender,
    required this.time,
    required this.name,
    this.mime,
    this.bytes,
    this.caption = '',
    this.senderLabel,
    this.delivered = false,
    this.pending = false,
    this.progress,
    this.onOpen,
    this.onDownload,
  });

  final MessageSender sender;
  final String time;
  final String name;
  final String? mime;
  final int? bytes;
  final String caption;
  final String? senderLabel;
  final bool delivered;
  final bool pending;
  final double? progress;
  final VoidCallback? onOpen;
  final VoidCallback? onDownload;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final s = bubbleColors(c, sender);
    final staff = sender == MessageSender.staff;
    final kind = MediaFileKind.of(mime);
    if (context.onDesk) {
      final (_, ink, quiet) = DeskBubble.colors(c, sender);
      return DeskBubble.media(
        sender: sender,
        time: time,
        senderLabel: senderLabel,
        delivered: delivered,
        pending: pending,
        width: 300,
        caption: caption,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Pressable(
              onTap: onOpen,
              borderRadius: Radii.md,
              motion: PressMotion.none,
              semanticLabel: 'פתיחת $name',
              builder: (_, _) => Padding(
                padding: const EdgeInsets.all(Space.xs),
                child: Row(
                  spacing: 10,
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: staff ? c.textOnPrimary.withValues(alpha: 0.18) : c.bgSurface, borderRadius: Radii.circular(Radii.md)),
                      child: AppGlyphIcon(kind.icon, size: 20, color: staff ? c.textOnPrimary : c.textBrand),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(name, maxLines: 2, overflow: TextOverflow.ellipsis, style: AppText.labelMedium.copyWith(color: ink)),
                          Text(fileMeta(name: name, mime: mime, bytes: bytes), style: AppText.caption.copyWith(color: quiet)),
                        ],
                      ),
                    ),
                    if (onDownload != null)
                      _InlineIconButton(icon: AppIcons.download, color: staff ? c.textOnPrimary : c.iconPrimary, semanticLabel: 'שמירת הקובץ', onTap: onDownload!),
                  ],
                ),
              ),
            ),
            if (progress != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(Space.sm, Space.xs, Space.sm, 0),
                child: AppProgressBar(value: progress!, tone: staff ? ProgressTone.onPrimary : ProgressTone.primary),
              ),
          ],
        ),
      );
    }
    return Align(
      alignment: sender == MessageSender.client ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 280),
        child: Container(
          padding: const EdgeInsets.fromLTRB(Space.sm, Space.sm, Space.sm, Space.sm),
          decoration: BoxDecoration(
            color: s.bg,
            borderRadius: Radii.circular(Radii.lg),
            border: s.border ? Border.all(color: c.borderDefault) : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (senderLabel != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(6, 2, 6, Space.xs),
                  child: Text(
                    senderLabel!,
                    style: AppText.caption.copyWith(color: s.meta, fontWeight: FontWeight.w600),
                  ),
                ),
              Pressable(
                onTap: onOpen,
                borderRadius: Radii.md,
                semanticLabel: 'פתיחת $name',
                builder: (_, pressed) => Container(
                  padding: const EdgeInsets.all(Space.sm),
                  decoration: BoxDecoration(
                    color: staff
                        ? c.textOnPrimary.withValues(alpha: pressed ? 0.18 : 0.12)
                        : (pressed ? c.actionTertiaryPressed : c.bgSubtle),
                    borderRadius: Radii.circular(Radii.md),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: staff ? c.textOnPrimary.withValues(alpha: 0.16) : c.bgSurface,
                          borderRadius: Radii.circular(Radii.sm),
                        ),
                        child: AppGlyphIcon(kind.icon, size: 22, color: staff ? c.textOnPrimary : c.textBrand),
                      ),
                      const SizedBox(width: Space.sm),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.labelMedium.copyWith(color: s.fg),
                            ),
                            Text(
                              fileMeta(name: name, mime: mime, bytes: bytes),
                              style: AppText.caption.copyWith(color: s.meta),
                            ),
                          ],
                        ),
                      ),
                      if (onDownload != null)
                        _InlineIconButton(
                          icon: AppIcons.download,
                          color: staff ? c.textOnPrimary : c.iconPrimary,
                          semanticLabel: 'שמירת הקובץ',
                          onTap: onDownload!,
                        ),
                    ],
                  ),
                ),
              ),
              if (progress != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(Space.xs, Space.sm, Space.xs, 0),
                  child: AppProgressBar(value: progress!, tone: staff ? ProgressTone.onPrimary : ProgressTone.primary),
                ),
              Padding(
                padding: const EdgeInsets.fromLTRB(6, Space.sm, 6, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: Space.xs,
                  children: [
                    if (caption.trim().isNotEmpty) Text(caption, style: AppText.bodyMedium.copyWith(color: s.fg)),
                    BubbleMeta(time: time, color: s.meta, sender: sender, delivered: delivered, pending: pending),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// A 44 pt round icon button drawn on a colored surface (a bubble, the viewer), where [AppIconButton]'s colors do not fit.
class _InlineIconButton extends StatelessWidget {
  const _InlineIconButton({required this.icon, required this.color, required this.semanticLabel, required this.onTap});

  final AppGlyph icon;
  final Color color;
  final String semanticLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Pressable(
    onTap: onTap,
    borderRadius: Radii.full,
    semanticLabel: semanticLabel,
    builder: (_, pressed) => Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: color.withValues(alpha: pressed ? 0.16 : 0),
      ),
      child: AppGlyphIcon(icon, color: color, size: 22),
    ),
  );
}

/// One file waiting in the composer: a thumbnail for a picture, its kind and name otherwise, and a remove button.
class AttachmentTile extends StatelessWidget {
  const AttachmentTile({super.key, required this.name, required this.onRemove, this.bytes, this.mime, this.size});

  final String name;

  /// A picture's bytes, for its thumbnail; null for other files.
  final Uint8List? bytes;
  final String? mime;
  final int? size;
  final VoidCallback onRemove;

  static const double extent = 72;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final kind = MediaFileKind.of(mime);
    final thumb = bytes != null && kind == MediaFileKind.image;
    if (context.onDesk) return _desk(context, thumb: thumb);
    return SizedBox(
      width: extent + Space.sm,
      height: extent + Space.sm,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          PositionedDirectional(
            start: 0,
            bottom: 0,
            child: Container(
              width: extent,
              height: extent,
              decoration: BoxDecoration(
                color: c.bgSubtle,
                borderRadius: Radii.circular(Radii.md),
                border: Border.all(color: c.borderDefault),
              ),
              clipBehavior: Clip.antiAlias,
              child: thumb
                  ? AppImage(bytes: bytes, decodeWidth: extent, semanticLabel: name)
                  : Semantics(
                      label: fileMeta(name: name, mime: mime, bytes: size),
                      child: Padding(
                        padding: const EdgeInsets.all(Space.xs),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          spacing: Space.xxs,
                          children: [
                            AppGlyphIcon(kind.icon, size: 24, color: c.textBrand),
                            Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppText.caption.copyWith(color: c.textPrimary),
                            ),
                          ],
                        ),
                      ),
                    ),
            ),
          ),
          // Centred on the tile's corner.
          PositionedDirectional(
            top: -8,
            end: -8,
            child: Pressable(
              onTap: onRemove,
              borderRadius: Radii.full,
              semanticLabel: 'הסרת $name',
              // A 32 pt target around a 22 pt mark: the tile itself is not a button, so the mark gets the room.
              builder: (_, pressed) => SizedBox(
                width: 32,
                height: 32,
                child: Center(
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: pressed ? c.actionPrimaryPressed : c.actionPrimary,
                      shape: BoxShape.circle,
                      border: Border.all(color: c.bgSurface, width: 2),
                    ),
                    child: AppGlyphIcon(AppIcons.close, size: 14, color: c.textOnPrimary),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _desk(BuildContext context, {required bool thumb}) {
    final c = context.colors;
    return Container(
      width: thumb ? 88 : 230,
      height: 88,
      decoration: BoxDecoration(color: context.inset, borderRadius: Radii.circular(Radii.inner)),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (thumb)
            AppImage(bytes: bytes, decodeWidth: 88, semanticLabel: name)
          else
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(14, 0, 32, 0),
              child: Row(
                spacing: 10,
                children: [
                  AppGlyphIcon(MediaFileKind.of(mime).icon, size: 24, color: c.textBrand),
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(name, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelMedium.copyWith(color: c.textPrimary)),
                        Text(fileMeta(name: name, mime: mime, bytes: size), maxLines: 1, style: context.meta.copyWith(color: c.textSecondary)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          PositionedDirectional(
            top: Space.xs,
            end: Space.xs,
            child: Pressable(
              onTap: onRemove,
              borderRadius: Radii.full,
              semanticLabel: 'הסרת $name',
              builder: (_, _) => Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(color: c.bgSurface, shape: BoxShape.circle, border: Border.all(color: c.borderDefault)),
                child: AppGlyphIcon(AppIcons.close, size: 14, color: c.iconPrimary),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Stands in the tray while the files just picked are made ready: a photo comes down from iCloud, a video is converted.
class AttachmentLoadingTile extends StatelessWidget {
  const AttachmentLoadingTile({super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final desk = context.onDesk;
    final side = desk ? 88.0 : AttachmentTile.extent;
    return Align(
      alignment: AlignmentDirectional.bottomStart,
      widthFactor: 1,
      heightFactor: desk ? 1 : null,
      child: Semantics(
        label: 'הקבצים בהכנה',
        liveRegion: true,
        child: Container(
          width: side,
          height: side,
          alignment: Alignment.center,
          decoration: desk
              ? BoxDecoration(color: context.inset, borderRadius: Radii.circular(Radii.inner))
              : BoxDecoration(color: c.bgSubtle, borderRadius: Radii.circular(Radii.md), border: Border.all(color: c.borderDefault)),
          child: const AppSpinner(),
        ),
      ),
    );
  }
}

/// The files picked for the next send, right above the [ComposerBar]; the field's text becomes their caption.
class AttachmentTray extends StatelessWidget {
  const AttachmentTray({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    // A mouse has no way to swipe a row: the files take as many lines as they need.
    if (context.onDesk) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: Wrap(spacing: 10, runSpacing: 10, children: children),
      );
    }
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.bgSurface,
        border: Border(top: BorderSide(color: c.borderDefault)),
      ),
      child: Padding(
        padding: const EdgeInsets.only(top: Space.md),
        child: SizedBox(
          height: AttachmentTile.extent + Space.sm,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: Space.md),
            clipBehavior: Clip.none,
            itemCount: children.length,
            separatorBuilder: (_, _) => const SizedBox(width: Space.xs),
            itemBuilder: (_, i) => children[i],
          ),
        ),
      ),
    );
  }
}

/// One picture of [showImageViewer].
class ViewerImage {
  const ViewerImage({required this.url, this.downloadUrl, this.caption = '', this.label});

  final String url;

  /// Saves the file under its name; null hides the save button.
  final String? downloadUrl;
  final String caption;

  /// Who sent it and when, under the counter.
  final String? label;
}

/// Pictures full screen, at full resolution: pinch or double-tap to zoom, swipe between them, save the one shown. On a
/// computer two buttons at the sides and the arrow keys go between them, and Escape closes.
Future<void> showImageViewer(
  BuildContext context, {
  required List<ViewerImage> images,
  int initialIndex = 0,
  required void Function(ViewerImage image) onDownload,
}) {
  if (images.isEmpty) return Future.value();
  return Navigator.of(context, rootNavigator: true).push(
    PageRouteBuilder<void>(
      opaque: false,
      barrierColor: Palette.night950,
      transitionDuration: const Duration(milliseconds: 220),
      reverseTransitionDuration: const Duration(milliseconds: 180),
      pageBuilder: (_, _, _) =>
          ImageViewer(images: images, initialIndex: initialIndex.clamp(0, images.length - 1), onDownload: onDownload),
      transitionsBuilder: (_, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: AppMotion.curve),
        child: child,
      ),
    ),
  );
}

class ImageViewer extends StatefulWidget {
  const ImageViewer({super.key, required this.images, required this.initialIndex, required this.onDownload});

  final List<ViewerImage> images;
  final int initialIndex;
  final void Function(ViewerImage image) onDownload;

  @override
  State<ImageViewer> createState() => _ImageViewerState();
}

class _ImageViewerState extends State<ImageViewer> {
  late final PageController _pages = PageController(initialPage: widget.initialIndex);
  late int _index = widget.initialIndex;
  bool _zoomed = false;
  bool _chrome = true;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _go(int to) {
    if (to < 0 || to >= widget.images.length) return;
    _pages.animateToPage(to, duration: const Duration(milliseconds: 220), curve: AppMotion.curve);
  }

  @override
  Widget build(BuildContext context) {
    final images = widget.images;
    final current = images[_index];
    const fg = Palette.white;
    final computer = AppMotion.isWide(context);
    // The next picture is towards the end of the line, which in Hebrew is the left.
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final page = Scaffold(
      backgroundColor: Palette.night950,
      body: Stack(
        children: [
          PageView.builder(
            controller: _pages,
            physics: _zoomed ? const NeverScrollableScrollPhysics() : const PageScrollPhysics(),
            itemCount: images.length,
            onPageChanged: (i) => setState(() {
              _index = i;
              _zoomed = false;
            }),
            itemBuilder: (_, i) => _ZoomablePicture(
              key: ValueKey(images[i].url),
              url: images[i].url,
              onZoomChanged: (z) {
                if (z != _zoomed) setState(() => _zoomed = z);
              },
              onTap: () => setState(() => _chrome = !_chrome),
            ),
          ),
          AnimatedOpacity(
            opacity: _chrome ? 1 : 0,
            duration: const Duration(milliseconds: 160),
            child: IgnorePointer(
              ignoring: !_chrome,
              child: Column(
                children: [
                  DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Palette.night950.withValues(alpha: 0.72), Palette.night950.withValues(alpha: 0)],
                      ),
                    ),
                    child: SafeArea(
                      bottom: false,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(Space.sm, Space.sm, Space.sm, Space.lg),
                        child: Row(
                          children: [
                            _InlineIconButton(
                              icon: AppIcons.close,
                              color: fg,
                              semanticLabel: 'סגירה',
                              onTap: () => Navigator.of(context).pop(),
                            ),
                            const SizedBox(width: Space.xs),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  if (images.length > 1)
                                    Text(
                                      '${_index + 1} מתוך ${images.length}',
                                      style: AppText.labelMedium.copyWith(color: fg),
                                    ),
                                  if (current.label != null)
                                    Text(
                                      current.label!,
                                      style: AppText.caption.copyWith(color: fg.withValues(alpha: 0.72)),
                                    ),
                                ],
                              ),
                            ),
                            if (current.downloadUrl != null)
                              _InlineIconButton(
                                icon: AppIcons.download,
                                color: fg,
                                semanticLabel: 'שמירת התמונה',
                                onTap: () => widget.onDownload(current),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const Spacer(),
                  if (current.caption.trim().isNotEmpty)
                    DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.bottomCenter,
                          end: Alignment.topCenter,
                          colors: [Palette.night950.withValues(alpha: 0.72), Palette.night950.withValues(alpha: 0)],
                        ),
                      ),
                      child: SafeArea(
                        top: false,
                        child: Padding(
                          padding: const EdgeInsets.fromLTRB(Space.lg, Space.xl, Space.lg, Space.lg),
                          child: SizedBox(
                            width: double.infinity,
                            child: Text(current.caption, style: AppText.bodyMedium.copyWith(color: fg)),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
          if (computer && images.length > 1) ...[
            if (_index > 0)
              PositionedDirectional(
                start: Space.xl,
                top: 0,
                bottom: 0,
                child: Center(child: _InlineIconButton(icon: AppIcons.back, color: fg, semanticLabel: 'התמונה הקודמת', onTap: () => _go(_index - 1))),
              ),
            if (_index < images.length - 1)
              PositionedDirectional(
                end: Space.xl,
                top: 0,
                bottom: 0,
                child: Center(child: _InlineIconButton(icon: AppIcons.forward, color: fg, semanticLabel: 'התמונה הבאה', onTap: () => _go(_index + 1))),
              ),
          ],
        ],
      ),
    );
    if (!computer) return page;
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () => Navigator.of(context).maybePop(),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _go(_index + (rtl ? 1 : -1)),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _go(_index + (rtl ? -1 : 1)),
      },
      child: Focus(autofocus: true, child: page),
    );
  }
}

/// One picture of the viewer: fits the screen, pinch to zoom up to 5x, double-tap to zoom in at the tap and out again.
class _ZoomablePicture extends StatefulWidget {
  const _ZoomablePicture({super.key, required this.url, required this.onZoomChanged, required this.onTap});

  final String url;
  final ValueChanged<bool> onZoomChanged;
  final VoidCallback onTap;

  @override
  State<_ZoomablePicture> createState() => _ZoomablePictureState();
}

class _ZoomablePictureState extends State<_ZoomablePicture> with SingleTickerProviderStateMixin {
  final _transform = TransformationController();
  late final AnimationController _anim = AnimationController(vsync: this, duration: const Duration(milliseconds: 220));
  Animation<Matrix4>? _zoom;
  Offset _lastTap = Offset.zero;

  @override
  void initState() {
    super.initState();
    _anim.addListener(() {
      final z = _zoom;
      if (z != null) _transform.value = z.value;
    });
    _transform.addListener(() => widget.onZoomChanged(_transform.value.getMaxScaleOnAxis() > 1.01));
  }

  @override
  void dispose() {
    _anim.dispose();
    _transform.dispose();
    super.dispose();
  }

  void _toggleZoom() {
    final zoomedIn = _transform.value.getMaxScaleOnAxis() > 1.01;
    const scale = 2.5;
    final target = zoomedIn
        ? Matrix4.identity()
        : (Matrix4.identity()
            ..translateByDouble(-_lastTap.dx * (scale - 1), -_lastTap.dy * (scale - 1), 0, 1)
            ..scaleByDouble(scale, scale, 1, 1));
    _zoom = Matrix4Tween(
      begin: _transform.value,
      end: target,
    ).animate(CurvedAnimation(parent: _anim, curve: AppMotion.curve));
    _anim.forward(from: 0);
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: widget.onTap,
    onDoubleTapDown: (d) => _lastTap = d.localPosition,
    onDoubleTap: _toggleZoom,
    child: InteractiveViewer(
      transformationController: _transform,
      maxScale: 5,
      // Tight to the screen, so a small picture is scaled up to fit like a large one, not shown at its pixel size.
      child: SizedBox.expand(
        child: AppImage(url: widget.url, fit: BoxFit.contain, semanticLabel: 'תמונה'),
      ),
    ),
  );
}

/// A row of square thumbnails (a request's inspiration pictures); a tap opens that picture full screen.
class ImageStrip extends StatelessWidget {
  const ImageStrip({super.key, required this.urls, required this.onOpen, this.extent = 104, this.wrap = false, this.ratio = 1});

  final List<String> urls;
  final ValueChanged<int> onOpen;
  final double extent;

  /// How wide a thumbnail is against its height; a square unless said otherwise.
  final double ratio;

  /// Breaks into rows instead of scrolling sideways: a mouse has no way to swipe the row.
  final bool wrap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    Widget picture(int i) => Pressable(
      onTap: () => onOpen(i),
      borderRadius: Radii.md,
      semanticLabel: 'פתיחת תמונה ${i + 1} מתוך ${urls.length}',
      builder: (_, pressed) => AnimatedScale(
        scale: pressed ? 0.97 : 1,
        duration: const Duration(milliseconds: 120),
        child: Container(
          width: extent,
          height: extent / ratio,
          decoration: BoxDecoration(
            color: c.bgSubtle,
            borderRadius: Radii.circular(Radii.md),
            border: Border.all(color: c.borderDefault),
          ),
          clipBehavior: Clip.antiAlias,
          child: AppImage(url: urls[i], decodeWidth: extent),
        ),
      ),
    );
    if (wrap) return Wrap(spacing: Space.sm, runSpacing: Space.sm, children: [for (var i = 0; i < urls.length; i++) picture(i)]);
    return SizedBox(
      height: extent / ratio,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: urls.length,
        separatorBuilder: (_, _) => const SizedBox(width: Space.sm),
        itemBuilder: (_, i) => picture(i),
      ),
    );
  }
}

/// A file in a list (a payment receipt, a document): its picture or kind, a title and a line under it, and a tap
/// that opens it. Sits among the rows of a card, like a [KeyValueRow].
class FileRow extends StatelessWidget {
  const FileRow({
    super.key,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.url,
    this.mime,
    this.trailing,
  });

  final String title;
  final String? subtitle;

  /// The picture's link, drawn as the thumbnail; without it the file's kind is shown.
  final String? url;
  final String? mime;
  final Widget? trailing;
  final VoidCallback onTap;

  static const double thumb = 48;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final kind = MediaFileKind.of(mime);
    return Pressable(
      onTap: onTap,
      semanticLabel: subtitle == null ? title : '$title, $subtitle',
      builder: (_, pressed) => AnimatedOpacity(
        opacity: pressed ? 0.7 : 1,
        duration: const Duration(milliseconds: 120),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Space.sm),
          child: Row(
            spacing: Space.md,
            children: [
              Container(
                width: thumb,
                height: thumb,
                decoration: BoxDecoration(
                  color: c.bgSubtle,
                  borderRadius: Radii.circular(Radii.sm),
                  border: Border.all(color: c.borderDefault),
                ),
                clipBehavior: Clip.antiAlias,
                child: url != null
                    ? AppImage(url: url, decodeWidth: thumb, semanticLabel: title)
                    : AppGlyphIcon(kind.icon, size: 22, color: c.textBrand),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.labelMedium.copyWith(color: c.textPrimary)),
                    if (subtitle != null)
                      Text(subtitle!, maxLines: 1, overflow: TextOverflow.ellipsis, style: context.meta.copyWith(color: c.textSecondary)),
                  ],
                ),
              ),
              ?trailing,
            ],
          ),
        ),
      ),
    );
  }
}
