import 'package:flutter/foundation.dart';

import '../data/in_memory_services.dart';
import '../data/sample_data.dart';
import '../domain/interfaces/exercise_interfaces.dart';
import '../domain/models/compatibility_models.dart';
import '../domain/models/exercise_models.dart';
import '../domain/models/m14_models.dart';
import 'm14_gatekeeper.dart';

enum ExerciseFlowStep {
  addPages,
  reviewQuestions,
  approveAndSolve,
  reviewSolutionsAndFill,
  handover,
}

class ExerciseController extends ChangeNotifier {
  ExerciseController({
    required OcrEngine ocrEngine,
    required ExerciseSolver solver,
    required DraftWriter draftWriter,
    required AndroidScriptExecutor scriptExecutor,
    required TempFileCleaner tempFileCleaner,
    M14Gatekeeper? gatekeeper,
  }) : _ocrEngine = ocrEngine,
       _solver = solver,
       _draftWriter = draftWriter,
       _scriptExecutor = scriptExecutor,
       _tempFileCleaner = tempFileCleaner,
       _gatekeeper = gatekeeper ?? M14Gatekeeper(),
       _profiles = SampleExerciseData.sampleAppProfiles() {
    _selectedProfile = _profiles.first;
  }

  final OcrEngine _ocrEngine;
  final ExerciseSolver _solver;
  final DraftWriter _draftWriter;
  final AndroidScriptExecutor _scriptExecutor;
  final TempFileCleaner _tempFileCleaner;
  final M14Gatekeeper _gatekeeper;
  final List<AppCompatibilityProfile> _profiles;

  ExerciseFlowStep _step = ExerciseFlowStep.addPages;
  List<ExercisePage> _pages = [];
  List<ExerciseQuestion> _questions = [];
  final Map<String, ExerciseSolution> _solutions = {};
  List<DraftWriteItem> _lastDraftResults = [];
  late AppCompatibilityProfile _selectedProfile;

  SolverConfig _solverConfig = const SolverConfig(
    targetId: 'in_memory_fake_ex_a',
    modelId: 'fake-model-vi-v1 (Mô phỏng)',
    maskedKeyRef: 'NONE-OFFLINE',
    estimatedCostVnd: 0,
    budgetCeilingVnd: 5000,
    sendImages: false,
    isSimulated: true,
  );

  ActionPreview? _pendingSolvePreview;
  ApprovalToken? _activeSolveToken;
  CancellationToken? _activeCancelToken;

  bool _isProcessing = false;
  bool _handedOver = false;
  String? _statusMessage;
  int _totalSubmitCalls = 0;
  int _totalEnterKeys = 0;

  // Getters
  ExerciseFlowStep get step => _step;
  List<ExercisePage> get pages => List.unmodifiable(_pages);
  List<ExerciseQuestion> get questions => List.unmodifiable(_questions);
  Map<String, ExerciseSolution> get solutions => Map.unmodifiable(_solutions);
  List<DraftWriteItem> get lastDraftResults =>
      List.unmodifiable(_lastDraftResults);
  List<AppCompatibilityProfile> get profiles => List.unmodifiable(_profiles);
  AppCompatibilityProfile get selectedProfile => _selectedProfile;
  SolverConfig get solverConfig => _solverConfig;
  ActionPreview? get pendingSolvePreview => _pendingSolvePreview;
  ApprovalToken? get activeSolveToken => _activeSolveToken;
  bool get isProcessing => _isProcessing;
  bool get handedOver => _handedOver;
  String? get statusMessage => _statusMessage;
  OcrEngine get ocrEngine => _ocrEngine;
  M14Gatekeeper get gatekeeper => _gatekeeper;
  AndroidScriptExecutor get scriptExecutor => _scriptExecutor;
  TempFileCleaner get tempFileCleaner => _tempFileCleaner;
  int get totalSubmitCalls => _totalSubmitCalls;
  int get totalEnterKeys => _totalEnterKeys;

  int get activePageCount => _pages.where((p) => !p.isDuplicate).length;

  void goToStep(ExerciseFlowStep next) {
    _step = next;
    notifyListeners();
  }

  /// Step 1: Load sample multi-page set or manual text.
  void loadSamplePages() {
    final sample = SampleExerciseData.sampleMultiPageSet();
    for (final p in sample) {
      if (p.imagePath != null) {
        _tempFileCleaner.trackTempFile(p.imagePath!);
      }
    }
    _pages = ExercisePageParser.deduplicateAndSort(sample);
    _statusMessage =
        'Đã nạp ${_pages.length} trang mẫu (có phát hiện trang trùng).';
    notifyListeners();
  }

