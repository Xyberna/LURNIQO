import 'package:lurniqo_server_client/lurniqo_server_client.dart';

/// Turns transport failures into short, non-technical copy.
String describeApiFailure(Object error) {
  return switch (error) {
    ServerpodClientNetworkException() =>
      'The LURNIQO server could not be reached. Check that it is running and '
          'that the API address is correct.',
    ServerpodClientUnauthorized() =>
      'Your session is no longer valid. Sign in again to continue.',
    ServerpodClientForbidden() =>
      'This account does not have access to that resource.',
    ServerpodClientNotFound() => 'That resource was not found.',
    ServerpodClientBadRequest() => 'The request was rejected by the server.',
    ServerpodClientInternalServerError() =>
      'The LURNIQO server reported an internal error. Try again shortly.',
    ServerpodClientUnknownHttpException() =>
      'The LURNIQO server returned an unexpected response.',
    _ => 'Something went wrong while talking to the LURNIQO server.',
  };
}
