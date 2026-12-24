import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:companion/core/auth/session_controller.dart';
import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/analytics/data/analytics_models.dart';
import 'package:companion/features/analytics/data/analytics_repository.dart';
import 'package:companion/features/analytics/screens/analytics_screen.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:companion/ui/ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkmind_api/inkmind_api.dart';
import 'package:material_ui/material_ui.dart';

/// One of the mock server's reports (`30d`, `90d`, `365d`, `few`, `empty`) as its JSON, the period's dates fixed.
Map<String, dynamic> seedJson(String key) {
  final all = jsonDecode(File('assets/mock/analytics/inquiries.json').readAsStringSync()) as Map<String, dynamic>;
  return {
    ...all[key] as Map<String, dynamic>,
    'period': {'from': '2026-11-23T18:00:00.000Z', 'to': '2026-12-23T18:00:00.000Z', 'days': 30},
  };
}

/// That report with [edit] applied to its JSON, read through the generated DTO like a real answer.
InquiriesReport seedReport(String key, [void Function(Map<String, dynamic> json)? edit]) {
  final json = jsonDecode(jsonEncode(seedJson(key))) as Map<String, dynamic>;
  edit?.call(json);
  return InquiriesReport.fromDto(AnalyticsDtoOutput.fromJson(json));
}

SourceLinks seedLinks({bool withPhone = true}) {
  final json = jsonDecode(File('assets/mock/analytics/source_links.json').readAsStringSync()) as Map<String, dynamic>;
  if (!withPhone) {
    json['phone'] = null;
    for (final l in (json['links'] as List).cast<Map<String, dynamic>>()) {
      l['url'] = null;
    }
  }
  return SourceLinks.fromDto(SourceLinksDtoOutput.fromJson(json));
}

class FakeAnalyticsRepository implements AnalyticsRepository {
  FakeAnalyticsRepository(this.answers);

  /// The report each period answers with.
  final Map<AnalyticsPeriod, InquiriesReport> answers;
  SourceLinks links = seedLinks();
  AppError? failWith;

  /// While set, an answer waits for it.
  Completer<void>? hold;
  final calls = <String>[];

  @override
  Future<InquiriesReport> inquiries(AnalyticsPeriod period) async {
    calls.add('inquiries ${period.wire}');
    await hold?.future;
    if (failWith != null) throw failWith!;
    return answers[period] ?? answers.values.first;
  }

  @override
  Future<SourceLinks> sourceLinks() async {
    calls.add('links');
    await hold?.future;
    if (failWith != null) throw failWith!;
    return links;
  }
}

Future<ProviderContainer> pumpAnalytics(
  WidgetTester tester,
  FakeAnalyticsRepository repo, {
  Size size = const Size(390, 844),
  ThemeData? theme,
  bool admin = true,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(
    overrides: [analyticsRepositoryProvider.overrideWithValue(repo), isAdminProvider.overrideWithValue(admin)],
  );
  addTearDown(container.dispose);
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: MaterialApp(
        theme: theme ?? AppTheme.light,
        locale: const Locale('he'),
        supportedLocales: const [Locale('he')],
        localizationsDelegates: const [
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        // The computer's frame says that its pages stand on the card look's ground.
        home: size.width >= Breakpoints.desktop ? const DeskScope(desk: Desk.page, child: AnalyticsScreen()) : const AnalyticsScreen(),
      ),
    ),
  );
  await settle(tester);
  return container;
}

/// Skeletons pulse forever, so pumpAndSettle would never return: advance a fixed time instead.
Future<void> settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}