  void addManualPage(String text) {
    if (text.trim().isEmpty) {
      _statusMessage = 'Nội dung nhập tay đang trống.';
      notifyListeners();
      return;
    }
    final nextOrder = _pages.length + 1;
    final page = ExercisePage(
      id: 'manual_$nextOrder',
      order: nextOrder,
      rawText: text.trim(),
      contentHash: 'manual_${text.trim().hashCode}',
      ocrStatus: OcrStatus.done,
    );
    _pages = ExercisePageParser.deduplicateAndSort([..._pages, page]);
    _invalidateApprovals('PAGE_ADDED');
    notifyListeners();
  }

  void addImagePage(String imagePath) {
    if (imagePath.trim().isEmpty) return;
    final nextOrder = _pages.length + 1;
    _tempFileCleaner.trackTempFile(imagePath);
    final page = ExercisePage(
      id: 'img_$nextOrder',
      order: nextOrder,
      imagePath: imagePath,
      rawText: '[Ảnh trang $nextOrder — nhấn Chạy OCR để nhận dạng chữ]',
      contentHash: 'img_${imagePath.hashCode}_$nextOrder',
      ocrStatus: OcrStatus.pending,
    );
    _pages = ExercisePageParser.deduplicateAndSort([..._pages, page]);
    _statusMessage = 'Đã thêm ảnh trang $nextOrder. Nhấn "Chạy OCR cục bộ & Phân loại câu" để trích xuất đề.';
    _invalidateApprovals('PAGE_ADDED');
    notifyListeners();
  }

  void removeDuplicatePages() {
    _pages = _pages.where((p) => !p.isDuplicate).toList();
    _statusMessage = 'Đã xóa các trang trùng lặp.';
    notifyListeners();
  }

  void movePageUp(int index) {
    if (index <= 0 || index >= _pages.length) return;
    final list = [..._pages];
    final item = list.removeAt(index);
    list.insert(index - 1, item);
    _pages = [
      for (var i = 0; i < list.length; i++) list[i].copyWith(order: i + 1),
    ];
    _invalidateApprovals('PAGE_REORDERED');
    notifyListeners();
  }

  /// Step 1 -> 2: Run offline OCR on all non-duplicate pages and parse questions.
  Future<void> runOfflineOcrAndParse() async {
    if (_pages.isEmpty) {
      _statusMessage = 'Chưa có trang nào để nhận dạng.';
      notifyListeners();
      return;
    }
    _isProcessing = true;
    _statusMessage = 'Đang chạy ${_ocrEngine.engineLabel}...';
    notifyListeners();

    final updated = <ExercisePage>[];
    for (final page in _pages) {
      if (page.isDuplicate) {
        updated.add(page);
        continue;
      }
      final res = await _ocrEngine.recognizePage(page);
      if (res.errorMessage != null) {
        updated.add(
          page.copyWith(
            ocrStatus: OcrStatus.error,
            errorMessage: res.errorMessage,
          ),
        );
      } else if (res.isEmpty) {
        updated.add(
          page.copyWith(
            rawText: '',
            ocrStatus: OcrStatus.empty,
            errorMessage: 'OCR trả về nội dung rỗng.',
          ),
        );
      } else {
        updated.add(
          page.copyWith(rawText: res.text, ocrStatus: OcrStatus.done),
        );
      }
    }

    _pages = updated;
    _questions = ExercisePageParser.parseQuestions(_pages);
    _solutions.clear();
    _invalidateApprovals('OCR_PARSED');
    _isProcessing = false;
    _step = ExerciseFlowStep.reviewQuestions;
    _statusMessage = 'Đã nhập ${_questions.length} câu hỏi.';
    notifyListeners();
  }

  /// Step 2: Edit a question prompt -> bumps version, invalidates related solution & M14 approval (EX-04).
  void editQuestionPrompt(String questionId, String newPrompt) {
    _questions = _questions.map((q) {
      if (q.id != questionId) return q;
      final missingImg = newPrompt.contains('[THIẾU HÌNH]');
      return q.copyWith(
        prompt: newPrompt,
        missingImage: missingImg,
        version: q.version + 1,
        status: missingImg
            ? QuestionWorkflowStatus.needsReview
            : QuestionWorkflowStatus.unsolved,
        selectedForFill: !missingImg,
      );
    }).toList();
    _solutions.remove(questionId);
    _invalidateApprovals('QUESTION_EDITED');
    notifyListeners();
  }

