import 'dart:io';

/// Resolves the address the HTTP adapters bind to.
///
/// LURNIQO patch: upstream Serverpod 4.2.0 hardcodes `anyIPv6`, which exposes
/// the API on every interface. This deployment must stay loopback-only behind
/// Tailscale Serve. Set `SERVERPOD_BIND_ADDRESS` to a literal IP (for example
/// `127.0.0.1` or `::1`); unset preserves upstream behavior.
InternetAddress resolveServerpodBindAddress() {
  final raw = Platform.environment['SERVERPOD_BIND_ADDRESS']?.trim();
  if (raw == null || raw.isEmpty) return InternetAddress.anyIPv6;

  final parsed = InternetAddress.tryParse(raw);
  if (parsed == null) {
    throw FormatException(
      'SERVERPOD_BIND_ADDRESS must be a literal IP address, got "$raw".',
    );
  }
  return parsed;
}
