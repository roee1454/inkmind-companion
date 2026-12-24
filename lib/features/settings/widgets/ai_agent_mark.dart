import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../ui/ui.dart';
import '../logic/ai_agents.dart';

/// The platform's own logo, in its own colours, in the leading slot of its row: Claude's orange, Gemini's colours, and
/// the OpenAI mark in black (white in dark mode, as OpenAI prints it on dark). The marks are trademarks of their owners
/// and are used only to identify the platform they belong to.
class AiAgentMark extends StatelessWidget {
  const AiAgentMark(this.agent, {super.key, this.glyphColor});

  final AiAgent agent;

  /// Of the plug that stands for a tool without a logo here.
  final Color? glyphColor;

  static const _assets = {
    AiAgent.claude: 'assets/brands/claude.svg',
    AiAgent.chatgpt: 'assets/brands/openai.svg',
    AiAgent.gemini: 'assets/brands/gemini.svg',
  };

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final asset = _assets[agent];
    if (asset == null)
      return AppGlyphIcon(AppIcons.plug, size: 20, color: glyphColor ?? c.iconSecondary);
    final dark = Theme.of(context).brightness == Brightness.dark;
    return Center(
      child: SvgPicture.asset(
        asset,
        width: 22,
        height: 22,
        theme: SvgTheme(currentColor: dark ? const Color(0xFFFFFFFF) : const Color(0xFF000000)),
        semanticsLabel: agent.label,
      ),
    );
  }
}
