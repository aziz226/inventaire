import 'package:flutter/material.dart';

class KpiData {
  const KpiData({
    required this.label,
    required this.value,
    required this.icon,
    required this.accent,
    required this.deltaPercent,
    required this.deltaLabel,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color accent;
  final double deltaPercent;
  final String deltaLabel;
}
