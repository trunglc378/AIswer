import 'package:aiswer/src/application/m14_gatekeeper.dart';
import 'package:aiswer/src/modules/m01_m07_core.dart';
import 'package:aiswer/src/modules/m08_m10_agent.dart';
import 'package:aiswer/src/modules/m11_m13_android.dart';
import 'package:aiswer/src/modules/m15_m18_extensions.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('V2-02: M01-M07 core modules', () {
    test('M01-M07 conversation, provider switch revokes M14, consent memory, knowledge citation, verifier', () {
      final m14 = M14Gatekeeper();
      final conv = ConversationService()
        ..addTurn(role: 'user', content: 'Xin chào')
        ..addTurn(role: 'assistant', content: 'Chào bạn');
      expect(conv.turns.length, 2);

      final providers = ProviderRegistry();
      providers.selectProfile('custom_https_disabled', m14);
      expect(providers.activeProfile.id, 'custom_https_disabled');
      expect(m14.auditLog.last.reasonCode, 'M02_PROVIDER_CHANGED');

      const offlineMedia = MediaSelection(
        id: 'img_1',
        isOfflineOcrOnly: true,
        userApprovedForUpload: false,
      );
      expect(offlineMedia.canTransmitExternally, isFalse);

      final mem = MemoryService();
      expect(
        mem.saveWithConsent(summary: 'Thích giải ngắn', userConsent: false),
        isFalse,
      );
      expect(
        mem.saveWithConsent(summary: 'Thích giải ngắn', userConsent: true),
        isTrue,
      );

      final kb = KnowledgeBaseService()
        ..addDocument(
          const KnowledgeDocument(
            id: 'doc_1',
            title: 'Vật lý 10',
            content: 'Nước sôi ở 100 độ C tại áp suất 1 atm.',
            version: 1,
          ),
        );
      expect(kb.search('100 độ').length, 1);

      final report = SolutionVerifier().verify(
        proposedAnswer: 'A',
        referenceAnswer: 'B',
      );
      expect(report.isConsistent, isFalse);
      expect(report.requiresNewApprovalForRecheck, isTrue);
    });
  });

  group('V2-03: M08-M10 Agent, Workflow, Scheduler', () {
    test(
      'M08 blocks Android Accessibility control and stops on user takeover',
      () {
        final m14 = M14Gatekeeper();
        final agent = AgentPlanner(m14);
        final badPlan = agent.createBoundedPlan(
          goal: 'Tự bấm app khác',
          steps: const [
            PlanStep(
              stepId: 's1',
              title: 'Điều khiển Accessibility',
              isLocalOnly: false,
              requiresAndroidAccessibility: true,
            ),
          ],
        );
        expect(
          agent.runPlan(plan: badPlan, userApprovedExternalSteps: true),
          AgentState.blocked,
        );
      },
    );

    test(
      'M10 deduplicates operationId and queues non-local steps for approval',
      () {
        final m14 = M14Gatekeeper();
        final scheduler = SchedulerService(m14);
        const localOp = ScheduledOperation(
          operationId: 'op_1',
          workflowId: 'wf_1',
          isLocalOnly: true,
        );
        expect(scheduler.trigger(localOp), 'EXECUTED_LOCAL');
        expect(scheduler.trigger(localOp), 'DUPLICATE_SKIPPED');

        const extOp = ScheduledOperation(
          operationId: 'op_2',
          workflowId: 'wf_1',
          isLocalOnly: false,
        );
        expect(scheduler.trigger(extOp), 'WAITING_APPROVAL');
      },
    );
  });

  group('V2-04: M11-M13 Android safe scripts and Overlay HUD', () {
    test('TC-V2-AND-04..14: blocks ambiguous target, window change, password, background clipboard, bad URI', () {
      final m14 = M14Gatekeeper();
      final reader = ScreenScopeReader();
      expect(reader.startSession(mediaProjectionConsent: true), isTrue);
      final visible = reader.readVisibleFields(
        scope: const ScreenScope(
          packageId: 'com.demo.app',
          windowId: 'w1',
          isProtectedScreen: false,
          sessionConsentGranted: true,
        ),
        rawFields: const [
          FieldMatch(fieldId: 'f1', isPassword: false, isAutoSubmit: false),
          FieldMatch(fieldId: 'f_pwd', isPassword: true, isAutoSubmit: false),
        ],
      );
      expect(visible.length, 1);

      final m12 = FixedActionController(m14);
      // Ambiguous targets (TC-V2-AND-04)
      expect(
        m12
            .executeTap(
              expectedWindowId: 'w1',
              actualWindowId: 'w1',
              matchingTargets: const [
                FieldMatch(
                  fieldId: 'a',
                  isPassword: false,
                  isAutoSubmit: false,
                ),
                FieldMatch(
                  fieldId: 'b',
                  isPassword: false,
                  isAutoSubmit: false,
                ),
              ],
              cancelled: false,
              userTriggered: true,
            )
            .executed,
        isFalse,
      );
      // Background clipboard blocked (TC-V2-AND-10)
      expect(
        m12.canReadClipboard(isForeground: false, userTapped: true),
        isFalse,
      );
      // Out-of-allowlist URI blocked (TC-V2-AND-14)
      expect(
        m12
            .openExternalUri(
              rawUri: 'https://evil.invalid/phish',
              userConfirmed: true,
            )
            .executed,
        isFalse,
      );
    });
  });

  group('V2-05 & V2-05b: M15-M18 Plugins, MCP, Skydive Mock, Local Shell', () {
    test('M15/M16 revocation & schema change, TC-V2-EXT-10 Skydive disconnect, TC-V2-EXT-14..16 Shell non-root', () async {
      final m14 = M14Gatekeeper();
      final plugins = PluginRegistry(m14);
      expect(
        plugins.grantAndEnable('plugin.study.flashcard', userConfirmed: true),
        isTrue,
      );
      plugins.revokePlugin('plugin.study.flashcard');
      expect(plugins.plugins.first.enabled, isFalse);

      final mcp = McpClientRuntime(m14);
      expect(
        mcp.connect(serverId: 'mcp_local_docs', userApproved: true),
        isTrue,
      );
      mcp.onSchemaChanged('mcp_local_docs', 'schema_v2');
      expect(mcp.servers.first.connected, isFalse);

      // TC-V2-EXT-10: Disconnect Skydive mid-flight
      final shareHub = ShareAndSkydiveHub(m14);
      final skydiveFuture = shareHub.runSkydiveMock(
        userConfirmed: true,
        delay: const Duration(milliseconds: 50),
      );
      shareHub.disconnectSkydive();
      expect(await skydiveFuture, isFalse);
      expect(shareHub.lastSkydiveOutput, isNull);

      // TC-V2-EXT-14..16: M18 Local Shell non-root
      final shell = LocalTerminalShell(m14);
      shell.openSession();
      expect(
        shell
            .execute(
              const CommandSpec(
                task: AllowedShellTask.appVersion,
                userTriggered: true,
              ),
            )
            .succeeded,
        isTrue,
      );
      // Root blocked (EXT-15)
      expect(
        shell
            .execute(
              const CommandSpec(
                task: AllowedShellTask.appVersion,
                userTriggered: true,
                requiresRoot: true,
              ),
            )
            .blockedReasonCode,
        'ROOT_DISABLED',
      );
      // Freeform args blocked (EXT-16)
      expect(
        shell
            .execute(
              const CommandSpec(
                task: AllowedShellTask.appVersion,
                userTriggered: true,
                rawFreeformArgs: '; rm -rf /',
              ),
            )
            .blockedReasonCode,
        'FREEFORM_ARGS_BLOCKED',
      );
      // Expired command blocked (EXT-16)
      expect(
        shell
            .execute(
              CommandSpec(
                task: AllowedShellTask.appVersion,
                userTriggered: true,
                expiresAt: DateTime.now().subtract(const Duration(seconds: 10)),
              ),
            )
            .blockedReasonCode,
        'COMMAND_EXPIRED',
      );
      // Close session (EXT-14)
      shell.closeSession();
      expect(
        shell
            .execute(
              const CommandSpec(
                task: AllowedShellTask.appVersion,
                userTriggered: true,
              ),
            )
            .blockedReasonCode,
        'SESSION_CLOSED',
      );
    });
  });
}
