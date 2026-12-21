import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/api/api_providers.dart';
import '../../../core/api/mock/mock_presets.dart';
import '../../../core/config/app_config.dart';
import '../../../ui/ui.dart';

/// Wraps the app so that picking another mock preset starts it over: the provider scope is rebuilt under a new key, so
/// every cache, session and in-memory server of the previous preset is gone. Does nothing outside the offline mode.
class MockPresetHost extends StatelessWidget {
  const MockPresetHost({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!AppConfig.fromEnvironment.useMockApi) return ProviderScope(child: child);
    return ValueListenableBuilder<String>(
      valueListenable: MockPresetSelection.current,
      builder: (context, id, _) => ProviderScope(key: ValueKey(id), child: child),
    );
  }
}

/// A small button on the sign-in and first-setup pages, only in the offline mode: shows which preset of mock data is
/// active and lets the tester switch. The same switch works from the address bar (`?preset=<id>`).
class MockPresetPicker extends ConsumerWidget {
  const MockPresetPicker({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!ref.watch(appConfigProvider).useMockApi) return const SizedBox.shrink();
    final id = ref.watch(mockPresetIdProvider);
    return Align(
      alignment: AlignmentDirectional.center,
      child: AppButton(
        label: 'נתוני דמו: $id',
        style: AppButtonStyle.tertiary,
        size: AppButtonSize.small,
        onPressed: () => showAdaptiveSheet<void>(
          context: context,
          isScrollControlled: true,
          builder: (_) => _PresetSheet(selected: id),
        ),
      ),
    );
  }
}

class _PresetSheet extends StatelessWidget {
  const _PresetSheet({required this.selected});

  final String selected;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: MediaQuery.sizeOf(context).height * 0.8),
        child: FutureBuilder<List<MockPresetInfo>>(
          future: MockPreset.index(rootBundle),
          builder: (context, snapshot) {
            final presets = snapshot.data;
            if (presets == null) return const Padding(padding: EdgeInsets.all(32), child: Center(child: AppSpinner(size: SpinnerSize.medium)));
            String? lastGroup;
            return ListView(
              shrinkWrap: true,
              children: [
                const Padding(padding: EdgeInsets.fromLTRB(16, 16, 16, 4), child: Text('נתוני דמו', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 18))),
                for (final p in presets) ...[
                  if (p.group != lastGroup && (lastGroup = p.group).isNotEmpty)
                    Padding(padding: const EdgeInsets.fromLTRB(16, 12, 16, 0), child: Text(p.group, style: Theme.of(context).textTheme.labelMedium)),
                  ListTile(
                    key: ValueKey('preset-${p.id}'),
                    title: Text(p.label),
                    subtitle: p.description.isEmpty ? null : Text(p.description),
                    trailing: p.id == selected ? const AppGlyphIcon(AppIcons.check) : null,
                    onTap: () {
                      Navigator.of(context).pop();
                      MockPresetSelection.select(p.id);
                    },
                  ),
                ],
              ],
            );
          },
        ),
      ),
    );
  }
}
