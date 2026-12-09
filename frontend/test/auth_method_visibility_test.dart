import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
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
}
