import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Where a list page was scrolled to.
class ListOffset {
  double value = 0;
}

/// The scroll position of a list page, by its path, kept outside the page.
///
/// On a computer opening a record moves to another copy of its list page (the page of `/customers/<id>` over the page of
/// `/customers`). The copy starts where the last one was, so the list does not jump to the top under the click.
final listOffsetProvider = Provider.family<ListOffset, String>((_, _) => ListOffset());
