// V2-02 Core Modules: M01 (Conversation), M02 (Provider/KeyRef), M03 (Media/Vision),
// M04 (Memory), M05 (Knowledge), M06 (Skill/Prompt), M07 (Verification).

import '../application/m14_gatekeeper.dart';
import '../domain/models/m14_models.dart';

// --- M01: Conversation & Context ---
class Turn {
  const Turn({
    required this.id,
    required this.role,
    required this.content,
    required this.timestamp,
  });

  final String id;
  final String role; // 'user' | 'assistant'
  final String content;
  final DateTime timestamp;
}

class ContextSelection {
  const ContextSelection({
    this.includedTurnIds = const [],
    this.includedDocumentIds = const [],
    this.allowImages = false,
  });

  final List<String> includedTurnIds;
  final List<String> includedDocumentIds;
  final bool allowImages;
}

class ConversationService {
  final List<Turn> _turns = [];

  List<Turn> get turns => List.unmodifiable(_turns);

  void addTurn({required String role, required String content}) {
    _turns.add(
      Turn(
        id: 'turn_${_turns.length + 1}',
        role: role,
        content: content,
        timestamp: DateTime.now(),
      ),
    );
  }

  List<Turn> selectContext(ContextSelection selection) {
    if (selection.includedTurnIds.isEmpty) return turns;
    return _turns
        .where((t) => selection.includedTurnIds.contains(t.id))
        .toList();
  }

  void clearSession() => _turns.clear();
}

// --- M02: Provider Profile & Masked KeyRef ---
class ProviderProfile {
  const ProviderProfile({
    required this.id,
    required this.name,
    required this.modelId,
    required this.maskedKeyRef,
    required this.endpointHost,
    required this.isMock,
    required this.estimatedCostPerCallVnd,
  });

  final String id;
  final String name;
  final String modelId;
  final String maskedKeyRef;
  final String endpointHost;
  final bool isMock;
  final double estimatedCostPerCallVnd;
}

class ProviderRegistry {
  ProviderRegistry({List<ProviderProfile>? initialProfiles})
    : _profiles =
          initialProfiles ??
          const [
            ProviderProfile(
              id: 'local_mock',
              name: 'AIswer Mock (Ngoại tuyến)',
              modelId: 'mock-vi-0.2',
              maskedKeyRef: 'NONE-OFFLINE',
              endpointHost: 'localhost',
              isMock: true,
              estimatedCostPerCallVnd: 0,
            ),
            ProviderProfile(
              id: 'custom_https_disabled',
              name: 'Provider HTTPS (Chưa cấu hình khóa)',
              modelId: 'unconfigured',
              maskedKeyRef: 'KEY-****',
              endpointHost: 'api.example.invalid',
              isMock: true,
              estimatedCostPerCallVnd: 200,
            ),
          ] {
    _active = _profiles.first;
  }

  final List<ProviderProfile> _profiles;
  late ProviderProfile _active;

  List<ProviderProfile> get profiles => List.unmodifiable(_profiles);
  ProviderProfile get activeProfile => _active;

  /// Switching profile/model always revokes previous M14 approvals (TD-07).
  void selectProfile(String profileId, M14Gatekeeper gatekeeper) {
    final found = _profiles.where((p) => p.id == profileId).firstOrNull;
    if (found != null && found.id != _active.id) {
      _active = found;
      gatekeeper.revokeAll('M02_PROVIDER_CHANGED');
    }
  }
}

// --- M03: Media & Vision (offline OCR separated from online vision) ---
class MediaSelection {
  const MediaSelection({
    required this.id,
    required this.isOfflineOcrOnly,
    required this.userApprovedForUpload,
    this.metadataStripped = true,
  });

  final String id;
  final bool isOfflineOcrOnly;
  final bool userApprovedForUpload;
  final bool metadataStripped;

  bool get canTransmitExternally =>
      !isOfflineOcrOnly && userApprovedForUpload && metadataStripped;
}

