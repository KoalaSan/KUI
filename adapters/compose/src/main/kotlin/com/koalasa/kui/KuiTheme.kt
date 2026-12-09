package com.koalasa.kui

import android.content.Context
import android.os.Build
import androidx.compose.foundation.isSystemInDarkTheme
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Shapes
import androidx.compose.material3.Typography
import androidx.compose.material3.darkColorScheme
import androidx.compose.material3.dynamicDarkColorScheme
import androidx.compose.material3.dynamicLightColorScheme
import androidx.compose.material3.lightColorScheme
import androidx.compose.runtime.Composable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.luminance
import androidx.compose.ui.unit.dp

/** Estilo visual completo. El acento y el modo de color son independientes. */
enum class KuiStyle { MINIMAL, EGIRL, KAWAII }

/** Modo de aparición independiente del estilo. */
enum class KuiMode { LIGHT, DARK, SYSTEM }

/** Métricas compartidas por los tres estilos. */
data class KuiMetrics(val radiusDp: Int, val strokeDp: Int, val motionScale: Float)

fun kuiMetrics(style: KuiStyle): KuiMetrics = when (style) {
    KuiStyle.MINIMAL -> KuiMetrics(12, 1, 1f)
    KuiStyle.EGIRL -> KuiMetrics(8, 2, 1f)
    KuiStyle.KAWAII -> KuiMetrics(24, 1, 0.85f)
}

val KuiTouchTarget = 48

private fun KuiStyle.primary(dark: Boolean): Color = when (this) {
    KuiStyle.MINIMAL -> if (dark) Color(0xFF9DD5C8) else Color(0xFF315C55)
    KuiStyle.EGIRL -> if (dark) Color(0xFFE7A8FF) else Color(0xFF7A2C91)
    KuiStyle.KAWAII -> if (dark) Color(0xFFFFB0CF) else Color(0xFFB04775)
}

private fun KuiStyle.secondary(dark: Boolean): Color = when (this) {
    KuiStyle.MINIMAL -> if (dark) Color(0xFFB7CAA1) else Color(0xFF687A58)
    KuiStyle.EGIRL -> if (dark) Color(0xFFFF8DBB) else Color(0xFFD43D78)
    KuiStyle.KAWAII -> if (dark) Color(0xFFC7B9FF) else Color(0xFF6E63A6)
}

private data class KuiPalette(
    val background: Color,
    val surface: Color,
    val onSurface: Color,
)

private fun KuiStyle.palette(dark: Boolean): KuiPalette = when (this) {
    KuiStyle.MINIMAL -> if (dark) {
        KuiPalette(Color(0xFF121414), Color(0xFF1B1F1E), Color(0xFFE6E9E6))
    } else {
        KuiPalette(Color(0xFFFAFAF7), Color(0xFFFFFFFF), Color(0xFF1B1D1B))
    }
    KuiStyle.EGIRL -> if (dark) {
        KuiPalette(Color(0xFF171119), Color(0xFF251A29), Color(0xFFF8EAF6))
    } else {
        KuiPalette(Color(0xFFFFF7FC), Color(0xFFFFFFFF), Color(0xFF241B25))
    }
    KuiStyle.KAWAII -> if (dark) {
        KuiPalette(Color(0xFF1D151B), Color(0xFF2B2028), Color(0xFFFFEAF3))
    } else {
        KuiPalette(Color(0xFFFFF8FB), Color(0xFFFFFFFF), Color(0xFF2A2027))
    }
}

/**
 * Esquema semántico del estilo. Si [accent] no es nulo, reemplaza el primary
 * conservando el secondary del estilo y calcula onPrimary por luminancia.
 */
fun kuiColorScheme(
    style: KuiStyle,
    dark: Boolean,
    accent: Color? = null,
    dynamic: Boolean = false,
    context: Context? = null,
    amoled: Boolean = false,
): androidx.compose.material3.ColorScheme {
    val palette = style.palette(dark)
    val base = when {
        dynamic && context != null && Build.VERSION.SDK_INT >= Build.VERSION_CODES.S ->
            if (dark) dynamicDarkColorScheme(context) else dynamicLightColorScheme(context)
        dark -> darkColorScheme()
        else -> lightColorScheme()
    }
    val primary = accent ?: style.primary(dark)
    val scheme = base.copy(
        primary = primary,
        onPrimary = if (primary.luminance() > 0.179f) Color.Black else Color.White,
        secondary = style.secondary(dark),
        background = palette.background,
        onBackground = palette.onSurface,
        surface = palette.surface,
        onSurface = palette.onSurface,
        surfaceVariant = palette.surface,
        onSurfaceVariant = palette.onSurface,
    )
    if (!amoled) return scheme
    return scheme.copy(
        background = Color.Black,
        onBackground = Color.White,
        surface = Color.Black,
        onSurface = Color.White,
        surfaceContainerLowest = Color.Black,
        surfaceContainerLow = Color(0xFF0B0B0B),
        surfaceContainer = Color(0xFF111111),
        surfaceContainerHigh = Color(0xFF191919),
        surfaceContainerHighest = Color(0xFF212121),
        surfaceBright = Color(0xFF212121),
        surfaceDim = Color.Black,
    )
}

@Composable
fun kuiIsDark(mode: KuiMode): Boolean = when (mode) {
    KuiMode.LIGHT -> false
    KuiMode.DARK -> true
    KuiMode.SYSTEM -> isSystemInDarkTheme()
}

/** Formas de KUI: radio base del estilo con derivados coherentes. */
fun kuiShapes(style: KuiStyle): Shapes {
    val radius = kuiMetrics(style).radiusDp
    return Shapes(
        small = androidx.compose.foundation.shape.RoundedCornerShape((radius / 2).dp),
        medium = androidx.compose.foundation.shape.RoundedCornerShape(radius.dp),
        large = androidx.compose.foundation.shape.RoundedCornerShape((radius + 8).dp),
    )
}

/** Escala de movimiento respetuosa con reduceMotion. */
data class KuiMotion(
    val durationShort: Long = 150,
    val durationBase: Long = 250,
    val durationLong: Long = 350,
    val reducedMotion: Boolean = false,
)

val DefaultKuiMotion = KuiMotion()

@Composable
fun KuiTheme(
    style: KuiStyle,
    dark: Boolean,
    content: @Composable () -> Unit,
    accent: Color? = null,
    dynamicColor: Boolean = false,
    context: android.content.Context? = null,
    amoled: Boolean = false,
    typography: Typography = Typography(),
    shapes: Shapes? = null,
    colorScheme: androidx.compose.material3.ColorScheme? = null,
) {
    MaterialTheme(
        colorScheme = colorScheme ?: kuiColorScheme(style, dark, accent, dynamicColor, context, amoled),
        shapes = shapes ?: kuiShapes(style),
        typography = typography,
        content = content,
    )
}

/** Variante conveniente para cuando la app ya resolvió el modo sistema. */
@Composable
fun KuiTheme(
    style: KuiStyle,
    mode: KuiMode,
    content: @Composable () -> Unit,
    accent: Color? = null,
    dynamicColor: Boolean = false,
    context: android.content.Context? = null,
    amoled: Boolean = false,
    typography: Typography = Typography(),
    shapes: Shapes? = null,
    colorScheme: androidx.compose.material3.ColorScheme? = null,
) {
    KuiTheme(
        style = style,
        dark = kuiIsDark(mode),
        content = content,
        accent = accent,
        dynamicColor = dynamicColor,
        context = context,
        amoled = amoled,
        typography = typography,
        shapes = shapes,
        colorScheme = colorScheme,
    )
}