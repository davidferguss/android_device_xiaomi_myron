/*
 * SPDX-FileCopyrightText: 2026 davidferguss
 * SPDX-License-Identifier: Apache-2.0
 */

package com.android.gamebar

import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.graphics.Color
import android.graphics.PixelFormat
import android.graphics.Typeface
import android.graphics.drawable.GradientDrawable
import android.os.Handler
import android.os.Looper
import android.provider.Settings
import android.util.Log
import android.util.TypedValue
import android.view.Gravity
import android.view.MotionEvent
import android.view.View
import android.view.ViewGroup
import android.view.WindowManager
import android.widget.LinearLayout
import android.widget.TextView

/**
 * Floating panel with in-game toggles: the Novatek D2 display chip
 * (handled by VisDisplay) and bypass charging.
 */
class QuickActionsOverlay private constructor(private val context: Context) {

    private val windowManager = context.getSystemService(WindowManager::class.java)
    private val handler = Handler(Looper.getMainLooper())
    private var overlayView: View? = null
    private var d2Status: TextView? = null
    private var bypassStatus: TextView? = null

    fun show() {
        if (overlayView != null) {
            hide()
            return
        }

        val container = LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(16), dp(16), dp(16), dp(8))
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#E0000000"))
                cornerRadius = dp(12).toFloat()
            }
        }

        container.addView(TextView(context).apply {
            setText(R.string.quick_actions_title)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 16f)
            setTextColor(Color.WHITE)
            typeface = Typeface.DEFAULT_BOLD
            gravity = Gravity.CENTER
            setPadding(0, 0, 0, dp(12))
        })

        if (isD2Available()) {
            container.addView(createRow(R.string.quick_action_d2) { status ->
                d2Status = status
                toggleD2()
            })
        }
        container.addView(createRow(R.string.quick_action_bypass) { status ->
            bypassStatus = status
            ChargeBypassController.toggle(context)
            refresh()
        })

        container.addView(TextView(context).apply {
            setText(R.string.quick_actions_close)
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 14f)
            setTextColor(Color.parseColor("#FF5252"))
            gravity = Gravity.CENTER
            setPadding(dp(12), dp(12), dp(12), dp(12))
            setOnClickListener { hide() }
        })

        container.setOnTouchListener { _, event ->
            if (event.action == MotionEvent.ACTION_OUTSIDE) {
                hide()
                true
            } else {
                false
            }
        }

        val params = WindowManager.LayoutParams(
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.WRAP_CONTENT,
            WindowManager.LayoutParams.TYPE_APPLICATION_OVERLAY,
            WindowManager.LayoutParams.FLAG_NOT_FOCUSABLE or
                WindowManager.LayoutParams.FLAG_WATCH_OUTSIDE_TOUCH,
            PixelFormat.TRANSLUCENT
        ).apply { gravity = Gravity.CENTER }

        overlayView = container
        windowManager.addView(container, params)
        refresh()
    }

    fun hide() {
        handler.removeCallbacksAndMessages(null)
        overlayView?.let {
            try {
                windowManager.removeView(it)
            } catch (e: Exception) {
                Log.w(TAG, "Overlay already removed")
            }
        }
        overlayView = null
        d2Status = null
        bypassStatus = null
    }

    private fun createRow(titleRes: Int, onClick: (TextView) -> Unit): View {
        val status = TextView(context).apply {
            setTextSize(TypedValue.COMPLEX_UNIT_SP, 12f)
            setTextColor(Color.parseColor("#B0FFFFFF"))
            setPadding(0, dp(2), 0, 0)
        }
        return LinearLayout(context).apply {
            orientation = LinearLayout.VERTICAL
            setPadding(dp(12), dp(10), dp(12), dp(10))
            background = GradientDrawable().apply {
                setColor(Color.parseColor("#40FFFFFF"))
                cornerRadius = dp(8).toFloat()
            }
            layoutParams = LinearLayout.LayoutParams(dp(260), ViewGroup.LayoutParams.WRAP_CONTENT)
                .apply { setMargins(0, dp(4), 0, dp(4)) }
            addView(TextView(context).apply {
                setText(titleRes)
                setTextSize(TypedValue.COMPLEX_UNIT_SP, 15f)
                setTextColor(Color.WHITE)
                typeface = Typeface.DEFAULT_BOLD
            })
            addView(status)
            if (titleRes == R.string.quick_action_d2) d2Status = status else bypassStatus = status
            setOnClickListener { onClick(status) }
        }
    }

    private fun refresh() {
        d2Status?.setText(if (isD2On()) R.string.quick_action_on else R.string.quick_action_off)
        bypassStatus?.let { status ->
            when {
                ChargeBypassController.isActive() -> status.setText(R.string.quick_action_bypass_on)
                else -> {
                    val reason = ChargeBypassController.blockReason(context)
                    status.setText(if (reason != 0) reason else R.string.quick_action_off)
                }
            }
        }
    }

    private fun isD2Available(): Boolean = try {
        context.packageManager.getPackageInfo(VISDISPLAY_PACKAGE, 0)
        true
    } catch (e: PackageManager.NameNotFoundException) {
        false
    }

    private fun isD2On(): Boolean {
        val preset = Settings.Secure.getString(context.contentResolver, VISDISPLAY_ACTIVE_PRESET)
        return preset != null && preset != "off"
    }

    private fun toggleD2() {
        try {
            context.startService(Intent(VISDISPLAY_ACTION_TOGGLE).setClassName(
                VISDISPLAY_PACKAGE, "$VISDISPLAY_PACKAGE.VisDisplayService"))
        } catch (e: Exception) {
            Log.e(TAG, "Failed to toggle D2", e)
        }
        // VisDisplay switches the chip asynchronously; read the result back shortly after.
        handler.postDelayed({ refresh() }, 800)
        handler.postDelayed({ refresh() }, 2000)
    }

    private fun dp(value: Int): Int = (value * context.resources.displayMetrics.density).toInt()

    companion object {
        private const val TAG = "GameBarQuickActions"
        private const val VISDISPLAY_PACKAGE = "com.xiaomi.visdisplay"
        private const val VISDISPLAY_ACTION_TOGGLE = "com.xiaomi.visdisplay.ACTION_TOGGLE_TILE"
        private const val VISDISPLAY_ACTIVE_PRESET = "visdisplay_active_preset"

        @Volatile
        private var instance: QuickActionsOverlay? = null

        fun getInstance(context: Context): QuickActionsOverlay =
            instance ?: synchronized(this) {
                instance ?: QuickActionsOverlay(context.applicationContext).also { instance = it }
            }
    }
}
