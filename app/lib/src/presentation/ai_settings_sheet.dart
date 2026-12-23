import 'package:flutter/material.dart';

import '../data/real_ai_services.dart';
import 'theme/aiswer_theme.dart';

Future<AiProviderSettings?> showAiSettingsSheet(
  BuildContext context, {
  required AiProviderSettings current,
}) {
  return showModalBottomSheet<AiProviderSettings>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (ctx) => _AiSettingsSheet(initial: current),
  );
}

class _AiSettingsSheet extends StatefulWidget {
  const _AiSettingsSheet({required this.initial});

  final AiProviderSettings initial;

  @override
  State<_AiSettingsSheet> createState() => _AiSettingsSheetState();
}

class _AiSettingsSheetState extends State<_AiSettingsSheet> {
  late AiProviderType _provider;
  late TextEditingController _apiKeyCtrl;
  late TextEditingController _modelCtrl;
  late TextEditingController _baseUrlCtrl;
  bool _obscureKey = true;

  @override
  void initState() {
    super.initState();
    _provider = widget.initial.provider;
    _apiKeyCtrl = TextEditingController(text: widget.initial.apiKey);
    _modelCtrl = TextEditingController(text: widget.initial.modelId);
    _baseUrlCtrl = TextEditingController(text: widget.initial.customBaseUrl);
  }

  @override
  void dispose() {
    _apiKeyCtrl.dispose();
    _modelCtrl.dispose();
    _baseUrlCtrl.dispose();
    super.dispose();
  }

  void _switchProvider(AiProviderType next) {
    setState(() {
      _provider = next;
      if (next == AiProviderType.gemini) {
        if (_modelCtrl.text.trim().isEmpty ||
            _modelCtrl.text.startsWith('gpt-')) {
          _modelCtrl.text = 'gemini-2.0-flash';
        }
      } else {
        if (_modelCtrl.text.trim().isEmpty ||
            _modelCtrl.text.startsWith('gemini-')) {
          _modelCtrl.text = 'gpt-4o-mini';
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.aiswerColors;
    final bottomInset = MediaQuery.of(context).viewInsets.bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: c.borderSubtle,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: c.primarySoft,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(Icons.key_rounded, color: c.primary, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cấu hình AI & API Key',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.w800,
                          color: c.textPrimary,
                        ),
                      ),
                      Text(
                        'Lưu cục bộ trên thiết bị. Để trống để dùng chế độ Mock.',
                        style: TextStyle(fontSize: 12.5, color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Provider selector
            SegmentedButton<AiProviderType>(
              segments: const [
                ButtonSegment(
                  value: AiProviderType.gemini,
                  label: Text('Google Gemini'),
                  icon: Icon(Icons.auto_awesome_rounded, size: 18),
                ),
                ButtonSegment(
                  value: AiProviderType.openAiCompatible,
                  label: Text('OpenAI / Khác'),
                  icon: Icon(Icons.api_rounded, size: 18),
                ),
              ],
              selected: {_provider},
              onSelectionChanged: (set) => _switchProvider(set.first),
            ),
            const SizedBox(height: 14),

            // API Key input
            TextField(
              controller: _apiKeyCtrl,
              obscureText: _obscureKey,
              decoration: InputDecoration(
                labelText: 'API Key',
                hintText: _provider == AiProviderType.gemini
                    ? 'AIzaSy...'
                    : 'sk-...',
                prefixIcon: const Icon(Icons.vpn_key_outlined),
                suffixIcon: IconButton(
                  tooltip: _obscureKey ? 'Hiện khóa' : 'Ẩn khóa',
                  onPressed: () => setState(() => _obscureKey = !_obscureKey),
                  icon: Icon(
                    _obscureKey
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),

            // Model ID input
            TextField(
              controller: _modelCtrl,
              decoration: InputDecoration(
                labelText: 'Model ID',
                hintText: _provider == AiProviderType.gemini
                    ? 'gemini-2.0-flash'
                    : 'gpt-4o-mini',
                prefixIcon: const Icon(Icons.memory_rounded),
              ),
            ),

            if (_provider == AiProviderType.openAiCompatible) ...[
              const SizedBox(height: 12),
              TextField(
                controller: _baseUrlCtrl,
                decoration: const InputDecoration(
                  labelText: 'Base URL (tương thích OpenAI)',
                  hintText: 'https://api.openai.com/v1',
                  prefixIcon: Icon(Icons.link_rounded),
                ),
              ),
            ],
            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(
                        context,
                        widget.initial.copyWith(apiKey: ''),
                      );
                    },
                    child: const Text('Xóa khóa (Mock)'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton.icon(
                    onPressed: () {
                      Navigator.pop(
                        context,
                        AiProviderSettings(
                          provider: _provider,
                          apiKey: _apiKeyCtrl.text.trim(),
                          modelId: _modelCtrl.text.trim(),
                          customBaseUrl: _baseUrlCtrl.text.trim(),
                        ),
                      );
                    },
                    icon: const Icon(Icons.save_rounded),
                    label: const Text('Lưu cấu hình'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
