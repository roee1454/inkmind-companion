import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/widgets/media_viewer.dart';
import '../data/bot_card_models.dart';

/// The customer's inspiration pictures of a request, as a row of thumbnails; a tap opens them full screen at full
/// resolution, to zoom into and save while pricing the piece.
class CardReferences extends ConsumerWidget {
  const CardReferences({super.key, required this.card});

  final BotCard card;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
        ImageStrip(
          urls: [for (final i in images) i.url],
          onOpen: (index) => showImageViewer(
            context,
            images: [
              for (final i in images) ViewerImage(url: i.url, downloadUrl: i.downloadUrl, label: card.customerName),
            ],
            initialIndex: index,
            onDownload: (image) => openMediaLink(ref, image.downloadUrl!),
          ),
        ),
      ],
    );
  }
}
