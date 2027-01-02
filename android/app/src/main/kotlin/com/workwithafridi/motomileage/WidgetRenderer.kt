package com.workwithafridi.motomileage

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.RectF
import android.graphics.Typeface
import android.os.Build
import android.text.StaticLayout
import android.text.TextPaint
import android.text.TextUtils
import kotlin.math.max
import kotlin.math.min
import kotlin.math.sqrt

/**
 * Draws the widgets with Canvas so they match the app's paper, Inter and dots.
 * Coordinates are in dp; the canvas is scaled once.
 */
object WidgetRenderer {
    /** Side of the square in the top right corner that opens the fuel form. */
    const val BUTTON = 56f

    private const val MAX_PIXELS = 1_000_000f
    private const val PAD = 16f
    private const val DOTS = 10
    private val typefaces = HashMap<Int, Typeface>()

    private fun fontFor(context: Context, weight: Int): Typeface = typefaces.getOrPut(weight) {
        val fallback = Typeface.create(Typeface.DEFAULT, if (weight >= 600) Typeface.BOLD else Typeface.NORMAL)
        if (Build.VERSION.SDK_INT < 26) return@getOrPut fallback
        try {
            Typeface.Builder(context.assets, "flutter_assets/assets/fonts/inter/Inter-Variable.ttf")
                .setFontVariationSettings("'wght' $weight")
                .build() ?: fallback
        } catch (_: Exception) {
            fallback
        }
    }

    private fun text(context: Context, weight: Int, size: Float, color: Int) =
        TextPaint(Paint.ANTI_ALIAS_FLAG).apply {
            typeface = fontFor(context, weight)
            textSize = size
            this.color = color
        }

    private fun fit(value: String, paint: TextPaint, width: Float): String =
        TextUtils.ellipsize(value, paint, max(0f, width), TextUtils.TruncateAt.END).toString()

    private fun surface(context: Context, width: Float, height: Float, palette: Palette): Pair<Bitmap, Canvas> {
        val density = context.resources.displayMetrics.density
        val scale = min(density, sqrt(MAX_PIXELS / (width * height)))
        val bitmap = Bitmap.createBitmap(
            max(1, (width * scale).toInt()),
            max(1, (height * scale).toInt()),
            Bitmap.Config.ARGB_8888,
        )
        val canvas = Canvas(bitmap)
        canvas.scale(bitmap.width / width, bitmap.height / height)
        val paint = Paint(Paint.ANTI_ALIAS_FLAG).apply { color = palette.paper }
        canvas.drawRoundRect(RectF(0f, 0f, width, height), 28f, 28f, paint)
        return Pair(bitmap, canvas)
    }

