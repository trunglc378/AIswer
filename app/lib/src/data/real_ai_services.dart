import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../domain/interfaces/exercise_interfaces.dart';
import '../domain/models/exercise_models.dart';
import '../domain/models/m14_models.dart';
import 'in_memory_services.dart';

enum AiProviderType {
  gemini,
  openAiCompatible,
}

class AiProviderSettings {
  const AiProviderSettings({
    this.provider = AiProviderType.gemini,
    this.apiKey = '',
    this.modelId = 'gemini-2.0-flash',
    this.customBaseUrl = 'https://api.openai.com/v1',
  });

  final AiProviderType provider;
  final String apiKey;
  final String modelId;
  final String customBaseUrl;

  bool get hasApiKey => apiKey.trim().isNotEmpty;

  String get providerLabel => provider == AiProviderType.gemini
      ? 'Google Gemini API'
      : 'OpenAI / Compatible API';

  String get maskedKeyRef {
    final trimmed = apiKey.trim();
    if (trimmed.isEmpty) return 'NONE-OFFLINE';
    if (trimmed.length <= 8) return 'KEY-****';
    return '${trimmed.substring(0, 4)}...${trimmed.substring(trimmed.length - 4)}';
  }

  SolverConfig toSolverConfig() {
    if (!hasApiKey) {
      return const SolverConfig(
        targetId: 'in_memory_fake_ex_a',
        modelId: 'fake-model-vi-v1 (Mô phỏng)',
        maskedKeyRef: 'NONE-OFFLINE',
        estimatedCostVnd: 0,
        budgetCeilingVnd: 5000,
        sendImages: false,
        isSimulated: true,
      );
    }
    return SolverConfig(
      targetId: provider == AiProviderType.gemini
          ? 'generativelanguage.googleapis.com'
          : (Uri.tryParse(customBaseUrl)?.host ?? 'api.openai.com'),
      modelId: modelId.trim().isEmpty
          ? (provider == AiProviderType.gemini
              ? 'gemini-2.0-flash'
              : 'gpt-4o-mini')
          : modelId.trim(),
      maskedKeyRef: maskedKeyRef,
      estimatedCostVnd: 150,
      budgetCeilingVnd: 5000,
      sendImages: false,
      isSimulated: false,
    );
  }

  AiProviderSettings copyWith({
    AiProviderType? provider,
    String? apiKey,
    String? modelId,
    String? customBaseUrl,
  }) {
    return AiProviderSettings(
      provider: provider ?? this.provider,
      apiKey: apiKey ?? this.apiKey,
      modelId: modelId ?? this.modelId,
      customBaseUrl: customBaseUrl ?? this.customBaseUrl,
    );
  }
}

/// Persists AI provider settings locally on device using SharedPreferences.
class RealSettingsStorage {
  static const _kProvider = 'aiswer_ai_provider';
  static const _kApiKey = 'aiswer_ai_api_key';
  static const _kModelId = 'aiswer_ai_model_id';
  static const _kBaseUrl = 'aiswer_ai_base_url';

  Future<AiProviderSettings> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final providerStr = prefs.getString(_kProvider) ?? 'gemini';
      final provider = providerStr == 'openai'
          ? AiProviderType.openAiCompatible
          : AiProviderType.gemini;
      final apiKey = prefs.getString(_kApiKey) ?? '';
      final modelId = prefs.getString(_kModelId) ??
          (provider == AiProviderType.gemini
              ? 'gemini-2.0-flash'
              : 'gpt-4o-mini');
      final baseUrl =
          prefs.getString(_kBaseUrl) ?? 'https://api.openai.com/v1';
      return AiProviderSettings(
        provider: provider,
        apiKey: apiKey,
        modelId: modelId,
        customBaseUrl: baseUrl,
      );
    } catch (_) {
      return const AiProviderSettings();
    }
  }

  Future<void> save(AiProviderSettings settings) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(
        _kProvider,
        settings.provider == AiProviderType.gemini ? 'gemini' : 'openai',
      );
      await prefs.setString(_kApiKey, settings.apiKey.trim());
      await prefs.setString(_kModelId, settings.modelId.trim());
      await prefs.setString(_kBaseUrl, settings.customBaseUrl.trim());
    } catch (_) {
      // Ignore storage failures in headless unit test environments.
    }
  }
}