// --- M04: Consent-based Memory ---
class MemoryItem {
  const MemoryItem({
    required this.id,
    required this.summary,
    required this.consentedAt,
  });

  final String id;
  final String summary;
  final DateTime consentedAt;
}

class MemoryService {
  final List<MemoryItem> _items = [];

  List<MemoryItem> get items => List.unmodifiable(_items);

  bool saveWithConsent({required String summary, required bool userConsent}) {
    if (!userConsent || summary.trim().isEmpty) return false;
    _items.add(
      MemoryItem(
        id: 'mem_${_items.length + 1}',
        summary: summary.trim(),
        consentedAt: DateTime.now(),
      ),
    );
    return true;
  }

  void revokeAndClearAll() => _items.clear();
}

// --- M05: Knowledge Base & Citation ---
class KnowledgeDocument {
  const KnowledgeDocument({
    required this.id,
    required this.title,
    required this.content,
    required this.version,
  });

  final String id;
  final String title;
  final String content;
  final int version;
}

class Citation {
  const Citation({
    required this.documentId,
    required this.title,
    required this.snippet,
  });

  final String documentId;
  final String title;
  final String snippet;
}

class KnowledgeBaseService {
  final List<KnowledgeDocument> _docs = [];

  List<KnowledgeDocument> get documents => List.unmodifiable(_docs);

  void addDocument(KnowledgeDocument doc) => _docs.add(doc);

  List<Citation> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return const [];
    return _docs
        .where(
          (d) =>
              d.title.toLowerCase().contains(q) ||
              d.content.toLowerCase().contains(q),
        )
        .map(
          (d) => Citation(
            documentId: d.id,
            title: d.title,
            snippet: d.content.length > 80
                ? '${d.content.substring(0, 80)}...'
                : d.content,
          ),
        )
        .toList();
  }
}

// --- M06: Skill & Prompt Manifest ---
class SkillManifest {
  const SkillManifest({
    required this.id,
    required this.name,
    required this.version,
    required this.template,
  });

  final String id;
  final String name;
  final String version;
  final String template;
}

class SkillPromptRegistry {
  final List<SkillManifest> _skills = const [
    SkillManifest(
      id: 'study_explain_vi',
      name: 'Giải thích từng bước (Tiếng Việt)',
      version: '1.0.0',
      template: 'Giải thích ngắn gọn, rõ ràng từng bước bằng tiếng Việt.',
    ),
    SkillManifest(
      id: 'verify_conflict',
      name: 'Kiểm tra mâu thuẫn đáp án',
      version: '1.0.0',
      template: 'Đối chiếu dữ kiện đề bài và phát hiện mâu thuẫn nếu có.',
    ),
  ];

  List<SkillManifest> get skills => _skills;
}

// --- M07: Verification & Conflict Detection ---
class VerificationReport {
  const VerificationReport({
    required this.isConsistent,
    required this.requiresNewApprovalForRecheck,
    required this.notes,
  });

  final bool isConsistent;
  final bool requiresNewApprovalForRecheck;
  final String notes;
}

class SolutionVerifier {
  VerificationReport verify({
    required String proposedAnswer,
    required String referenceAnswer,
    M14Gatekeeper? gatekeeper,
    ActionPreview? recheckPreview,
  }) {
    final consistent =
        proposedAnswer.trim().toLowerCase() ==
        referenceAnswer.trim().toLowerCase();
    if (!consistent && gatekeeper != null && recheckPreview != null) {
      gatekeeper.revokeAll('M07_CONFLICT_DETECTED');
    }
    return VerificationReport(
      isConsistent: consistent,
      requiresNewApprovalForRecheck: !consistent,
      notes: consistent ? 'Đáp án khớp, không phát hiện mâu thuẫn.' : 'Phát hiện sai khác. Cần người dùng kiểm tra và duyệt lại trước khi gọi AI lần nữa.',
    );
  }
}