    /** The next services as dot meters, with a button that logs fuel. */
    fun service(context: Context, palette: Palette, data: WidgetData, width: Float, height: Float): Bitmap {
        val (bitmap, canvas) = surface(context, width, height, palette)
        val fill = Paint(Paint.ANTI_ALIAS_FLAG)

        val tall = height >= 130f
        val headWidth = width - PAD - BUTTON
        if (tall) {
            val name = text(context, 600, 12f, palette.muted)
            canvas.drawText(fit(data.text("bike") ?: "", name, headWidth), PAD, PAD + 11f, name)
            val odometer = text(context, 800, 24f, palette.ink)
            canvas.drawText(fit(data.text("odometer") ?: "—", odometer, headWidth), PAD, PAD + 36f, odometer)
        } else {
            val name = text(context, 800, 15f, palette.ink)
            canvas.drawText(fit(data.text("bike") ?: "", name, headWidth), PAD, PAD + 17f, name)
        }

        fill.color = palette.ink
        val cx = width - BUTTON / 2f - 2f
        val cy = BUTTON / 2f + 2f
        canvas.drawCircle(cx, cy, 18f, fill)
        fill.color = palette.paper
        canvas.drawRoundRect(RectF(cx - 7f, cy - 1.2f, cx + 7f, cy + 1.2f), 1.2f, 1.2f, fill)
        canvas.drawRoundRect(RectF(cx - 1.2f, cy - 7f, cx + 1.2f, cy + 7f), 1.2f, 1.2f, fill)

        val top = if (tall) 64f else BUTTON - 4f
        val rowHeight = 40f
        val rows = ((height - top - 6f) / rowHeight).toInt()
        if (data.services.isEmpty()) {
            val note = text(context, 500, 13f, palette.muted)
            canvas.drawText(fit(data.text("noServices") ?: "", note, width - PAD * 2), PAD, top + 20f, note)
            return bitmap
        }
        val title = text(context, 700, 13.5f, palette.ink)
        val detail = text(context, 500, 11f, palette.muted)
        val late = text(context, 600, 11f, palette.signalText)
        val dot = 7f
        val step = 10f
        // Ten dots, and room for the ring that marks an overdue job.
        val meter = (DOTS + 1) * step - (step - dot)
        val textWidth = width - PAD * 2 - meter - 10f
        data.services.take(max(1, rows)).forEachIndexed { index, item ->
            val y = top + index * rowHeight
            fill.style = Paint.Style.FILL
            fill.color = palette.rule
            canvas.drawRect(PAD, y, width - PAD, y + 1f, fill)
            canvas.drawText(fit(item.title, title, textWidth), PAD, y + 18f, title)
            val note = if (item.overdue) late else detail
            canvas.drawText(fit(item.detail, note, textWidth), PAD, y + 32f, note)
            val filled = (item.progress * DOTS).toInt().coerceIn(0, DOTS)
            val left = width - PAD - meter + dot / 2f
            for (position in 0 until DOTS) {
                fill.color = if (position < filled) palette.ink else palette.rule
                canvas.drawCircle(left + position * step, y + rowHeight / 2f, dot / 2f, fill)
            }
            if (item.overdue) {
                fill.style = Paint.Style.STROKE
                fill.strokeWidth = 1.8f
                fill.color = palette.signal
                canvas.drawCircle(left + DOTS * step, y + rowHeight / 2f, dot / 2f - 0.9f, fill)
            }
        }
        return bitmap
    }

    /** Average mileage as one large number, with the range under it. */
    fun mileage(context: Context, palette: Palette, data: WidgetData, width: Float, height: Float): Bitmap {
        val average = data.text("average")
            ?: return message(context, palette, data.text("averageLabel") ?: "", data.text("noAverage") ?: "", width, height)
        val (bitmap, canvas) = surface(context, width, height, palette)
        val room = width - PAD * 2
        val small = text(context, 600, 11.5f, palette.muted)
        canvas.drawText(fit(data.text("averageLabel") ?: "", small, room), PAD, PAD + 11f, small)

        val figure = text(context, 800, (height * 0.38f).coerceIn(24f, 64f), palette.ink).apply { letterSpacing = -0.05f }
        val measured = figure.measureText(average)
        if (measured > room) figure.textSize *= room / measured
        val range = data.text("range")
        val foot = listOfNotNull(data.text("mileageUnit"), range)
        // Units, then range, sit on the bottom edge. Small widgets keep the unit.
        val lines = if (height >= 110f) foot else foot.take(1)
        var y = height - PAD - (lines.size - 1) * 16f
        canvas.drawText(average, PAD, y - 18f, figure)
        for (line in lines) {
            canvas.drawText(fit(line, small, room), PAD, y, small)
            y += 16f
        }
        return bitmap
    }

    fun message(context: Context, palette: Palette, title: String, body: String, width: Float, height: Float): Bitmap {
        val (bitmap, canvas) = surface(context, width, height, palette)
        val room = max(1, (width - PAD * 2).toInt())
        fun layout(value: String, paint: TextPaint, lines: Int) =
            StaticLayout.Builder.obtain(value, 0, value.length, paint, room)
                .setMaxLines(lines).setEllipsize(TextUtils.TruncateAt.END).build()
        val head = layout(title, text(context, 800, 15f, palette.ink), 2)
        val rest = layout(body, text(context, 500, 12f, palette.muted), 3)
        canvas.translate(PAD, max(PAD, (height - head.height - 6f - rest.height) / 2f))
        head.draw(canvas)
        canvas.translate(0f, head.height + 6f)
        rest.draw(canvas)
        return bitmap
    }
}
