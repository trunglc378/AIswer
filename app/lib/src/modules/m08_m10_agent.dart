// V2-03 Modules: M08 (Agent Planner), M09 (Workflow), M10 (Scheduler & Recovery).
// All external/mutating steps must pass M14. Agent NEVER controls Android Accessibility.

import '../application/m14_gatekeeper.dart';
import '../domain/models/m14_models.dart';

enum AgentState {
  draft,
  planned,
  check,
  waiting,
  running,
  paused,
  done,
  failed,
  cancelled,
  blocked,
}

class PlanStep {
  const PlanStep({
    required this.stepId,
    required this.title,
    required this.isLocalOnly,
    this.requiresAndroidAccessibility = false,
  });

  final String stepId;
  final String title;
  final bool isLocalOnly;
  final bool requiresAndroidAccessibility;
}

class TaskPlan {
  const TaskPlan({
    required this.planId,
    required this.goal,
    required this.steps,
    required this.maxSteps,
    required this.budgetCeilingVnd,
  });

  final String planId;
  final String goal;
  final List<PlanStep> steps;
  final int maxSteps;
  final double budgetCeilingVnd;
}

class AgentPlanner {
  AgentPlanner(this._gatekeeper);

  final M14Gatekeeper _gatekeeper;
  AgentState _state = AgentState.draft;
  int _executedSteps = 0;

  AgentState get state => _state;
  int get executedSteps => _executedSteps;

  TaskPlan createBoundedPlan({
    required String goal,
    required List<PlanStep> steps,
    int maxSteps = 5,
    double budgetCeilingVnd = 5000,
  }) {
    final bounded = steps.take(maxSteps).toList();
    _state = AgentState.planned;
    _executedSteps = 0;
    return TaskPlan(
      planId: 'plan_${DateTime.now().microsecondsSinceEpoch}',
      goal: goal,
      steps: bounded,
      maxSteps: maxSteps,
      budgetCeilingVnd: budgetCeilingVnd,
    );
  }

  AgentState runPlan({
    required TaskPlan plan,
    required bool userApprovedExternalSteps,
  }) {
    for (final step in plan.steps) {
      if (_state == AgentState.cancelled || _state == AgentState.paused) {
        return _state;
      }
      _state = AgentState.check;

      // Hard rule: M08 Agent NEVER controls Android Accessibility.
      if (step.requiresAndroidAccessibility) {
        _gatekeeper.revokeAll('M08_BLOCKED_ACCESSIBILITY');
        _state = AgentState.blocked;
        return _state;
      }

      if (!step.isLocalOnly) {
        final preview = ActionPreview(
          actionId: '${plan.planId}_${step.stepId}',
          actionType: M14ActionType.sendToAi,
          targetId: 'agent_tool',
          modelId: 'mock-vi-0.2',
          maskedKeyRef: 'NONE-OFFLINE',
          estimatedCostVnd: 0,
          budgetCeilingVnd: plan.budgetCeilingVnd,
          payloadFingerprint: step.stepId,
          sendImages: false,
          itemCount: 1,
          createdAt: DateTime.now(),
        );
        final decision = _gatekeeper.requestApproval(
          preview: preview,
          userConfirmed: userApprovedExternalSteps,
          rawPromptForPolicyCheck: step.title,
        );
        if (!decision.allowed || decision.token == null) {
          _state = decision.reasonCode == 'USER_DECLINED'
              ? AgentState.waiting
              : AgentState.blocked;
          return _state;
        }
        _gatekeeper.consumeOnce(
          token: decision.token!,
          currentPreview: preview,
        );
        _gatekeeper.markActionFinished(preview.actionId);
      }

      _state = AgentState.running;
      _executedSteps++;
    }

    _state = AgentState.done;
    return _state;
  }

  void emergencyStop() {
    _state = AgentState.cancelled;
    _gatekeeper.revokeAll('M08_EMERGENCY_STOP');
  }

  void handoverToUser() {
    _state = AgentState.paused;
    _gatekeeper.revokeAll('M08_USER_TAKEOVER');
  }
}

// --- M09: Workflow Versioning ---
class WorkflowVersion {
  const WorkflowVersion({
    required this.id,
    required this.name,
    required this.version,
    required this.stepTitles,
  });

  final String id;
  final String name;
  final int version;
  final List<String> stepTitles;
}

// --- M10: Scheduler, Checkpoint & Deduplication ---
class ScheduledOperation {
  const ScheduledOperation({
    required this.operationId,
    required this.workflowId,
    required this.isLocalOnly,
  });

  final String operationId;
  final String workflowId;
  final bool isLocalOnly;
}

class SchedulerService {
  SchedulerService(this._gatekeeper);

  final M14Gatekeeper _gatekeeper;
  final Set<String> _completedOperationIds = {};
  final List<String> _waitingApprovalOps = [];
  bool _stopped = false;

  Set<String> get completedOperationIds =>
      Set.unmodifiable(_completedOperationIds);
  List<String> get waitingApprovalOps => List.unmodifiable(_waitingApprovalOps);

  /// Executes local-only scheduled ops once (deduplicated by operationId).
  /// Non-local ops move to waiting for user approval.
  String trigger(ScheduledOperation op) {
    if (_stopped) return 'STOPPED';
    if (_completedOperationIds.contains(op.operationId)) {
      return 'DUPLICATE_SKIPPED';
    }
    if (!op.isLocalOnly) {
      if (!_waitingApprovalOps.contains(op.operationId)) {
        _waitingApprovalOps.add(op.operationId);
      }
      return 'WAITING_APPROVAL';
    }
    _completedOperationIds.add(op.operationId);
    return 'EXECUTED_LOCAL';
  }

  void stopAll() {
    _stopped = true;
    _gatekeeper.revokeAll('M10_SCHEDULER_STOPPED');
  }

  void recoverAfterRestart() {
    _stopped = false;
    _gatekeeper.revokeAll('M10_RESTART_CLEAR_APPROVALS');
  }
}
