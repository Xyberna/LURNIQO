/// Server-side permission identifiers.
///
/// Permissions are checked in services and endpoints, never trusted from the
/// client. Role-to-permission mappings are versioned in source so a database
/// role assignment alone cannot invent new capabilities.
class Permissions {
  static const catalogueRead = 'catalogue.read';
  static const catalogueWrite = 'catalogue.write';

  static const resourceCreate = 'resource.create';
  static const resourceUpdateOwn = 'resource.update.own';
  static const resourceSubmit = 'resource.submit';
  static const resourceReview = 'resource.review';
  static const resourceRequestChanges = 'resource.request_changes';
  static const resourcePublish = 'resource.publish';
  static const resourceUnpublish = 'resource.unpublish';
  static const moderationDecide = 'moderation.decide';
  static const copyrightReview = 'copyright.review';

  static const orderCreate = 'order.create';
  static const orderReadOwn = 'order.read.own';
  static const orderReadAny = 'order.read.any';
  static const refundRequestOwn = 'refund.request.own';
  static const refundApprove = 'refund.approve';
  static const paymentReconcile = 'payment.reconcile';
  static const ledgerRead = 'ledger.read';

  static const entitlementReadOwn = 'entitlement.read.own';
  static const downloadOwn = 'download.own';
  static const storageUpload = 'storage.upload';

  static const sellerApply = 'seller.apply';
  static const sellerReadOwn = 'seller.read.own';
  static const sellerVerify = 'seller.verify';
  static const payoutReadOwn = 'payout.read.own';
  static const payoutApprove = 'payout.approve';

  static const userReadOwn = 'user.read.own';
  static const userUpdateOwn = 'user.update.own';
  static const userReadAny = 'user.read.any';
  static const userRoleAssign = 'user.role.assign';
  static const userDisable = 'user.disable';

  static const guardianReadOwn = 'guardian.read.own';
  static const guardianConsent = 'guardian.consent';

  static const assessmentAttempt = 'assessment.attempt';
  static const assessmentAuthor = 'assessment.author';
  static const assessmentGrade = 'assessment.grade';
  static const learningReadOwn = 'learning.read.own';

  static const subscriptionManageOwn = 'subscription.manage.own';

  static const supportRead = 'support.read';
  static const supportWrite = 'support.write';

  static const analyticsRead = 'analytics.read';
  static const auditRead = 'audit.read';
  static const adminDashboard = 'admin.dashboard';

  /// Every permission known to this server version.
  static const all = <String>{
    catalogueRead,
    catalogueWrite,
    resourceCreate,
    resourceUpdateOwn,
    resourceSubmit,
    resourceReview,
    resourceRequestChanges,
    resourcePublish,
    resourceUnpublish,
    moderationDecide,
    copyrightReview,
    orderCreate,
    orderReadOwn,
    orderReadAny,
    refundRequestOwn,
    refundApprove,
    paymentReconcile,
    ledgerRead,
    entitlementReadOwn,
    downloadOwn,
    storageUpload,
    sellerApply,
    sellerReadOwn,
    sellerVerify,
    payoutReadOwn,
    payoutApprove,
    userReadOwn,
    userUpdateOwn,
    userReadAny,
    userRoleAssign,
    userDisable,
    guardianReadOwn,
    guardianConsent,
    assessmentAttempt,
    assessmentAuthor,
    assessmentGrade,
    learningReadOwn,
    subscriptionManageOwn,
    supportRead,
    supportWrite,
    analyticsRead,
    auditRead,
    adminDashboard,
  };
}

/// Stable role codes stored in `app_roles.code`.
class RoleCodes {
  static const student = 'student';
  static const parent = 'parent';
  static const seller = 'seller';
  static const contributor = 'contributor';
  static const reviewer = 'reviewer';
  static const moderator = 'moderator';
  static const support = 'support';
  static const admin = 'admin';
  static const superAdmin = 'super_admin';

  static const all = <String>{
    student,
    parent,
    seller,
    contributor,
    reviewer,
    moderator,
    support,
    admin,
    superAdmin,
  };

