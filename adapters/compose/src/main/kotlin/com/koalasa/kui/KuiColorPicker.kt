package com.koalasa.kui

import androidx.compose.foundation.Canvas
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.gestures.detectDragGestures
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.wrapContentSize
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Switch
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.drawscope.Stroke
import androidx.compose.ui.graphics.luminance
import androidx.compose.ui.input.pointer.pointerInput
import androidx.compose.ui.unit.dp
import kotlin.math.atan2
import kotlin.math.hypot
import kotlin.math.min
import kotlin.math.roundToInt

private val KuiPresetColors = listOf(
    Color(0xFF315C55),
    Color(0xFF7A2C91),
    Color(0xFFB04775),
    Color(0xFF687A58),
    Color(0xFFD43D78),
    Color(0xFF6E63A6),
    Color(0xFF3366FF),
    Color(0xFF111111),
)

private fun Color.toHex(): String {
    val r = (red * 255f).roundToInt().coerceIn(0, 255)
    val g = (green * 255f).roundToInt().coerceIn(0, 255)
    val b = (blue * 255f).roundToInt().coerceIn(0, 255)
    return "#%02X%02X%02X".format(r, g, b)
}

private fun parseHex(value: String): Color? {
    val cleaned = value.trim().removePrefix("#").uppercase()
    if (cleaned.length != 6 || cleaned.any { !it.isDigit() && it.lowercaseChar() !in 'a'..'f' }) return null
    val r = cleaned.substring(0, 2).toInt(16)
    val g = cleaned.substring(2, 4).toInt(16)
    val b = cleaned.substring(4, 6).toInt(16)
    return Color(red = r / 255f, green = g / 255f, blue = b / 255f, alpha = 1f)
}

@Composable
private fun KuiSwatch(
    color: Color,
    selected: Boolean,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
) {
    Box(
        modifier = modifier
            .size(28.dp)
            .clip(CircleShape)
            .background(color)
            .clickable(onClick = onClick),
        contentAlignment = Alignment.Center,
    ) {
        if (selected) {
            Box(
                Modifier.size(30.dp).clip(CircleShape).background(Color.White.copy(alpha = 0.9f)),
            )
        }
    }
}

/**
 * Selector de acento KUI: HEX, rueda HSV, favoritos, recientes, Material You,
 * vista previa y restablecimiento. El color se emite solo cuando es válido.
 */
@Composable
fun KuiColorPicker(
    currentColor: Color,
    onColorChange: (Color) -> Unit,
    modifier: Modifier = Modifier,
    recentColors: List<Color> = emptyList(),
    favoriteColors: List<Color> = emptyList(),
    dynamicColor: Boolean = false,
    showMaterialYou: Boolean = true,
    onToggleMaterialYou: ((Boolean) -> Unit)? = null,
    onReset: (() -> Unit)? = null,
) {
    var hex by remember(currentColor) { mutableStateOf(currentColor.toHex()) }

    LaunchedEffect(currentColor) {
        hex = currentColor.toHex()
    }

    Column(
        modifier = modifier.fillMaxWidth(),
        verticalArrangement = Arrangement.spacedBy(12.dp),
    ) {
        Row(
            modifier = Modifier.fillMaxWidth(),
            verticalAlignment = Alignment.CenterVertically,
            horizontalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            Text("Acento", style = MaterialTheme.typography.titleSmall, modifier = Modifier.weight(1f))
            if (showMaterialYou) {
                Text("Material You", style = MaterialTheme.typography.bodySmall)
                Switch(
                    checked = dynamicColor,
                    onCheckedChange = { onToggleMaterialYou?.invoke(it) },
                )
            }
        }

        Box(
            modifier = Modifier
                .fillMaxWidth()
                .height(88.dp)
                .clip(MaterialTheme.shapes.medium)
                .background(currentColor),
            contentAlignment = Alignment.CenterStart,
        ) {
            Text(
                text = if (currentColor.luminance() > 0.179f) "Texto oscuro" else "Texto claro",
                color = if (currentColor.luminance() > 0.179f) Color.Black else Color.White,
                modifier = Modifier.padding(16.dp),
                style = MaterialTheme.typography.labelLarge,
            )
        }

        OutlinedTextField(
            value = hex,
            onValueChange = { value ->
                hex = value
                parseHex(value)?.let(onColorChange)
            },
            modifier = Modifier.fillMaxWidth(),
            singleLine = true,
            label = { Text("HEX (#RRGGBB)") },
            isError = hex.isNotBlank() && parseHex(hex) == null && hex.length >= 7,
            supportingText = { Text("Usa #RRGGBB. El color se aplica al terminar de escribir un valor válido.") },
        )

        KuiColorWheel(
            color = currentColor,
            onColorChange = onColorChange,
            modifier = Modifier.align(Alignment.CenterHorizontally),
        )

        KuiColorRow("Recientes", recentColors, onColorChange)
        KuiColorRow("Favoritos", favoriteColors, onColorChange)

        Row(
            modifier = Modifier.fillMaxWidth().horizontalScroll(rememberScrollState()),
            horizontalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            KuiPresetColors.forEach { color ->
                KuiSwatch(
                    color = color,
                    selected = color.toHex().equals(currentColor.toHex(), ignoreCase = true),
                    onClick = { onColorChange(color) },
                    modifier = Modifier,
                )
            }
        }

        Row(
            modifier = Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.End,
        ) {
            if (onReset != null) {
                androidx.compose.material3.TextButton(onClick = onReset) {
                    Text("Restablecer")
                }
            }
        }
    }
}

