import 'package:flutter/material.dart';

import 'src/application/exercise_controller.dart';
import 'src/data/in_memory_services.dart';
import 'src/presentation/exercise_screen.dart';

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
  late final ExerciseController _controller;

  @override
  void initState() {
    super.initState();
    _controller =
        widget.controller ??
        ExerciseController(
          ocrEngine: OfflineDemoOcrEngine(),
          solver: InMemoryFakeExerciseSolver(),
          draftWriter: FakeOfficialDraftApiWriter(),
          scriptExecutor: SafeAndroidScriptExecutor(),
          tempFileCleaner: InMemoryTempFileCleaner(),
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
      home: ExerciseScreen(controller: _controller),
    );
  }
}
