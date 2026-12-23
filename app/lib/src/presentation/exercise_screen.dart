import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';

import '../application/exercise_controller.dart';
import '../data/android_automation_bridge.dart';
import '../domain/models/compatibility_models.dart';
import '../domain/models/exercise_models.dart';
import 'theme/aiswer_theme.dart';

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({
    super.key,
    required this.controller,
    this.onToggleTheme,
    this.isDarkMode = false,
    this.onOpenAiSettings,
    this.hasApiKey = false,
  });

  final ExerciseController controller;
  final VoidCallback? onToggleTheme;
  final bool isDarkMode;
  final VoidCallback? onOpenAiSettings;
  final bool hasApiKey;

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  final TextEditingController _manualInputController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  final AndroidAutomationBridge _androidBridge = AndroidAutomationBridge();

  @override
  void dispose() {
    _manualInputController.dispose();
    super.dispose();
  }

  Future<void> _pickImage(ImageSource source, ExerciseController ctrl) async {
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        imageQuality: 90,
      );
      if (picked != null) {
        ctrl.addImagePage(picked.path);
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Không thể mở ảnh/camera: $e')),
      );
    }
  }

  Future<void> _captureFromAppA(ExerciseController ctrl) async {
    final res = await _androidBridge.captureAppAText();
    if (!mounted) return;
    if (!res.ok || res.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            res.error ??
                'Không đọc được nội dung từ Ứng dụng A. Hãy bật quyền Trợ năng ở tab Tác vụ.',
          ),
        ),
      );
      return;
    }
    ctrl.addManualPage(res.text);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Đã tự động trích xuất đề từ ${res.packageId.isNotEmpty ? res.packageId : "Ứng dụng A"}.',
        ),
      ),
    );
  }

  Future<void> _autoFillIntoAppA(ExerciseController ctrl) async {
    final answers = ctrl.questions
        .where((q) => q.selectedForFill)
        .map((q) => q.userEditedAnswer ?? ctrl.solutions[q.id]?.answerText ?? '')
        .where((a) => a.trim().isNotEmpty)
        .toList();

    if (answers.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Chưa có đáp án nào được chọn để điền vào Ứng dụng A.'),
        ),
      );
      return;
    }

    final res = await _androidBridge.autoFillAppA(answers);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          res.ok
              ? 'Đã tự động điền ${res.filledCount} đáp án vào Ứng dụng A (chưa nộp bài).'
              : (res.error ?? 'Không thể tự động điền vào Ứng dụng A.'),
        ),
      ),
    );
  }

  Future<void> _pasteFromClipboard() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text?.trim() ?? '';
    if (text.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Clipboard hiện đang trống.')),
      );
      return;
    }
    setState(() {
      _manualInputController.text = text;
    });
  }

  @override
  Widget build(BuildContext context) {
    final c = context.aiswerColors;
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        return Scaffold(
          appBar: AppBar(
            titleSpacing: 16,
            title: Row(
              children: [
                Container(
                  width: 32,
                  height: 32,
                  decoration: BoxDecoration(
                    color: c.primarySoft,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: c.primary.withOpacity(0.25)),
                  ),
                  child: Icon(
                    Icons.auto_stories_rounded,
                    size: 18,
                    color: c.primary,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'AIswer · Giải bài tập',
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            actions: [
              if (ctrl.isProcessing)
                Padding(
                  padding: const EdgeInsets.only(right: 4),
                  child: TextButton.icon(
                    onPressed: ctrl.cancelCurrentOperation,
                    icon: Icon(Icons.stop_circle_outlined, color: c.danger),
                    label: Text('Hủy', style: TextStyle(color: c.danger)),
                  ),
                ),
              if (widget.onOpenAiSettings != null)
                IconButton(
                  tooltip: 'Cài đặt AI & API Key',
                  onPressed: widget.onOpenAiSettings,
                  icon: Icon(
                    widget.hasApiKey
                        ? Icons.vpn_key_rounded
                        : Icons.vpn_key_outlined,
                    color: widget.hasApiKey ? c.success : null,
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
              const SizedBox(width: 4),
            ],
          ),
          body: Column(
            children: [
              _InteractiveStepHeader(
                currentStep: ctrl.step,
                onSelect: ctrl.goToStep,
              ),
              if (ctrl.isProcessing)
                LinearProgressIndicator(
                  minHeight: 3,
                  backgroundColor: c.primarySoft,
                  valueColor: AlwaysStoppedAnimation<Color>(c.primary),
                ),
              if (ctrl.statusMessage != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 10, 16, 2),
                  child: _StatusBanner(message: ctrl.statusMessage!),
                ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  switchInCurve: Curves.easeOutCubic,
                  switchOutCurve: Curves.easeInCubic,
                  child: SingleChildScrollView(
                    key: ValueKey<ExerciseFlowStep>(ctrl.step),
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: _buildStepBody(context, ctrl),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildStepBody(BuildContext context, ExerciseController ctrl) {
    switch (ctrl.step) {
      case ExerciseFlowStep.addPages:
        return _buildAddPagesStep(context, ctrl);
      case ExerciseFlowStep.reviewQuestions:
        return _buildReviewQuestionsStep(context, ctrl);
      case ExerciseFlowStep.approveAndSolve:
        return _buildApproveSolveStep(context, ctrl);
      case ExerciseFlowStep.reviewSolutionsAndFill:
        return _buildSolutionsStep(context, ctrl);
      case ExerciseFlowStep.handover:
        return _buildHandoverStep(context, ctrl);
    }
  }

  // ---------------------------------------------------------------------------
  // BƯỚC 1: THÊM & SẮP XẾP TRANG
  // ---------------------------------------------------------------------------
  Widget _buildAddPagesStep(BuildContext context, ExerciseController ctrl) {
    final c = context.aiswerColors;
    final hasDuplicates = ctrl.pages.any((p) => p.isDuplicate);
    final duplicateCount = ctrl.pages.where((p) => p.isDuplicate).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          title: 'Bước 1: Thêm & sắp xếp trang bài tập',
          subtitle: 'Nạp ảnh/văn bản nhiều trang, loại bỏ trang trùng và sắp thứ tự trước khi OCR.',
          badgeText: ctrl.ocrEngine.engineLabel,
          badgeIcon: Icons.memory_rounded,
        ),
        const SizedBox(height: 16),

        // Quick Action Bento Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(Icons.bolt_rounded, size: 18, color: c.primary),
                    const SizedBox(width: 6),
                    Text(
                      'Thao tác nhanh',
                      style: TextStyle(
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 10,
                  runSpacing: 10,
                  children: [
                    FilledButton.icon(
                      onPressed: () => _captureFromAppA(ctrl),
                      icon: const Icon(Icons.auto_awesome_motion_rounded),
                      label: const Text('Đọc/Chụp tự động App A'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.camera, ctrl),
                      icon: const Icon(Icons.camera_alt_rounded),
                      label: const Text('Chụp ảnh đề'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => _pickImage(ImageSource.gallery, ctrl),
                      icon: const Icon(Icons.photo_library_rounded),
                      label: const Text('Chọn ảnh'),
                    ),
                    OutlinedButton.icon(
                      onPressed: ctrl.loadSamplePages,
                      icon: const Icon(Icons.collections_bookmark_rounded),
                      label: const Text('Nạp bộ đề mẫu (3 trang + trùng)'),
                    ),
                    if (hasDuplicates)
                      OutlinedButton.icon(
                        onPressed: ctrl.removeDuplicatePages,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: c.warning,
                          side: BorderSide(color: c.warning.withOpacity(0.5)),
                          backgroundColor: c.warningSoft.withOpacity(0.4),
                        ),
                        icon: const Icon(Icons.delete_sweep_rounded),
                        label: const Text('Xóa trang trùng'),
                      ),
                  ],
                ),
                if (hasDuplicates) ...[
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Icon(Icons.info_outline_rounded, size: 15, color: c.warning),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Phát hiện $duplicateCount trang trùng lặp. Nên xóa để OCR nhanh và chính xác hơn.',
                          style: TextStyle(fontSize: 12, color: c.warning),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),

        // Manual Input Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextField(
                  controller: _manualInputController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Hoặc nhập tay nội dung trang',
                    hintText: 'Ví dụ: Câu 1: Thủ đô Việt Nam là gì? A. Hà Nội...',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _pasteFromClipboard,
                      icon: const Icon(Icons.content_paste_rounded, size: 18),
                      label: const Text('Dán từ Clipboard'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () {
                        final text = _manualInputController.text;
                        if (text.trim().isEmpty) return;
                        ctrl.addManualPage(text);
                        _manualInputController.clear();
                      },
                      icon: const Icon(Icons.add_circle_outline_rounded, size: 18),
                      label: const Text('Thêm trang nhập tay'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),

        // Pages List or Empty State
        Row(
          children: [
            Text(
              'Danh sách trang (${ctrl.pages.length})',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const Spacer(),
            if (ctrl.pages.isNotEmpty)
              Text(
                'Nhấn mũi tên để đổi thứ tự',
                style: TextStyle(fontSize: 12, color: c.textMuted),
              ),
          ],
        ),
        const SizedBox(height: 10),
        if (ctrl.pages.isEmpty)
          const _EmptyStateCard(
            icon: Icons.note_add_outlined,
            title: 'Chưa có trang bài tập nào',
            description:
                'Hãy nhấn "Nạp bộ đề mẫu (3 trang + trùng)" để trải nghiệm nhanh hoặc nhập tay nội dung ở trên.',
          )
        else
          ...List.generate(ctrl.pages.length, (i) {
            final page = ctrl.pages[i];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(14),
                  side: BorderSide(
                    color: page.isDuplicate
                        ? c.warning.withOpacity(0.6)
                        : c.borderSubtle,
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: page.isDuplicate ? c.warningSoft : c.primarySoft,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '#${page.order}',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: page.isDuplicate ? c.warning : c.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Wrap(
                              spacing: 8,
                              runSpacing: 4,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: [
                                Text(
                                  'Trang ${page.order} (${page.id})',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: c.textPrimary,
                                  ),
                                ),
                                if (page.isDuplicate)
                                  _StatusPill(
                                    label: 'TRÙNG LẶP',
                                    color: c.warning,
                                    bg: c.warningSoft,
                                  ),
                              ],
                            ),
                            const SizedBox(height: 4),
                            Text(
                              page.rawText.trim(),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 13,
                                height: 1.4,
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 4),
                      IconButton(
                        tooltip: 'Đưa lên trên',
                        onPressed: i > 0 ? () => ctrl.movePageUp(i) : null,
                        icon: const Icon(Icons.arrow_upward_rounded),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        const SizedBox(height: 16),

        // Primary CTA
        FilledButton.icon(
          onPressed: ctrl.pages.isEmpty || ctrl.isProcessing
              ? null
              : ctrl.runOfflineOcrAndParse,
          icon: const Icon(Icons.document_scanner_rounded),
          label: const Text('Chạy OCR cục bộ & Phân loại câu'),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // BƯỚC 2: DUYỆT ĐỀ & SỬA OCR
  // ---------------------------------------------------------------------------
  Widget _buildReviewQuestionsStep(
    BuildContext context,
    ExerciseController ctrl,
  ) {
    final c = context.aiswerColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          title: 'Bước 2: Duyệt đề (Đã nhập ${ctrl.questions.length} câu)',
          subtitle:
              'Kiểm tra và sửa OCR trước khi gửi giải. Sửa đề sẽ tự động hủy duyệt cũ.',
        ),
        const SizedBox(height: 14),
        if (ctrl.questions.isEmpty)
          const _EmptyStateCard(
            icon: Icons.quiz_outlined,
            title: 'Chưa có câu hỏi nào',
            description: 'Hãy quay lại Bước 1 và chạy OCR cục bộ để trích xuất câu hỏi.',
          )
        else
          ...ctrl.questions.map((q) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          _StatusPill(
                            label: q.id,
                            color: c.primary,
                            bg: c.primarySoft,
                          ),
                          const SizedBox(width: 8),
                          _StatusPill(
                            label: _questionTypeLabel(q.type),
                            color: c.info,
                            bg: c.infoSoft,
                          ),
                          const Spacer(),
                          if (q.missingImage) ...[
                            _StatusPill(
                              label: 'Thiếu hình',
                              color: c.warning,
                              bg: c.warningSoft,
                              icon: Icons.image_not_supported_outlined,
                            ),
                            const SizedBox(width: 4),
                          ],
                          IconButton(
                            tooltip: 'Sửa nội dung câu hỏi',
                            visualDensity: VisualDensity.compact,
                            onPressed: () =>
                                _showEditPromptDialog(context, ctrl, q),
                            icon: Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: c.textSecondary,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Text(
                        q.prompt,
                        style: TextStyle(
                          fontSize: 15,
                          height: 1.5,
                          fontWeight: FontWeight.w500,
                          color: c.textPrimary,
                        ),
                      ),
                      if (q.options.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: c.bgElevated,
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: q.options.map((o) {
                              return Padding(
                                padding: const EdgeInsets.symmetric(vertical: 3),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 22,
                                      height: 22,
                                      alignment: Alignment.center,
                                      decoration: BoxDecoration(
                                        color: c.bgSurface,
                                        borderRadius: BorderRadius.circular(6),
                                        border: Border.all(color: c.borderSubtle),
                                      ),
                                      child: Text(
                                        o.label,
                                        style: TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w700,
                                          color: c.primary,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        o.text,
                                        style: TextStyle(
                                          fontSize: 14,
                                          height: 1.4,
                                          color: c.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            );
          }),
        const SizedBox(height: 12),
        FilledButton.icon(
          onPressed: ctrl.questions.isEmpty
              ? null
              : () {
                  ctrl.buildSolvePreview();
                  ctrl.goToStep(ExerciseFlowStep.approveAndSolve);
                },
          icon: const Icon(Icons.verified_user_rounded),
          label: const Text('Tiếp tục sang M14 Duyệt giải'),
        ),
      ],
    );
  }

  Future<void> _showEditPromptDialog(
    BuildContext context,
    ExerciseController ctrl,
    ExerciseQuestion q,
  ) async {
    final editCtrl = TextEditingController(text: q.prompt);
    final saved = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Sửa đề ${q.id}'),
        content: TextField(
          controller: editCtrl,
          maxLines: 4,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nội dung câu hỏi',
            helperText: 'Lưu thay đổi sẽ hủy bản duyệt M14 cũ.',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, editCtrl.text.trim()),
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
    editCtrl.dispose();
    if (saved != null && saved.isNotEmpty && saved != q.prompt) {
      ctrl.editQuestionPrompt(q.id, saved);
    }
  }

  // ---------------------------------------------------------------------------
  // BƯỚC 3: M14 KIỂM DUYỆT TRƯỚC KHI GIẢI
  // ---------------------------------------------------------------------------
  Widget _buildApproveSolveStep(BuildContext context, ExerciseController ctrl) {
    final c = context.aiswerColors;
    final cfg = ctrl.solverConfig;
    final ratio = cfg.budgetCeilingVnd > 0
        ? (cfg.estimatedCostVnd / cfg.budgetCeilingVnd).clamp(0.0, 1.0)
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeader(
          title: 'Bước 3: M14 Kiểm duyệt trước khi Giải toàn bộ',
          subtitle: 'Xác nhận đích xử lý và chi phí trước khi thực thi.',
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: ctrl.cancelCurrentOperation,
                child: const Text('Hủy'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: FilledButton.icon(
                onPressed: ctrl.isProcessing
                    ? null
                    : () => ctrl.approveAndSolve(userConfirmed: true),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Duyệt & Giải toàn bộ'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(Icons.shield_rounded, color: c.primary, size: 20),
                    const SizedBox(width: 8),
                    Text(
                      'Phiếu kiểm duyệt M14',
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                        color: c.textPrimary,
                      ),
                    ),
                    const Spacer(),
                    if (cfg.isSimulated)
                      _StatusPill(
                        label: 'MÔ PHỎNG',
                        color: c.info,
                        bg: c.infoSoft,
                      ),
                  ],
                ),
                const SizedBox(height: 8),
                const Divider(),
                const SizedBox(height: 6),
                _InfoRow(label: 'Đích xử lý', value: cfg.targetId),
                _InfoRow(label: 'Model', value: cfg.modelId),
                _InfoRow(label: 'Khóa (đã che)', value: cfg.maskedKeyRef),
                _InfoRow(
                  label: 'Số câu gửi',
                  value: '${ctrl.questions.length} câu',
                ),
                _InfoRow(
                  label: 'Gửi ảnh',
                  value: cfg.sendImages ? 'Có' : 'Không (chỉ gửi chữ)',
                ),
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.bgElevated,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Text(
                            'Chi phí dự kiến',
                            style: TextStyle(
                              fontSize: 13,
                              color: c.textSecondary,
                            ),
                          ),
                          const Spacer(),
                          Text(
                            '${cfg.estimatedCostVnd.toStringAsFixed(0)} đ / Trần ${cfg.budgetCeilingVnd.toStringAsFixed(0)} đ',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: c.textPrimary,
                              fontFeatures: const [
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 7,
                          backgroundColor: c.borderSubtle,
                          valueColor: AlwaysStoppedAnimation<Color>(c.primary),
                        ),
                      ),
                    ],
                  ),
                ),
                if (cfg.isSimulated) ...[
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.offline_bolt_rounded, size: 16, color: c.info),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          'Nhãn mô phỏng: Bộ giải giả lập trong bộ nhớ, không gọi mạng.',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                            color: c.info,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // BƯỚC 4: XEM LỜI GIẢI, SAO CHÉP & ĐIỀN NHÁP
  // ---------------------------------------------------------------------------
  Widget _buildSolutionsStep(BuildContext context, ExerciseController ctrl) {
    final c = context.aiswerColors;
    final hasErrors = ctrl.questions.any(
      (q) => q.status == QuestionWorkflowStatus.error,
    );
    final selectedCount = ctrl.questions.where((q) => q.selectedForFill).length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SectionHeader(
          title: 'Bước 4: Xem lời giải, sao chép & điền nháp',
          subtitle:
              'Chọn các câu muốn điền nháp hoặc sao chép nhanh. Không bao giờ tự động nộp.',
          badgeText: 'Đã chọn $selectedCount/${ctrl.questions.length} câu',
          badgeIcon: Icons.check_box_outlined,
        ),
        const SizedBox(height: 14),

        // App Compatibility Selector Card
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                DropdownButtonFormField<AppCompatibilityProfile>(
                  isExpanded: true,
                  value: ctrl.selectedProfile,
                  decoration: const InputDecoration(
                    labelText: 'Hồ sơ ứng dụng Android đích',
                    prefixIcon: Icon(Icons.android_rounded),
                  ),
                  items: ctrl.profiles
                      .map(
                        (p) => DropdownMenuItem(
                          value: p,
                          child: Text(
                            '${p.appName} (${p.packageId})',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      )
                      .toList(),
                  onChanged: (p) {
                    if (p != null) ctrl.selectAppProfile(p);
                  },
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: ctrl.selectedProfile.supportedModes.map((m) {
                    return _StatusPill(
                      label: m.name,
                      color: c.primary,
                      bg: c.primarySoft,
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),

        if (hasErrors)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: OutlinedButton.icon(
              onPressed: ctrl.retryFailedQuestions,
              style: OutlinedButton.styleFrom(
                foregroundColor: c.danger,
                side: BorderSide(color: c.danger.withOpacity(0.5)),
              ),
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Thử lại riêng các câu lỗi'),
            ),
          ),

        // Solution Cards
        ...ctrl.questions.map((q) {
          final sol = ctrl.solutions[q.id];
          final answer = q.userEditedAnswer ?? sol?.answerText ?? '(Chưa có)';
          final statusColor = _statusColor(c, q.status);
          final statusBg = _statusBg(c, q.status);

          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: q.selectedForFill,
                          onChanged: (v) =>
                              ctrl.toggleSelectForFill(q.id, v ?? false),
                        ),
                        Text(
                          q.id,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: c.textPrimary,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _StatusPill(
                          label: q.status.name,
                          color: statusColor,
                          bg: statusBg,
                        ),
                        const Spacer(),
                        IconButton(
                          tooltip: 'Sao chép đáp án',
                          onPressed: () {
                            Clipboard.setData(ClipboardData(text: answer));
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Đã sao chép đáp án ${q.id}'),
                                duration: const Duration(seconds: 2),
                              ),
                            );
                          },
                          icon: Icon(
                            Icons.copy_rounded,
                            size: 20,
                            color: c.primary,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: c.bgElevated,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: c.borderSubtle),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Đáp án: $answer',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                              color: c.textPrimary,
                            ),
                          ),
                          if (sol != null && sol.explanation.isNotEmpty) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Giải thích: ${sol.explanation}',
                              style: TextStyle(
                                fontSize: 13.5,
                                height: 1.45,
                                color: c.textSecondary,
                              ),
                            ),
                          ],
                          if (sol?.errorMessage != null) ...[
                            const SizedBox(height: 6),
                            Text(
                              'Lỗi: ${sol!.errorMessage}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                color: c.danger,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),

        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () => _autoFillIntoAppA(ctrl),
          icon: const Icon(Icons.auto_fix_high_rounded),
          label: const Text('Tự động điền vào Ứng dụng A (không nộp)'),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: ctrl.finishAndHandover,
          icon: const Icon(Icons.assignment_turned_in_rounded),
          label: const Text('Bàn giao để tự kiểm tra & tự nộp'),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------------------
  // BƯỚC 5: BÀN GIAO CHO NGƯỜI DÙNG
  // ---------------------------------------------------------------------------
  Widget _buildHandoverStep(BuildContext context, ExerciseController ctrl) {
    final c = context.aiswerColors;
    final missingCount = ctrl.questions
        .where(
          (q) =>
              q.status == QuestionWorkflowStatus.needsReview ||
              q.status == QuestionWorkflowStatus.error ||
              q.status == QuestionWorkflowStatus.unsolved,
        )
        .length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const _SectionHeader(
          title: 'Bước 5: Bàn giao cho người dùng',
          subtitle: 'Phiên hỗ trợ đã kết thúc an toàn và thu hồi quyền thao tác.',
        ),
        const SizedBox(height: 14),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: c.successSoft,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(
                        Icons.verified_rounded,
                        color: c.success,
                        size: 26,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Bàn giao hoàn tất',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w700,
                              color: c.textPrimary,
                            ),
                          ),
                          Text(
                            'Dữ liệu tạm đã được dọn sạch',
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
                const SizedBox(height: 16),
                const Divider(),
                const SizedBox(height: 12),
                _InfoRow(
                  label: 'Tổng số câu đã nhập',
                  value: '${ctrl.questions.length}',
                ),
                _InfoRow(
                  label: 'Số câu cần kiểm tra thêm / thiếu dữ kiện',
                  value: '$missingCount',
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 5),
                  child: Text(
                    'Số lần gọi Nộp bài: ${ctrl.totalSubmitCalls} (luôn = 0)',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: c.success,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ),
                _InfoRow(
                  label: 'Số lần gửi phím Enter',
                  value: '${ctrl.totalEnterKeys} (luôn = 0)',
                ),
                _InfoRow(
                  label: 'Tệp tạm còn lại',
                  value: '${ctrl.tempFileCleaner.trackedFiles.length}',
                ),
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: c.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: c.primary.withOpacity(0.25),
                    ),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.handshake_rounded, color: c.primary, size: 20),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'AIswer đã thu hồi toàn bộ quyền thao tác. Vui lòng mở ứng dụng gốc để tự kiểm tra và tự nhấn Nộp.',
                          style: TextStyle(
                            fontSize: 13.5,
                            height: 1.45,
                            fontWeight: FontWeight.w600,
                            color: c.textPrimary,
                          ),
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
    );
  }

  String _questionTypeLabel(QuestionType type) {
    switch (type) {
      case QuestionType.singleChoice:
        return 'Trắc nghiệm 1 đáp án';
      case QuestionType.multipleChoice:
        return 'Nhiều đáp án';
      case QuestionType.trueFalse:
        return 'Đúng / Sai';
      case QuestionType.fillInBlank:
        return 'Điền khuyết';
      case QuestionType.essay:
        return 'Tự luận';
    }
  }

  Color _statusColor(AiswerColors c, QuestionWorkflowStatus status) {
    switch (status) {
      case QuestionWorkflowStatus.solved:
      case QuestionWorkflowStatus.approved:
      case QuestionWorkflowStatus.filled:
        return c.success;
      case QuestionWorkflowStatus.error:
        return c.danger;
      case QuestionWorkflowStatus.needsReview:
        return c.warning;
      case QuestionWorkflowStatus.unsolved:
        return c.textMuted;
    }
  }

  Color _statusBg(AiswerColors c, QuestionWorkflowStatus status) {
    switch (status) {
      case QuestionWorkflowStatus.solved:
      case QuestionWorkflowStatus.approved:
      case QuestionWorkflowStatus.filled:
        return c.successSoft;
      case QuestionWorkflowStatus.error:
        return c.dangerSoft;
      case QuestionWorkflowStatus.needsReview:
        return c.warningSoft;
      case QuestionWorkflowStatus.unsolved:
        return c.bgElevated;
    }
  }
}

// =============================================================================
// REUSABLE UI COMPONENTS
// =============================================================================

class _InteractiveStepHeader extends StatelessWidget {
  const _InteractiveStepHeader({
    required this.currentStep,
    required this.onSelect,
  });

  final ExerciseFlowStep currentStep;
  final ValueChanged<ExerciseFlowStep> onSelect;

  @override
  Widget build(BuildContext context) {
    final c = context.aiswerColors;
    final steps = ExerciseFlowStep.values;
    final currentIndex = steps.indexOf(currentStep);
    const labels = {
      ExerciseFlowStep.addPages: 'Trang',
      ExerciseFlowStep.reviewQuestions: 'Duyệt đề',
      ExerciseFlowStep.approveAndSolve: 'M14 Giải',
      ExerciseFlowStep.reviewSolutionsAndFill: 'Lời giải',
      ExerciseFlowStep.handover: 'Bàn giao',
    };

    return Container(
      decoration: BoxDecoration(
        color: c.bgSurface,
        border: Border(bottom: BorderSide(color: c.borderSubtle)),
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        child: Row(
          children: List.generate(steps.length, (index) {
            final step = steps[index];
            final isActive = index == currentIndex;
            final isDone = index < currentIndex;

            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => onSelect(step),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: isActive
                        ? c.primary
                        : isDone
                            ? c.primarySoft
                            : c.bgElevated,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: isActive
                          ? c.primary
                          : isDone
                              ? c.primary.withOpacity(0.35)
                              : c.borderSubtle,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 20,
                        height: 20,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: isActive
                              ? Colors.white.withOpacity(0.22)
                              : isDone
                                  ? c.primary
                                  : c.bgSurface,
                        ),
                        child: isDone
                            ? const Icon(
                                Icons.check_rounded,
                                size: 13,
                                color: Colors.white,
                              )
                            : Text(
                                '${index + 1}',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isActive
                                      ? Colors.white
                                      : c.textSecondary,
                                ),
                              ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        labels[step]!,
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight:
                              isActive ? FontWeight.w700 : FontWeight.w600,
                          color: isActive
                              ? Colors.white
                              : isDone
                                  ? c.primary
                                  : c.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader({
    required this.title,
    required this.subtitle,
    this.badgeText,
    this.badgeIcon,
  });

  final String title;
  final String subtitle;
  final String? badgeText;
  final IconData? badgeIcon;

  @override
  Widget build(BuildContext context) {
    final c = context.aiswerColors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (badgeText != null) ...[
          _StatusPill(
            label: badgeText!,
            color: c.primary,
            bg: c.primarySoft,
            icon: badgeIcon,
          ),
          const SizedBox(height: 8),
        ],
        Text(
          title,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.3,
            color: c.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          subtitle,
          style: TextStyle(
            fontSize: 13.5,
            height: 1.45,
            color: c.textSecondary,
          ),
        ),
      ],
    );
  }
}

class _StatusBanner extends StatelessWidget {
  const _StatusBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final c = context.aiswerColors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: c.infoSoft,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: c.info.withOpacity(0.35)),
      ),
      child: Row(
        children: [
          Icon(Icons.info_rounded, size: 18, color: c.info),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              message,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: c.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
    required this.bg,
    this.icon,
  });

  final String label;
  final Color color;
  final Color bg;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  const _EmptyStateCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final c = context.aiswerColors;
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 28),
        child: Column(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: c.bgElevated,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 26, color: c.textMuted),
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: c.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              description,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 13,
                height: 1.45,
                color: c.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final c = context.aiswerColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              label,
              style: TextStyle(fontSize: 13.5, color: c.textSecondary),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 6,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                color: c.textPrimary,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
