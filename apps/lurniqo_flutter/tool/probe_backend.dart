import 'dart:io';

import 'package:lurniqo_server_client/lurniqo_server_client.dart';

/// Operator/development probe for the generated Serverpod client.
///
/// Usage:
///   dart run tool/probe_backend.dart [base-url]
///
/// It performs no writes and needs no token. It is deliberately excluded from
/// `flutter test` because it requires a running backend.
Future<void> main(List<String> args) async {
  final baseUrl = args.isEmpty ? 'http://127.0.0.1:8006/' : args.first;
  final client = Client(baseUrl);

  try {
    final configuration = await client.identity.configuration();
    stdout.writeln('backend: $baseUrl');
    stdout.writeln('issuer: ${configuration.issuer}');
    stdout.writeln('configured: ${configuration.configured}');
    stdout.writeln('providerReachable: ${configuration.providerReachable}');
    stdout.writeln('scopes: ${configuration.scopes.join(' ')}');

    try {
      await client.session.me();
      stdout.writeln('session/me: unexpectedly succeeded without a token');
      exitCode = 1;
    } on ServerpodClientUnauthorized {
      stdout.writeln('session/me: 401 without a token (expected)');
    }
  } on Object catch (error) {
    stderr.writeln('probe failed: $error');
    exitCode = 1;
  } finally {
    client.close();
  }
}
