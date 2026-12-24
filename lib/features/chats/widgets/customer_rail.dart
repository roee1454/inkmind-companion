import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/routing/app_links.dart';
import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../../customers/data/customer_models.dart';
import '../../customers/logic/customer_format.dart';
import '../../customers/state/customers_state.dart';

const _failed = 'לא הצלחנו לטעון את הפרויקטים.';
const _none = 'אין פרויקטים עדיין.';

/// Open work first (a project with a next appointment, then the rest), finished and lost ones last.
List<CustomerProject> _ordered(List<CustomerProject> projects) {
  int rank(CustomerProject p) => switch (p.stage) {
    'completed' || 'lost' => 2,
    _ => p.nextAppointmentAt != null ? 0 : 1,
  };
  return [...projects]..sort((a, b) => rank(a).compareTo(rank(b)));
}

/// The customer's projects and money in one line under the conversation's head, on a computer: the project that matters
/// now, where it stands, and what is still owed. It opens the [CustomerRail].
class CustomerGlance extends ConsumerWidget {
  const CustomerGlance({super.key, required this.customerId, required this.onOpen});

  final String customerId;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final overview = ref.watch(customerOverviewProvider(customerId));
    final o = overview.value;
    final first = o == null ? null : _ordered(o.projects).firstOrNull;
    final meta = first == null ? '' : projectMeta(first);
    // A narrow window keeps the project, its stage and the debt.
    final roomy = MediaQuery.sizeOf(context).width >= Breakpoints.wide;
    final quiet = AppText.bodySmall.copyWith(color: c.textSecondary);
    final List<Widget> words = o == null
        ? overview.hasError
              ? [Expanded(child: Text(_failed, maxLines: 1, overflow: TextOverflow.ellipsis, style: quiet))]
              : const [AppSkeleton(width: 120, height: 14), AppSkeleton(width: 60, height: 22, radius: 11), Spacer()]
        : first == null
        ? [Expanded(child: Text(_none, maxLines: 1, overflow: TextOverflow.ellipsis, style: quiet))]
        : [
            Expanded(
              child: LayoutBuilder(
                builder: (_, box) {
                  final title = Text(first.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.bodyMedium.copyWith(color: c.textPrimary, fontWeight: FontWeight.w600));
                  final stage = StatusBadge(label: stageLabel(first.stage), tone: stageTone(first.stage), dot: false);
                  return Row(
                    spacing: 10,
                    children: meta.isEmpty || !roomy
                        ? [Flexible(child: title), stage]
                        : [
                            ConstrainedBox(constraints: BoxConstraints(maxWidth: box.maxWidth * 0.5), child: title),
                            stage,
                            Expanded(child: Text(meta, maxLines: 1, overflow: TextOverflow.ellipsis, style: quiet)),
                          ],
                  );
                },
              ),
            ),
          ];
    return Pressable(
      onTap: onOpen,
      borderRadius: Radii.inner,
      motion: PressMotion.none,
      semanticLabel: 'פרויקטים וכסף',
      builder: (_, pressed) => Container(
        height: 44,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        decoration: BoxDecoration(color: pressed ? c.bgSubtle : context.inset, borderRadius: Radii.circular(Radii.inner)),
        child: Row(
          spacing: 10,
          children: [
            AppGlyphIcon(AppIcons.folder, size: 20, color: c.iconPrimary),
            ...words,
            if (o != null && o.totals.due > 0)
              Text.rich(
                TextSpan(
                  text: 'יתרה לתשלום ',
                  children: [
                    TextSpan(
                      text: '₪${shekels(o.totals.due)}',
                      style: TextStyle(color: c.textDanger, fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                style: quiet,
              ),
            AppGlyphIcon(AppIcons.forward, size: 18, color: c.textSecondary),
          ],
        ),
      ),
    );
  }
}

/// Beside a conversation on a computer: the customer's projects (stage, sessions, next appointment) and money, so staff
/// answer with the whole picture without leaving the chat.
class CustomerRail extends ConsumerWidget {
  const CustomerRail({super.key, required this.customerId, this.onClose});

  /// Null while the conversation loads.
  final String? customerId;

  /// Null where the rail always stands.
  final VoidCallback? onClose;

  static double width(BuildContext context) => MediaQuery.sizeOf(context).width >= DeskSizes.large ? 320 : 300;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final id = customerId;
    return ColoredBox(
      color: c.bgSurface,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(DeskSizes.edge, Space.lg, Space.md, 0),
            child: SizedBox(
              height: 44,
              child: Row(
                children: [
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text('פרויקטים וכסף', style: AppText.titleMedium.copyWith(color: c.textBrand)),
                    ),
                  ),
                  if (onClose != null) AppIconButton(icon: AppIcons.close, onPressed: onClose, semanticLabel: 'סגירה'),
                ],
              ),
            ),
          ),
          Expanded(child: id == null ? const SizedBox.shrink() : _RailContent(customerId: id)),
        ],
      ),
    );
  }
}

