import 'package:flutter/material.dart';

import '../application/exercise_controller.dart';
import '../application/m14_gatekeeper.dart';
import '../data/android_automation_bridge.dart';
import '../data/real_ai_services.dart';
import '../modules/m01_m07_core.dart';
import '../modules/m08_m10_agent.dart';
import '../modules/m11_m13_android.dart';
import '../modules/m15_m18_extensions.dart';
import 'ai_settings_sheet.dart';
import 'exercise_screen.dart';
import 'theme/aiswer_theme.dart';

class AiswerShell extends StatefulWidget {
  const AiswerShell({
    super.key,
    required this.exerciseController,
    required this.gatekeeper,
    this.aiSettings = const AiProviderSettings(),
    this.onUpdateAiSettings,
    this.onToggleTheme,
    this.isDarkMode = false,
  });

  final ExerciseController exerciseController;
  final M14Gatekeeper gatekeeper;
  final AiProviderSettings aiSettings;
  final Future<void> Function(AiProviderSettings)? onUpdateAiSettings;
  final VoidCallback? onToggleTheme;
  final bool isDarkMode;

  @override
  State<AiswerShell> createState() => _AiswerShellState();
}

class _AiswerShellState extends State<AiswerShell> {
  int _selectedIndex = 0;

  late final ConversationService _conversation = ConversationService();
  late final ProviderRegistry _providers = ProviderRegistry();
  late final MemoryService _memory = MemoryService();
  late final KnowledgeBaseService _knowledge = KnowledgeBaseService();
  late final AgentPlanner _agent = AgentPlanner(widget.gatekeeper);
  late final SchedulerService _scheduler = SchedulerService(widget.gatekeeper);
  late final OverlayHudController _overlay = OverlayHudController(
    widget.gatekeeper,
  );
  late final PluginRegistry _plugins = PluginRegistry(widget.gatekeeper);
  late final McpClientRuntime _mcp = McpClientRuntime(widget.gatekeeper);
  late final ShareAndSkydiveHub _shareHub = ShareAndSkydiveHub(
    widget.gatekeeper,
  );
  late final LocalTerminalShell _terminal = LocalTerminalShell(
    widget.gatekeeper,
  );

  final TextEditingController _chatInput = TextEditingController();
  final RealChatService _chatService = RealChatService();
  final AndroidAutomationBridge _androidBridge = AndroidAutomationBridge();
  bool _isSendingChat = false;
  bool _overlayRunning = false;
  String _terminalOutput = 'Phiên Terminal đang đóng (không Root).';

  @override
  void dispose() {
    _chatInput.dispose();
    super.dispose();
  }

