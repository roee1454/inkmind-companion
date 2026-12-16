import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/platform/url_opener.dart';
import '../../../ui/ui.dart';
import '../data/chat_models.dart';
import '../logic/chat_format.dart';

/// Opens a file's link outside the app: a PDF to read, or a download link, which the browser saves under the file's name.
Future<void> openMediaLink(WidgetRef ref, String url) => ref.read(urlOpenerProvider).open(Uri.parse(url));

/// Every picture of the conversation full screen, starting at [message]: swipe through them, zoom, save.
Future<void> openThreadPictures(
  BuildContext context,
  WidgetRef ref, {
  required List<ChatMessage> messages,
  required ChatMessage message,
}) {
  final pictures = [
    for (final m in messages)
      if (m.isImage && m.media != null) m,
  ];
  final now = DateTime.now();
  return showImageViewer(
    context,
    images: [
      for (final m in pictures)
        ViewerImage(
          url: m.media!.url,
          downloadUrl: m.media!.downloadUrl,
          caption: m.body,
          label: '${switch (m.sender) {
            MessageSender.client => 'הלקוח',
            MessageSender.bot => 'הבוט',
            MessageSender.staff => m.senderName ?? 'צוות',
          }} · ${dayLabel(m.timestamp, now)} ${clock(m.timestamp.toLocal())}',
        ),
    ],
    initialIndex: pictures.indexWhere((m) => m.id == message.id).clamp(0, pictures.length),
    onDownload: (image) => openMediaLink(ref, image.downloadUrl!),
  );
}