  static const displayNames = <String, String>{
    student: 'Student',
    parent: 'Parent or guardian',
    seller: 'Seller',
    contributor: 'Verified contributor',
    reviewer: 'Content reviewer',
    moderator: 'Moderator',
    support: 'Support administrator',
    admin: 'Administrator',
    superAdmin: 'Super administrator',
  };
}

/// Versioned role-to-permission mapping.
///
/// `super_admin` is the only role with every permission. No role can be
/// self-assigned through a client request; role changes require
/// `user.role.assign` and an audit record.
class RolePermissions {
  static const _learner = <String>{
    Permissions.catalogueRead,
    Permissions.orderCreate,
    Permissions.orderReadOwn,
    Permissions.refundRequestOwn,
    Permissions.entitlementReadOwn,
    Permissions.downloadOwn,
    Permissions.assessmentAttempt,
    Permissions.learningReadOwn,
    Permissions.subscriptionManageOwn,
    Permissions.userReadOwn,
    Permissions.userUpdateOwn,
    Permissions.sellerApply,
  };

  static const _guardian = <String>{
    ..._learner,
    Permissions.guardianReadOwn,
    Permissions.guardianConsent,
  };

  static const _contributor = <String>{
    Permissions.catalogueRead,
    Permissions.userReadOwn,
    Permissions.userUpdateOwn,
    Permissions.resourceCreate,
    Permissions.resourceUpdateOwn,
    Permissions.resourceSubmit,
    Permissions.storageUpload,
  };

  static const _seller = <String>{
    ..._learner,
    Permissions.resourceCreate,
    Permissions.resourceUpdateOwn,
    Permissions.resourceSubmit,
    Permissions.storageUpload,
    Permissions.sellerReadOwn,
    Permissions.payoutReadOwn,
  };

  static const _reviewer = <String>{
    Permissions.catalogueRead,
    Permissions.resourceReview,
    Permissions.resourceRequestChanges,
    Permissions.userReadOwn,
    Permissions.userUpdateOwn,
  };

  static const _moderator = <String>{
    ..._reviewer,
    Permissions.moderationDecide,
    Permissions.resourcePublish,
    Permissions.resourceUnpublish,
    Permissions.copyrightReview,
    Permissions.auditRead,
  };

  static const _support = <String>{
    Permissions.catalogueRead,
    Permissions.supportRead,
    Permissions.supportWrite,
    Permissions.userReadAny,
    Permissions.orderReadAny,
    Permissions.userReadOwn,
    Permissions.userUpdateOwn,
  };

  static const _admin = <String>{
    ..._moderator,
    Permissions.supportRead,
    Permissions.supportWrite,
    Permissions.userReadAny,
    Permissions.orderReadAny,
    Permissions.catalogueWrite,
    Permissions.refundApprove,
    Permissions.paymentReconcile,
    Permissions.ledgerRead,
    Permissions.sellerVerify,
    Permissions.payoutApprove,
    Permissions.userRoleAssign,
    Permissions.userDisable,
    Permissions.assessmentAuthor,
    Permissions.assessmentGrade,
    Permissions.analyticsRead,
    Permissions.adminDashboard,
    Permissions.storageUpload,
  };

  static const _map = <String, Set<String>>{
    RoleCodes.student: _learner,
    RoleCodes.parent: _guardian,
    RoleCodes.seller: _seller,
    RoleCodes.contributor: _contributor,
    RoleCodes.reviewer: _reviewer,
    RoleCodes.moderator: _moderator,
    RoleCodes.support: _support,
    RoleCodes.admin: _admin,
    RoleCodes.superAdmin: Permissions.all,
  };

  static Set<String> forRole(String role) =>
      Set.unmodifiable(_map[role] ?? const <String>{});

  static Set<String> forRoles(Iterable<String> roles) {
    final result = <String>{};
    for (final role in roles) {
      result.addAll(forRole(role));
    }
    return Set.unmodifiable(result);
  }

  static Set<String> get mappedRoles => Set.unmodifiable(_map.keys.toSet());
}