/// Real on-device offline OCR engine powered by Google ML Kit Text Recognition.
/// Falls back cleanly to rawText when a page has no local image file (e.g. manual input or sample).
class RealMlKitOcrEngine implements OcrEngine {
  @override
  String get engineLabel => 'ML Kit OCR cục bộ (Offline)';

  @override
  bool get isOfflineRealEngine => true;

  @override
  Future<OcrResult> recognizePage(ExercisePage page) async {
    final path = page.imagePath;
    if (path == null || path.isEmpty || kIsWeb) {
      return OcrResult(text: page.rawText, isSimulated: false);
    }

    final file = File(path);
    if (!file.existsSync()) {
      return OcrResult(text: page.rawText, isSimulated: false);
    }

    TextRecognizer? recognizer;
    try {
      recognizer = TextRecognizer(script: TextRecognitionScript.latin);
      final inputImage = InputImage.fromFilePath(path);
      final recognized = await recognizer.processImage(inputImage);
      final extracted = recognized.text.trim();
      if (extracted.isEmpty) {
        return const OcrResult(
          text: '',
          isSimulated: false,
          errorMessage: 'Không tìm thấy văn bản trong ảnh. Hãy chụp rõ nét hơn.',
        );
      }
      return OcrResult(text: extracted, isSimulated: false);
    } catch (e) {
      return OcrResult(
        text: page.rawText,
        isSimulated: false,
        errorMessage: 'Lỗi OCR thiết bị: $e',
      );
    } finally {
      await recognizer?.close();
    }
  }
}

/// Real ExerciseSolver that calls Google Gemini or OpenAI-compatible APIs when an API key is set,
/// and seamlessly falls back to InMemoryFakeExerciseSolver when running offline without a key.
class RealGeminiOpenAiSolver implements ExerciseSolver {
  RealGeminiOpenAiSolver({
    required this.settingsProvider,
    http.Client? httpClient,
    InMemoryFakeExerciseSolver? fallbackSolver,
  })  : _http = httpClient ?? http.Client(),
        _fallback = fallbackSolver ?? InMemoryFakeExerciseSolver();

  final AiProviderSettings Function() settingsProvider;
  final http.Client _http;
  final InMemoryFakeExerciseSolver _fallback;

  @override
  Future<SolveBatchResult> solveQuestions({
    required List<ExerciseQuestion> questions,
    required SolverConfig config,
    required ApprovalToken approval,
    required CancellationToken cancelToken,
  }) async {
    final settings = settingsProvider();
    if (!settings.hasApiKey || config.isSimulated) {
      return _fallback.solveQuestions(
        questions: questions,
        config: config,
        approval: approval,
        cancelToken: cancelToken,
      );
    }

    if (cancelToken.isCancelled) {
      return const SolveBatchResult(
        solutions: [],
        sentImageCount: 0,
        cancelled: true,
      );
    }

    final prompt = _buildBatchPrompt(questions);
    try {
      final rawText = settings.provider == AiProviderType.gemini
          ? await _callGemini(settings, prompt)
          : await _callOpenAiCompatible(settings, prompt);

      if (cancelToken.isCancelled) {
        return const SolveBatchResult(
          solutions: [],
          sentImageCount: 0,
          cancelled: true,
        );
      }

      final solutions = _parseSolutionsJson(rawText, questions);
      return SolveBatchResult(
        solutions: solutions,
        sentImageCount: 0,
        cancelled: false,
      );
    } catch (e) {
      return SolveBatchResult(
        solutions: questions
            .map(
              (q) => ExerciseSolution(
                questionId: q.id,
                questionVersion: q.version,
                answerText: '',
                explanation: '',
                isSimulated: false,
                errorMessage: 'Lỗi gọi AI: $e',
              ),
            )
            .toList(),
        sentImageCount: 0,
        cancelled: false,
      );
    }
  }

