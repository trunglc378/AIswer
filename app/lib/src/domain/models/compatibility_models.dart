// Compatibility profiles and draft/script models for EX-B and EX-C.

enum CompatibilityMode { manual, officialDraftApi, androidScriptOptIn }

enum DraftWriteStatus {
  pending,
  written,
  verified,
  unverified,
  failed,
  skipped,
  blocked,
}

class AppCompatibilityProfile {
  const AppCompatibilityProfile({
    required this.packageId,
    required this.appName,
    required this.verifiedVersion,
    required this.supportedModes,
    required this.supportsReadBack,
    this.autoSubmitOnSelect = false,
    this.autoSubmitOnEnter = false,
    this.isVerified = true,
    this.verifiedDate = '2026-12-22',
    this.notes = '',
  });

  final String packageId;
  final String appName;
  final String verifiedVersion;
  final List<CompatibilityMode> supportedModes;
  final bool supportsReadBack;
  final bool autoSubmitOnSelect;
  final bool autoSubmitOnEnter;
  final bool isVerified;
  final String verifiedDate;
  final String notes;

  bool supports(CompatibilityMode mode) => supportedModes.contains(mode);
}

class DraftWriteItem {
  const DraftWriteItem({
    required this.questionId,
    required this.targetFieldId,
    required this.currentValue,
    required this.proposedValue,
    required this.questionVersion,
    required this.optionsFingerprint,
    this.selectedForWrite = true,
    this.hasManualOverrideOnTarget = false,
    this.approvedOverwriteManual = false,
    this.status = DraftWriteStatus.pending,
    this.reasonCode,
  });

  final String questionId;
  final String targetFieldId;
  final String currentValue;
  final String proposedValue;
  final int questionVersion;
  final String optionsFingerprint;
  final bool selectedForWrite;
  final bool hasManualOverrideOnTarget;
  final bool approvedOverwriteManual;
  final DraftWriteStatus status;
  final String? reasonCode;

  DraftWriteItem copyWith({
    DraftWriteStatus? status,
    String? reasonCode,
    bool? selectedForWrite,
    bool? approvedOverwriteManual,
  }) {
    return DraftWriteItem(
      questionId: questionId,
      targetFieldId: targetFieldId,
      currentValue: currentValue,
      proposedValue: proposedValue,
      questionVersion: questionVersion,
      optionsFingerprint: optionsFingerprint,
      selectedForWrite: selectedForWrite ?? this.selectedForWrite,
      hasManualOverrideOnTarget: hasManualOverrideOnTarget,
      approvedOverwriteManual:
          approvedOverwriteManual ?? this.approvedOverwriteManual,
      status: status ?? this.status,
      reasonCode: reasonCode ?? this.reasonCode,
    );
  }
}

class ScriptStepRequest {
  const ScriptStepRequest({
    required this.packageId,
    required this.expectedWindowId,
    required this.actualWindowId,
    required this.targetFieldId,
    required this.valueToFill,
    required this.userTriggered,
    this.isPasswordField = false,
    this.isAutoGradeField = false,
    this.promptContainsCommand = false,
  });

  final String packageId;
  final String expectedWindowId;
  final String actualWindowId;
  final String targetFieldId;
  final String valueToFill;
  final bool userTriggered;
  final bool isPasswordField;
  final bool isAutoGradeField;
  final bool promptContainsCommand;
}
