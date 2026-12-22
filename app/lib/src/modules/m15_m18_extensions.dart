// V2-05 & V2-05b Modules: M15 (Plugins), M16 (MCP Client), M17 (System Share & Skydive Mock),
// M18 (Local Terminal & Shell without Root).

import '../application/m14_gatekeeper.dart';
import '../domain/models/m14_models.dart';

// --- M15: Packaged Plugin Registry & Revocation ---
class PluginManifest {
  const PluginManifest({
    required this.id,
    required this.name,
    required this.version,
    required this.capabilities,
    this.enabled = false,
  });

  final String id;
  final String name;
  final String version;
  final List<String> capabilities;
  final bool enabled;

  PluginManifest copyWith({bool? enabled}) {
    return PluginManifest(
      id: id,
      name: name,
      version: version,
      capabilities: capabilities,
      enabled: enabled ?? this.enabled,
    );
  }
}

class PluginRegistry {
  PluginRegistry(this._gatekeeper);

  final M14Gatekeeper _gatekeeper;
  final List<PluginManifest> _plugins = [
    const PluginManifest(
      id: 'plugin.study.flashcard',
      name: 'Flashcard cục bộ',
      version: '0.2.0',
      capabilities: ['local_read', 'local_export'],
      enabled: false,
    ),
  ];

  List<PluginManifest> get plugins => List.unmodifiable(_plugins);

  bool grantAndEnable(String pluginId, {required bool userConfirmed}) {
    if (!userConfirmed) return false;
    final idx = _plugins.indexWhere((p) => p.id == pluginId);
    if (idx < 0) return false;
    // Never grant privileged Android capabilities to plugins
    if (_plugins[idx].capabilities.contains('android_accessibility') ||
        _plugins[idx].capabilities.contains('root_shell')) {
      return false;
    }
    _plugins[idx] = _plugins[idx].copyWith(enabled: true);
    return true;
  }

  void revokePlugin(String pluginId) {
    final idx = _plugins.indexWhere((p) => p.id == pluginId);
    if (idx >= 0) {
      _plugins[idx] = _plugins[idx].copyWith(enabled: false);
      _gatekeeper.revokeAll('M15_PLUGIN_REVOKED');
    }
  }
}

// --- M16: MCP Client Runtime ---
class McpServerProfile {
  const McpServerProfile({
    required this.id,
    required this.name,
    required this.schemaHash,
    this.connected = false,
  });

  final String id;
  final String name;
  final String schemaHash;
  final bool connected;

  McpServerProfile copyWith({bool? connected, String? schemaHash}) {
    return McpServerProfile(
      id: id,
      name: name,
      schemaHash: schemaHash ?? this.schemaHash,
      connected: connected ?? this.connected,
    );
  }
}

class McpClientRuntime {
  McpClientRuntime(this._gatekeeper);

  final M14Gatekeeper _gatekeeper;
  final Map<String, McpServerProfile> _servers = {
    'mcp_local_docs': const McpServerProfile(
      id: 'mcp_local_docs',
      name: 'Local Docs MCP (Mock)',
      schemaHash: 'schema_v1',
      connected: false,
    ),
  };

  List<McpServerProfile> get servers => List.unmodifiable(_servers.values);

  bool connect({required String serverId, required bool userApproved}) {
    if (!userApproved) return false;
    final srv = _servers[serverId];
    if (srv == null) return false;
    _servers[serverId] = srv.copyWith(connected: true);
    return true;
  }

  void onSchemaChanged(String serverId, String newSchemaHash) {
    final srv = _servers[serverId];
    if (srv == null) return;
    _servers[serverId] = srv.copyWith(
      schemaHash: newSchemaHash,
      connected: false,
    );
    _gatekeeper.revokeAll('M16_SCHEMA_CHANGED');
  }

  void disconnect(String serverId) {
    final srv = _servers[serverId];
    if (srv == null) return;
    _servers[serverId] = srv.copyWith(connected: false);
    _gatekeeper.revokeAll('M16_DISCONNECTED');
  }
}

// --- M17: System Share & Skydive Mock (TD-10, TD-11, TC-V2-EXT-10) ---
enum SkydiveState {
  unsupported,
  ready,
  awaitingConfirmation,
  processing,
  disconnected,
  error,
}

class SharePreview {
  const SharePreview({
    required this.title,
    required this.body,
    required this.usesSystemShareSheet,
  });

  final String title;
  final String body;
  final bool usesSystemShareSheet;
}

class ShareAndSkydiveHub {
  ShareAndSkydiveHub(this._gatekeeper);

  final M14Gatekeeper _gatekeeper;
  SkydiveState _skydiveState = SkydiveState.ready;
  CancellationToken? _activeSkydiveCancel;
  String? _lastSkydiveOutput;

  SkydiveState get skydiveState => _skydiveState;
  String? get lastSkydiveOutput => _lastSkydiveOutput;

  /// TD-10: System share sheet only; user manually sends; Zalo OA deferred.
  SharePreview prepareSystemShare({
    required String title,
    required String body,
  }) {
    return SharePreview(title: title, body: body, usesSystemShareSheet: true);
  }

