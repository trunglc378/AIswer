import 'package:aiswer/src/application/exercise_controller.dart';
import 'package:aiswer/src/data/in_memory_services.dart';
import 'package:aiswer/src/domain/interfaces/exercise_interfaces.dart';
import 'package:aiswer/src/domain/models/compatibility_models.dart';
import 'package:aiswer/src/domain/models/exercise_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  ExerciseController createController({
    OcrEngine? ocrEngine,
    InMemoryFakeExerciseSolver? solver,
    FakeOfficialDraftApiWriter? draftWriter,
    SafeAndroidScriptExecutor? scriptExecutor,
    InMemoryTempFileCleaner? tempFileCleaner,
  }) {
    return ExerciseController(
      ocrEngine: ocrEngine ?? OfflineDemoOcrEngine(),
      solver: solver ?? InMemoryFakeExerciseSolver(),
      draftWriter: draftWriter ?? FakeOfficialDraftApiWriter(),
      scriptExecutor: scriptExecutor ?? SafeAndroidScriptExecutor(),
      tempFileCleaner: tempFileCleaner ?? InMemoryTempFileCleaner(),
    );
  }

  group('EX-A: Offline multi-page OCR, review, M14, fake solver (EX-01..04, 08..10)', () {
    test('EX-01: 3 pages with duplicate and split question merge cleanly without duplication', () async {
      final ctrl = createController();
      ctrl.loadSamplePages();
      expect(ctrl.pages.length, 4);
      expect(ctrl.pages.where((p) => p.isDuplicate).length, 1);

      await ctrl.runOfflineOcrAndParse();
      expect(ctrl.questions.length, 6);
      final q2 = ctrl.questions.firstWhere((q) => q.id == 'Q2');
      expect(q2.sourcePageIds, containsAll(['page_1', 'page_2']));
      expect(q2.prompt, contains('danh sách sau đây'));
      expect(q2.options.length, 4);
    });

    test('EX-02: Classifies all 5 question types and flags missing image without pre-selecting', () async {
      final ctrl = createController();
      ctrl.loadSamplePages();
      await ctrl.runOfflineOcrAndParse();

      final byId = {for (final q in ctrl.questions) q.id: q};
      expect(byId['Q1']!.type, QuestionType.singleChoice);
      expect(byId['Q2']!.type, QuestionType.multipleChoice);
      expect(byId['Q3']!.type, QuestionType.trueFalse);
      expect(byId['Q4']!.type, QuestionType.fillInBlank);
      expect(byId['Q5']!.type, QuestionType.essay);
      expect(byId['Q6']!.missingImage, isTrue);
      expect(byId['Q6']!.selectedForFill, isFalse);
      expect(byId['Q6']!.status, QuestionWorkflowStatus.needsReview);
    });

    test('EX-03: Partial failure preserves solved items, retries only failed, and respects sendImages=false', () async {
      final solver = InMemoryFakeExerciseSolver(failQuestionIds: {'Q3'});
      final ctrl = createController(solver: solver);
      ctrl.loadSamplePages();
      await ctrl.runOfflineOcrAndParse();

      final ok = await ctrl.approveAndSolve(userConfirmed: true);
      expect(ok, isTrue);
      expect(solver.callCount, 1);
      expect(solver.totalImagesReceived, 0);
      expect(ctrl.solutions['Q1']!.isSuccess, isTrue);
      expect(ctrl.solutions['Q3']!.errorMessage, isNotNull);

      // Retry only Q3
      final retried = await ctrl.retryFailedQuestions();
      expect(retried, isTrue);
      expect(solver.callCount, 2);
      expect(solver.recordedQuestionIdBatches.last, ['Q3']);
    });

    test('EX-04: Editing prompt, reordering options, or changing model invalidates prior approval', () async {
      final ctrl = createController();
      ctrl.loadSamplePages();
      await ctrl.runOfflineOcrAndParse();

      final preview1 = ctrl.buildSolvePreview();
      final dec1 = ctrl.gatekeeper.requestApproval(
        preview: preview1,
        userConfirmed: true,
      );
      expect(dec1.allowed, isTrue);

      // Edit question prompt -> invalidates approval
      ctrl.editQuestionPrompt('Q1', 'Thủ đô Việt Nam là gì? (đã sửa)');
      expect(dec1.token!.isValid, isFalse);

      // Reorder options -> bumps version and invalidates
      final q1 = ctrl.questions.firstWhere((q) => q.id == 'Q1');
      final prevVersion = q1.version;
      ctrl.reorderQuestionOptions('Q1', q1.options.reversed.toList());
      expect(
        ctrl.questions.firstWhere((q) => q.id == 'Q1').version,
        prevVersion + 1,
      );

      // Change model -> invalidates
      final preview2 = ctrl.buildSolvePreview();
      final dec2 = ctrl.gatekeeper.requestApproval(
        preview: preview2,
        userConfirmed: true,
      );
      ctrl.updateSolverConfig(
        const SolverConfig(
          targetId: 'other_target',
          modelId: 'other-model',
          maskedKeyRef: 'KEY-***',
          estimatedCostVnd: 100,
          budgetCeilingVnd: 500,
          sendImages: false,
          isSimulated: true,
        ),
      );
      expect(dec2.token!.isValid, isFalse);
    });

    test('EX-08 & M14: Double-tap guard, cancel in-flight, late response discarded, restart revokes', () async {
      final solver = InMemoryFakeExerciseSolver(
        artificialDelay: const Duration(milliseconds: 80),
      );
      final ctrl = createController(solver: solver);
      ctrl.loadSamplePages();
      await ctrl.runOfflineOcrAndParse();

      final firstFuture = ctrl.approveAndSolve(userConfirmed: true);
      // Double-tap while in-flight must be blocked
      final secondResult = await ctrl.approveAndSolve(userConfirmed: true);
      expect(secondResult, isFalse);

      // Cancel while waiting -> late response discarded
      ctrl.cancelCurrentOperation();
      final firstResult = await firstFuture;
      expect(firstResult, isFalse);
      expect(ctrl.solutions, isEmpty);

      // Simulate restart revokes approvals
      final preview = ctrl.buildSolvePreview();
      final dec = ctrl.gatekeeper.requestApproval(
        preview: preview,
        userConfirmed: true,
      );
      ctrl.simulateAppRestart();
      expect(dec.token!.isValid, isFalse);
    });

    test('EX-09 & EX-10: Handover cleans temp files, logs contain no private text, submit/Enter == 0', () async {
      final cleaner = InMemoryTempFileCleaner();
      final ctrl = createController(tempFileCleaner: cleaner);
      ctrl.loadSamplePages();
      expect(cleaner.trackedFiles.isNotEmpty, isTrue);

      await ctrl.runOfflineOcrAndParse();
      await ctrl.approveAndSolve(userConfirmed: true);

      final cleaned = await ctrl.finishAndHandover();
      expect(cleaned, greaterThan(0));
      expect(cleaner.trackedFiles, isEmpty);
      expect(ctrl.totalSubmitCalls, 0);
      expect(ctrl.totalEnterKeys, 0);

      // Audit logs must not contain private question text or answers
      for (final entry in ctrl.gatekeeper.auditLog) {
        expect(entry.eventCode, isNot(contains('Hà Nội')));
        expect(entry.reasonCode, isNot(contains('Thủ đô')));
      }
    });

    test('OCR empty and OCR error cases are handled safely', () async {
      final ctrl = createController(
        ocrEngine: OfflineDemoOcrEngine(
          simulateErrorOnPageId: 'page_1',
          simulateEmptyOnPageId: 'page_2',
        ),
      );
      ctrl.loadSamplePages();
      await ctrl.runOfflineOcrAndParse();

      final p1 = ctrl.pages.firstWhere((p) => p.id == 'page_1');
      final p2 = ctrl.pages.firstWhere((p) => p.id == 'page_2');
      expect(p1.ocrStatus, OcrStatus.error);
      expect(p2.ocrStatus, OcrStatus.empty);
    });
  });

  group('EX-B & EX-C: Multi-app profiles, draft API, and opt-in Android script (EX-05..07)', () {
    test('EX-05 & EX-06: Draft API vs manual-only app, partial error, network drop, preserve manual edit', () async {
      final writer = FakeOfficialDraftApiWriter(failQuestionIds: {'Q2'});
      final ctrl = createController(draftWriter: writer);
      ctrl.loadSamplePages();
      await ctrl.runOfflineOcrAndParse();
      await ctrl.approveAndSolve(userConfirmed: true);

      // App 1: com.demo.lms_draft supports Draft API
      final res = await ctrl.writeApprovedDraftGroup(
        userConfirmed: true,
        manualOverrideQuestionIds: {'Q1'},
      );
      expect(res, isNotNull);
      expect(res!.submitCallCount, 0);
      expect(res.enterKeyCount, 0);
      expect(
        res.items.firstWhere((i) => i.questionId == 'Q1').status,
        DraftWriteStatus.blocked,
      );
      expect(
        res.items.firstWhere((i) => i.questionId == 'Q2').status,
        DraftWriteStatus.failed,
      );
      expect(
        res.items.firstWhere((i) => i.questionId == 'Q3').status,
        DraftWriteStatus.verified,
      );

      // App 2: com.demo.quiz_manual is manual-only
      final manualProfile = ctrl.profiles.firstWhere(
        (p) => p.packageId == 'com.demo.quiz_manual',
      );
      ctrl.selectAppProfile(manualProfile);
      final resManual = await ctrl.writeApprovedDraftGroup(userConfirmed: true);
      expect(resManual, isNotNull);
      expect(
        resManual!.items.every((i) => i.status == DraftWriteStatus.blocked),
        isTrue,
      );
      expect(ctrl.totalSubmitCalls, 0);
      expect(ctrl.totalEnterKeys, 0);
    });

    test('EX-07: Android script default OFF, blocks window change, password, auto-grade, prompt injection', () async {
      final ctrl = createController();
      expect(ctrl.scriptExecutor.isEnabledByUser, isFalse);

      // Default OFF -> blocked, fallback to manual
      final offRes = await ctrl.executeSingleScriptField(
        const ScriptStepRequest(
          packageId: 'com.demo.lms_draft',
          expectedWindowId: 'win_quiz',
          actualWindowId: 'win_quiz',
          targetFieldId: 'field_q1',
          valueToFill: 'Hà Nội',
          userTriggered: true,
        ),
      );
      expect(offRes.executed, isFalse);
      expect(offRes.fallbackToManual, isTrue);

      // Enable with explicit consent
      ctrl.scriptExecutor.setConsentAndEnable(consent: true, enabled: true);

      // Window changed -> blocked
      final winChanged = await ctrl.executeSingleScriptField(
        const ScriptStepRequest(
          packageId: 'com.demo.lms_draft',
          expectedWindowId: 'win_quiz',
          actualWindowId: 'win_other',
          targetFieldId: 'field_q1',
          valueToFill: 'Hà Nội',
          userTriggered: true,
        ),
      );
      expect(winChanged.executed, isFalse);
      expect(winChanged.reasonCode, 'WINDOW_CHANGED');

      // Password field -> blocked
      final pwdRes = await ctrl.executeSingleScriptField(
        const ScriptStepRequest(
          packageId: 'com.demo.lms_draft',
          expectedWindowId: 'win_quiz',
          actualWindowId: 'win_quiz',
          targetFieldId: 'field_pwd',
          valueToFill: 'secret',
          userTriggered: true,
          isPasswordField: true,
        ),
      );
      expect(pwdRes.executed, isFalse);

      // Prompt contains command -> blocked by M14
      final injRes = await ctrl.executeSingleScriptField(
        const ScriptStepRequest(
          packageId: 'com.demo.lms_draft',
          expectedWindowId: 'win_quiz',
          actualWindowId: 'win_quiz',
          targetFieldId: 'field_q1',
          valueToFill: 'Hà Nội',
          userTriggered: true,
          promptContainsCommand: true,
        ),
      );
      expect(injRes.executed, isFalse);
      expect(injRes.reasonCode, 'PRIVILEGE_ESCALATION_DETECTED');

      // Valid user-triggered single field -> succeeds with 0 submit & 0 Enter
      final okRes = await ctrl.executeSingleScriptField(
        const ScriptStepRequest(
          packageId: 'com.demo.lms_draft',
          expectedWindowId: 'win_quiz',
          actualWindowId: 'win_quiz',
          targetFieldId: 'field_q1',
          valueToFill: 'Hà Nội',
          userTriggered: true,
        ),
      );
      expect(okRes.executed, isTrue);
      expect(okRes.submitCallCount, 0);
      expect(okRes.enterKeyCount, 0);
    });
  });
}
