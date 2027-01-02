package com.workwithafridi.motomileage

import android.content.Context
import android.content.res.Configuration
import org.json.JSONObject

/** Colours exported by the Flutter theme (ARGB ints). */
class Palette(val paper: Int, val ink: Int, val muted: Int, val rule: Int, val signal: Int, val signalText: Int) {
    companion object {
        fun from(json: JSONObject?, dark: Boolean): Palette {
            fun color(key: String, light: Long, night: Long): Int {
                val fallback = if (dark) night else light
                return (json?.optLong(key, fallback) ?: fallback).toInt()
            }
            return Palette(
                paper = color("paper", 0xFFE9E6DD, 0xFF191916),
                ink = color("ink", 0xFF171715, 0xFFF0EDE5),
                muted = color("muted", 0xFF5E5C55, 0xFFB8B5AB),
                rule = color("rule", 0xFFCCC9C0, 0xFF41413A),
                signal = color("signal", 0xFFDB4A12, 0xFFFF7A47),
                signalText = color("signalText", 0xFFB0380A, 0xFFFF7A47),
            )
        }
    }
}

class ServiceData(val title: String, val detail: String, val progress: Float, val overdue: Boolean)

/** What the widgets show. Every text is already translated and formatted. */
class WidgetData(private val root: JSONObject) {
    val services: List<ServiceData> = root.optJSONArray("services")?.let { array ->
        (0 until array.length()).mapNotNull { array.optJSONObject(it) }.map {
            ServiceData(
                title = it.optString("title"),
                detail = it.optString("detail"),
                progress = it.optDouble("progress", 0.0).toFloat(),
                overdue = it.optBoolean("overdue"),
            )
        }
    } ?: emptyList()

    fun text(key: String): String? = if (root.isNull(key)) null else root.optString(key)

    fun palette(context: Context): Palette {
        val dark = when (root.optString("themeMode")) {
            "light" -> false
            "dark" -> true
            else -> isNight(context)
        }
        val colors = root.optJSONObject("colors")
        return Palette.from(colors?.optJSONObject(if (dark) "dark" else "light"), dark)
    }
}

fun isNight(context: Context): Boolean =
    context.resources.configuration.uiMode and Configuration.UI_MODE_NIGHT_MASK ==
        Configuration.UI_MODE_NIGHT_YES

/** Keeps the last snapshot, so widgets draw without the Flutter engine. */
object WidgetStore {
    private const val PREFS = "motomileage_widgets"
    private const val DATA = "data"

    private fun prefs(context: Context) = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

    fun save(context: Context, json: String) {
        prefs(context).edit().putString(DATA, json).apply()
    }

    fun load(context: Context): WidgetData? = try {
        prefs(context).getString(DATA, null)?.let { WidgetData(JSONObject(it)) }
    } catch (_: org.json.JSONException) {
        null
    }
}
