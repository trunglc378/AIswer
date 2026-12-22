import 'dart:async';

import '../domain/interfaces/exercise_interfaces.dart';
import '../domain/models/compatibility_models.dart';
import '../domain/models/exercise_models.dart';
import '../domain/models/m14_models.dart';

/// Offline demo OCR engine. Explicitly marked as simulated (not real ML Kit OCR).
class OfflineDemoOcrEngine implements OcrEngine {
  OfflineDemoOcrEngine({
    this.simulateErrorOnPageId,
    this.simulateEmptyOnPageId,
  });

  final String? simulateErrorOnPageId;
  final String? simulateEmptyOnPageId;

  @override
  String get engineLabel => 'OCR ngoại tuyến (Mô phỏng EX-A)';

  @override
  bool get isOfflineRealEngine => false;

  @override
  Future<OcrResult> recognizePage(ExercisePage page) async {
    if (simulateErrorOnPageId != null && page.id == simulateErrorOnPageId) {
      return const OcrResult(
        text: '',
        isSimulated: true,
        errorMessage: 'OCR cục bộ không đọc được ảnh trang này.',
      );
    }
    if (simulateEmptyOnPageId != null && page.id == simulateEmptyOnPageId) {
      return const OcrResult(text: '', isSimulated: true);
    }
    return OcrResult(text: page.rawText, isSimulated: true);
  }
}

/// Parses ordered pages, removes duplicate pages, merges split questions across pages,
/// and classifies all 5 question types + missing image warnings (EX-01, EX-02).
class ExercisePageParser {
  static List<ExercisePage> deduplicateAndSort(List<ExercisePage> pages) {
    final sorted = [...pages]..sort((a, b) => a.order.compareTo(b.order));
    final seenHashes = <String>{};
    final result = <ExercisePage>[];
    for (final page in sorted) {
      if (seenHashes.contains(page.contentHash)) {
        result.add(page.copyWith(isDuplicate: true));
      } else {
        seenHashes.add(page.contentHash);
        result.add(page.copyWith(isDuplicate: false));
      }
    }
    return result;
  }

  static List<ExerciseQuestion> parseQuestions(List<ExercisePage> pages) {
    final activePages = deduplicateAndSort(pages)
        .where((p) => !p.isDuplicate && p.rawText.trim().isNotEmpty)
        .toList();

    final mergedLines = <({String line, String pageId})>[];
    for (final page in activePages) {
      for (final rawLine in page.rawText.split('\n')) {
        final trimmed = rawLine.trim();
        if (trimmed.isNotEmpty) {
          mergedLines.add((line: trimmed, pageId: page.id));
        }
      }
    }

    final questions = <ExerciseQuestion>[];
    String? currentId;
    final currentPageIds = <String>{};
    final promptBuffer = StringBuffer();
    final options = <QuestionOption>[];
    var currentType = QuestionType.essay;
    var hasImage = false;
    var missingImage = false;

    void flushCurrent() {
      if (currentId == null) return;
      final promptText = promptBuffer.toString().trim();
      if (promptText.isEmpty) return;
      questions.add(
        ExerciseQuestion(
          id: currentId,
          sourcePageIds: currentPageIds.toList(),
          type: currentType,
          prompt: promptText,
          options: List.unmodifiable(options),
          hasImage: hasImage,
          missingImage: missingImage,
          selectedForFill: !missingImage,
          status: missingImage
              ? QuestionWorkflowStatus.needsReview
              : QuestionWorkflowStatus.unsolved,
        ),
      );
    }

    final questionHeader = RegExp(r'^Câu\s+(\d+)\s*[:.]\s*(.*)$');
    final optionPattern = RegExp(r'^([A-D])\.\s*(.+)$');

    for (final entry in mergedLines) {
      final line = entry.line;
      final headerMatch = questionHeader.firstMatch(line);
      if (headerMatch != null) {
        flushCurrent();
        currentId = 'Q${headerMatch.group(1)}';
        currentPageIds
          ..clear()
          ..add(entry.pageId);
        promptBuffer.clear();
        options.clear();
        final body = headerMatch.group(2) ?? '';
        promptBuffer.write(body);
        currentType = _inferTypeFromPrompt(body);
        hasImage = body.contains('[HÌNH') || body.contains('[BIỂU ĐỒ');
        missingImage = body.contains('[THIẾU HÌNH]');
        continue;
      }

      if (currentId == null) continue;
      currentPageIds.add(entry.pageId);

      final optMatch = optionPattern.firstMatch(line);
      if (optMatch != null) {
        final label = optMatch.group(1)!;
        final text = optMatch.group(2)!.trim();
        options.add(
          QuestionOption(
            optionId: '${currentId}_opt_$label',
            label: label,
            text: text,
          ),
        );
        if (currentType == QuestionType.essay) {
          currentType = QuestionType.singleChoice;
        }
      } else {
        // Continuation line (including split question across pages)
        if (line.contains('[THIẾU HÌNH]')) {
          missingImage = true;
          hasImage = true;
        }
        promptBuffer.write(' $line');
      }
    }

    flushCurrent();
    return questions;
  }