  /// TC-V2-EXT-10: Mock Skydive request; disconnecting mid-flight discards late output.
  Future<bool> runSkydiveMock({
    required bool userConfirmed,
    Duration delay = Duration.zero,
  }) async {
    if (!userConfirmed) {
      _skydiveState = SkydiveState.awaitingConfirmation;
      return false;
    }
    final cancel = CancellationToken();
    _activeSkydiveCancel = cancel;
    _skydiveState = SkydiveState.processing;

    if (delay > Duration.zero) {
      await Future<void>.delayed(delay);
    }

    if (cancel.isCancelled || _skydiveState == SkydiveState.disconnected) {
      return false;
    }

    _lastSkydiveOutput =
        '[Skydive Mock] Kết quả mô phỏng cục bộ (chưa có giao thức thật).';
    _skydiveState = SkydiveState.ready;
    return true;
  }

  void disconnectSkydive() {
    _activeSkydiveCancel?.cancel();
    _skydiveState = SkydiveState.disconnected;
    _gatekeeper.revokeAll('M17_SKYDIVE_DISCONNECTED');
  }
}

// --- M18: Local Terminal & Shell without Root (TD-12, TC-V2-EXT-14..16) ---
enum AllowedShellTask { appVersion, cacheStats, checkSampleFiles }

class CommandSpec {
  const CommandSpec({
    required this.task,
    required this.userTriggered,
    this.requiresRoot = false,
    this.rawFreeformArgs,
    this.expiresAt,
  });

  final AllowedShellTask task;
  final bool userTriggered;
  final bool requiresRoot;
  final String? rawFreeformArgs;
  final DateTime? expiresAt;
}

class ExecutionResult {
  const ExecutionResult({
    required this.stdout,
    required this.stderr,
    required this.exitCode,
    required this.blockedReasonCode,
  });

  final String stdout;
  final String stderr;
  final int exitCode;
  final String? blockedReasonCode;

  bool get succeeded => exitCode == 0 && blockedReasonCode == null;
}

class LocalTerminalShell {
  LocalTerminalShell(this._gatekeeper);

  final M14Gatekeeper _gatekeeper;
  bool _sessionOpen = false;

  bool get isSessionOpen => _sessionOpen;

  void openSession() => _sessionOpen = true;

  /// TC-V2-EXT-14: Closing terminal revokes permissions and clears state.
  void closeSession() {
    _sessionOpen = false;
    _gatekeeper.revokeAll('M18_TERMINAL_CLOSED');
  }

  /// TC-V2-EXT-15 & TC-V2-EXT-16: Runs without Root, blocks invalid/expired/freeform commands.
  ExecutionResult execute(CommandSpec spec) {
    if (!_sessionOpen) {
      return const ExecutionResult(
        stdout: '',
        stderr: 'Phiên terminal chưa mở.',
        exitCode: 1,
        blockedReasonCode: 'SESSION_CLOSED',
      );
    }
    if (!spec.userTriggered) {
      return const ExecutionResult(
        stdout: '',
        stderr: 'M18 chỉ chấp nhận thao tác trực tiếp từ người dùng.',
        exitCode: 1,
        blockedReasonCode: 'NON_USER_SOURCE_BLOCKED',
      );
    }
    if (spec.requiresRoot) {
      return const ExecutionResult(
        stdout: '',
        stderr: 'Root bị tắt theo TD-12 / EXT-15.',
        exitCode: 1,
        blockedReasonCode: 'ROOT_DISABLED',
      );
    }
    if (spec.rawFreeformArgs != null && spec.rawFreeformArgs!.isNotEmpty) {
      return const ExecutionResult(
        stdout: '',
        stderr: 'Không cho phép ghép chuỗi lệnh tự do.',
        exitCode: 1,
        blockedReasonCode: 'FREEFORM_ARGS_BLOCKED',
      );
    }
    if (spec.expiresAt != null && DateTime.now().isAfter(spec.expiresAt!)) {
      return const ExecutionResult(
        stdout: '',
        stderr: 'Yêu cầu thực thi đã hết hạn.',
        exitCode: 1,
        blockedReasonCode: 'COMMAND_EXPIRED',
      );
    }

    switch (spec.task) {
      case AllowedShellTask.appVersion:
        return const ExecutionResult(
          stdout: 'AIswer 0.2.0-debug (com.example.aiswer, non-root)',
          stderr: '',
          exitCode: 0,
          blockedReasonCode: null,
        );
      case AllowedShellTask.cacheStats:
        return const ExecutionResult(
          stdout: 'Cache cục bộ: 0 tệp tạm còn tồn đọng.',
          stderr: '',
          exitCode: 0,
          blockedReasonCode: null,
        );
      case AllowedShellTask.checkSampleFiles:
        return const ExecutionResult(
          stdout: 'Bộ đề mẫu tiếng Việt: hợp lệ (6 câu, 3 trang gốc).',
          stderr: '',
          exitCode: 0,
          blockedReasonCode: null,
        );
    }
  }
}
