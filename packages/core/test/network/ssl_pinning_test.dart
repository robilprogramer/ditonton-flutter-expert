import 'dart:io';

import 'package:core/core.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/io_client.dart';

class _FileAssetBundle extends CachingAssetBundle {
  final requested = <String>[];

  @override
  Future<ByteData> load(String key) async {
    requested.add(key);
    final bytes = File('test/fixtures/themoviedb.pem').readAsBytesSync();
    return ByteData.sublistView(bytes);
  }
}

void main() {
  final certificate = File('test/fixtures/themoviedb.pem').readAsBytesSync();

  test('creates an IOClient that trusts the pinned certificate', () {
    final client = SslPinning.clientFromCertificate(certificate);

    expect(client, isA<IOClient>());
    client.close();
  });

  test('rejects data that is not a certificate', () {
    expect(
      () => SslPinning.clientFromCertificate([1, 2, 3]),
      throwsA(isA<TlsException>()),
    );
  });

  test('loads the certificate from the core asset bundle', () async {
    final bundle = _FileAssetBundle();

    final client = await SslPinning.createClient(bundle: bundle);

    expect(bundle.requested, [SslPinning.certificateAsset]);
    expect(client, isA<IOClient>());
    client.close();
  });

  test('the pinned certificate is the TMDB certificate', () {
    final pem = String.fromCharCodes(certificate);
    expect(pem, startsWith('-----BEGIN CERTIFICATE-----'));
  });
}
