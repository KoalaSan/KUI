package com.koalasa.kui

import androidx.compose.ui.unit.dp

/** Small dependency-free semantic bridge; apps map these roles to their own Material theme. */
data class KuiMetrics(val radius: Int, val stroke: Int, val motionScale: Float)

enum class KuiStyle { MINIMAL, EGIRL, KAWAII }

fun KuiStyle.metrics(): KuiMetrics = when (this) {
    KuiStyle.MINIMAL -> KuiMetrics(12, 1, 1f)
    KuiStyle.EGIRL -> KuiMetrics(8, 2, 1f)
    KuiStyle.KAWAII -> KuiMetrics(24, 1, .85f)
}

val KuiTouchTarget = 48.dp
