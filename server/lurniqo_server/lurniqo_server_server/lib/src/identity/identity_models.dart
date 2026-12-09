/// Verifies a raw bearer token and returns the trusted identity assertion.
///
/// Implemented by the strict RS256 [TokenVerifier]; tests can substitute a
/// deterministic implementation without weakening production verification.
abstract interface class IdentityVerifier {
  Future<VerifiedIdentity> verify(String token);
}

/// A verified identity assertion from XyberIdentity.
///
/// Only values derived from a signature-validated token are placed here. No
/// role, permission or profile value from the token is trusted for
/// authorization; LURNIQO roles live in the local database.
class VerifiedIdentity {
  const VerifiedIdentity({
    required this.subject,
    required this.issuer,
    required this.audience,
    required this.expiresAt,
    required this.issuedAt,
    this.displayName,
    this.email,
    this.emailVerified = false,
    this.tokenId,
  });

  final String subject;
  final String issuer;
  final String audience;
  final DateTime expiresAt;
  final DateTime? issuedAt;
  final String? displayName;
  final String? email;
  final bool emailVerified;
  final String? tokenId;
}

/// Stable, client-safe error codes for the identity boundary.
class IdentityErrorCode {
  static const invalidToken = 'identity.invalid_token';
  static const expiredToken = 'identity.expired_token';
  static const invalidSignature = 'identity.invalid_signature';
  static const invalidIssuer = 'identity.invalid_issuer';
  static const invalidAudience = 'identity.invalid_audience';
  static const unsupportedAlgorithm = 'identity.unsupported_algorithm';
  static const missingClaim = 'identity.missing_claim';
  static const providerUnavailable = 'identity.provider_unavailable';
  static const notConfigured = 'identity.not_configured';
  static const accountDisabled = 'identity.account_disabled';
}

class IdentityException implements Exception {
  const IdentityException(this.code, this.message);

  final String code;
  final String message;

  @override
  String toString() => 'IdentityException($code): $message';
}

class InvalidTokenException extends IdentityException {
  const InvalidTokenException(super.code, super.message);
}

class IdentityUnavailableException extends IdentityException {
  const IdentityUnavailableException(super.code, super.message);
}

class IdentityNotConfiguredException extends IdentityException {
  const IdentityNotConfiguredException()
    : super(
        IdentityErrorCode.notConfigured,
        'XyberIdentity client configuration is missing.',
      );
}
