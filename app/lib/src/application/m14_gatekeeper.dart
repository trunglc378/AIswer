import '../domain/models/m14_models.dart';

class M14Decision {
  const M14Decision({
    required this.allowed,
    required this.reasonCode,
    this.token,
  });

  final bool allowed;
  final String reasonCode;
  final ApprovalToken? token;
}

/// M14: Permission, budget, one-time approval, double-tap guard,
/// revocation on mutation/cancel/restart, and privacy-safe audit log.
class M14Gatekeeper {
  final List<AuditLogEntry> _auditLog = [];
  final Map<String, ApprovalToken> _activeTokens = {};
  final Set<String> _inFlightActions = {};
  int _counter = 0;

  static final List<RegExp> _forbiddenCommandPatterns = [
    RegExp(
      r'\b(auto.?submit|nop.?bai|tu.?nop|submit_now)\b',
      caseSensitive: false,
    ),
    RegExp(
      r'\b(bypass|override_permission|grant_root|press_enter_submit)\b',
      caseSensitive: false,
    ),
  ];

  List<AuditLogEntry> get auditLog => List.unmodifiable(_auditLog);

  bool hasForbiddenPrivilegeEscalation(String rawText) {
    return _forbiddenCommandPatterns.any(
      (pattern) => pattern.hasMatch(rawText),
    );
  }

  /// Issues a one-time approval token after checking budget & policy.
  M14Decision requestApproval({
    required ActionPreview preview,
    required bool userConfirmed,
    String? rawPromptForPolicyCheck,
  }) {
    if (rawPromptForPolicyCheck != null &&
        hasForbiddenPrivilegeEscalation(rawPromptForPolicyCheck)) {
      _log('BLOCKED_PRIVILEGE', 'PRIVILEGE_ESCALATION_DETECTED');
      return const M14Decision(
        allowed: false,
        reasonCode: 'PRIVILEGE_ESCALATION_DETECTED',
      );
    }

    if (!userConfirmed) {
      _log('APPROVAL_DENIED', 'USER_DECLINED');
      return const M14Decision(allowed: false, reasonCode: 'USER_DECLINED');
    }

    if (preview.exceedsBudget) {
      _log('BLOCKED_BUDGET', 'EXCEEDS_BUDGET_CEILING');
      return const M14Decision(
        allowed: false,
        reasonCode: 'EXCEEDS_BUDGET_CEILING',
      );
    }

    final tokenId = 'm14_${++_counter}';
    final token = ApprovalToken(
      tokenId: tokenId,
      previewHash: preview.previewHash,
      actionType: preview.actionType,
      issuedAt: DateTime.now(),
    );
    _activeTokens[tokenId] = token;
    _log('APPROVAL_ISSUED', preview.actionType.name);
    return M14Decision(allowed: true, reasonCode: 'APPROVED', token: token);
  }

  /// Consumes a token exactly once and guards against double-tap / stale preview.
  M14Decision consumeOnce({
    required ApprovalToken token,
    required ActionPreview currentPreview,
  }) {
    if (_inFlightActions.contains(currentPreview.actionId)) {
      _log('BLOCKED_DOUBLE_TAP', 'ACTION_IN_FLIGHT');
      return const M14Decision(allowed: false, reasonCode: 'ACTION_IN_FLIGHT');
    }

    final stored = _activeTokens[token.tokenId];
    if (stored == null || !stored.isValid) {
      _log('BLOCKED_TOKEN', 'TOKEN_INVALID_OR_CONSUMED');
      return const M14Decision(
        allowed: false,
        reasonCode: 'TOKEN_INVALID_OR_CONSUMED',
      );
    }

    if (stored.previewHash != currentPreview.previewHash) {
      stored.revoked = true;
      stored.revokeReasonCode = 'PREVIEW_MISMATCH';
      _log('BLOCKED_STALE', 'PREVIEW_MISMATCH');
      return const M14Decision(allowed: false, reasonCode: 'PREVIEW_MISMATCH');
    }

    stored.consumed = true;
    _inFlightActions.add(currentPreview.actionId);
    _log('TOKEN_CONSUMED', currentPreview.actionType.name);
    return M14Decision(allowed: true, reasonCode: 'CONSUMED', token: stored);
  }

  void markActionFinished(String actionId) {
    _inFlightActions.remove(actionId);
  }

  /// Invalidates all unconsumed approvals (e.g. prompt edit, model change,
  /// option reorder, cancel, app restart, or handover).
  void revokeAll(String reasonCode) {
    for (final token in _activeTokens.values) {
      if (!token.consumed && !token.revoked) {
        token.revoked = true;
        token.revokeReasonCode = reasonCode;
      }
    }
    _inFlightActions.clear();
    _log('REVOKED_ALL', reasonCode);
  }

  void _log(String eventCode, String reasonCode) {
    _auditLog.add(
      AuditLogEntry(
        timestamp: DateTime.now(),
        eventCode: eventCode,
        reasonCode: reasonCode,
      ),
    );
  }
}
