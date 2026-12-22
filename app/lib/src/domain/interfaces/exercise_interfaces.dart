import '../models/compatibility_models.dart';
import '../models/exercise_models.dart';
import '../models/m14_models.dart';

class OcrResult {
  const OcrResult({
    required this.text,
    required this.isSimulated,
    this.errorMessage,
  });

  final String text;
  final bool isSimulated;
  final String? errorMessage;

  bool get isEmpty => text.trim().isEmpty;
}

abstract class OcrEngine {
  String get engineLabel;
  bool get isOfflineRealEngine;
  Future<OcrResult> recognizePage(ExercisePage page);
}

class SolverConfig {
  const SolverConfig({
    required this.targetId,
    required this.modelId,
    required this.maskedKeyRef,
    required this.estimatedCostVnd,
    required this.budgetCeilingVnd,
    required this.sendImages,
    required this.isSimulated,
  });

  final String targetId;
  final String modelId;
  final String maskedKeyRef;
  final double estimatedCostVnd;
  final double budgetCeilingVnd;
  final bool sendImages;
  final bool isSimulated;
}

class SolveBatchResult {
  const SolveBatchResult({
    required this.solutions,
    required this.sentImageCount,
    required this.cancelled,
  });

  final List<ExerciseSolution> solutions;
  final int sentImageCount;
  final bool cancelled;
}

abstract class ExerciseSolver {
  Future<SolveBatchResult> solveQuestions({
    required List<ExerciseQuestion> questions,
    required SolverConfig config,
    required ApprovalToken approval,
    required CancellationToken cancelToken,
  });
}

class DraftWriteResult {
  const DraftWriteResult({
    required this.items,
    required this.submitCallCount,
    required this.enterKeyCount,
    required this.networkErrorOccurred,
  });

  final List<DraftWriteItem> items;
  final int submitCallCount;
  final int enterKeyCount;
  final bool networkErrorOccurred;
}

abstract class DraftWriter {
  Future<DraftWriteResult> writeDraftGroup({
    required AppCompatibilityProfile profile,
    required List<DraftWriteItem> items,
    required ApprovalToken approval,
    required CancellationToken cancelToken,
  });
}

class ScriptStepResult {
  const ScriptStepResult({
    required this.executed,
    required this.fallbackToManual,
    required this.reasonCode,
    required this.submitCallCount,
    required this.enterKeyCount,
  });

  final bool executed;
  final bool fallbackToManual;
  final String reasonCode;
  final int submitCallCount;
  final int enterKeyCount;
}

abstract class AndroidScriptExecutor {
  bool get isEnabledByUser;
  bool get hasExplicitConsent;
  void setConsentAndEnable({required bool consent, required bool enabled});
  void revokeAll();

  Future<ScriptStepResult> executeSingleField({
    required AppCompatibilityProfile profile,
    required ScriptStepRequest request,
    required ApprovalToken approval,
    required CancellationToken cancelToken,
  });
}

abstract class TempFileCleaner {
  Future<int> cleanupSessionFiles();
  List<String> get trackedFiles;
  void trackTempFile(String path);
}
