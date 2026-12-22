import '../domain/models/compatibility_models.dart';
import '../domain/models/exercise_models.dart';

class SampleExerciseData {
  /// 3 pages + 1 duplicate page + 1 split question across pages + 5 question types + missing image.
  static List<ExercisePage> sampleMultiPageSet() {
    return const [
      ExercisePage(
        id: 'page_1',
        order: 1,
        contentHash: 'hash_p1',
        imagePath: '/tmp/aiswer_p1.jpg',
        rawText: '''
Câu 1: Thủ đô của nước Việt Nam là thành phố nào?
A. Đà Nẵng
B. Hà Nội
C. Hải Phòng
D. Cần Thơ
Câu 2: (Chọn nhiều) Chọn các số nguyên tố trong
''',
      ),
      ExercisePage(
        id: 'page_1_dup',
        order: 2,
        contentHash: 'hash_p1',
        imagePath: '/tmp/aiswer_p1_dup.jpg',
        rawText: '''
Câu 1: Thủ đô của nước Việt Nam là thành phố nào?
A. Đà Nẵng
B. Hà Nội
C. Hải Phòng
D. Cần Thơ
Câu 2: (Chọn nhiều) Chọn các số nguyên tố trong
''',
      ),
      ExercisePage(
        id: 'page_2',
        order: 3,
        contentHash: 'hash_p2',
        imagePath: '/tmp/aiswer_p2.jpg',
        rawText: '''
danh sách sau đây:
A. 2
B. 3
C. 4
D. 5
Câu 3: (Đúng/Sai) Nước tinh khiết sôi ở 100°C tại áp suất 1 atm.
A. Đúng
B. Sai
''',
      ),
      ExercisePage(
        id: 'page_3',
        order: 4,
        contentHash: 'hash_p3',
        imagePath: '/tmp/aiswer_p3.jpg',
        rawText: '''
Câu 4: (Điền khuyết) Cây xanh tổng hợp chất hữu cơ nhờ quá trình ___.
Câu 5: (Tự luận) Nêu ngắn gọn lợi ích của việc bảo vệ môi trường.
Câu 6: Quan sát biểu đồ nhiệt độ [THIẾU HÌNH] và nhận xét xu hướng.
''',
      ),
    ];
  }

  /// Two distinct Android app profiles for EX-05 / EX-06 / EX-07.
  static List<AppCompatibilityProfile> sampleAppProfiles() {
    return const [
      AppCompatibilityProfile(
        packageId: 'com.demo.lms_draft',
        appName: 'Demo LMS (API Nháp giả)',
        verifiedVersion: '2.1.0-demo',
        supportedModes: [
          CompatibilityMode.manual,
          CompatibilityMode.officialDraftApi,
          CompatibilityMode.androidScriptOptIn,
        ],
        supportsReadBack: true,
        autoSubmitOnSelect: false,
        autoSubmitOnEnter: false,
        isVerified: true,
        verifiedDate: '2026-12-22',
        notes: 'Ứng dụng thử hỗ trợ API ghi nháp tách biệt với nút Nộp.',
      ),
      AppCompatibilityProfile(
        packageId: 'com.demo.quiz_manual',
        appName: 'Demo Quiz (Chỉ thủ công)',
        verifiedVersion: '1.0.0-demo',
        supportedModes: [CompatibilityMode.manual],
        supportsReadBack: false,
        autoSubmitOnSelect: true,
        autoSubmitOnEnter: true,
        isVerified: true,
        verifiedDate: '2026-12-22',
        notes: 'Ứng dụng thử chỉ hỗ trợ sao chép thủ công, có rủi ro tự chấm.',
      ),
    ];
  }
}