  /// EX-04: Reordering options invalidates previous approval & solution.
  void reorderQuestionOptions(
    String questionId,
    List<QuestionOption> newOrder,
  ) {
    _questions = _questions.map((q) {
      if (q.id != questionId) return q;
      return q.copyWith(
        options: newOrder,
        version: q.version + 1,
        status: QuestionWorkflowStatus.unsolved,
      );
    }).toList();
    _solutions.remove(questionId);
    _invalidateApprovals('OPTIONS_REORDERED');
    notifyListeners();
  }

  /// Change solver model/config -> invalidates previous M14 approval.
  void updateSolverConfig(SolverConfig nextConfig) {
    _solverConfig = nextConfig;
    _invalidateApprovals('SOLVER_CONFIG_CHANGED');
    notifyListeners();
  }

  void selectAppProfile(AppCompatibilityProfile profile) {
    _selectedProfile = profile;
    _lastDraftResults = [];
    _invalidateApprovals('TARGET_APP_CHANGED');
    notifyListeners();
  }

  /// Step 3: Prepare M14 ActionPreview before solving.
  ActionPreview buildSolvePreview({List<String>? subsetQuestionIds}) {
    final targetQuestions = subsetQuestionIds == null
        ? _questions
        : _questions.where((q) => subsetQuestionIds.contains(q.id)).toList();

    final fingerprint = targetQuestions
        .map((q) => '${q.id}@v${q.version}:${q.optionsFingerprint}')
        .join(';');

    final preview = ActionPreview(
      actionId: 'solve_${DateTime.now().microsecondsSinceEpoch}',
      actionType: M14ActionType.sendToAi,
      targetId: _solverConfig.targetId,
      modelId: _solverConfig.modelId,
      maskedKeyRef: _solverConfig.maskedKeyRef,
      estimatedCostVnd: _solverConfig.estimatedCostVnd,
      budgetCeilingVnd: _solverConfig.budgetCeilingVnd,
      payloadFingerprint: fingerprint,
      sendImages: _solverConfig.sendImages,
      itemCount: targetQuestions.length,
      createdAt: DateTime.now(),
    );
    _pendingSolvePreview = preview;
    notifyListeners();
    return preview;
  }

  /// Step 3: Approve via M14 and solve all (or failed subset).
  Future<bool> approveAndSolve({
    required bool userConfirmed,
    List<String>? onlyQuestionIds,
  }) async {
    if (_isProcessing) {
      _statusMessage = 'Đang xử lý, đã chặn nhấn đôi.';
      notifyListeners();
      return false;
    }

    final preview = buildSolvePreview(subsetQuestionIds: onlyQuestionIds);
    final combinedPrompt = _questions.map((q) => q.prompt).join('\n');

    final decision = _gatekeeper.requestApproval(
      preview: preview,
      userConfirmed: userConfirmed,
      rawPromptForPolicyCheck: combinedPrompt,
    );
    if (!decision.allowed || decision.token == null) {
      _statusMessage = 'M14 từ chối: ${decision.reasonCode}';
      notifyListeners();
      return false;
    }

    _activeSolveToken = decision.token;
    return _executeSolveWithToken(
      preview: preview,
      token: decision.token!,
      onlyQuestionIds: onlyQuestionIds,
    );
  }

  Future<bool> _executeSolveWithToken({
    required ActionPreview preview,
    required ApprovalToken token,
    List<String>? onlyQuestionIds,
  }) async {
    final consume = _gatekeeper.consumeOnce(
      token: token,
      currentPreview: preview,
    );
    if (!consume.allowed) {
      _statusMessage = 'M14 chặn thực thi: ${consume.reasonCode}';
      notifyListeners();
      return false;
    }

    final cancelToken = CancellationToken();
    _activeCancelToken = cancelToken;
    _isProcessing = true;
    _statusMessage = 'Đang giải bài tập...';
    notifyListeners();

    final targetQuestions = onlyQuestionIds == null
        ? _questions
        : _questions.where((q) => onlyQuestionIds.contains(q.id)).toList();

    final result = await _solver.solveQuestions(
      questions: targetQuestions,
      config: _solverConfig,
      approval: token,
      cancelToken: cancelToken,
    );

    _gatekeeper.markActionFinished(preview.actionId);

    // EX-08: Discard late responses if cancelled while waiting.
    if (cancelToken.isCancelled || result.cancelled) {
      _isProcessing = false;
      _statusMessage = 'Đã hủy. Bỏ qua kết quả đến muộn.';
      notifyListeners();
      return false;
    }

    for (final sol in result.solutions) {
      _solutions[sol.questionId] = sol;
    }

    _questions = _questions.map((q) {
      final sol = _solutions[q.id];
      if (sol == null) return q;
      if (sol.errorMessage != null) {
        return q.copyWith(
          status: QuestionWorkflowStatus.error,
          selectedForFill: false,
        );
      }
      if (sol.needsUserFix || sol.hasConflict) {
        return q.copyWith(
          status: QuestionWorkflowStatus.needsReview,
          selectedForFill: false,
        );
      }
      return q.copyWith(
        status: QuestionWorkflowStatus.solved,
        selectedForFill: true,
      );
    }).toList();

    _isProcessing = false;
    _step = ExerciseFlowStep.reviewSolutionsAndFill;
    _statusMessage = 'Hoàn tất giải ${result.solutions.length} câu.';
    notifyListeners();
    return true;
  }

