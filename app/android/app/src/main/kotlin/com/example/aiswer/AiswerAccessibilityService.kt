package com.example.aiswer

import android.accessibilityservice.AccessibilityService
import android.os.Bundle
import android.view.accessibility.AccessibilityEvent
import android.view.accessibility.AccessibilityNodeInfo

/**
 * Dịch vụ trợ năng AIswer:
 * - Đọc nội dung bài tập đang hiển thị trên Ứng dụng A.
 * - Tự động điền đáp án vào các ô nhập liệu / lựa chọn của Ứng dụng A.
 * - TUYỆT ĐỐI KHÔNG BAO GIỜ nhấn nút Nộp bài / Submit / Gửi.
 */
class AiswerAccessibilityService : AccessibilityService() {

    companion object {
        @Volatile
        var instance: AiswerAccessibilityService? = null
            private set

        @Volatile
        var lastTargetPackage: String = ""
            private set

        private val FORBIDDEN_SUBMIT_KEYWORDS = listOf(
            "nộp", "nop", "submit", "gửi", "gui", "hoàn thành", "finish", "turn in"
        )
    }

    override fun onServiceConnected() {
        super.onServiceConnected()
        instance = this
    }

    override fun onDestroy() {
        instance = null
        super.onDestroy()
    }

    override fun onAccessibilityEvent(event: AccessibilityEvent?) {
        val pkg = event?.packageName?.toString() ?: return
        if (pkg != packageName && pkg != "com.android.systemui") {
            lastTargetPackage = pkg
        }
    }

    override fun onInterrupt() {}

    /**
     * Trích xuất toàn bộ văn bản hiển thị trên màn hình Ứng dụng A.
     */
    fun captureVisibleText(): String {
        val root = rootInActiveWindow ?: return ""
        val sb = StringBuilder()
        collectText(root, sb)
        return sb.toString().trim()
    }

    private fun collectText(node: AccessibilityNodeInfo?, sb: StringBuilder) {
        if (node == null || !node.isVisibleToUser) return
        if (node.isPassword) return // Không bao giờ đọc trường mật khẩu

        val text = node.text?.toString()?.trim()
        if (!text.isNullOrEmpty()) {
            sb.append(text).append('\n')
        }
        for (i in 0 until node.childCount) {
            collectText(node.getChild(i), sb)
        }
    }

    /**
     * Tự động điền danh sách đáp án vào các trường nhập liệu hoặc lựa chọn trắc nghiệm trên Ứng dụng A.
     * Bỏ qua mọi nút có nhãn Nộp / Submit / Gửi.
     */
    fun autoFillAnswers(answers: List<String>): Int {
        val root = rootInActiveWindow ?: return 0
        var filledCount = 0

        // 1. Điền vào các ô EditText (tự luận / điền khuyết)
        val editableNodes = mutableListOf<AccessibilityNodeInfo>()
        findEditableNodes(root, editableNodes)

        for ((index, answer) in answers.withIndex()) {
            val clean = answer.trim()
            if (clean.isEmpty()) continue

            if (index < editableNodes.size) {
                val target = editableNodes[index]
                val args = Bundle().apply {
                    putCharSequence(
                        AccessibilityNodeInfo.ACTION_ARGUMENT_SET_TEXT_CHARSEQUENCE,
                        clean
                    )
                }
                if (target.performAction(AccessibilityNodeInfo.ACTION_SET_TEXT, args)) {
                    filledCount++
                }
            } else {
                // 2. Thử chọn phương án trắc nghiệm khớp nội dung (không click nút Nộp)
                if (clickMatchingOption(root, clean)) {
                    filledCount++
                }
            }
        }
        return filledCount
    }

    private fun findEditableNodes(
        node: AccessibilityNodeInfo?,
        out: MutableList<AccessibilityNodeInfo>
    ) {
        if (node == null || !node.isVisibleToUser || node.isPassword) return
        if (node.isEditable) {
            out.add(node)
        }
        for (i in 0 until node.childCount) {
            findEditableNodes(node.getChild(i), out)
        }
    }

    private fun clickMatchingOption(node: AccessibilityNodeInfo?, answer: String): Boolean {
        if (node == null || !node.isVisibleToUser || node.isPassword) return false
        val text = node.text?.toString()?.trim() ?: ""
        val lower = text.lowercase()

        // Chặn tuyệt đối nút Nộp / Submit / Gửi
        if (FORBIDDEN_SUBMIT_KEYWORDS.any { lower.contains(it) }) {
            return false
        }

        if (text.isNotEmpty() &&
            (text.equals(answer, ignoreCase = true) || lower.contains(answer.lowercase()))
        ) {
            val clickable = findClickableParent(node)
            if (clickable != null) {
                val parentLabel = clickable.text?.toString()?.lowercase() ?: ""
                if (FORBIDDEN_SUBMIT_KEYWORDS.none { parentLabel.contains(it) }) {
                    return clickable.performAction(AccessibilityNodeInfo.ACTION_CLICK)
                }
            }
        }

        for (i in 0 until node.childCount) {
            if (clickMatchingOption(node.getChild(i), answer)) return true
        }
        return false
    }

    private fun findClickableParent(node: AccessibilityNodeInfo?): AccessibilityNodeInfo? {
        var cur = node
        var depth = 0
        while (cur != null && depth < 4) {
            if (cur.isClickable) return cur
            cur = cur.parent
            depth++
        }
        return null
    }
}
