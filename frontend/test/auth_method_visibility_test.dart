import 'package:flutter/material.dart';
import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:arucad_campus_prototype/app/app.dart';
import 'package:arucad_campus_prototype/app/config/app_config.dart';
import 'package:arucad_campus_prototype/core/auth/entra_auth_provider.dart';
import 'package:arucad_campus_prototype/core/auth/rest_auth_provider.dart';
import 'package:arucad_campus_prototype/core/network/api_client.dart';
import 'package:arucad_campus_prototype/core/services/mock_analytics_tracker.dart';
import 'package:arucad_campus_prototype/core/services/mock_campus_repository.dart';
import 'package:arucad_campus_prototype/core/services/url_launcher_map_provider.dart';

void main() {
  testWidgets('disabled Active Directory hides the password form',
      (tester) async {
    SharedPreferences.setMockInitialValues(
        {'settings.privacy_notice.acknowledged': true});
    final provider = RestAuthProvider(
      client: ApiClient(
        baseUrl: 'https://api.example.test/api/v1',
        client: MockClient((_) async => throw StateError('unexpected request')),
      ),
      entra: EntraAuthProvider(
        tenantId: 'tenant',
        clientId: 'client',
        redirectUri: 'app:/callback',
      ),
      passwordSignInAvailable: false,
    );

    await tester.pumpWidget(ArucadCampusApp(
      config: AppConfig.demo(),
      repository: MockCampusRepository(),
      authProvider: provider,
      mapProvider: const UrlLauncherMapProvider(),
      analyticsTracker: MockAnalyticsTracker(),
    ));
    await tester.pumpAndSettle();

    expect(find.byType(TextField), findsNothing);
    expect(find.byIcon(Icons.window_outlined), findsOneWidget);
  });
  testWidgets('browser Microsoft sign-in is offered through the server flow',
      (tester) async {
    SharedPreferences.setMockInitialValues(
        {'settings.privacy_notice.acknowledged': true});
    final provider = RestAuthProvider(
      client: ApiClient(
        baseUrl: 'https://api.example.test/api/v1',
        client: MockClient((_) async => throw StateError('unexpected request')),
      ),
      passwordSignInAvailable: false,
      webStartUrl: 'https://api.example.test/api/v1/auth/entra/web/start',
    );

    expect(provider.microsoftSignInAvailable, isTrue);
    expect(provider.microsoftUsesRedirect, isTrue);

    await tester.pumpWidget(ArucadCampusApp(
      config: AppConfig.demo(),
      repository: MockCampusRepository(),
      authProvider: provider,
      mapProvider: const UrlLauncherMapProvider(),
      analyticsTracker: MockAnalyticsTracker(),
    ));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.window_outlined), findsOneWidget);
  });

  test('the one-time code from the server becomes a session', () async {
    SharedPreferences.setMockInitialValues({});
    late http.Request seen;
    final provider = RestAuthProvider(
      client: ApiClient(
        baseUrl: 'https://api.example.test/api/v1',
        client: MockClient((request) async {
          seen = request;
          return http.Response(
            jsonEncode({
              'data': {
                'token': 'tok',
                'user': {'email': 'Hoca@arucad.edu.tr'},
              },
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      ),
      webStartUrl: 'https://api.example.test/api/v1/auth/entra/web/start',
    );

    expect(await provider.completeWebSignIn('abc'), isTrue);
    expect(seen.url.path, endsWith('/auth/entra/web/exchange'));
    expect(jsonDecode(seen.body), {'code': 'abc'});
    expect(provider.currentEmail, 'hoca@arucad.edu.tr');
  });
}
