/*
 * SPDX-FileCopyrightText: 2025-2026 kenway214
 * SPDX-License-Identifier: Apache-2.0
 */

package com.android.gamebar

import com.android.gamebar.utils.SysfsDetector
import java.io.BufferedReader
import java.io.File
import java.io.FileReader
import java.io.IOException
import java.util.Locale

object GameBarCpuInfo {
    /** Half of the cores: the ones that a game keeps busy. */
    private const val HOTTEST_CORES = 4

    private var prevIdle = -1L
    private var prevTotal = -1L

    fun getCpuUsage(): String {
        val line = readLine(GameBarConfig.procStatPath)
        if (line == null || !line.startsWith("cpu ")) return "N/A"
        val parts = line.split("\\s+".toRegex())
        if (parts.size < 8) return "N/A"

        return try {
            val user = parts[1].toLong()
            val nice = parts[2].toLong()
            val system = parts[3].toLong()
            val idle = parts[4].toLong()
            val iowait = parts[5].toLong()
            val irq = parts[6].toLong()
            val softirq = parts[7].toLong()
            val steal = if (parts.size > 8) parts[8].toLong() else 0L

            val total = user + nice + system + idle + iowait + irq + softirq + steal

            if (prevTotal != -1L && total != prevTotal) {
                val diffTotal = total - prevTotal
                val diffIdle = idle - prevIdle
                val usage = 100 * (diffTotal - diffIdle) / diffTotal
                prevTotal = total
                prevIdle = idle
                usage.toString()
            } else {
                prevTotal = total
                prevIdle = idle
                "N/A"
            }
        } catch (_: NumberFormatException) {
            "N/A"
        }
    }

    fun getCpuFrequencies(): List<String> {
        val result = mutableListOf<String>()
        val basePath = GameBarConfig.cpuBasePath ?: return result

        val cpuDir = File(basePath)
        val files = cpuDir.listFiles { _, name -> name.matches(Regex("cpu\\d+")) }
        if (files.isNullOrEmpty()) {
            return result
        }

        val cpuFolders = files.toMutableList()
        cpuFolders.sortBy { extractCpuNumber(it) }

        for (cpu in cpuFolders) {
            val freqPath = "${cpu.absolutePath}/cpufreq/scaling_cur_freq"
            val freqStr = readLine(freqPath)
            if (!freqStr.isNullOrEmpty()) {
                try {
                    val khz = freqStr.trim().toInt()
                    val mhz = khz / 1000
                    result.add("${cpu.name}: $mhz MHz")
                } catch (_: NumberFormatException) {
                    result.add("${cpu.name}: N/A")
                }
            } else {
                result.add("${cpu.name}: offline or frequency not available")
            }
        }
        return result
    }

    /** Readable temperature sensors of each core, which are inside the processor. */
    private val coreSensors: List<List<File>> by lazy {
        val name = Regex("cpu-(\\d+-\\d+)-\\d+")
        File("/sys/class/thermal").listFiles { zone -> zone.name.startsWith("thermal_zone") }
            .orEmpty()
            .mapNotNull { zone ->
                val core = readLine("$zone/type")?.trim()?.let(name::matchEntire)
                core?.let { it.groupValues[1] to File(zone, "temp") }
            }
            .groupBy({ it.first }, { it.second })
            .values.toList()
    }

    /**
     * Average of the hottest cores, or null without sensors in the cores. The thermistor of the
     * board (cpu_therm) can stay 40 degrees below them under load.
     */
    private fun getHottestCoresTemp(): Float? {
        val hottest = coreSensors
            .mapNotNull { sensors ->
                sensors.mapNotNull { readLine(it.path)?.trim()?.toFloatOrNull()?.div(1000f) }
                    .filter { it in 1f..150f }
                    .maxOrNull()
            }
            .sortedDescending()
            .take(HOTTEST_CORES)
        return if (hottest.isEmpty()) null else hottest.average().toFloat()
    }

    fun getCpuTemp(): String {
        getHottestCoresTemp()?.let { return String.format(Locale.getDefault(), "%.1f", it) }

        val (path, divider) = GameBarConfig.getCpuTempConfig()
        if (!path.isNullOrEmpty()) {
            val line = readLine(path)
            if (line != null) {
                val cleanLine = line.trim()
                try {
                    val raw = cleanLine.toFloat()
                    val div = if (divider > 0) divider else 1000
                    val celsius = raw / div.toFloat()
                    if (celsius in 0f..150f) {
                        return String.format(Locale.getDefault(), "%.1f", celsius)
                    }
                } catch (_: NumberFormatException) {}
            }
        }

        // Fallback: HardwarePropertiesManager framework API
        GameBarConfig.context?.let { ctx ->
            SysfsDetector.getHardwarePropertiesCpuTemp(ctx)?.let { c ->
                return String.format(Locale.getDefault(), "%.1f", c)
            }
        }

        return "N/A"
    }

    private fun extractCpuNumber(file: File): Int {
        val name = file.name
        val numberPart = name.replace("cpu", "")
        return numberPart.toIntOrNull() ?: 0
    }

    private fun readLine(path: String): String? {
        return try {
            BufferedReader(FileReader(path)).use { it.readLine() }
        } catch (_: IOException) {
            null
        }
    }
}