  String _buildBatchPrompt(List<ExerciseQuestion> questions) {
    final payload = questions
        .map(
          (q) => {
            'id': q.id,
            'type': q.type.name,
            'prompt': q.prompt,
            'options': q.options
                .map((o) => {'label': o.label, 'text': o.text})
                .toList(),
            'missingImage': q.missingImage,
          },
        )
        .toList();

    return '''
Bạn là trợ lý học tập AIswer. Hãy giải các câu hỏi sau bằng tiếng Việt chính xác, ngắn gọn và dễ hiểu.
Trả về DUY NHẤT một mảng JSON hợp lệ (không bọc markdown ```json), mỗi phần tử có dạng:
{"id": "Q1", "answer": "đáp án ngắn gọn", "explanation": "giải thích từng bước", "needsUserFix": false}
Nếu câu hỏi có "missingImage": true hoặc thiếu dữ kiện không thể giải, đặt "needsUserFix": true và giải thích lý do trong "explanation".

Danh sách câu hỏi:
${jsonEncode(payload)}
''';
  }

  Future<String> _callGemini(AiProviderSettings settings, String prompt) async {
    final model = settings.modelId.trim().isEmpty
        ? 'gemini-2.0-flash'
        : settings.modelId.trim();
    final uri = Uri.parse(
      'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=${settings.apiKey.trim()}',
    );
    final resp = await _http
        .post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'contents': [
              {
                'parts': [
                  {'text': prompt},
                ],
              },
            ],
            'generationConfig': {
              'temperature': 0.2,
            },
          }),
        )
        .timeout(const Duration(seconds: 45));

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception('HTTP ${resp.statusCode}: ${resp.body}');
    }
    final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
    final candidates = decoded['candidates'] as List<dynamic>?;
    if (candidates == null || candidates.isEmpty) {
      throw Exception('Gemini không trả về kết quả.');
    }
    final content = candidates.first['content'] as Map<String, dynamic>?;
    final parts = content?['parts'] as List<dynamic>?;
    final text = parts?.first['text'] as String?;
    if (text == null || text.trim().isEmpty) {
      throw Exception('Phản hồi Gemini trống.');
    }
    return text.trim();
  }

  Future<String> _callOpenAiCompatible(
    AiProviderSettings settings,
    String prompt,
  ) async {
    final base = settings.customBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
    final model = settings.modelId.trim().isEmpty
        ? 'gpt-4o-mini'
        : settings.modelId.trim();
    final uri = Uri.parse('$base/chat/completions');
    final resp = await _http
        .post(
          uri,
          headers: {
            'Content-Type': 'application/json',
            'Authorization': 'Bearer ${settings.apiKey.trim()}',
          },
          body: jsonEncode({
            'model': model,
            'temperature': 0.2,
            'messages': [
              {
                'role': 'system',
                'content': 'Bạn là trợ lý học tập AIswer, trả lời tiếng Việt.',
              },
              {'role': 'user', 'content': prompt},
            ],
          }),
        )
        .timeout(const Duration(seconds: 45));

    if (resp.statusCode < 200 || resp.statusCode >= 300) {
      throw Exception('HTTP ${resp.statusCode}: ${resp.body}');
    }
    final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
    final choices = decoded['choices'] as List<dynamic>?;
    if (choices == null || choices.isEmpty) {
      throw Exception('API không trả về kết quả.');
    }
    final msg = choices.first['message'] as Map<String, dynamic>?;
    return (msg?['content'] as String? ?? '').trim();
  }

  List<ExerciseSolution> _parseSolutionsJson(
    String rawText,
    List<ExerciseQuestion> questions,
  ) {
    final cleaned = rawText
        .replaceAll(RegExp(r'^```json\s*', multiLine: true), '')
        .replaceAll(RegExp(r'^```\s*', multiLine: true), '')
        .replaceAll(RegExp(r'```$', multiLine: true), '')
        .trim();

    try {
      final decoded = jsonDecode(cleaned);
      if (decoded is List) {
        final byId = <String, Map<String, dynamic>>{};
        for (final item in decoded) {
          if (item is Map<String, dynamic> && item['id'] is String) {
            byId[item['id'] as String] = item;
          }
        }
        return questions.map((q) {
          final row = byId[q.id];
          if (row == null) {
            return ExerciseSolution(
              questionId: q.id,
              questionVersion: q.version,
              answerText: '',
              explanation: 'AI không trả về lời giải cho câu ${q.id}.',
              isSimulated: false,
              needsUserFix: true,
            );
          }
          final answer = (row['answer'] ?? '').toString().trim();
          final explanation = (row['explanation'] ?? '').toString().trim();
          final needsFix = row['needsUserFix'] == true || answer.isEmpty;
          return ExerciseSolution(
            questionId: q.id,
            questionVersion: q.version,
            answerText: answer,
            explanation: explanation,
            isSimulated: false,
            needsUserFix: needsFix,
          );
        }).toList();
      }
    } catch (_) {
      // Fallback: attach raw response to first question if JSON parsing fails.
    }

    return questions
        .map(
          (q) => ExerciseSolution(
            questionId: q.id,
            questionVersion: q.version,
            answerText: 'Xem giải thích chi tiết',
            explanation: rawText,
            isSimulated: false,
          ),
        )
        .toList();
  }
}

