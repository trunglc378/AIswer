import 'package:flutter/material.dart';

import '../application/exercise_controller.dart';
import '../application/m14_gatekeeper.dart';
import '../modules/m01_m07_core.dart';
import '../modules/m08_m10_agent.dart';
import '../modules/m11_m13_android.dart';
import '../modules/m15_m18_extensions.dart';
import 'exercise_screen.dart';

class AiswerShell extends StatefulWidget {
  const AiswerShell({
    super.key,
    required this.exerciseController,
    required this.gatekeeper,
  });

  final ExerciseController exerciseController;
  final M14Gatekeeper gatekeeper;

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
  String _terminalOutput = 'Phiên Terminal đang đóng (không Root).';

  @override
  void dispose() {
    _chatInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      ExerciseScreen(controller: widget.exerciseController),
      _buildAiChatTab(),
      _buildAgentAndroidTab(),
      _buildExtensionsTab(),
    ];

    return Scaffold(
      body: IndexedStack(index: _selectedIndex, children: pages),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.assignment),
            label: 'Giải bài tập',
          ),
          NavigationDestination(icon: Icon(Icons.chat), label: 'Hội thoại'),
          NavigationDestination(icon: Icon(Icons.smart_toy), label: 'Tác vụ'),
          NavigationDestination(icon: Icon(Icons.extension), label: 'Mở rộng'),
        ],
      ),
    );
  }

  Widget _buildAiChatTab() {
    return Scaffold(
      appBar: AppBar(title: const Text('Hội thoại & AI (M01–M07)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'Hồ sơ AI hiện tại: ${_providers.activeProfile.name} (${_providers.activeProfile.maskedKeyRef})',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Text('Bộ nhớ đã duyệt (M04): ${_memory.items.length} mục'),
          Text(
            'Tài liệu cục bộ (M05): ${_knowledge.documents.length} tài liệu',
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _chatInput,
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              labelText: 'Nhập câu hỏi (chế độ Mock ngoại tuyến)',
            ),
          ),
          const SizedBox(height: 8),
          FilledButton(
            onPressed: () {
              final text = _chatInput.text.trim();
              if (text.isEmpty) return;
              setState(() {
                _conversation.addTurn(role: 'user', content: text);
                _conversation.addTurn(
                  role: 'assistant',
                  content: '[Mock M01/M02] Đã nhận câu hỏi cục bộ. Chưa kết nối mạng ngoài.',
                );
                _chatInput.clear();
              });
            },
            child: const Text('Gửi hội thoại cục bộ'),
          ),
          const SizedBox(height: 12),
          ..._conversation.turns.map(
            (t) => Card(
              child: ListTile(
                title: Text(t.role == 'user' ? 'Bạn' : 'AIswer'),
                subtitle: Text(t.content),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAgentAndroidTab() {
    return Scaffold(
      appBar: AppBar(title: const Text('Tác vụ & Android (M08–M13)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: ListTile(
              title: const Text('M08 Agent Planner'),
              subtitle: Text(
                'Trạng thái: ${_agent.state.name} · Bước đã chạy: ${_agent.executedSteps}',
              ),
              trailing: OutlinedButton(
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
                child: const Text('Chạy mẫu'),
              ),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('M10 Lịch & Phục hồi'),
              subtitle: Text(
                'Đã chạy không trùng: ${_scheduler.completedOperationIds.length}',
              ),
              trailing: OutlinedButton(
                onPressed: () => setState(() => _scheduler.stopAll()),
                child: const Text('Dừng lịch'),
              ),
            ),
          ),
          Card(
            child: ListTile(
              title: const Text('M13 Bảng nổi & Dừng khẩn'),
              subtitle: Text('Trạng thái: ${_overlay.status}'),
              trailing: FilledButton(
                onPressed: () => setState(() => _overlay.emergencyStop()),
                child: const Text('Dừng khẩn'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExtensionsTab() {
    return Scaffold(
      appBar: AppBar(title: const Text('Mở rộng & Hệ thống (M15–M18)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text(
            'M15 Plugins (${_plugins.plugins.length}) · M16 MCP (${_mcp.servers.length})',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          Card(
            child: ListTile(
              title: const Text('M17 Skydive (Mock theo TD-11)'),
              subtitle: Text('Trạng thái: ${_shareHub.skydiveState.name}'),
              trailing: OutlinedButton(
                onPressed: () => setState(() => _shareHub.disconnectSkydive()),
                child: const Text('Ngắt kết nối'),
              ),
            ),
          ),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'M18 Terminal cục bộ (Không Root · TD-12)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text(_terminalOutput),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    children: [
                      OutlinedButton(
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
                        child: const Text('Xem phiên bản'),
                      ),
                      OutlinedButton(
                        onPressed: () {
                          setState(() {
                            _terminal.closeSession();
                            _terminalOutput = 'Đã đóng phiên Terminal.';
                          });
                        },
                        child: const Text('Đóng phiên'),
                      ),
                    ],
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