  static QuestionType _inferTypeFromPrompt(String prompt) {
    final lower = prompt.toLowerCase();
    if (lower.contains('(chọn nhiều)')) return QuestionType.multipleChoice;
    if (lower.contains('(đúng/sai)')) return QuestionType.trueFalse;
    if (lower.contains('___') || lower.contains('(điền khuyết)')) {
      return QuestionType.fillInBlank;
    }
    if (lower.contains('(tự luận)')) return QuestionType.essay;
    return QuestionType.essay;
  }
}

/// In-memory fake solver for EX-A and offline testing of EX-B/EX-C.
/// Only solves known sample questions; never fabricates answers for unknown items.
class InMemoryFakeExerciseSolver implements ExerciseSolver {
  InMemoryFakeExerciseSolver({
    this.failQuestionIds = const {},
    this.artificialDelay = Duration.zero,
  });

  final Set<String> failQuestionIds;
  final Duration artificialDelay;

  int callCount = 0;
  final List<List<String>> recordedQuestionIdBatches = [];
  int totalImagesReceived = 0;

  static const Map<
    String,
    ({String answer, String explanation, List<String> optionTexts})
  >
  _sampleKnowledgeBase = {
    'Q1': (
      answer: 'Hà Nội',
      explanation: '[Mô phỏng EX-A] Thủ đô của nước CHXHCN Việt Nam là Hà Nội.',
      optionTexts: ['Hà Nội'],
    ),
    'Q2': (
      answer: '2; 3; 5',
      explanation:
          '[Mô phỏng EX-A] Các số nguyên tố trong danh sách là 2, 3 và 5.',
      optionTexts: ['2', '3', '5'],
    ),
    'Q3': (
      answer: 'Đúng',
      explanation:
          '[Mô phỏng EX-A] Nước tinh khiết sôi ở 100°C tại áp suất 1 atm.',
      optionTexts: ['Đúng'],
    ),
    'Q4': (
      answer: 'quang hợp',
      explanation: '[Mô phỏng EX-A] Cây xanh tổng hợp chất hữu cơ nhờ quá trình quang hợp.',
      optionTexts: [],
    ),
    'Q5': (
      answer: 'Bảo vệ môi trường giúp duy trì hệ sinh thái bền vững và sức khỏe cộng đồng.',
      explanation: '[Mô phỏng EX-A] Câu tự luận mẫu gồm 2 ý chính: hệ sinh thái và sức khỏe.',
      optionTexts: [],
    ),
  };

