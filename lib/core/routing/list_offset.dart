import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../ui/app_pager.dart' show PagedListPosition;

/// Where a list page was scrolled to and, on a computer, which of its pages is open.
class ListOffset {
  double value = 0;
  final page = PagedListPosition();
}

/// The scroll position of a list page, by its path, kept outside the page.
///
/// On a computer opening a record moves to another copy of its list page (the page of `/customers/<id>` over the page of
/// `/customers`). The copy starts where the last one was, so the list does not jump to the top under the click.
final listOffsetProvider = Provider.family<ListOffset, String>((_, _) => ListOffset());