  Future<void> _openAiSettings() async {
    final updated = await showAiSettingsSheet(
      context,
      current: widget.aiSettings,
    );
    if (updated != null && widget.onUpdateAiSettings != null) {
      await widget.onUpdateAiSettings!(updated);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updated.hasApiKey
                ? 'Đã lưu API Key (${updated.providerLabel} · ${updated.modelId})'
                : 'Đã chuyển về chế độ Mock ngoại tuyến.',
          ),
        ),
      );
    }
  }

  Future<void> _sendChatMessage([String? preset]) async {
    final text = (preset ?? _chatInput.text).trim();
    if (text.isEmpty || _isSendingChat) return;
    setState(() {
      _conversation.addTurn(role: 'user', content: text);
      if (preset == null) _chatInput.clear();
      _isSendingChat = true;
    });

    final reply = await _chatService.sendMessage(
      settings: widget.aiSettings,
      userMessage: text,
    );

    if (!mounted) return;
    setState(() {
      _conversation.addTurn(role: 'assistant', content: reply);
      _isSendingChat = false;
    });
  }

  List<Widget> _commonAppBarActions() {
    return [
      IconButton(
        tooltip: 'Cài đặt AI & API Key',
        onPressed: _openAiSettings,
        icon: Icon(
          widget.aiSettings.hasApiKey
              ? Icons.vpn_key_rounded
              : Icons.vpn_key_outlined,
          color: widget.aiSettings.hasApiKey
              ? context.aiswerColors.success
              : null,
        ),
      ),
      if (widget.onToggleTheme != null)
        IconButton(
          tooltip: widget.isDarkMode ? 'Chế độ sáng' : 'Chế độ tối',
          onPressed: widget.onToggleTheme,
          icon: Icon(
            widget.isDarkMode
                ? Icons.light_mode_rounded
                : Icons.dark_mode_rounded,
          ),
        ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final c = context.aiswerColors;
    final pages = [
      ExerciseScreen(
        controller: widget.exerciseController,
        onToggleTheme: widget.onToggleTheme,
        isDarkMode: widget.isDarkMode,
        onOpenAiSettings: _openAiSettings,
        hasApiKey: widget.aiSettings.hasApiKey,
      ),
      _buildAiChatTab(context),
      _buildAgentAndroidTab(context),
      _buildExtensionsTab(context),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: c.borderSubtle)),
        ),
        child: NavigationBar(
          selectedIndex: _selectedIndex,
          onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.assignment_outlined),
              selectedIcon: Icon(Icons.assignment_rounded),
              label: 'Giải bài tập',
            ),
            NavigationDestination(
              icon: Icon(Icons.chat_bubble_outline_rounded),
              selectedIcon: Icon(Icons.chat_bubble_rounded),
              label: 'Hội thoại',
            ),
            NavigationDestination(
              icon: Icon(Icons.smart_toy_outlined),
              selectedIcon: Icon(Icons.smart_toy_rounded),
              label: 'Tác vụ',
            ),
            NavigationDestination(
              icon: Icon(Icons.extension_outlined),
              selectedIcon: Icon(Icons.extension_rounded),
              label: 'Mở rộng',
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 2: HỘI THOẠI & AI (M01-M07)
  // ---------------------------------------------------------------------------
  Widget _buildAiChatTab(BuildContext context) {
    final c = context.aiswerColors;
    const quickPrompts = [
      'Tóm tắt bài học hôm nay',
      'Giải thích công thức Toán',
      'Kiểm tra ngữ pháp tiếng Anh',
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hội thoại & AI (M01–M07)'),
        actions: _commonAppBarActions(),
      ),
      body: Column(
        children: [
          // Top Bento Status Strip
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.auto_awesome_rounded,
                                size: 18, color: c.primary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                widget.aiSettings.hasApiKey
                                    ? '${widget.aiSettings.providerLabel} · ${widget.aiSettings.modelId} (${widget.aiSettings.maskedKeyRef})'
                                    : '${_providers.activeProfile.name} (${_providers.activeProfile.maskedKeyRef})',
                                style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 13.5,
                                  color: c.textPrimary,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                            TextButton(
                              onPressed: _openAiSettings,
                              child: const Text('API Key'),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            _MiniMetricBadge(
                              icon: Icons.psychology_outlined,
                              label: 'Bộ nhớ M04: ${_memory.items.length}',
                            ),
                            _MiniMetricBadge(
                              icon: Icons.folder_copy_outlined,
                              label:
                                  'Tài liệu M05: ${_knowledge.documents.length}',
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Chat Messages List
          Expanded(
            child: _conversation.turns.isEmpty
                ? Center(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(24),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 520),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Container(
                              width: 56,
                              height: 56,
                              decoration: BoxDecoration(
                                color: c.primarySoft,
                                shape: BoxShape.circle,
                              ),
                              child: Icon(
                                Icons.forum_rounded,
                                size: 28,
                                color: c.primary,
                              ),
                            ),
                            const SizedBox(height: 14),
                            Text(
                              'Bắt đầu hội thoại cục bộ',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w700,
                                color: c.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Chế độ Mock ngoại tuyến giúp bạn thử nghiệm luồng hỏi đáp mà không gửi dữ liệu ra ngoài.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5,
                                height: 1.45,
                                color: c.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              alignment: WrapAlignment.center,
                              children: quickPrompts
                                  .map(
                                    (prompt) => ActionChip(
                                      label: Text(prompt),
                                      onPressed: () => _sendChatMessage(prompt),
                                    ),
                                  )
                                  .toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                    itemCount: _conversation.turns.length,
                    itemBuilder: (context, index) {
                      final turn = _conversation.turns[index];
                      final isUser = turn.role == 'user';
                      return Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 760),
                          child: Align(
                            alignment: isUser
                                ? Alignment.centerRight
                                : Alignment.centerLeft,
                            child: Container(
                              margin: const EdgeInsets.only(bottom: 10),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 11,
                              ),
                              constraints: const BoxConstraints(maxWidth: 540),
                              decoration: BoxDecoration(
                                color: isUser ? c.primary : c.bgSurface,
                                borderRadius: BorderRadius.only(
                                  topLeft: const Radius.circular(16),
                                  topRight: const Radius.circular(16),
                                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                                  bottomRight: Radius.circular(isUser ? 4 : 16),
                                ),
                                border: isUser
                                    ? null
                                    : Border.all(color: c.borderSubtle),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isUser ? 'Bạn' : 'AIswer',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: isUser
                                          ? Colors.white.withOpacity(0.85)
                                          : c.primary,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    turn.content,
                                    style: TextStyle(
                                      fontSize: 14,
                                      height: 1.45,
                                      color: isUser
                                          ? Colors.white
                                          : c.textPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),

          // Bottom Composer
          Container(
            decoration: BoxDecoration(
              color: c.bgSurface,
              border: Border(top: BorderSide(color: c.borderSubtle)),
            ),
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 760),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _chatInput,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _sendChatMessage(),
                        decoration: const InputDecoration(
                          hintText: 'Nhập câu hỏi (chế độ Mock ngoại tuyến)...',
                          isDense: true,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    FilledButton(
                      onPressed: _isSendingChat ? null : () => _sendChatMessage(),
                      style: FilledButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                      ),
                      child: _isSendingChat
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.send_rounded, size: 20),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 3: TÁC VỤ & ANDROID (M08-M13)
  // ---------------------------------------------------------------------------
  Widget _buildAgentAndroidTab(BuildContext context) {
    final c = context.aiswerColors;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tác vụ & Android (M08–M13)'),
        actions: _commonAppBarActions(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // M08 Agent Planner Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              _IconBox(
                                icon: Icons.account_tree_rounded,
                                color: c.primary,
                                bg: c.primarySoft,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'M08 Agent Planner',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15.5,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Trạng thái: ${_agent.state.name} · Bước đã chạy: ${_agent.executedSteps}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: c.textSecondary,
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 14),
                          Align(
                            alignment: Alignment.centerRight,
                            child: FilledButton.icon(
                              onPressed: () {
                                setState(() {
                                  final plan = _agent.createBoundedPlan(
                                    goal: 'Kiểm tra cục bộ',
                                    steps: const [
                                      PlanStep(
                                        stepId: 's1',
                                        title: 'Đọc dữ liệu mẫu cục bộ',
                                        isLocalOnly: true,
                                      ),
                                    ],
                                  );
                                  _agent.runPlan(
                                    plan: plan,
                                    userApprovedExternalSteps: false,
                                  );
                                });
                              },
                              icon: const Icon(Icons.play_arrow_rounded),
                              label: const Text('Chạy mẫu'),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // M10 Scheduler Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          _IconBox(
                            icon: Icons.schedule_rounded,
                            color: c.info,
                            bg: c.infoSoft,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'M10 Lịch & Phục hồi',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15.5,
                                    color: c.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Đã chạy không trùng: ${_scheduler.completedOperationIds.length}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: c.textSecondary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () =>
                                setState(() => _scheduler.stopAll()),
                            child: const Text('Dừng lịch'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // M13 Emergency Stop & Background Overlay Card
                  Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                      side: BorderSide(color: c.danger.withOpacity(0.45)),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            children: [
                              _IconBox(
                                icon: Icons.layers_rounded,
                                color: c.primary,
                                bg: c.primarySoft,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'M13 Bảng nổi chạy nền & Tự động điền App A',
                                      style: TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15,
                                        color: c.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Trạng thái: ${_overlayRunning ? "Đang chạy nền" : _overlay.status}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: c.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: () async {
                                  if (_overlayRunning) {
                                    await _androidBridge.stopOverlay();
                                    setState(() {
                                      _overlayRunning = false;
                                      _overlay.hide();
                                    });
                                  } else {
                                    await _androidBridge
                                        .requestOverlayPermission();
                                    final ok =
                                        await _androidBridge.startOverlay();
                                    setState(() {
                                      _overlayRunning = ok;
                                      if (ok) {
                                        _overlay.show('Bảng nổi đang hoạt động');
                                      }
                                    });
                                  }
                                },
                                icon: Icon(
                                  _overlayRunning
                                      ? Icons.stop_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 18,
                                ),
                                label: Text(
                                  _overlayRunning
                                      ? 'Tắt bảng nổi'
                                      : 'Bật bảng nổi chạy nền',
                                ),
                              ),
                              OutlinedButton.icon(
                                onPressed: () => _androidBridge
                                    .openAccessibilitySettings(),
                                icon: const Icon(
                                  Icons.accessibility_new_rounded,
                                  size: 18,
                                ),
                                label: const Text('Bật quyền Trợ năng'),
                              ),
                              FilledButton(
                                onPressed: () async {
                                  await _androidBridge.stopOverlay();
                                  setState(() {
                                    _overlayRunning = false;
                                    _overlay.emergencyStop();
                                  });
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: c.danger,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Dừng khẩn'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------------------
  // TAB 4: MỞ RỘNG & HỆ THỐNG (M15-M18)
  // ---------------------------------------------------------------------------
  Widget _buildExtensionsTab(BuildContext context) {
    final c = context.aiswerColors;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mở rộng & Hệ thống (M15–M18)'),
        actions: _commonAppBarActions(),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Bento Stats Row
                  Row(
                    children: [
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.extension_rounded,
                                    color: c.primary, size: 22),
                                const SizedBox(height: 8),
                                Text(
                                  '${_plugins.plugins.length}',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: c.textPrimary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                Text(
                                  'M15 Plugins',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Card(
                          child: Padding(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.hub_rounded,
                                    color: c.info, size: 22),
                                const SizedBox(height: 8),
                                Text(
                                  '${_mcp.servers.length}',
                                  style: TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.w800,
                                    color: c.textPrimary,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures(),
                                    ],
                                  ),
                                ),
                                Text(
                                  'M16 MCP Servers',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // M17 Skydive Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          _IconBox(
                            icon: Icons.cloud_sync_rounded,
                            color: c.accent,
                            bg: c.accentSoft,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'M17 Skydive (Mock theo TD-11)',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                    color: c.textPrimary,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'Trạng thái: ${_shareHub.skydiveState.name}',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: c.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          OutlinedButton(
                            onPressed: () =>
                                setState(() => _shareHub.disconnectSkydive()),
                            child: const Text('Ngắt kết nối'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // M18 Local Terminal Card
                  Card(
                    clipBehavior: Clip.antiAlias,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
                          child: Row(
                            children: [
                              Icon(Icons.terminal_rounded,
                                  size: 20, color: c.primary),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'M18 Terminal cục bộ (Không Root · TD-12)',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    fontSize: 14.5,
                                    color: c.textPrimary,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: c.terminalBg,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            '> $_terminalOutput',
                            style: TextStyle(
                              fontFamily: 'monospace',
                              fontSize: 13,
                              height: 1.45,
                              color: c.terminalText,
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Wrap(
                            spacing: 10,
                            runSpacing: 8,
                            children: [
                              FilledButton.icon(
                                onPressed: () {
                                  setState(() {
                                    _terminal.openSession();
                                    final res = _terminal.execute(
                                      const CommandSpec(
                                        task: AllowedShellTask.appVersion,
                                        userTriggered: true,
                                      ),
                                    );
                                    _terminalOutput = res.stdout;
                                  });
                                },
                                icon: const Icon(Icons.info_outline_rounded,
                                    size: 18),
                                label: const Text('Xem phiên bản'),
                              ),
                              OutlinedButton.icon(
                                onPressed: () {
                                  setState(() {
                                    _terminal.closeSession();
                                    _terminalOutput = 'Đã đóng phiên Terminal.';
                                  });
                                },
                                icon: const Icon(Icons.power_settings_new,
                                    size: 18),
                                label: const Text('Đóng phiên'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IconBox extends StatelessWidget {
  const _IconBox({
    required this.icon,
    required this.color,
    required this.bg,
  });

  final IconData icon;
  final Color color;
  final Color bg;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Icon(icon, color: color, size: 22),
    );
  }
}

class _MiniMetricBadge extends StatelessWidget {
  const _MiniMetricBadge({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = context.aiswerColors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.bgElevated,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: c.textSecondary),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: c.textSecondary,
            ),
          ),
        ],
      ),
    );
  }
}