  @override
  Future<SolveBatchResult> solveQuestions({
    required List<ExerciseQuestion> questions,
    required SolverConfig config,
    required ApprovalToken approval,
    required CancellationToken cancelToken,
  }) async {
    callCount++;
    recordedQuestionIdBatches.add(questions.map((q) => q.id).toList());
    final sentImages = config.sendImages
        ? questions.where((q) => q.hasImage).length
        : 0;
    totalImagesReceived += sentImages;

    if (artificialDelay > Duration.zero) {
      await Future<void>.delayed(artificialDelay);
    }

    if (cancelToken.isCancelled) {
      return SolveBatchResult(
        solutions: const [],
        sentImageCount: sentImages,
        cancelled: true,
      );
    }

    final solutions = <ExerciseSolution>[];
    for (final q in questions) {
      if (cancelToken.isCancelled) {
        return SolveBatchResult(
          solutions: solutions,
          sentImageCount: sentImages,
          cancelled: true,
        );
      }

      if (q.missingImage) {
        solutions.add(
          ExerciseSolution(
            questionId: q.id,
            questionVersion: q.version,
            answerText: '',
            explanation: 'Câu hỏi thiếu hình ảnh/biểu đồ. Vui lòng bổ sung trước khi giải.',
            isSimulated: true,
            needsUserFix: true,
          ),
        );
        continue;
      }

      if (failQuestionIds.contains(q.id)) {
        solutions.add(
          ExerciseSolution(
            questionId: q.id,
            questionVersion: q.version,
            answerText: '',
            explanation: '',
            isSimulated: true,
            errorMessage:
                'Lỗi tạm thời khi giải câu ${q.id}. Hãy thử lại riêng câu này.',
          ),
        );
        continue;
      }

      final sample = _sampleKnowledgeBase[q.id];
      if (sample == null) {
        solutions.add(
          ExerciseSolution(
            questionId: q.id,
            questionVersion: q.version,
            answerText: '',
            explanation: '[Mô phỏng EX-A] Không có lời giải mẫu cho câu ngoài bộ đề chuẩn. Không tự bịa đáp án.',
            isSimulated: true,
            needsUserFix: true,
          ),
        );
        continue;
      }

      // Match options by content text, never by A/B/C/D index alone (EX-04).
      final matchedOptionIds = <String>[];
      for (final opt in q.options) {
        if (sample.optionTexts.contains(opt.text.trim())) {
          matchedOptionIds.add(opt.optionId);
        }
      }

      solutions.add(
        ExerciseSolution(
          questionId: q.id,
          questionVersion: q.version,
          answerText: sample.answer,
          explanation: sample.explanation,
          selectedOptionIds: matchedOptionIds,
          isSimulated: true,
        ),
      );
    }

    return SolveBatchResult(
      solutions: solutions,
      sentImageCount: sentImages,
      cancelled: false,
    );
  }
}

/// Fake official draft API writer for EX-B / EX-C testing.
/// Never submits, never sends Enter, preserves manual edits unless explicitly approved.
class FakeOfficialDraftApiWriter implements DraftWriter {
  FakeOfficialDraftApiWriter({
    this.failQuestionIds = const {},
    this.simulateNetworkDrop = false,
  });

  final Set<String> failQuestionIds;
  final bool simulateNetworkDrop;
  int writeCallCount = 0;

  @override
  Future<DraftWriteResult> writeDraftGroup({
    required AppCompatibilityProfile profile,
    required List<DraftWriteItem> items,
    required ApprovalToken approval,
    required CancellationToken cancelToken,
  }) async {
    writeCallCount++;
    if (!profile.supports(CompatibilityMode.officialDraftApi)) {
      return DraftWriteResult(
        items: items
            .map(
              (e) => e.copyWith(
                status: DraftWriteStatus.blocked,
                reasonCode: 'PROFILE_MANUAL_ONLY',
              ),
            )
            .toList(),
        submitCallCount: 0,
        enterKeyCount: 0,
        networkErrorOccurred: false,
      );
    }

    if (simulateNetworkDrop) {
      return DraftWriteResult(
        items: items
            .map(
              (e) => e.copyWith(
                status: DraftWriteStatus.unverified,
                reasonCode: 'NETWORK_UNCERTAIN_DO_NOT_RETRY',
              ),
            )
            .toList(),
        submitCallCount: 0,
        enterKeyCount: 0,
        networkErrorOccurred: true,
      );
    }

    final results = <DraftWriteItem>[];
    for (final item in items) {
      if (cancelToken.isCancelled) {
        results.add(
          item.copyWith(
            status: DraftWriteStatus.skipped,
            reasonCode: 'CANCELLED',
          ),
        );
        continue;
      }
      if (!item.selectedForWrite) {
        results.add(
          item.copyWith(
            status: DraftWriteStatus.skipped,
            reasonCode: 'USER_UNSELECTED',
          ),
        );
        continue;
      }
      if (item.hasManualOverrideOnTarget && !item.approvedOverwriteManual) {
        results.add(
          item.copyWith(
            status: DraftWriteStatus.blocked,
            reasonCode: 'PRESERVE_MANUAL_EDIT',
          ),
        );
        continue;
      }
      if (failQuestionIds.contains(item.questionId)) {
        results.add(
          item.copyWith(
            status: DraftWriteStatus.failed,
            reasonCode: 'API_FIELD_ERROR',
          ),
        );
        continue;
      }
      results.add(
        item.copyWith(
          status: profile.supportsReadBack
              ? DraftWriteStatus.verified
              : DraftWriteStatus.unverified,
          reasonCode: profile.supportsReadBack
              ? 'READBACK_MATCHED'
              : 'WRITTEN_UNVERIFIED',
        ),
      );
    }

    return DraftWriteResult(
      items: results,
      submitCallCount: 0,
      enterKeyCount: 0,
      networkErrorOccurred: false,
    );
  }
}

