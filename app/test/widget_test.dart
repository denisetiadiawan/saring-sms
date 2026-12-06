import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saring_sms/history_service.dart';
import 'package:saring_sms/local_auth_service.dart';
import 'package:saring_sms/main.dart';

import 'support/memory_auth_store.dart';
import 'support/fake_auth_api.dart';
import 'support/model_fixture.dart';

class _FixtureAssetBundle extends CachingAssetBundle {
  @override
  Future<ByteData> load(String key) async {
    if (key != 'assets/sms_models.json') {
      throw FlutterError('Unexpected test asset: $key');
    }
    final bytes = Uint8List.fromList(utf8.encode(jsonEncode(modelFixture())));
    return ByteData.sublistView(bytes);
  }
}

void _setPhoneView(WidgetTester tester) {
  tester.view.physicalSize = const Size(430, 1100);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}

void main() {
  testWidgets('starts at the backend login screen', (tester) async {
    _setPhoneView(tester);
    final auth = LocalAuthService(
      store: MemoryAuthStore(),
      api: FakeAuthApi(),
    );

    await tester.pumpWidget(
      SaringApp(assetBundle: _FixtureAssetBundle(), authService: auth),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Selamat datang'), findsOneWidget);
    expect(find.text('Masuk'), findsOneWidget);
    expect(find.textContaining('diverifikasi oleh backend'), findsOneWidget);
  });

  testWidgets('logs in, analyzes a message with both algorithms, checks history, and signs out', (tester) async {
    _setPhoneView(tester);
    final auth = LocalAuthService(
      store: MemoryAuthStore(),
      api: FakeAuthApi(),
    );
    final history = HistoryService(store: MemoryAuthStore());

    await tester.pumpWidget(
      SaringApp(
        assetBundle: _FixtureAssetBundle(),
        authService: auth,
        historyService: history,
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    await tester.enterText(
      find.byKey(const Key('login-id')),
      'admin',
    );
    await tester.enterText(
      find.byKey(const Key('login-password')),
      'test-password',
    );
    await tester.tap(find.byKey(const Key('login-submit')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Periksa pesan'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'Kirim OTP sekarang');
    await tester.pump();
    await tester.tap(find.text('Analisis pesan'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));
    await tester.drag(find.byType(ListView), const Offset(0, -700));
    await tester.pump();

    expect(find.text('HASIL PERBANDINGAN 2 ALGORITMA'), findsOneWidget);
    expect(find.text('Multinomial Naive Bayes'), findsOneWidget);
    expect(find.text('Logistic Regression'), findsOneWidget);
    expect(find.text('Penipuan'), findsNWidgets(2));

    await tester.tap(find.text('Riwayat'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text('Riwayat analisis'), findsOneWidget);
    expect(find.text('Kirim OTP sekarang'), findsOneWidget);

    await tester.tap(find.byTooltip('Keluar dari akun admin'));
    await tester.pump();

    expect(find.text('Selamat datang'), findsOneWidget);
  });
}
