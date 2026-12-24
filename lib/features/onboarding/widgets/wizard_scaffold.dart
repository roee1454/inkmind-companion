import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';

/// The page every wizard step shares: a back button and "step n of m" with the stepper, then title, fields and
/// stacked actions. The welcome and finish pages carry the logo instead. On a wide window the form sits beside a
/// brand panel.
class WizardScaffold extends StatelessWidget {
  const WizardScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    this.number,
    this.total = 6,
    this.onBack,
    this.fields = const [],
    this.actions = const [],
  });

  final String title;
  final String subtitle;

  /// 1-based step shown in the stepper; null for pages without one (welcome, all set).
  final int? number;
  final int total;
  final VoidCallback? onBack;
  final List<Widget> fields;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: LayoutBuilder(
        builder: (context, box) => box.maxWidth >= Breakpoints.desktop ? _wide(context) : SafeArea(child: _phone(context)),
      ),
    );
  }

  Widget _top(BuildContext context) {
    final c = context.colors;
    if (number == null) {
      return Align(
        alignment: AlignmentDirectional.centerStart,
        child: LogoMark(height: 72, inked: DisplayScope.of(context).signIn.hasInk),
      );
    }
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.md,
      children: [
        Row(
          children: [
            if (onBack != null) AppBackButton(onPressed: onBack),
            const Spacer(),
            Text('שלב $number מתוך $total', style: AppText.labelMedium.copyWith(color: c.textSecondary)),
          ],
        ),
        AppStepper(steps: total, current: number!),
      ],
    );
  }

  Widget _header(BuildContext context, {required bool wide}) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: Space.sm,
      children: [
        Text(title, style: (wide ? AppText.displayLarge : AppText.titleLarge).copyWith(color: c.textPrimary)),
        if (subtitle.isNotEmpty) Text(subtitle, style: (wide ? AppText.bodyLarge : AppText.under).copyWith(color: c.textSecondary)),
      ],
    );
  }

  Widget _body() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Space.lg, children: fields);

  Widget _actions() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Space.md, children: actions);

  Widget _phone(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Space.xl, Space.xxxl, Space.xl, Space.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: Space.xl,
              children: [
                _top(context),
                _header(context, wide: false),
                if (fields.isNotEmpty) _body(),
                const Spacer(),
                _actions(),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _wide(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(vertical: Space.xxl),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Space.xl,
                  children: [
                    if (number != null) _top(context),
                    _header(context, wide: true),
                    if (fields.isNotEmpty) _body(),
                    _actions(),
                  ],
                ),
              ),
            ),
          ),
        ),
        const BrandPanel(width: 480),
      ],
    );
  }
}
