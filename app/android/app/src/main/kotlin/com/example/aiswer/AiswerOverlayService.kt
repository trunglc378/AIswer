package com.example.aiswer

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.Service
import android.content.Intent
import android.graphics.Color
import android.graphics.PixelFormat
import android.os.Build
import android.os.IBinder
import android.view.Gravity
import android.view.WindowManager
import android.widget.Button

/**
 * Dịch vụ chạy nền & Bảng nổi (Floating Overlay HUD) cho phép người dùng
 * kích hoạt AIswer ngay trên màn hình Ứng dụng A.
 */
class AiswerOverlayService : Service() {

    companion object {
        const val CHANNEL_ID = "aiswer_overlay_channel"
        const val NOTIFICATION_ID = 2026
        @Volatile
        var isRunning: Boolean = false
            private set
    }

    private var windowManager: WindowManager? = null
    private var overlayButton: Button? = null

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onCreate() {
        super.onCreate()
        isRunning = true
        startForegroundNotification()
        showFloatingButton()
    }

    private fun startForegroundNotification() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val channel = NotificationChannel(
                CHANNEL_ID,
                "AIswer Bảng nổi",
                NotificationManager.IMPORTANCE_LOW
            )
            val manager = getSystemService(NotificationManager::class.java)
            manager?.createNotificationChannel(channel)
        }
        val builder = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            Notification.Builder(this, CHANNEL_ID)
        } else {
            @Suppress("DEPRECATION")
            Notification.Builder(this)
        }
        val notification = builder
            .setContentTitle("AIswer đang chạy nền")
            .setContentText("Bảng nổi sẵn sàng đọc đề & điền đáp án (không tự nộp).")
            .setSmallIcon(android.R.drawable.ic_menu_edit)
            .build()
        startForeground(NOTIFICATION_ID, notification)
    }

    private fun showFloatingButton() {
        windowManager = getSystemService(WINDOW_SERVICE) as WindowManager
        val btn = Button(this).apply {
            text = "AIswer"
            setTextColor(Color.WHITE)
            setBackgroundColor(Color.parseColor("#0F766E"))
            setPadding(28, 16, 28, 16)
            setOnClickListener {
                val launch = packageManager.getLaunchIntentForPackage(packageName)?.apply {
                    addFlags(Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP)
                    putExtra("trigger_auto_capture", true)
                }
                if (launch != null) startActivity(launch)
            }
        }
        val layoutType = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY
        } else {
            @Suppress("DEPRECATION")
            WindowManager.LayoutParams.TYPE_PHONE
        }
        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            layoutType,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE,
            PixelFormat.TRANSLUCENT
        ).apply {
            gravity = Gravity.TOP or Gravity.END
            x = 24
            y = 220
        }
        overlayButton = btn
        try {
            windowManager?.addView(btn, params)
        } catch (_: Exception) {
            // Bỏ qua nếu chưa được cấp quyền SYSTEM_ALERT_WINDOW
        }
    }

    override fun onDestroy() {
        isRunning = false
        overlayButton?.let {
            try {
                windowManager?.removeView(it)
            } catch (_: Exception) {
            }
        }
        overlayButton = null
        super.onDestroy()
    }
}