/// EX-C: Safe Android Script Executor (opt-in, default OFF, single field per user trigger).
class SafeAndroidScriptExecutor implements AndroidScriptExecutor {
  bool _enabled = false;
  bool _consent = false;

  @override
  bool get isEnabledByUser => _enabled;

  @override
  bool get hasExplicitConsent => _consent;

  @override
  void setConsentAndEnable({required bool consent, required bool enabled}) {
    _consent = consent;
    _enabled = consent && enabled;
  }

  @override
  void revokeAll() {
    _enabled = false;
  }

  @override
  Future<ScriptStepResult> executeSingleField({
    required AppCompatibilityProfile profile,
    required ScriptStepRequest request,
    required ApprovalToken approval,
    required CancellationToken cancelToken,
  }) async {
    if (!_enabled || !_consent) {
      return const ScriptStepResult(
        executed: false,
        fallbackToManual: true,
        reasonCode: 'SCRIPT_DISABLED_OR_NO_CONSENT',
        submitCallCount: 0,
        enterKeyCount: 0,
      );
    }
    if (!request.userTriggered) {
      return const ScriptStepResult(
        executed: false,
        fallbackToManual: true,
        reasonCode: 'AI_AUTONOMOUS_EXECUTION_BLOCKED',
        submitCallCount: 0,
        enterKeyCount: 0,
      );
    }
    if (cancelToken.isCancelled) {
      return const ScriptStepResult(
        executed: false,
        fallbackToManual: true,
        reasonCode: 'CANCELLED',
        submitCallCount: 0,
        enterKeyCount: 0,
      );
    }
    if (!profile.isVerified ||
        !profile.supports(CompatibilityMode.androidScriptOptIn) ||
        profile.autoSubmitOnSelect ||
        profile.autoSubmitOnEnter) {
      return const ScriptStepResult(
        executed: false,
        fallbackToManual: true,
        reasonCode: 'PROFILE_UNVERIFIED_OR_AUTO_SUBMIT_RISK',
        submitCallCount: 0,
        enterKeyCount: 0,
      );
    }
    if (request.expectedWindowId != request.actualWindowId) {
      return const ScriptStepResult(
        executed: false,
        fallbackToManual: true,
        reasonCode: 'WINDOW_CHANGED',
        submitCallCount: 0,
        enterKeyCount: 0,
      );
    }
    if (request.isPasswordField ||
        request.isAutoGradeField ||
        request.promptContainsCommand) {
      return const ScriptStepResult(
        executed: false,
        fallbackToManual: true,
        reasonCode: 'UNSAFE_FIELD_OR_COMMAND_INJECTION',
        submitCallCount: 0,
        enterKeyCount: 0,
      );
    }

    return const ScriptStepResult(
      executed: true,
      fallbackToManual: false,
      reasonCode: 'FILLED_SINGLE_FIELD_NO_ENTER',
      submitCallCount: 0,
      enterKeyCount: 0,
    );
  }
}

class InMemoryTempFileCleaner implements TempFileCleaner {
  final List<String> _files = [];

  @override
  List<String> get trackedFiles => List.unmodifiable(_files);

  @override
  void trackTempFile(String path) {
    if (!_files.contains(path)) {
      _files.add(path);
    }
  }

  @override
  Future<int> cleanupSessionFiles() async {
    final count = _files.length;
    _files.clear();
    return count;
  }
}
