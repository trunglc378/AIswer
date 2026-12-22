import 'package:flutter/material.dart';

import 'src/application/exercise_controller.dart';
import 'src/application/m14_gatekeeper.dart';
import 'src/data/in_memory_services.dart';
import 'src/presentation/aiswer_shell.dart';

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

  @override
  void initState() {
    super.initState();
    _gatekeeper = M14Gatekeeper();
    _controller =
        widget.controller ??
        ExerciseController(
          ocrEngine: OfflineDemoOcrEngine(),
          solver: InMemoryFakeExerciseSolver(),
          draftWriter: FakeOfficialDraftApiWriter(),
          scriptExecutor: SafeAndroidScriptExecutor(),
          tempFileCleaner: InMemoryTempFileCleaner(),
          gatekeeper: _gatekeeper,
        );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AIswer',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
        useMaterial3: true,
      ),
      home: AiswerShell(
        exerciseController: _controller,
        gatekeeper: _gatekeeper,
      ),
    );
  }
}
