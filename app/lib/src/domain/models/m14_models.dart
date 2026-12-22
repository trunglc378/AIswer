// M14 Governance models: ActionPreview, ApprovalToken, Budget, AuditLogEntry.
// No sensitive content (prompts, images, answers, keys, tokens) may ever be logged.

enum M14ActionType { sendToAi, writeDraft, androidScriptStep }

class ActionPreview {
  const ActionPreview({
    required this.actionId,
    required this.actionType,
    required this.targetId,
    required this.modelId,
    required this.maskedKeyRef,
    required this.estimatedCostVnd,
    required this.budgetCeilingVnd,
    required this.payloadFingerprint,
    required this.sendImages,
    required this.itemCount,
    required this.createdAt,
  });

  final String actionId;
  final M14ActionType actionType;
  final String targetId;
  final String modelId;
  final String maskedKeyRef;
  final double estimatedCostVnd;
  final double budgetCeilingVnd;
  final String payloadFingerprint;
  final bool sendImages;
  final int itemCount;
  final DateTime createdAt;

  bool get exceedsBudget => estimatedCostVnd > budgetCeilingVnd;

  String get previewHash =>
      '${actionType.name}|$targetId|$modelId|$maskedKeyRef|'
      '${estimatedCostVnd.toStringAsFixed(2)}|$sendImages|$payloadFingerprint';
}

class ApprovalToken {
  ApprovalToken({
    required this.tokenId,
    required this.previewHash,
    required this.actionType,
    required this.issuedAt,
    this.consumed = false,
    this.revoked = false,
    this.revokeReasonCode,
  });

  final String tokenId;
  final String previewHash;
  final M14ActionType actionType;
  final DateTime issuedAt;
  bool consumed;
  bool revoked;
  String? revokeReasonCode;

  bool get isValid => !consumed && !revoked;
}

class AuditLogEntry {
  const AuditLogEntry({
    required this.timestamp,
    required this.eventCode,
    required this.reasonCode,
  });

  final DateTime timestamp;
  final String eventCode;
  final String reasonCode;
}

class CancellationToken {
  bool _isCancelled = false;

  bool get isCancelled => _isCancelled;

  void cancel() {
    _isCancelled = true;
  }
}
