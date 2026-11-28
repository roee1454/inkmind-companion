import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:companion/core/api/problem_mapper.dart';
import 'package:companion/core/errors/app_error.dart';

DioException _failure({int? status, Object? data}) {
  final request = RequestOptions(path: '/v1/x');
  return DioException(
    requestOptions: request,
    response: status == null ? null : Response(requestOptions: request, statusCode: status, data: data),
    type: status == null ? DioExceptionType.connectionError : DioExceptionType.badResponse,
  );
}

void main() {
  test('a problem body keeps the server code and its Hebrew text', () {
    final error = appErrorFrom(
      _failure(status: 401, data: {'type': 'about:blank', 'title': 'Unauthorized', 'status': 401, 'code': 'invalid_credentials', 'detail': 'אימייל או סיסמה שגויים.'}),
    );
    expect(error.code, 'invalid_credentials');
    expect(error.message, 'אימייל או סיסמה שגויים.');
    expect(error.status, 401);
  });

  test('validation_failed carries one message per field', () {
    final error = appErrorFrom(
      _failure(status: 400, data: {
        'code': 'validation_failed',
        'detail': 'Validation failed',
        'errors': [
          {'path': 'email', 'message': 'נא להזין אימייל תקין'},
          {'path': 'phone', 'message': 'נא להזין מספר טלפון תקין'},
        ],
      }),
    );
    expect(error.code, 'validation_failed');
    expect(error.fields, {'email': 'נא להזין אימייל תקין', 'phone': 'נא להזין מספר טלפון תקין'});
  });

  test('no response means the network failed', () {
    expect(appErrorFrom(_failure()), AppError.network);
  });

  test('a body that is not a problem (a gateway page) is unexpected but keeps the status', () {
    final error = appErrorFrom(_failure(status: 502, data: '<html>Bad gateway</html>'));
    expect(error.code, 'unexpected');
    expect(error.status, 502);
  });

  test('a problem without text falls back to the generic message', () {
    final error = appErrorFrom(_failure(status: 500, data: {'code': 'internal_error'}));
    expect(error.code, 'internal_error');
    expect(error.message, AppError.unexpected.message);
  });

  test('guard rethrows as AppError and lets an AppError through untouched', () async {
    await expectLater(guard<void>(() async => throw _failure(status: 429, data: {'code': 'rate_limited', 'detail': 'יותר מדי ניסיונות.'})), throwsA(isA<AppError>().having((e) => e.code, 'code', 'rate_limited')));
    await expectLater(guard<void>(() async => throw AppError.network), throwsA(AppError.network));
    expect(await guard(() async => 7), 7);
  });
}
