import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';
import '../../../core/routing/back_navigation.dart';
import '../../../core/routing/route_guard.dart';
import '../state/customers_state.dart';
import 'customer_card.dart';

/// A customer's card as a page of its own (`/customers/:id`), the way it opens on a phone.
/// On a wide screen the card belongs beside the list, so the link opens the list with this customer selected.
class CustomerScreen extends ConsumerStatefulWidget {
  const CustomerScreen({super.key, required this.customerId});
  final String customerId;

  @override
  ConsumerState<CustomerScreen> createState() => _CustomerScreenState();
}

class _CustomerScreenState extends ConsumerState<CustomerScreen> {
  bool _redirected = false;

  void _back() => goBack(context, fallback: Paths.customers);

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width >= Breakpoints.desktop) {
      if (!_redirected) {
        _redirected = true;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!mounted) return;
          ref.read(selectedCustomerProvider.notifier).set(widget.customerId);
          context.go(Paths.customers);
        });
      }
      return const SizedBox.shrink();
    }
    return Scaffold(
      backgroundColor: context.colors.bgCanvas,
      body: SafeArea(child: CustomerCard(customerId: widget.customerId, onBack: _back)),
    );
  }
}
