import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../chats/widgets/media_viewer.dart' show openMediaLink;
import '../../customers/logic/customer_format.dart' show paymentKindLabel, paymentStatusLabel, paymentStatusTone;
import '../data/project_models.dart';
import '../logic/project_format.dart';

/// The customer's inspiration pictures for the piece (BC-072): a row of thumbnails that open full screen at full
/// resolution, to zoom into and save while drawing. Files that are not pictures follow as rows.
class ProjectInspiration extends ConsumerWidget {
  const ProjectInspiration({super.key, required this.detail, this.wrap = false});

  final ProjectDetail detail;

  /// Thumbnails in rows, for a computer.
  final bool wrap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final pictures = [for (final f in detail.inspiration) if (f.isPicture) f];
    final others = [for (final f in detail.inspiration) if (!f.isPicture) f];
    if (detail.inspiration.isEmpty) {
      return Text('הלקוח עוד לא שלח תמונות השראה. מה שישלח בוואטסאפ יופיע כאן.', style: AppText.bodySmall.copyWith(color: c.textSecondary));
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.md,
      children: [
        if (pictures.isNotEmpty)
          LayoutBuilder(
            builder: (context, box) => ImageStrip(
              urls: [for (final f in pictures) f.url],
              wrap: wrap,
              // Three in a row, whatever the column's width.
              extent: wrap ? ((box.maxWidth - 2 * Space.sm) / 3).floorToDouble() : 104,
              onOpen: (index) => _view(context, ref, pictures, index, (f) => _sentLabel(detail, f)),
            ),
          ),
        if (others.isNotEmpty)
          InfoCard(
            rows: [
              for (final f in others)
                FileRow(
                  title: f.name,
                  subtitle: f.receivedAt == null ? null : 'נשלח ${agoText(f.receivedAt!)}',
                  mime: f.mime,
                  onTap: () => openMediaLink(ref, f.url),
                ),
            ],
          ),
      ],
    );
  }
}

/// The payment receipts the customer sent for the project: what each was for, when it came, and whether it was checked.
class ProjectReceipts extends ConsumerWidget {
  const ProjectReceipts({super.key, required this.detail});

  final ProjectDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final receipts = detail.receipts;
    final pictures = [for (final f in receipts) if (f.isPicture) f];
    return InfoCard(
      rows: [
        for (final f in receipts)
          FileRow(
            title: _receiptTitle(f),
            subtitle: f.receivedAt == null ? f.name : 'נשלחה ${agoText(f.receivedAt!)}',
            url: f.isPicture ? f.url : null,
            mime: f.mime,
            // A checked receipt needs no badge: only one still waiting or refused stands out.
            trailing: f.payment == null || f.payment!.status == 'verified'
                ? null
                : StatusBadge(label: paymentStatusLabel(f.payment!.status), tone: paymentStatusTone(f.payment!.status)),
            onTap: f.isPicture
                ? () => _view(context, ref, pictures, pictures.indexOf(f), _receiptTitle)
                : () => openMediaLink(ref, f.url),
          ),
      ],
    );
  }
}

String _receiptTitle(ProjectFile f) {
  final p = f.payment;
  return p == null ? 'אסמכתה' : '${paymentKindLabel(p.kind)} · ₪${formatAmount(p.amount)}';
}

String _sentLabel(ProjectDetail d, ProjectFile f) {
  final who = d.customerName ?? 'הלקוח';
  return f.receivedAt == null ? who : '$who · ${agoText(f.receivedAt!)}';
}

Future<void> _view(BuildContext context, WidgetRef ref, List<ProjectFile> files, int index, String Function(ProjectFile) label) =>
    showImageViewer(
      context,
      images: [for (final f in files) ViewerImage(url: f.url, downloadUrl: f.downloadUrl, label: label(f))],
      initialIndex: index,
      onDownload: (image) => openMediaLink(ref, image.downloadUrl!),
    );
