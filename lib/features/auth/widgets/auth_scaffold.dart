import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import 'status_icon.dart';

/// The page every auth screen shares: logo, title, body and stacked actions. On a wide window the form sits
/// beside a brand panel; a status page (message with an icon) centers its content.
class AuthScaffold extends StatelessWidget {
  const AuthScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    this.fields = const [],
    this.actions = const [],
    this.status,
    this.statusIcon,
  });

  final String title;
  final String subtitle;

  /// The form: banner and fields, spaced evenly.
  final List<Widget> fields;

  /// Buttons, primary first, full width.
  final List<Widget> actions;

  /// Makes this a status page: the icon above a centered title.
  final StatusIconTone? status;
  final IconData? statusIcon;

  bool get _isStatus => status != null && statusIcon != null;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Scaffold(
      backgroundColor: c.bgCanvas,
      body: LayoutBuilder(
        builder: (context, box) {
          if (box.maxWidth >= Breakpoints.desktop) return _wide(context);
          return SafeArea(child: _phone(context));
        },
      ),
    );
  }

  Widget _header(BuildContext context, {required bool wide}) {
    final c = context.colors;
    final align = _isStatus ? TextAlign.center : TextAlign.start;
    return Column(
      crossAxisAlignment: _isStatus ? CrossAxisAlignment.center : CrossAxisAlignment.stretch,
      spacing: Space.sm,
      children: [
        Text(title, textAlign: align, style: (wide ? AppText.displayLarge : AppText.titleLarge).copyWith(color: c.textPrimary)),
        Text(subtitle, textAlign: align, style: (wide ? AppText.bodyLarge : AppText.bodyMedium).copyWith(color: c.textSecondary)),
      ],
    );
  }

  Widget _form(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Space.lg, children: fields);

  Widget _actions() => Column(crossAxisAlignment: CrossAxisAlignment.stretch, spacing: Space.md, children: actions);

  Widget _phone(BuildContext context) {
    return CustomScrollView(
      slivers: [
        SliverFillRemaining(
          hasScrollBody: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Space.xl, Space.xxl, Space.xl, Space.xl),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Align(alignment: AlignmentDirectional.centerStart, child: LogoMark(height: 56)),
                if (_isStatus) ...[
                  const Spacer(),
                  Center(child: StatusIcon(icon: statusIcon!, tone: status!)),
                  const SizedBox(height: Space.xl),
                  _header(context, wide: false),
                  const Spacer(),
                ] else ...[
                  const SizedBox(height: Space.xl),
                  _header(context, wide: false),
                  const SizedBox(height: Space.xl),
                  _form(context),
                  const SizedBox(height: Space.xl),
                ],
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
                constraints: const BoxConstraints(maxWidth: 440),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Space.xl,
                  children: [
                    if (_isStatus) Center(child: StatusIcon(icon: statusIcon!, tone: status!)),
                    _header(context, wide: true),
                    if (!_isStatus) _form(context),
                    _actions(),
                  ],
                ),
              ),
            ),
          ),
        ),
        const BrandPanel(),
      ],
    );
  }
}