class _RailContent extends ConsumerWidget {
  const _RailContent({required this.customerId});

  final String customerId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.colors;
    final overview = ref.watch(customerOverviewProvider(customerId));
    final totals = overview.value?.totals;
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: Space.sm),
      child: Semantics(header: true, child: Text(text, style: AppText.titleSmall.copyWith(color: c.textBrand))),
    );
    Widget note(String text) => Padding(
      padding: const EdgeInsets.symmetric(vertical: Space.sm),
      child: Text(text, style: AppText.bodySmall.copyWith(color: c.textSecondary)),
    );
    return ListView(
      padding: const EdgeInsets.fromLTRB(DeskSizes.edge, 0, DeskSizes.edge, DeskSizes.edge),
      children: [
        heading('פרויקטים'),
        // A failed load is tried again by itself for about a minute; it says so meanwhile.
        if (overview.value case final o?)
          o.projects.isEmpty ? note(_none) : Column(children: [for (final (i, p) in _ordered(o.projects).indexed) _ProjectRow(project: p, line: i > 0)])
        else if (overview.hasError)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              note(_failed),
              AppLinkText('ניסיון חוזר', onTap: () => ref.invalidate(customerOverviewProvider(customerId))),
            ],
          )
        else
          const Padding(
            padding: EdgeInsets.symmetric(vertical: Space.md),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Space.md,
              children: [AppSkeleton.line(width: 160), AppSkeleton(width: 200, height: 11), AppSkeleton.line(width: 120)],
            ),
          ),
        if (totals != null) ...[
          const SizedBox(height: Space.md),
          heading('כסף'),
          _MoneyLine('שולם', totals.paid, line: false),
          _MoneyLine('יתרה לתשלום', totals.due, owed: totals.due > 0),
          _MoneyLine('זיכוי', totals.credit),
          _MoneyLine('ממתין לאימות', totals.awaitingVerification),
        ],
        const SizedBox(height: Space.lg),
        AppButton(
          label: 'כרטיס לקוח',
          icon: AppIcons.user,
          style: AppButtonStyle.secondary,
          expand: true,
          onPressed: () => AppLinks.customer(context, customerId),
        ),
      ],
    );
  }
}

class _ProjectRow extends StatelessWidget {
  const _ProjectRow({required this.project, required this.line});

  final CustomerProject project;

  /// The hairline above it.
  final bool line;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final meta = projectMeta(project);
    final quote = quoteText(project.quoteMin, project.quoteMax);
    final quiet = AppText.bodySmall.copyWith(color: c.textSecondary);
    return Pressable(
      onTap: () => AppLinks.project(context, project.id),
      borderRadius: Radii.sm,
      motion: PressMotion.none,
      semanticLabel: project.title,
      builder: (_, pressed) => Container(
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
          color: pressed ? c.bgSubtle : null,
          border: line ? Border(top: BorderSide(color: c.borderHair)) : null,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Space.sm,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(project.title, style: AppText.labelLarge.copyWith(color: c.textPrimary)),
                  if (meta.isNotEmpty) Text(meta, style: quiet),
                  if (quote != null) Text(quote, textDirection: TextDirection.ltr, style: quiet),
                ],
              ),
            ),
            StatusBadge(label: stageLabel(project.stage), tone: stageTone(project.stage), dot: false),
          ],
        ),
      ),
    );
  }
}

class _MoneyLine extends StatelessWidget {
  const _MoneyLine(this.label, this.amount, {this.owed = false, this.line = true});

  final String label;
  final int amount;
  final bool owed;
  final bool line;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      constraints: const BoxConstraints(minHeight: 36),
      decoration: BoxDecoration(border: line ? Border(top: BorderSide(color: c.borderHair)) : null),
      child: Row(
        children: [
          Expanded(child: Text(label, style: AppText.bodyMedium.copyWith(color: c.textSecondary))),
          Text('₪${shekels(amount)}', textDirection: TextDirection.ltr, style: AppText.labelLarge.copyWith(color: owed ? c.textDanger : c.textPrimary)),
        ],
      ),
    );
  }
}
