import 'package:companion/core/config/firebase_config.dart';
import 'package:flutter_test/flutter_test.dart';

// Built here, so that nothing in the repository looks like a real key.
final _key = 'A'.padRight(39, 'x');

FirebaseConfig _config({String appId = '1:123:ios:0a1b2c', String? apiKey, String projectId = 'studio', String senderId = '123'}) =>
    FirebaseConfig(appId: appId, apiKey: apiKey ?? _key, projectId: projectId, senderId: senderId);

void main() {
  test('takes the values of an iPhone app', () => expect(_config().isUsable, isTrue));

  test('a build without the settings has no Firebase', () => expect(FirebaseConfig.fromEnvironment.isUsable, isFalse));

  test('refuses what would close the app inside Firebase', () {
    expect(_config(appId: '').isUsable, isFalse);
    expect(_config(appId: '1:123:android:0a1b2c').isUsable, isFalse);
    expect(_config(apiKey: '').isUsable, isFalse);
    expect(_config(apiKey: '$_key ').isUsable, isFalse);
    expect(_config(apiKey: _key.replaceFirst('A', 'B')).isUsable, isFalse);
    expect(_config(projectId: '').isUsable, isFalse);
    expect(_config(senderId: 'studio').isUsable, isFalse);
  });
}
