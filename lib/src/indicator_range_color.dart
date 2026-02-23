
import 'package:flutter/cupertino.dart';

/// ------------------------------------------------------------
/// IndicatorRangeColor
/// ------------------------------------------------------------
/// Used for range-based coloring logic.
class IndicatorRangeColor {
  final double start;
  final double end;
  final Color color;

  const IndicatorRangeColor({
    required this.start,
    required this.end,
    required this.color,
  }) : assert(start < end);
}