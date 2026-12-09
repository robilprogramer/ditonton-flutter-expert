import 'dart:io';

import 'package:core/core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Verifies SSL pinning against the real TMDB API on a device/emulator
/// (requires an internet connection).
void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  final configurationUrl = Uri.parse(
    '$tmdbBaseUrl/configuration?api_key=$tmdbApiKey',
  );

  testWidgets('the pinned client can reach the TMDB API', (tester) async {
    final client = await SslPinning.createClient();

    final response = await client.get(configurationUrl);

    expect(response.statusCode, 200);
    client.close();
  });

  testWidgets('a client pinned to another certificate is rejected', (
    tester,
  ) async {
    // Any certificate other than the TMDB one must fail the TLS handshake.
    const otherCertificate = '''
-----BEGIN CERTIFICATE-----
MIIBezCCASGgAwIBAgIUYg3IBQxkDwqEe/BVJ1Jg3rrrSM8wCgYIKoZIzj0EAwIw
EzERMA8GA1UEAwwIbm90LXRtZGIwHhcNMjYxMTI0MTA0NTMyWhcNMzYxMTIxMTA0
NTMyWjATMREwDwYDVQQDDAhub3QtdG1kYjBZMBMGByqGSM49AgEGCCqGSM49AwEH
A0IABKVbmNgE0xN42/RXt3ZK6vtkvSv6GGqeDiaZ7IITi224H+pGnEAo25PToeYf
cw0NTl1lqoul3NT+NxDAmMWNtNejUzBRMB0GA1UdDgQWBBRcvrZWGNa7werzlfgP
H56LH3si6jAfBgNVHSMEGDAWgBRcvrZWGNa7werzlfgPH56LH3si6jAPBgNVHRMB
Af8EBTADAQH/MAoGCCqGSM49BAMCA0gAMEUCIEQO+2+yc9aRdVZ+FqWI1guoNLho
+5n9TE/prXvUSWvrAiEA7U1rQ2ryjySxlfdxUT46uconVe2aChcP45WNEeS9dFg=
-----END CERTIFICATE-----
''';
    Object? error;
    try {
      final client = SslPinning.clientFromCertificate(
        otherCertificate.codeUnits,
      );
      await client.get(configurationUrl);
    } catch (e) {
      error = e;
    }

    expect(error, isA<HandshakeException>());
  });
}
