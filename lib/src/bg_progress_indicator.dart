import 'package:bg_progress_indicator/bg_progress_indicator.dart';
import 'package:bg_progress_indicator/src/circle_painter.dart';
import 'package:flutter/material.dart';

/// ------------------------------------------------------------
/// BGProgressIndicator
/// ------------------------------------------------------------
/// A fully customizable animated circular progress indicator.
///
/// ✔ Supports:
/// - Gradient progress
/// - Range-based coloring
/// - Animation
/// - Custom center widget
/// - Adjustable stroke & size
///
/// Example:
///
/// BGProgressIndicator(
///   percentage: 75,
///   showPercentageText: true,
///   tag: "Storage",
///   gradientColors: [Colors.red, Colors.orange, Colors.green],
/// )
///
class BGProgressIndicator extends StatefulWidget {

  /// Current progress value
  final double percentage;

  /// Minimum allowed value
  final double min;

  /// Maximum allowed value
  final double max;

  /// Overall widget size (width & height)
  final double size;

  /// Thickness of circular stroke
  final double strokeWidth;

  /// Background circle solid color
  final Color backgroundColor;

  /// Optional gradient for background circle
  final List<Color>? backgroundGradient;

  /// Solid progress color (used if no gradient/rangeColors)
  final Color progressColor;

  /// Sweep gradient colors for progress arc
  final List<Color>? gradientColors;

  /// Dynamic color ranges for progress
  final List<IndicatorRangeColor>? rangeColors;

  /// Animation duration
  final Duration animationDuration;

  /// Animation curve
  final Curve animationCurve;

  /// Enable/disable animation
  final bool enableAnimation;

  /// Direction of progress arc
  final bool clockwise;

  /// Starting angle of progress arc (-90 = top)
  final double startAngle;

  /// Stroke cap style (round, butt, square)
  final StrokeCap strokeCap;

  /// Show numeric percentage text inside
  final bool showPercentageText;

  /// Style for percentage text
  final TextStyle? percentageTextStyle;

  /// Optional label below/above percentage
  final String? tag;

  /// Style for tag text
  final TextStyle? tagStyle;

  /// Position of tag relative to percentage
  final IndicatorTagPosition tagPosition;

  /// Spacing between tag & percentage text
  final double tagSpacing;

  /// Replace entire center with custom widget
  final Widget? centerWidget;

  const BGProgressIndicator({
    super.key,
    required this.percentage,
    this.min = 0,
    this.max = 100,
    this.size = 120,
    this.strokeWidth = 10,
    this.backgroundColor = const Color(0xFFE0E0E0),
    this.backgroundGradient,
    this.progressColor = Colors.blue,
    this.gradientColors,
    this.rangeColors,
    this.animationDuration = const Duration(milliseconds: 600),
    this.animationCurve = Curves.easeInOut,
    this.enableAnimation = true,
    this.clockwise = true,
    this.startAngle = -90,
    this.strokeCap = StrokeCap.round,
    this.showPercentageText = false,
    this.percentageTextStyle,
    this.tag,
    this.tagStyle,
    this.tagPosition = IndicatorTagPosition.bottom,
    this.tagSpacing = 4,
    this.centerWidget,
  })  : assert(min < max), // Ensure valid range
        assert(percentage >= min && percentage <= max),
        assert(!(gradientColors != null && rangeColors != null)); // Avoid conflict

  @override
  State<BGProgressIndicator> createState() =>
      _BGProgressIndicatorState();
}

/// ------------------------------------------------------------
/// _BGProgressIndicatorState
/// ------------------------------------------------------------
/// Handles animation lifecycle & rebuild logic.
class _BGProgressIndicatorState extends State<BGProgressIndicator>
    with SingleTickerProviderStateMixin {

  late AnimationController _controller;
  late Animation<double> _animation;

  /// Converts actual value into normalized range (0.0 → 1.0)
  double get _normalizedValue =>
      (widget.percentage - widget.min) /
      (widget.max - widget.min);

  @override
  void initState() {
    super.initState();

    /// Initialize animation controller
    _controller = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    );

    /// Animate from 0 → target normalized value
    _animation = Tween<double>(
      begin: 0,
      end: _normalizedValue,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: widget.animationCurve,
      ),
    );

    /// Start animation if enabled
    if (widget.enableAnimation) {
      _controller.forward();
    } else {
      _controller.value = 1;
    }
  }

  /// Re-run animation when percentage changes
  @override
  void didUpdateWidget(
      covariant BGProgressIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.percentage != widget.percentage) {

      /// Animate smoothly from current value to new value
      _animation = Tween<double>(
        begin: _animation.value,
        end: _normalizedValue,
      ).animate(
        CurvedAnimation(
          parent: _controller,
          curve: widget.animationCurve,
        ),
      );

      if (widget.enableAnimation) {
        _controller
          ..reset()
          ..forward();
      } else {
        _controller.value = 1;
      }
    }
  }

  @override
  void dispose() {
    /// Dispose controller to avoid memory leaks
    _controller.dispose();
    super.dispose();
  }

  /// Builds center content (percentage + tag OR custom widget)
  Widget _buildCenterContent() {

    /// If custom center widget provided, use it
    if (widget.centerWidget != null) {
      return widget.centerWidget!;
    }

    /// Percentage text
    final percentageText = widget.showPercentageText
        ? Text(
            "${widget.percentage.toInt()}",
            style: widget.percentageTextStyle ??
                const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
          )
        : null;

    /// Tag label text
    final tagText = widget.tag != null
        ? Text(
            widget.tag!,
            style: widget.tagStyle ??
                const TextStyle(
                  fontSize: 14,
                  color: Colors.grey,
                ),
          )
        : null;

    /// Layout depending on tag position
    switch (widget.tagPosition) {
      case IndicatorTagPosition.top:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (tagText != null) tagText,
            if (percentageText != null)
              SizedBox(height: widget.tagSpacing),
            if (percentageText != null) percentageText,
          ],
        );

      case IndicatorTagPosition.bottom:
      default:
        return Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (percentageText != null) percentageText,
            if (tagText != null)
              SizedBox(height: widget.tagSpacing),
            if (tagText != null) tagText,
          ],
        );
    }
  }

  @override
  Widget build(BuildContext context) {

    /// Semantics improves accessibility (screen readers)
    return Semantics(
      label: widget.tag ?? "Progress Indicator",
      value: "${widget.percentage}",
      child: SizedBox(
        height: widget.size,
        width: widget.size,
        child: AnimatedBuilder(
          animation: _animation,
          builder: (context, child) {
            return Stack(
              alignment: Alignment.center,
              children: [

                /// Custom circular painter
                CustomPaint(
                  size: Size(widget.size, widget.size),
                  painter: CirclePainter(
                    progress: _animation.value,
                    percentage: widget.percentage,
                    min: widget.min,
                    max: widget.max,
                    backgroundColor: widget.backgroundColor,
                    backgroundGradient: widget.backgroundGradient,
                    progressColor: widget.progressColor,
                    gradientColors: widget.gradientColors,
                    rangeColors: widget.rangeColors,
                    strokeWidth: widget.strokeWidth,
                    startAngle: widget.startAngle,
                    clockwise: widget.clockwise,
                    strokeCap: widget.strokeCap,
                  ),
                ),

                /// Center content
                _buildCenterContent(),
              ],
            );
          },
        ),
      ),
    );
  }
}
