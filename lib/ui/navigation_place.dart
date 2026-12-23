import 'package:flutter/widgets.dart';

import 'app_bottom_nav.dart';
import 'brand/ink_landing.dart';
import 'side_navigation.dart';

/// Where the ink of the opening and of signing in runs to: the bottom navigation of a phone, the side one of a computer;
/// null where there is neither, and where it is plain on a computer. The app's own ones, unless told which.
InkTarget? navigationPlace(RenderBox space, {GlobalKey? bottom, GlobalKey<SideNavigationState>? side}) =>
    AppBottomNav.placeIn(space, key: bottom) ?? SideNavigation.placeIn(space, key: side);
