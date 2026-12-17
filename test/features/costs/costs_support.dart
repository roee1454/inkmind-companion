import 'dart:convert';
import 'dart:io';

import 'package:companion/core/errors/app_error.dart';
import 'package:companion/features/costs/data/cost_models.dart';
import 'package:companion/features/costs/data/costs_repository.dart';
import 'package:companion/features/costs/screens/costs_screen.dart';
import 'package:companion/theme/app_theme.dart';
import 'package:cupertino_ui/cupertino_ui.dart' show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart' show GlobalWidgetsLocalizations;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:inkmind_api/inkmind_api.dart';
import 'package:material_ui/material_ui.dart';

/// The month the mock server starts with (day 17 of December), its `@now` times fixed to [seedNow].
final seedNow = DateTime.utc(2026, 12, 17, 18);

Map<String, dynamic> seedJson() {
  Object? resolve(Object? v) {
    if (v is String && v.startsWith('@now')) {
      final sign = v[4] == '+' ? 1 : -1;
      var d = Duration.zero;
      for (final m in RegExp(r'(\d+)([dhm])').allMatches(v)) {
        final n = int.parse(m[1]!);
        d += switch (m[2]) { 'd' => Duration(days: n), 'h' => Duration(hours: n), _ => Duration(minutes: n) };
      }
      return seedNow.add(d * sign).toIso8601String();
    }
    if (v is List) return [for (final e in v) resolve(e)];
    if (v is Map) return <String, dynamic>{for (final e in v.entries) e.key as String: resolve(e.value)};
    return v;
  }

  return resolve(jsonDecode(File('assets/mock/costs/monthly.json').readAsStringSync())) as Map<String, dynamic>;
}

/// The seed with [edit] applied to its JSON, read through the generated DTO like a real answer.
CostsMonth seedMonth([void Function(Map<String, dynamic> json)? edit]) {
  final json = seedJson();
  edit?.call(json);
  return CostsMonth.fromDto(CostsMonthDtoOutput.fromJson(json));
}

Map<String, dynamic> providerJson(Map<String, dynamic> month, String provider) =>
    (month['providers'] as List).cast<Map<String, dynamic>>().firstWhere((p) => p['provider'] == provider);

class FakeCostsRepository implements CostsRepository {
  FakeCostsRepository(this.answer);

  CostsMonth answer;
  AppError? failWith;
  final calls = <String>[];

  @override
  Future<CostsMonth> month(String? month) async {
    calls.add('month ${month ?? 'now'}');
    if (failWith != null) throw failWith!;
    return answer;
  }

  @override
  Future<CostsMonth> refresh(String? month) async {
    calls.add('refresh ${month ?? 'now'}');
    if (failWith != null) throw failWith!;
    return answer;
  }

  @override
  Future<CostSettings> saveSettings(CostSettings s) async {
    calls.add('save ${s.claudeBudget} ${s.whatsappBudget} ${s.usdRate} ${s.usdRateAuto} ${s.groqPaidPlan}');
    return s;
  }
}

Future<ProviderContainer> pumpCosts(
  WidgetTester tester,
  FakeCostsRepository repo, {
  Size size = const Size(390, 844),
  ThemeData? theme,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final container = ProviderContainer(overrides: [costsRepositoryProvider.overrideWithValue(repo)]);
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
        home: const CostsScreen(),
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
