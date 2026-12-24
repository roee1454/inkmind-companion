import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/widgets/media_viewer.dart';
import '../data/bot_card_models.dart';

/// The customer's inspiration pictures of a request, as a row of thumbnails; a tap opens them full screen at full
/// resolution, to zoom into and save while pricing the piece.
class CardReferences extends StatelessWidget {
  const CardReferences({super.key, required this.card});

  final BotCard card;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final images = card.referenceImages;
    if (images.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.sm,
      children: [
        Text(
          images.length == 1 ? 'תמונת השראה' : '${images.length} תמונות השראה',
          style: AppText.labelMedium.copyWith(color: c.textSecondary),
        ),
        ReferenceStrip(card: card),
      ],
    );
  }
}

/// The pictures alone. On a computer they are larger and break into rows; a mouse cannot swipe them.
class ReferenceStrip extends ConsumerWidget {
  const ReferenceStrip({super.key, required this.card});

  final BotCard card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final images = card.referenceImages;
    void open(int index) => showImageViewer(
      context,
      images: [
        for (final i in images) ViewerImage(url: i.url, downloadUrl: i.downloadUrl, label: card.customerName),
      ],
      initialIndex: index,
      onDownload: (image) => openMediaLink(ref, image.downloadUrl!),
    );
    final urls = [for (final i in images) i.url];
    if (!context.onDesk) return ImageStrip(urls: urls, onOpen: open);
    return LayoutBuilder(
      builder: (_, box) {
        // Up to four show as pictures; more of them share one row of six squares.
        final many = images.length > 4;
        final across = many ? 6 : (box.maxWidth < 480 ? 3 : 0);
        final extent = across == 0 ? 170.0 : ((box.maxWidth - (across - 1) * Space.sm) / across).floorToDouble().clamp(64.0, 170.0);
        return ImageStrip(urls: urls, onOpen: open, wrap: true, extent: extent, ratio: many ? 1 : 4 / 3);
      },
    );
  }
}
