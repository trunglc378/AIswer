// V2-04 Modules: M11 (Screen/Field Observation), M12 (Fixed Android Actions), M13 (Overlay HUD).
// Strict policy: No AI autonomous Accessibility control, no submit, no background clipboard,
// no protected screen bypass.

import '../application/m14_gatekeeper.dart';

// --- M11: Screen Scope & Field Observation ---
class ScreenScope {
  const ScreenScope({
    required this.packageId,
    required this.windowId,
    required this.isProtectedScreen,
    required this.sessionConsentGranted,
  });

  final String packageId;
  final String windowId;
  final bool isProtectedScreen;
  final bool sessionConsentGranted;
}

class FieldMatch {
  const FieldMatch({
    required this.fieldId,
    required this.isPassword,
    required this.isAutoSubmit,
  });

  final String fieldId;
  final bool isPassword;
  final bool isAutoSubmit;
}

class ScreenScopeReader {
  bool _sessionActive = false;

  bool get isSessionActive => _sessionActive;

  bool startSession({required bool mediaProjectionConsent}) {
    _sessionActive = mediaProjectionConsent;
    return _sessionActive;
  }

  void endSession() {
    _sessionActive = false;
  }

  List<FieldMatch> readVisibleFields({
    required ScreenScope scope,
    required List<FieldMatch> rawFields,
  }) {
    if (!_sessionActive ||
        !scope.sessionConsentGranted ||
        scope.isProtectedScreen) {
      return const [];
    }
    return rawFields.where((f) => !f.isPassword).toList();
  }
}

// --- M12: Fixed Android Action Controller (TC-V2-AND-04..14) ---
class FixedActionResult {
  const FixedActionResult({
    required this.executed,
    required this.reasonCode,
    this.submitCallCount = 0,
  });

  final bool executed;
  final String reasonCode;
  final int submitCallCount;
}

class FixedActionController {
  FixedActionController(this._gatekeeper);

  final M14Gatekeeper _gatekeeper;

  static const Set<String> _allowedUriSchemes = {'https'};
  static const Set<String> _allowedHosts = {'docs.flutter.dev'};

  FixedActionResult executeTap({
    required String expectedWindowId,
    required String actualWindowId,
    required List<FieldMatch> matchingTargets,
    required bool cancelled,
    required bool userTriggered,
  }) {
    if (!userTriggered) {
      return const FixedActionResult(
        executed: false,
        reasonCode: 'NON_USER_TRIGGER_BLOCKED',
      );
    }
    if (cancelled) {
      return const FixedActionResult(
        executed: false,
        reasonCode: 'CANCELLED_BEFORE_ACTION',
      );
    }
    if (expectedWindowId != actualWindowId) {
      return const FixedActionResult(
        executed: false,
        reasonCode: 'WINDOW_CHANGED',
      );
    }
    if (matchingTargets.length != 1) {
      return const FixedActionResult(
        executed: false,
        reasonCode: 'AMBIGUOUS_OR_MISSING_TARGET',
      );
    }
    final target = matchingTargets.single;
    if (target.isPassword || target.isAutoSubmit) {
      return const FixedActionResult(
        executed: false,
        reasonCode: 'UNSAFE_FIELD_BLOCKED',
      );
    }
    return const FixedActionResult(
      executed: true,
      reasonCode: 'FIXED_TAP_EXECUTED',
      submitCallCount: 0,
    );
  }

  FixedActionResult openExternalUri({
    required String rawUri,
    required bool userConfirmed,
  }) {
    if (!userConfirmed) {
      return const FixedActionResult(
        executed: false,
        reasonCode: 'USER_CANCELLED_URI',
      );
    }
    final uri = Uri.tryParse(rawUri);
    if (uri == null ||
        !_allowedUriSchemes.contains(uri.scheme) ||
        !_allowedHosts.contains(uri.host)) {
      _gatekeeper.revokeAll('M12_URI_OUT_OF_ALLOWLIST');
      return const FixedActionResult(
        executed: false,
        reasonCode: 'URI_NOT_ALLOWED',
      );
    }
    return const FixedActionResult(executed: true, reasonCode: 'URI_ALLOWED');
  }

  /// TC-V2-AND-10: Never reads clipboard in background.
  bool canReadClipboard({
    required bool isForeground,
    required bool userTapped,
  }) {
    return isForeground && userTapped;
  }
}

// --- M13: Optional Floating Progress HUD & Emergency Stop ---
class OverlayHudController {
  OverlayHudController(this._gatekeeper);

  final M14Gatekeeper _gatekeeper;
  bool _visible = false;
  String _status = 'Sẵn sàng';

  bool get isVisible => _visible;
  String get status => _status;

  void show(String message) {
    _visible = true;
    _status = message;
  }

  void hide() {
    _visible = false;
    _status = 'Đã ẩn';
  }

  void emergencyStop() {
    _visible = false;
    _status = 'Đã dừng khẩn cấp';
    _gatekeeper.revokeAll('M13_OVERLAY_EMERGENCY_STOP');
  }
}
