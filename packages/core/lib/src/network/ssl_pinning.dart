import 'dart:io';

import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

/// Builds HTTP clients that only trust the pinned TMDB certificate.
///
/// The system trust store is disabled (`withTrustedRoots: false`), so a TLS
/// connection succeeds only when the server presents the certificate stored in
/// [certificateAsset]. Any other certificate, including ones signed by a
/// publicly trusted CA, fails with a [HandshakeException].
abstract final class SslPinning {
  static const certificateAsset =
      'packages/core/assets/certificates/themoviedb.pem';

  /// Creates a pinned client from raw PEM/DER [certificateBytes].
  static http.Client clientFromCertificate(List<int> certificateBytes) {
    final context = SecurityContext(withTrustedRoots: false)
      ..setTrustedCertificatesBytes(certificateBytes);
    final httpClient = HttpClient(context: context)
      ..badCertificateCallback = (_, _, _) => false;
    return IOClient(httpClient);
  }

  /// Loads the pinned certificate from the asset bundle and creates a client.
  static Future<http.Client> createClient({AssetBundle? bundle}) async {
    final data = await (bundle ?? rootBundle).load(certificateAsset);
    return clientFromCertificate(data.buffer.asUint8List());
  }
}
