import 'package:aiswer/main.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets(
    'Full Vietnamese Exercise flow from Add Pages to Handover with zero Submit button',
    (WidgetTester tester) async {
      await tester.pumpWidget(const AiswerApp());

      // Step 1: Load sample pages & run offline OCR
      expect(find.text('AIswer · Giải bài tập'), findsOneWidget);
      await tester.tap(find.text('Nạp bộ đề mẫu (3 trang + trùng)'));
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Chạy OCR cục bộ & Phân loại câu'));
      await tester.tap(find.text('Chạy OCR cục bộ & Phân loại câu'));
      await tester.pumpAndSettle();

      // Step 2: Review questions
      expect(find.text('Bước 2: Duyệt đề (Đã nhập 6 câu)'), findsOneWidget);
      await tester.ensureVisible(find.text('Tiếp tục sang M14 Duyệt giải'));
      await tester.tap(find.text('Tiếp tục sang M14 Duyệt giải'));
      await tester.pumpAndSettle();

      // Step 3: M14 Approve & Solve
      expect(
        find.text('Bước 3: M14 Kiểm duyệt trước khi Giải toàn bộ'),
        findsOneWidget,
      );
      await tester.tap(find.text('Duyệt & Giải toàn bộ'));
      await tester.pumpAndSettle();

      // Step 4: Solutions & Draft Fill (never a Submit button)
      expect(
        find.text('Bước 4: Xem lời giải, sao chép & điền nháp'),
        findsOneWidget,
      );
      expect(find.text('Nộp bài'), findsNothing);
      expect(find.text('Tự động nộp'), findsNothing);

      await tester.ensureVisible(find.text('Bàn giao để tự kiểm tra & tự nộp'));
      await tester.tap(find.text('Bàn giao để tự kiểm tra & tự nộp'));
      await tester.pumpAndSettle();

      // Step 5: Handover
      expect(find.text('Bước 5: Bàn giao cho người dùng'), findsOneWidget);
      expect(find.text('Số lần gọi Nộp bài: 0 (luôn = 0)'), findsOneWidget);
    },
  );
}