@Composable
private fun KuiColorRow(
    label: String,
    colors: List<Color>,
    onColorChange: (Color) -> Unit,
) {
    if (colors.isEmpty()) return
    Column(verticalArrangement = Arrangement.spacedBy(4.dp)) {
        Text(label, style = MaterialTheme.typography.labelMedium)
        Row(
            modifier = Modifier.horizontalScroll(rememberScrollState()),
            horizontalArrangement = Arrangement.spacedBy(8.dp),
        ) {
            colors.forEach { color ->
                KuiSwatch(
                    color = color,
                    selected = color.toHex().equals(currentHex(color), ignoreCase = true),
                    onClick = { onColorChange(color) },
                    modifier = Modifier,
                )
            }
        }
    }
}

private fun currentHex(color: Color): String = color.toHex()

@Composable
fun KuiColorWheel(
    color: Color,
    onColorChange: (Color) -> Unit,
    modifier: Modifier = Modifier,
) {
    val radius = 112.dp
    Box(
        modifier = modifier
            .wrapContentSize()
            .size(radius * 2f),
        contentAlignment = Alignment.Center,
    ) {
        Canvas(
            modifier = Modifier
                .size(radius * 2f)
                .pointerInput(color) {
                    detectDragGestures { change, _ ->
                        change.consume()
                        val maxRadius = min(size.width, size.height) / 2f
                        if (maxRadius <= 0f) return@detectDragGestures
                        val center = Offset(size.width / 2f, size.height / 2f)
                        val dx = change.position.x - center.x
                        val dy = change.position.y - center.y
                        val distance = hypot(dx, dy)
                        val saturation = (distance / maxRadius).coerceIn(0f, 1f)
                        var hue = Math.toDegrees(atan2(dy.toDouble(), dx.toDouble())).toFloat()
                        if (hue < 0f) hue += 360f
                        onColorChange(Color.hsv(hue, saturation, 1f))
                    }
                },
        ) {
            val center = Offset(size.width / 2f, size.height / 2f)
            val circleRadius = min(size.width, size.height) / 2f
            val hues = List(12) { Color.hsv(it * 30f, 1f, 1f) }
            drawCircle(
                brush = Brush.sweepGradient(hues),
                radius = circleRadius,
                center = center,
            )
            drawCircle(
                brush = Brush.verticalGradient(
                    colors = listOf(
                        Color.White.copy(alpha = 0.55f),
                        Color.Transparent,
                        Color.Black.copy(alpha = 0.55f),
                    ),
                ),
                radius = circleRadius,
                center = center,
            )
            drawCircle(
                color = Color.Black.copy(alpha = 0.18f),
                radius = circleRadius,
                style = Stroke(width = 2f),
            )
        }
    }
}