import 'dart:convert';

import 'package:serverpod/serverpod.dart';

import '../generated/protocol.dart';

/// Append-only audit trail for security-relevant actions.
///
/// Audit records never contain tokens, passwords or raw request bodies. The
/// caller supplies a short action code and non-sensitive metadata.
class AuditService {
  const AuditService();

  static const actions = <String>{
    'identity.profile.create',
    'identity.profile.disable',
    'identity.role.default_grant',
    'identity.role.assign',
    'identity.role.revoke',
    'identity.login.denied',
    'catalogue.item.create',
    'catalogue.item.update',
    'catalogue.item.submit',
    'catalogue.item.withdraw',
    'catalogue.item.publish',
    'catalogue.item.unpublish',
    'catalogue.item.request_changes',
    'catalogue.item.reject',
  };

  Future<void> record(
    Session session, {
    required String action,
    UuidValue? actorUserId,
    String? targetType,
    String? targetId,
    Map<String, Object?>? metadata,
  }) async {
    if (!actions.contains(action)) {
      throw ArgumentError.value(action, 'action', 'Unknown audit action.');
    }

    final entry = AuditLog(
      actorUserId: actorUserId,
      action: action,
      targetType: targetType,
      targetId: targetId,
      metadata: metadata == null || metadata.isEmpty
          ? null
          : jsonEncode(metadata),
      createdAt: DateTime.now().toUtc(),
    );

    try {
      await AuditLog.db.insertRow(session, entry);
    } on Object catch (error, stackTrace) {
      // An audit write failure must be visible to operators. Authentication
      // still fails closed on the authorization decision itself, so this is
      // logged rather than silently swallowed.
      session.log(
        'Failed to write audit record for $action.',
        level: LogLevel.error,
        exception: error,
        stackTrace: stackTrace,
        metadata: {'action': action, 'targetType': targetType},
      );
    }
  }
}
