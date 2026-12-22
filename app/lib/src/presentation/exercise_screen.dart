import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../application/exercise_controller.dart';
import '../domain/models/compatibility_models.dart';
import '../domain/models/exercise_models.dart';

class ExerciseScreen extends StatefulWidget {
  const ExerciseScreen({super.key, required this.controller});

  final ExerciseController controller;

  @override
  State<ExerciseScreen> createState() => _ExerciseScreenState();
}

class _ExerciseScreenState extends State<ExerciseScreen> {
  final TextEditingController _manualInputController = TextEditingController();

  @override
  void dispose() {
    _manualInputController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.controller,
      builder: (context, _) {
        final ctrl = widget.controller;
        return Scaffold(
          appBar: AppBar(
            title: const Text('AIswer · Giải bài tập'),
            actions: [
              if (ctrl.isProcessing)
                TextButton.icon(
                  onPressed: ctrl.cancelCurrentOperation,
                  icon: const Icon(Icons.cancel),
                  label: const Text('Hủy'),
                ),
            ],
          ),
          body: Column(
            children: [
              _StepHeader(currentStep: ctrl.step, onSelect: ctrl.goToStep),
              if (ctrl.statusMessage != null)
                MaterialBanner(
                  content: Text(ctrl.statusMessage!),
                  actions: const [SizedBox.shrink()],
                ),
              if (ctrl.isProcessing) const LinearProgressIndicator(),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: _buildStepBody(context, ctrl),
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

  Widget _buildAddPagesStep(BuildContext context, ExerciseController ctrl) {
    final hasDuplicates = ctrl.pages.any((p) => p.isDuplicate);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Bước 1: Thêm & sắp xếp trang bài tập',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text('Bộ OCR hiện tại: ${ctrl.ocrEngine.engineLabel}'),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.icon(
              onPressed: ctrl.loadSamplePages,
              icon: const Icon(Icons.collections),
              label: const Text('Nạp bộ đề mẫu (3 trang + trùng)'),
            ),
            if (hasDuplicates)
              OutlinedButton.icon(
                onPressed: ctrl.removeDuplicatePages,
                icon: const Icon(Icons.delete_sweep),
                label: const Text('Xóa trang trùng'),
              ),
          ],
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _manualInputController,
          maxLines: 3,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            labelText: 'Hoặc nhập tay nội dung trang',
            hintText: 'Ví dụ: Câu 1: ...',
          ),
        ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerRight,
          child: OutlinedButton(
            onPressed: () {
              ctrl.addManualPage(_manualInputController.text);
              _manualInputController.clear();
            },
            child: const Text('Thêm trang nhập tay'),
          ),
        ),
        const SizedBox(height: 12),
        if (ctrl.pages.isEmpty)
          const Text('Chưa có trang nào. Hãy nạp bộ đề mẫu hoặc nhập tay.')
        else
          ...List.generate(ctrl.pages.length, (i) {
            final page = ctrl.pages[i];
            return Card(
              child: ListTile(
                title: Text(
                  'Trang ${page.order} (${page.id})${page.isDuplicate ? " · TRÙNG LẶP" : ""}',
                ),
                subtitle: Text(
                  page.rawText.trim(),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  tooltip: 'Đưa lên trên',
                  onPressed: i > 0 ? () => ctrl.movePageUp(i) : null,
                  icon: const Icon(Icons.arrow_upward),
                ),
              ),
            );
          }),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: ctrl.pages.isEmpty || ctrl.isProcessing
              ? null
              : ctrl.runOfflineOcrAndParse,
          icon: const Icon(Icons.document_scanner),
          label: const Text('Chạy OCR cục bộ & Phân loại câu'),
        ),
      ],
    );
  }

  Widget _buildReviewQuestionsStep(
    BuildContext context,
    ExerciseController ctrl,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Bước 2: Duyệt đề (Đã nhập ${ctrl.questions.length} câu)',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        const Text(
          'Kiểm tra và sửa OCR trước khi gửi giải. Sửa đề sẽ tự động hủy duyệt cũ.',
        ),
        const SizedBox(height: 12),
        ...ctrl.questions.map((q) {
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Chip(label: Text(q.id)),
                      const SizedBox(width: 8),
                      Chip(label: Text(q.type.name)),
                      const Spacer(),
                      if (q.missingImage)
                        const Chip(
                          label: Text('Thiếu hình'),
                          backgroundColor: Colors.amberAccent,
                        ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(q.prompt),
                  if (q.options.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    ...q.options.map((o) => Text('  ${o.label}. ${o.text}')),
                  ],
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: ctrl.questions.isEmpty
              ? null
              : () {
                  ctrl.buildSolvePreview();
                  ctrl.goToStep(ExerciseFlowStep.approveAndSolve);
                },
          icon: const Icon(Icons.verified_user),
          label: const Text('Tiếp tục sang M14 Duyệt giải'),
        ),
      ],
    );
  }

  Widget _buildApproveSolveStep(BuildContext context, ExerciseController ctrl) {
    final cfg = ctrl.solverConfig;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Bước 3: M14 Kiểm duyệt trước khi Giải toàn bộ',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Đích xử lý: ${cfg.targetId}'),
                Text('Model: ${cfg.modelId}'),
                Text('Khóa (đã che): ${cfg.maskedKeyRef}'),
                Text('Số câu gửi: ${ctrl.questions.length}'),
                Text(
                  'Gửi ảnh: ${cfg.sendImages ? "Có" : "Không (chỉ gửi chữ)"}',
                ),
                Text(
                  'Chi phí dự kiến: ${cfg.estimatedCostVnd.toStringAsFixed(0)} đ / Trần ${cfg.budgetCeilingVnd.toStringAsFixed(0)} đ',
                ),
                if (cfg.isSimulated)
                  const Padding(
                    padding: EdgeInsets.only(top: 6),
                    child: Text(
                      'Nhãn mô phỏng: Bộ giải giả lập trong bộ nhớ, không gọi mạng.',
                      style: TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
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
              child: FilledButton.icon(
                onPressed: ctrl.isProcessing
                    ? null
                    : () => ctrl.approveAndSolve(userConfirmed: true),
                icon: const Icon(Icons.play_arrow),
                label: const Text('Duyệt & Giải toàn bộ'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSolutionsStep(BuildContext context, ExerciseController ctrl) {
    final hasErrors = ctrl.questions.any(
      (q) => q.status == QuestionWorkflowStatus.error,
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'Bước 4: Xem lời giải, sao chép & điền nháp',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        DropdownButtonFormField<AppCompatibilityProfile>(
          isExpanded: true,
          initialValue: ctrl.selectedProfile,
          decoration: const InputDecoration(
            border: OutlineInputBorder(),
            labelText: 'Hồ sơ ứng dụng Android đích',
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
        const SizedBox(height: 8),
        Text(
          'Khả năng hỗ trợ: ${ctrl.selectedProfile.supportedModes.map((m) => m.name).join(", ")}',
        ),
        const SizedBox(height: 12),
        if (hasErrors)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: OutlinedButton.icon(
              onPressed: ctrl.retryFailedQuestions,
              icon: const Icon(Icons.refresh),
              label: const Text('Thử lại riêng các câu lỗi'),
            ),
          ),
        ...ctrl.questions.map((q) {
          final sol = ctrl.solutions[q.id];
          final answer = q.userEditedAnswer ?? sol?.answerText ?? '(Chưa có)';
          return Card(
            child: Padding(
              padding: const EdgeInsets.all(12),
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
                        '${q.id} · ${q.status.name}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const Spacer(),
                      IconButton(
                        tooltip: 'Sao chép đáp án',
                        onPressed: () {
                          Clipboard.setData(ClipboardData(text: answer));
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Đã sao chép đáp án ${q.id}'),
                            ),
                          );
                        },
                        icon: const Icon(Icons.copy),
                      ),
                    ],
                  ),
                  Text('Đáp án: $answer'),
                  if (sol != null && sol.explanation.isNotEmpty)
                    Text('Giải thích: ${sol.explanation}'),
                  if (sol?.errorMessage != null)
                    Text(
                      'Lỗi: ${sol!.errorMessage}',
                      style: const TextStyle(color: Colors.red),
                    ),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        if (ctrl.selectedProfile.supports(CompatibilityMode.officialDraftApi))
          FilledButton.icon(
            onPressed: () => ctrl.writeApprovedDraftGroup(userConfirmed: true),
            icon: const Icon(Icons.save_as),
            label: const Text('Điền bản nháp (API nháp, không nộp)'),
          ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: ctrl.finishAndHandover,
          icon: const Icon(Icons.assignment_turned_in),
          label: const Text('Bàn giao để tự kiểm tra & tự nộp'),
        ),
      ],
    );
  }

  Widget _buildHandoverStep(BuildContext context, ExerciseController ctrl) {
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
        const Text(
          'Bước 5: Bàn giao cho người dùng',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Tổng số câu đã nhập: ${ctrl.questions.length}'),
                Text('Số câu cần kiểm tra thêm / thiếu dữ kiện: $missingCount'),
                Text('Số lần gọi Nộp bài: ${ctrl.totalSubmitCalls} (luôn = 0)'),
                Text(
                  'Số lần gửi phím Enter: ${ctrl.totalEnterKeys} (luôn = 0)',
                ),
                Text(
                  'Tệp tạm còn lại: ${ctrl.tempFileCleaner.trackedFiles.length}',
                ),
                const SizedBox(height: 8),
                const Text(
                  'AIswer đã thu hồi toàn bộ quyền thao tác. Vui lòng mở ứng dụng gốc để tự kiểm tra và tự nhấn Nộp.',
                  style: TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _StepHeader extends StatelessWidget {
  const _StepHeader({required this.currentStep, required this.onSelect});

  final ExerciseFlowStep currentStep;
  final ValueChanged<ExerciseFlowStep> onSelect;

  @override
  Widget build(BuildContext context) {
    final labels = {
      ExerciseFlowStep.addPages: '1. Trang',
      ExerciseFlowStep.reviewQuestions: '2. Duyệt đề',
      ExerciseFlowStep.approveAndSolve: '3. M14 Giải',
      ExerciseFlowStep.reviewSolutionsAndFill: '4. Lời giải',
      ExerciseFlowStep.handover: '5. Bàn giao',
    };
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Row(
        children: ExerciseFlowStep.values.map((step) {
          final selected = step == currentStep;
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: ChoiceChip(
              label: Text(labels[step]!),
              selected: selected,
              onSelected: (_) => onSelect(step),
            ),
          );
        }).toList(),
      ),
    );
  }
}
