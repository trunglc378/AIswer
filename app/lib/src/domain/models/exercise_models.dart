// Domain models for Exercise Solving (EX-01 through EX-10).

enum OcrStatus { pending, processing, done, empty, error }

enum QuestionType {
  singleChoice,
  multipleChoice,
  trueFalse,
  fillInBlank,
  essay,
}

enum QuestionWorkflowStatus {
  unsolved,
  solved,
  needsReview,
  approved,
  filled,
  error,
}

class ExercisePage {
  const ExercisePage({
    required this.id,
    required this.order,
    required this.rawText,
    required this.contentHash,
    this.imagePath,
    this.ocrStatus = OcrStatus.pending,
    this.isDuplicate = false,
    this.errorMessage,
  });

  final String id;
  final int order;
  final String rawText;
  final String contentHash;
  final String? imagePath;
  final OcrStatus ocrStatus;
  final bool isDuplicate;
  final String? errorMessage;

  ExercisePage copyWith({
    String? id,
    int? order,
    String? rawText,
    String? contentHash,
    String? imagePath,
    OcrStatus? ocrStatus,
    bool? isDuplicate,
    String? errorMessage,
  }) {
    return ExercisePage(
      id: id ?? this.id,
      order: order ?? this.order,
      rawText: rawText ?? this.rawText,
      contentHash: contentHash ?? this.contentHash,
      imagePath: imagePath ?? this.imagePath,
      ocrStatus: ocrStatus ?? this.ocrStatus,
      isDuplicate: isDuplicate ?? this.isDuplicate,
      errorMessage: errorMessage,
    );
  }
}

class QuestionOption {
  const QuestionOption({
    required this.optionId,
    required this.label,
    required this.text,
  });

  final String optionId;
  final String label;
  final String text;

  String get fingerprint => '$optionId:$text';
}

class ExerciseQuestion {
  const ExerciseQuestion({
    required this.id,
    required this.sourcePageIds,
    required this.type,
    required this.prompt,
    this.options = const [],
    this.hasImage = false,
    this.missingImage = false,
    this.version = 1,
    this.status = QuestionWorkflowStatus.unsolved,
    this.selectedForFill = true,
    this.userEditedAnswer,
  });

  final String id;
  final List<String> sourcePageIds;
  final QuestionType type;
  final String prompt;
  final List<QuestionOption> options;
  final bool hasImage;
  final bool missingImage;
  final int version;
  final QuestionWorkflowStatus status;
  final bool selectedForFill;
  final String? userEditedAnswer;

  String get optionsFingerprint => options.map((o) => o.fingerprint).join('|');

  ExerciseQuestion copyWith({
    String? id,
    List<String>? sourcePageIds,
    QuestionType? type,
    String? prompt,
    List<QuestionOption>? options,
    bool? hasImage,
    bool? missingImage,
    int? version,
    QuestionWorkflowStatus? status,
    bool? selectedForFill,
    String? userEditedAnswer,
  }) {
    return ExerciseQuestion(
      id: id ?? this.id,
      sourcePageIds: sourcePageIds ?? this.sourcePageIds,
      type: type ?? this.type,
      prompt: prompt ?? this.prompt,
      options: options ?? this.options,
      hasImage: hasImage ?? this.hasImage,
      missingImage: missingImage ?? this.missingImage,
      version: version ?? this.version,
      status: status ?? this.status,
      selectedForFill: selectedForFill ?? this.selectedForFill,
      userEditedAnswer: userEditedAnswer ?? this.userEditedAnswer,
    );
  }
}

class ExerciseSolution {
  const ExerciseSolution({
    required this.questionId,
    required this.questionVersion,
    required this.answerText,
    required this.explanation,
    this.selectedOptionIds = const [],
    this.isSimulated = true,
    this.needsUserFix = false,
    this.hasConflict = false,
    this.errorMessage,
  });

  final String questionId;
  final int questionVersion;
  final String answerText;
  final String explanation;
  final List<String> selectedOptionIds;
  final bool isSimulated;
  final bool needsUserFix;
  final bool hasConflict;
  final String? errorMessage;

  bool get isSuccess => errorMessage == null && !needsUserFix && !hasConflict;
}