  /// Cancel in-flight operation and revoke unused tokens (EX-08).
  void cancelCurrentOperation() {
    _activeCancelToken?.cancel();
    _gatekeeper.revokeAll('USER_CANCELLED');
    _activeSolveToken = null;
    _pendingSolvePreview = null;
    _isProcessing = false;
    _statusMessage = 'Đã hủy thao tác hiện tại.';
    notifyListeners();
  }

  /// EX-03: Retry only failed questions while preserving solved ones.
  Future<bool> retryFailedQuestions() async {
    final failedIds = _questions
        .where((q) => q.status == QuestionWorkflowStatus.error)
        .map((q) => q.id)
        .toList();
    if (failedIds.isEmpty) return false;
    return approveAndSolve(userConfirmed: true, onlyQuestionIds: failedIds);
  }

  /// Step 4: Edit answer or toggle selection for fill.
  void editUserAnswer(String questionId, String newAnswer) {
    _questions = _questions.map((q) {
      if (q.id != questionId) return q;
      return q.copyWith(
        userEditedAnswer: newAnswer,
        status: QuestionWorkflowStatus.approved,
      );
    }).toList();
    notifyListeners();
  }

  void toggleSelectForFill(String questionId, bool selected) {
    _questions = _questions.map((q) {
      if (q.id != questionId) return q;
      return q.copyWith(selectedForFill: selected);
    }).toList();
    notifyListeners();
  }

  /// Step 4 (EX-B): Write approved draft group via official Draft API.
  Future<DraftWriteResult?> writeApprovedDraftGroup({
    required bool userConfirmed,
    Set<String> manualOverrideQuestionIds = const {},
    Set<String> approvedOverwriteIds = const {},
  }) async {
    final items = _questions.map((q) {
      final sol = _solutions[q.id];
      final proposed = q.userEditedAnswer ?? sol?.answerText ?? '';
      return DraftWriteItem(
        questionId: q.id,
        targetFieldId: '${_selectedProfile.packageId}:${q.id}',
        currentValue: manualOverrideQuestionIds.contains(q.id)
            ? 'Sửa tay trên app đích'
            : '',
        proposedValue: proposed,
        questionVersion: q.version,
        optionsFingerprint: q.optionsFingerprint,
        selectedForWrite: q.selectedForFill && proposed.isNotEmpty,
        hasManualOverrideOnTarget: manualOverrideQuestionIds.contains(q.id),
        approvedOverwriteManual: approvedOverwriteIds.contains(q.id),
      );
    }).toList();

    final preview = ActionPreview(
      actionId: 'draft_${DateTime.now().microsecondsSinceEpoch}',
      actionType: M14ActionType.writeDraft,
      targetId: _selectedProfile.packageId,
      modelId: 'NONE',
      maskedKeyRef: 'DRAFT_API',
      estimatedCostVnd: 0,
      budgetCeilingVnd: 0,
      payloadFingerprint: items
          .map(
            (e) => '${e.questionId}@v${e.questionVersion}:${e.proposedValue}',
          )
          .join(';'),
      sendImages: false,
      itemCount: items.where((e) => e.selectedForWrite).length,
      createdAt: DateTime.now(),
    );

    final approval = _gatekeeper.requestApproval(
      preview: preview,
      userConfirmed: userConfirmed,
    );
    if (!approval.allowed || approval.token == null) {
      _statusMessage = 'M14 từ chối ghi nháp: ${approval.reasonCode}';
      notifyListeners();
      return null;
    }

    final consume = _gatekeeper.consumeOnce(
      token: approval.token!,
      currentPreview: preview,
    );
    if (!consume.allowed) {
      _statusMessage = 'M14 chặn ghi nháp: ${consume.reasonCode}';
      notifyListeners();
      return null;
    }

    final cancelToken = CancellationToken();
    _activeCancelToken = cancelToken;

    final result = await _draftWriter.writeDraftGroup(
      profile: _selectedProfile,
      items: items,
      approval: approval.token!,
      cancelToken: cancelToken,
    );
    _gatekeeper.markActionFinished(preview.actionId);

    _totalSubmitCalls += result.submitCallCount;
    _totalEnterKeys += result.enterKeyCount;
    _lastDraftResults = result.items;

    _questions = _questions.map((q) {
      final matched = result.items
          .where((r) => r.questionId == q.id)
          .firstOrNull;
      if (matched == null) return q;
      if (matched.status == DraftWriteStatus.verified ||
          matched.status == DraftWriteStatus.written) {
        return q.copyWith(status: QuestionWorkflowStatus.filled);
      }
      return q;
    }).toList();

    _statusMessage = result.networkErrorOccurred
        ? 'Mất mạng khi ghi nháp. Không tự gửi lại.'
        : 'Đã xử lý ghi nháp cho ${_selectedProfile.appName}.';
    notifyListeners();
    return result;
  }

