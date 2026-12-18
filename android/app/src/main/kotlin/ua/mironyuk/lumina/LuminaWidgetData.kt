package ua.mironyuk.lumina

import android.content.SharedPreferences
import java.util.Calendar
import kotlin.math.floor
import kotlin.math.max

/**
 * Reads what the app saved (see home_widget_sync.dart) and works out
 * "safe to spend today" for the current date. After midnight it moves
 * yesterday's spending into "before today" itself, so the morning number
 * is right even if the app has not been opened yet.
 */
object LuminaWidgetData {

    data class Snapshot(
        val ready: Boolean,
        val hasLimit: Boolean,
        val safeToday: Double,
        val spentMonth: Double,
        val limit: Double,
        val daysLeft: Int,
        val lang: String,
        val currency: String,
    ) {
        val progress: Int
            get() = if (limit > 0) (spentMonth / limit * 100).toInt().coerceIn(0, 100) else 0
    }

    fun read(prefs: SharedPreferences, now: Calendar = Calendar.getInstance()): Snapshot {
        val lang = prefs.getString("lw_lang", null) ?: "uk"
        val currency = prefs.getString("lw_currency", null) ?: "₴"
        val saved = prefs.getString("lw_date", null)
            ?: return Snapshot(false, false, 0.0, 0.0, 0.0, 0, lang, currency)

        val parts = saved.split("-").mapNotNull { it.toIntOrNull() }
        val limit = num(prefs, "lw_limit")
        var before = num(prefs, "lw_spent_before")
        var today = num(prefs, "lw_spent_today")

        val year = now.get(Calendar.YEAR)
        val month = now.get(Calendar.MONTH) + 1
        val day = now.get(Calendar.DAY_OF_MONTH)
        val sameMonth = parts.size == 3 && parts[0] == year && parts[1] == month
        if (!sameMonth) {
            // A new month: nothing spent in it yet as far as we know.
            before = 0.0
            today = 0.0
        } else if (parts[2] != day) {
            before += today
            today = 0.0
        }

        val daysInMonth = now.getActualMaximum(Calendar.DAY_OF_MONTH)
        val daysLeft = daysInMonth - day + 1
        var safe = 0.0
        val leftAtStart = limit - before
        if (limit > 0 && leftAtStart > 0 && daysLeft > 0) {
            safe = max(0.0, floor(leftAtStart / daysLeft - today))
        }
        return Snapshot(true, limit > 0, safe, before + today, limit, daysLeft, lang, currency)
    }

    private fun num(prefs: SharedPreferences, key: String): Double =
        prefs.getString(key, null)?.toDoubleOrNull() ?: 0.0

    // ── Texts in the app's language (not the phone's) ──────────────────

    fun safeTodayLabel(lang: String) = when (lang) {
        "ru" -> "Можно сегодня"
        "en" -> "Safe to spend today"
        else -> "Можна сьогодні"
    }

    fun monthSpentLabel(lang: String) = when (lang) {
        "ru" -> "Траты за месяц"
        "en" -> "Spent this month"
        else -> "Витрати за місяць"
    }

    fun openAppLabel(lang: String) = when (lang) {
        "ru" -> "Откройте Lumina"
        "en" -> "Open Lumina"
        else -> "Відкрийте Lumina"
    }

    fun daysLeftLabel(lang: String, n: Int): String {
        if (lang == "en") return if (n == 1) "1 day left" else "$n days left"
        val mod10 = n % 10
        val mod100 = n % 100
        val form = when {
            mod10 == 1 && mod100 != 11 -> 0
            mod10 in 2..4 && mod100 !in 12..14 -> 1
            else -> 2
        }
        return if (lang == "ru") {
            listOf("Остался $n день", "Осталось $n дня", "Осталось $n дней")[form]
        } else {
            listOf("Залишився $n день", "Залишилось $n дні", "Залишилось $n днів")[form]
        }
    }

    /** "1 479 ₴": whole units, thin-spaced thousands, like in the app. */
    fun money(value: Double, currency: String): String {
        val digits = floor(value).toLong().toString()
        val grouped = digits.reversed().chunked(3).joinToString("\u00A0").reversed()
        return "$grouped\u00A0$currency"
    }
}
