import 'package:flutter_test/flutter_test.dart';
import 'package:saring_sms/local_auth_service.dart';

import 'support/fake_auth_api.dart';
import 'support/memory_auth_store.dart';

void main() {
  late MemoryAuthStore store;
  late FakeAuthApi api;
  late LocalAuthService auth;

  setUp(() {
    store = MemoryAuthStore();
    api = FakeAuthApi();
    auth = LocalAuthService(store: store, api: api);
  });

  test('authenticates ID and password through backend and keeps token', () async {
    expect(await auth.signIn(id: ' Admin ', password: 'test-password'), 'admin');
    expect(store.values['saring_api_session_token'], 'test-token');
    expect(await auth.restoreSession(), 'admin');
  });

  test('rejects wrong credentials', () async {
    expect(await auth.signIn(id: 'admin', password: 'wrongpass'), isNull);
    expect(store.values, isEmpty);
  });

  test('logout revokes session and clears stored token', () async {
    await auth.signIn(id: 'admin', password: 'test-password');
    await auth.signOut();
    expect(store.values, isEmpty);
    expect(await auth.restoreSession(), isNull);
  });

  test('clears expired or revoked session token', () async {
    store.values['saring_api_session_token'] = 'expired-token';
    expect(await auth.restoreSession(), isNull);
    expect(store.values, isEmpty);
  });
}