  /// Step 4 (EX-C): Opt-in single-field Android script execution.
  Future<ScriptStepResult> executeSingleScriptField(
    ScriptStepRequest request,
  ) async {
    final preview = ActionPreview(
      actionId: 'script_${DateTime.now().microsecondsSinceEpoch}',
      actionType: M14ActionType.androidScriptStep,
      targetId: '${request.packageId}/${request.targetFieldId}',
      modelId: 'NONE',
      maskedKeyRef: 'LOCAL_SCRIPT',
      estimatedCostVnd: 0,
      budgetCeilingVnd: 0,
      payloadFingerprint: '${request.targetFieldId}:${request.valueToFill}',
      sendImages: false,
      itemCount: 1,
      createdAt: DateTime.now(),
    );

    final approval = _gatekeeper.requestApproval(
      preview: preview,
      userConfirmed: request.userTriggered,
      rawPromptForPolicyCheck: request.promptContainsCommand
          ? 'auto_submit'
          : null,
    );
    if (!approval.allowed || approval.token == null) {
      return ScriptStepResult(
        executed: false,
        fallbackToManual: true,
        reasonCode: approval.reasonCode,
        submitCallCount: 0,
        enterKeyCount: 0,
      );
    }

    final consume = _gatekeeper.consumeOnce(
      token: approval.token!,
      currentPreview: preview,
    );
    if (!consume.allowed) {
      return ScriptStepResult(
        executed: false,
        fallbackToManual: true,
        reasonCode: consume.reasonCode,
        submitCallCount: 0,
        enterKeyCount: 0,
      );
    }

    final result = await _scriptExecutor.executeSingleField(
      profile: _selectedProfile,
      request: request,
      approval: approval.token!,
      cancelToken: CancellationToken(),
    );
    _gatekeeper.markActionFinished(preview.actionId);

    _totalSubmitCalls += result.submitCallCount;
    _totalEnterKeys += result.enterKeyCount;
    notifyListeners();
    return result;
  }

  /// Step 5: Handover to user (revoke permissions, clean temp files, never submit).
  Future<int> finishAndHandover() async {
    _gatekeeper.revokeAll('HANDOVER_TO_USER');
    _scriptExecutor.revokeAll();
    _activeSolveToken = null;
    _pendingSolvePreview = null;
    final cleanedCount = await _tempFileCleaner.cleanupSessionFiles();
    _handedOver = true;
    _step = ExerciseFlowStep.handover;
    _statusMessage =
        'Đã bàn giao để bạn tự kiểm tra và tự nộp trong ứng dụng gốc. Đã dọn $cleanedCount tệp tạm.';
    notifyListeners();
    return cleanedCount;
  }

  /// Simulate app restart: clears all prior approvals (EX-08).
  void simulateAppRestart() {
    _gatekeeper.revokeAll('APP_RESTARTED');
    _scriptExecutor.revokeAll();
    _activeSolveToken = null;
    _pendingSolvePreview = null;
    notifyListeners();
  }

  void _invalidateApprovals(String reasonCode) {
    _gatekeeper.revokeAll(reasonCode);
    _activeSolveToken = null;
    _pendingSolvePreview = null;
  }
}
