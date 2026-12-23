import 'package:material_ui/material_ui.dart';

import '../../../core/routing/back_navigation.dart';
import '../../../core/routing/route_guard.dart';
import '../../../theme/app_theme.dart';
import 'customer_card.dart';

/// A customer's card as a page of its own (`/customers/:id`), the way it opens on a phone. A computer shows the same
/// address as the customers page with this card beside the list (the router picks between them).
class CustomerScreen extends StatelessWidget {
  const CustomerScreen({super.key, required this.customerId});
  final String customerId;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: context.colors.bgCanvas,
    body: SafeArea(child: CustomerCard(customerId: customerId, onBack: () => goBack(context, fallback: Paths.customers))),
  );
}
