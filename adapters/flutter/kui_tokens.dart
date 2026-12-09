import 'package:flutter/material.dart';

enum KuiStyle { minimal, egirl, kawaii }

class KuiMetrics {
  const KuiMetrics(this.radius, this.stroke, this.motionScale);
  final double radius;
  final double stroke;
  final double motionScale;
}

KuiMetrics kuiMetrics(KuiStyle style) => switch (style) {
      KuiStyle.minimal => const KuiMetrics(12, 1, 1),
      KuiStyle.egirl => const KuiMetrics(8, 2, 1),
      KuiStyle.kawaii => const KuiMetrics(24, 1, .85),
    };

const kuiTouchTarget = Size(48, 48);