/// Real multi-turn chat service for Tab 2 (Hội thoại & AI).
class RealChatService {
  RealChatService({http.Client? httpClient})
      : _http = httpClient ?? http.Client();

  final http.Client _http;

  Future<String> sendMessage({
    required AiProviderSettings settings,
    required String userMessage,
  }) async {
    if (!settings.hasApiKey) {
      return '[Mock M01/M02] Đã nhận câu hỏi cục bộ. Chưa nhập API Key nên đang chạy chế độ ngoại tuyến.';
    }

    try {
      if (settings.provider == AiProviderType.gemini) {
        final model = settings.modelId.trim().isEmpty
            ? 'gemini-2.0-flash'
            : settings.modelId.trim();
        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=${settings.apiKey.trim()}',
        );
        final resp = await _http
            .post(
              uri,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({
                'contents': [
                  {
                    'parts': [
                      {'text': userMessage},
                    ],
                  },
                ],
              }),
            )
            .timeout(const Duration(seconds: 30));

        if (resp.statusCode < 200 || resp.statusCode >= 300) {
          return 'Lỗi Gemini HTTP ${resp.statusCode}: vui lòng kiểm tra lại API Key hoặc Model ID.';
        }
        final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
        final candidates = decoded['candidates'] as List<dynamic>?;
        final text = candidates?.first['content']?['parts']?.first['text']
            as String?;
        return text?.trim() ?? 'Không nhận được phản hồi từ Gemini.';
      } else {
        final base =
            settings.customBaseUrl.trim().replaceAll(RegExp(r'/+$'), '');
        final model = settings.modelId.trim().isEmpty
            ? 'gpt-4o-mini'
            : settings.modelId.trim();
        final uri = Uri.parse('$base/chat/completions');
        final resp = await _http
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'Authorization': 'Bearer ${settings.apiKey.trim()}',
              },
              body: jsonEncode({
                'model': model,
                'messages': [
                  {'role': 'user', 'content': userMessage},
                ],
              }),
            )
            .timeout(const Duration(seconds: 30));

        if (resp.statusCode < 200 || resp.statusCode >= 300) {
          return 'Lỗi API HTTP ${resp.statusCode}: vui lòng kiểm tra lại API Key hoặc Base URL.';
        }
        final decoded = jsonDecode(resp.body) as Map<String, dynamic>;
        final choices = decoded['choices'] as List<dynamic>?;
        return (choices?.first['message']?['content'] as String? ?? '')
            .trim();
      }
    } catch (e) {
      return 'Không thể kết nối máy chủ AI: $e';
    }
  }
}
