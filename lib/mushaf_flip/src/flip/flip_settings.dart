import 'dart:ui';
import '../enums/turnable_enums.dart';

class FlipSettings {
  final int startPageIndex;
  final SizeType size;
  final double width;
  final double height;
  final PageViewMode pageViewMode;
  final Color pageBackgroundColor;
  final bool drawShadow;
  final bool showCover;
  final bool showPageEdges;
  final double pageEdgeWidth;
  final double cornerHoverSize;
  final bool enableZoom;
  final bool enableDoubleTapZoom;
  final double minScale;
  final double maxScale;

  const FlipSettings({
    this.startPageIndex = 0,
    this.size = SizeType.stretch,
    this.width = 400,
    this.height = 600,
    this.pageViewMode = PageViewMode.single,
    this.pageBackgroundColor = const Color(0xFFFFFFFF),
    this.drawShadow = true,
    this.showCover = false,
    this.showPageEdges = false,
    this.pageEdgeWidth = 8.0,
    this.cornerHoverSize = 40.0,
    this.enableZoom = false,
    this.enableDoubleTapZoom = false,
    this.minScale = 1.0,
    this.maxScale = 3.0,
  });

  FlipSettings copyWith({
    int? startPageIndex,
    SizeType? size,
    double? width,
    double? height,
    PageViewMode? pageViewMode,
    Color? pageBackgroundColor,
    bool? drawShadow,
    bool? showCover,
    bool? showPageEdges,
    double? pageEdgeWidth,
    double? cornerHoverSize,
    bool? enableZoom,
    bool? enableDoubleTapZoom,
    double? minScale,
    double? maxScale,
  }) {
    return FlipSettings(
      startPageIndex: startPageIndex ?? this.startPageIndex,
      size: size ?? this.size,
      width: width ?? this.width,
      height: height ?? this.height,
      pageViewMode: pageViewMode ?? this.pageViewMode,
      pageBackgroundColor: pageBackgroundColor ?? this.pageBackgroundColor,
      drawShadow: drawShadow ?? this.drawShadow,
      showCover: showCover ?? this.showCover,
      showPageEdges: showPageEdges ?? this.showPageEdges,
      pageEdgeWidth: pageEdgeWidth ?? this.pageEdgeWidth,
      cornerHoverSize: cornerHoverSize ?? this.cornerHoverSize,
      enableZoom: enableZoom ?? this.enableZoom,
      enableDoubleTapZoom: enableDoubleTapZoom ?? this.enableDoubleTapZoom,
      minScale: minScale ?? this.minScale,
      maxScale: maxScale ?? this.maxScale,
    );
  }
}
