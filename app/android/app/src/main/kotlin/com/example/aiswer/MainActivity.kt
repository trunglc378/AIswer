package com.example.aiswer

import android.content.Intent
import android.net.Uri
import android.os.Build
import android.provider.Settings
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    companion object {
        private const val CHANNEL = "com.example.aiswer/automation"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "checkPermissions" -> {
                        val overlayGranted = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            Settings.canDrawOverlays(this)
                        } else {
                            true
                        }
                        val accessibilityGranted = AiswerAccessibilityService.instance != null
                        result.success(
                            mapOf(
                                "overlay" to overlayGranted,
                                "accessibility" to accessibilityGranted,
                                "overlayRunning" to AiswerOverlayService.isRunning,
                                "lastTargetPackage" to AiswerAccessibilityService.lastTargetPackage
                            )
                        )
                    }

                    "requestOverlayPermission" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M &&
                            !Settings.canDrawOverlays(this)
                        ) {
                            val intent = Intent(
                                Settings.ACTION_MANAGE_OVERLAY_PERMISSION,
                                Uri.parse("package:$packageName")
                            )
                            startActivity(intent)
                        }
                        result.success(true)
                    }

                    "openAccessibilitySettings" -> {
                        startActivity(Intent(Settings.ACTION_ACCESSIBILITY_SETTINGS))
                        result.success(true)
                    }

                    "startOverlay" -> {
                        val intent = Intent(this, AiswerOverlayService::class.java)
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
                            startForegroundService(intent)
                        } else {
                            startService(intent)
                        }
                        result.success(true)
                    }

                    "stopOverlay" -> {
                        stopService(Intent(this, AiswerOverlayService::class.java))
                        result.success(true)
                    }

                    "captureAppAText" -> {
                        val svc = AiswerAccessibilityService.instance
                        if (svc == null) {
                            result.success(
                                mapOf(
                                    "ok" to false,
                                    "error" to "Chưa bật quyền Trợ năng (Accessibility) cho AIswer."
                                )
                            )
                        } else {
                            val text = svc.captureVisibleText()
                            result.success(
                                mapOf(
                                    "ok" to text.isNotEmpty(),
                                    "text" to text,
                                    "packageId" to AiswerAccessibilityService.lastTargetPackage
                                )
                            )
                        }
                    }

                    "autoFillAppA" -> {
                        val svc = AiswerAccessibilityService.instance
                        val answers = call.argument<List<String>>("answers") ?: emptyList()
                        if (svc == null) {
                            result.success(
                                mapOf(
                                    "ok" to false,
                                    "filledCount" to 0,
                                    "error" to "Chưa bật quyền Trợ năng (Accessibility) để điền vào Ứng dụng A."
                                )
                            )
                        } else {
                            val filled = svc.autoFillAnswers(answers)
                            result.success(
                                mapOf(
                                    "ok" to (filled > 0),
                                    "filledCount" to filled,
                                    "submitCallCount" to 0
                                )
                            )
                        }
                    }

                    else -> result.notImplemented()
                }
            }
    }
}
