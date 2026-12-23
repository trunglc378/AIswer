import 'package:flutter/services.dart';

class AndroidAutomationStatus {
  const AndroidAutomationStatus({
    this.overlayGranted = false,
    this.accessibilityGranted = false,
    this.overlayRunning = false,
    this.lastTargetPackage = '',
  });

  final bool overlayGranted;
  final bool accessibilityGranted;
  final bool overlayRunning;
  final String lastTargetPackage;
}

class AutoFillAppAResult {
  const AutoFillAppAResult({
    required this.ok,
    required this.filledCount,
    this.error,
  });

  final bool ok;
  final int filledCount;
  final String? error;
}

/// Cầu nối Flutter <-> Android Native (Bảng nổi chạy nền + Đọc đề & Tự động điền vào Ứng dụng A).
/// Tuyệt đối không bao giờ thực hiện thao tác Nộp bài / Gửi.
class AndroidAutomationBridge {
  static const MethodChannel _channel =
      MethodChannel('com.example.aiswer/automation');

  Future<AndroidAutomationStatus> checkPermissions() async {
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>(
        'checkPermissions',
      );
      if (res == null) return const AndroidAutomationStatus();
      return AndroidAutomationStatus(
        overlayGranted: res['overlay'] == true,
        accessibilityGranted: res['accessibility'] == true,
        overlayRunning: res['overlayRunning'] == true,
        lastTargetPackage: (res['lastTargetPackage'] ?? '').toString(),
      );
    } catch (_) {
      return const AndroidAutomationStatus();
    }
  }

  Future<void> requestOverlayPermission() async {
    try {
      await _channel.invokeMethod('requestOverlayPermission');
    } catch (_) {}
  }

  Future<void> openAccessibilitySettings() async {
    try {
      await _channel.invokeMethod('openAccessibilitySettings');
    } catch (_) {}
  }

  Future<bool> startOverlay() async {
    try {
      return (await _channel.invokeMethod<bool>('startOverlay')) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> stopOverlay() async {
    try {
      return (await _channel.invokeMethod<bool>('stopOverlay')) ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<({bool ok, String text, String packageId, String? error})>
      captureAppAText() async {
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>(
        'captureAppAText',
      );
      if (res == null) {
        return (
          ok: false,
          text: '',
          packageId: '',
          error: 'Không kết nối được dịch vụ Android.',
        );
      }
      return (
        ok: res['ok'] == true,
        text: (res['text'] ?? '').toString(),
        packageId: (res['packageId'] ?? '').toString(),
        error: res['error']?.toString(),
      );
    } catch (e) {
      return (
        ok: false,
        text: '',
        packageId: '',
        error: 'Chức năng đọc tự động Ứng dụng A chỉ khả dụng trên Android thật.',
      );
    }
  }

  Future<AutoFillAppAResult> autoFillAppA(List<String> answers) async {
    try {
      final res = await _channel.invokeMapMethod<String, dynamic>(
        'autoFillAppA',
        {'answers': answers},
      );
      if (res == null) {
        return const AutoFillAppAResult(
          ok: false,
          filledCount: 0,
          error: 'Không kết nối được dịch vụ tự động điền Android.',
        );
      }
      return AutoFillAppAResult(
        ok: res['ok'] == true,
        filledCount: (res['filledCount'] as num?)?.toInt() ?? 0,
        error: res['error']?.toString(),
      );
    } catch (_) {
      return const AutoFillAppAResult(
        ok: false,
        filledCount: 0,
        error: 'Tự động điền Ứng dụng A chỉ khả dụng trên thiết bị Android thật.',
      );
    }
  }
}
