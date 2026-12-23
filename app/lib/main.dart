import 'package:flutter/material.dart';

import 'src/application/exercise_controller.dart';
import 'src/application/m14_gatekeeper.dart';
import 'src/data/in_memory_services.dart';
import 'src/data/real_ai_services.dart';
import 'src/presentation/aiswer_shell.dart';
import 'src/presentation/theme/aiswer_theme.dart';

void main() {
  runApp(const AiswerApp());
}

class AiswerApp extends StatefulWidget {
  const AiswerApp({super.key, this.controller});

  final ExerciseController? controller;

  @override
  State<AiswerApp> createState() => _AiswerAppState();
}

class _AiswerAppState extends State<AiswerApp> {
  late final M14Gatekeeper _gatekeeper;
  late final ExerciseController _controller;
  final RealSettingsStorage _settingsStorage = RealSettingsStorage();
  AiProviderSettings _aiSettings = const AiProviderSettings();
  ThemeMode _themeMode = ThemeMode.light;

  @override
  void initState() {
    super.initState();
    _gatekeeper = M14Gatekeeper();
    _controller =
        widget.controller ??
        ExerciseController(
          ocrEngine: RealMlKitOcrEngine(),
          solver: RealGeminiOpenAiSolver(settingsProvider: () => _aiSettings),
          draftWriter: FakeOfficialDraftApiWriter(),
          scriptExecutor: SafeAndroidScriptExecutor(),
          tempFileCleaner: InMemoryTempFileCleaner(),
          gatekeeper: _gatekeeper,
        );
    _loadSavedSettings();
  }

  Future<void> _loadSavedSettings() async {
    final loaded = await _settingsStorage.load();
    if (!mounted) return;
    setState(() {
      _aiSettings = loaded;
    });
    _controller.updateSolverConfig(loaded.toSolverConfig());
  }

  Future<void> _updateAiSettings(AiProviderSettings next) async {
    setState(() {
      _aiSettings = next;
    });
    await _settingsStorage.save(next);
    _controller.updateSolverConfig(next.toSolverConfig());
  }

  void _toggleTheme() {
    setState(() {
      _themeMode =
          _themeMode == ThemeMode.light ? ThemeMode.dark : ThemeMode.light;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AIswer',
      debugShowCheckedModeBanner: false,
      theme: AiswerTheme.light(),
      darkTheme: AiswerTheme.dark(),
      themeMode: _themeMode,
      home: AiswerShell(
        exerciseController: _controller,
        gatekeeper: _gatekeeper,
        aiSettings: _aiSettings,
        onUpdateAiSettings: _updateAiSettings,
        onToggleTheme: _toggleTheme,
        isDarkMode: _themeMode == ThemeMode.dark,
      ),
    );
  }
}
