import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/keep_awake.dart';
import '../../core/platform/device_apis.dart';
import '../chats/state/chats_state.dart';

/// Keeps two browser features in step with the app while signed in: the number of unread chats on the app icon, and the
/// screen staying on when the person asked for it.
class DeviceApisSync extends ConsumerStatefulWidget {
  const DeviceApisSync({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<DeviceApisSync> createState() => _DeviceApisSyncState();
}

class _DeviceApisSyncState extends ConsumerState<DeviceApisSync> {
  late final DeviceApis _apis;

  @override
  void initState() {
    super.initState();
    final apis = _apis = ref.read(deviceApisProvider);
    apis.setBadge(ref.read(unreadTotalProvider));
    if (ref.read(keepAwakeProvider)) apis.keepAwake(true);
  }

  @override
  void dispose() {
    // Signed out: the icon and the screen go back to normal.
    _apis.setBadge(0);
    _apis.keepAwake(false);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(unreadTotalProvider, (_, count) => ref.read(deviceApisProvider).setBadge(count));
    ref.listen(keepAwakeProvider, (_, on) => ref.read(deviceApisProvider).keepAwake(on));
    return widget.child;
  }
}
