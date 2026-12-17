/*
 * SPDX-FileCopyrightText: 2026 davidferguss
 * SPDX-License-Identifier: Apache-2.0
 */

package com.android.gamebar

import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.content.IntentFilter
import android.os.BatteryManager
import android.os.Handler
import android.os.Looper
import android.os.SystemProperties
import android.util.Log
import android.widget.Toast

/**
 * Bypass charging while gaming: the phone keeps running from the charger
 * but the battery neither charges nor discharges.
 *
 * The app only flips [PROP]; an init trigger writes the charger node, so
 * no app domain needs write access to vendor sysfs.
 *
 * Safety rules, modelled on the Resurrection Remix bypass charge service:
 *  - only with a wired charger plugged in, and switched off when unplugged;
 *  - never below [MIN_LEVEL] percent;
 *  - charging resumes [SCREEN_OFF_TIMEOUT_MS] after the screen turns off;
 *  - charging resumes when the GameBar overlay goes away (game closed).
 */
object ChargeBypassController {

    private const val TAG = "GameBarBypass"
    private const val PROP = "sys.gamebar.charge_bypass"
    const val MIN_LEVEL = 20
    private const val SCREEN_OFF_TIMEOUT_MS = 5 * 60 * 1000L

    private val handler = Handler(Looper.getMainLooper())
    private var appContext: Context? = null
    private var receiverRegistered = false

    private val screenOffRunnable = Runnable {
        appContext?.let { disable(it, R.string.bypass_off_screen) }
    }

    private val receiver = object : BroadcastReceiver() {
        override fun onReceive(context: Context, intent: Intent) {
            when (intent.action) {
                Intent.ACTION_BATTERY_CHANGED -> {
                    val reason = blockReason(intent)
                    if (reason != 0) disable(context, reason)
                }
                Intent.ACTION_SCREEN_OFF ->
                    handler.postDelayed(screenOffRunnable, SCREEN_OFF_TIMEOUT_MS)
                Intent.ACTION_SCREEN_ON ->
                    handler.removeCallbacks(screenOffRunnable)
            }
        }
    }

    fun isActive(): Boolean = SystemProperties.getBoolean(PROP, false)

    /** Returns 0 when bypass may run, otherwise the string id of the reason it can't. */
    fun blockReason(context: Context): Int {
        val battery = context.registerReceiver(null, IntentFilter(Intent.ACTION_BATTERY_CHANGED))
            ?: return R.string.bypass_not_plugged
        return blockReason(battery)
    }

    private fun blockReason(battery: Intent): Int {
        val plugged = battery.getIntExtra(BatteryManager.EXTRA_PLUGGED, 0)
        if (plugged and (BatteryManager.BATTERY_PLUGGED_AC or BatteryManager.BATTERY_PLUGGED_USB) == 0) {
            return R.string.bypass_not_plugged
        }
        val level = battery.getIntExtra(BatteryManager.EXTRA_LEVEL, -1)
        val scale = battery.getIntExtra(BatteryManager.EXTRA_SCALE, 100)
        if (level < 0 || scale <= 0 || level * 100 / scale < MIN_LEVEL) {
            return R.string.bypass_low_battery
        }
        return 0
    }

    /** Toggles bypass and returns the new state. */
    fun toggle(context: Context): Boolean {
        if (isActive()) {
            disable(context, R.string.bypass_off)
            return false
        }
        return enable(context)
    }

    fun enable(context: Context): Boolean {
        val ctx = context.applicationContext
        val reason = blockReason(ctx)
        if (reason != 0) {
            Toast.makeText(ctx, reason, Toast.LENGTH_SHORT).show()
            return false
        }
        appContext = ctx
        if (!receiverRegistered) {
            val filter = IntentFilter().apply {
                addAction(Intent.ACTION_BATTERY_CHANGED)
                addAction(Intent.ACTION_SCREEN_OFF)
                addAction(Intent.ACTION_SCREEN_ON)
            }
            ctx.registerReceiver(receiver, filter, Context.RECEIVER_NOT_EXPORTED)
            receiverRegistered = true
        }
        setProp(true)
        Toast.makeText(ctx, R.string.bypass_on, Toast.LENGTH_SHORT).show()
        return true
    }

    fun disable(context: Context, messageRes: Int = 0) {
        val ctx = context.applicationContext
        handler.removeCallbacks(screenOffRunnable)
        if (receiverRegistered) {
            try {
                ctx.unregisterReceiver(receiver)
            } catch (e: IllegalArgumentException) {
                Log.w(TAG, "Receiver already unregistered")
            }
            receiverRegistered = false
        }
        if (isActive()) {
            setProp(false)
            if (messageRes != 0) Toast.makeText(ctx, messageRes, Toast.LENGTH_SHORT).show()
        }
    }

    private fun setProp(on: Boolean) {
        try {
            SystemProperties.set(PROP, if (on) "1" else "0")
            Log.i(TAG, "Bypass charging ${if (on) "on" else "off"}")
        } catch (e: RuntimeException) {
            Log.e(TAG, "Failed to set $PROP", e)
        }
    }
}
