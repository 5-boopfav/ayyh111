import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

/// أوضاع عرض الكتب/الصفحات المستوحاة من turnable_page
enum MushafBookMode {
  singlePage,
  doublePage,
}

/// متحكم تقليب الصفحات داخل مكتبة MushafFlipKit
class MushafFlipController extends ChangeNotifier {
  MushafFlipController({int initialPage = 0})
      : _currentPage = initialPage < 0 ? 0 : initialPage;

  int _currentPage;
  int _pageCount = 1;

  int get currentPage => _currentPage;
  int get pageCount => _pageCount;

  _MushafFlipViewState? _attachedState;

  void _attach(_MushafFlipViewState state) {
    _attachedState = state;
  }

  void _detach(_MushafFlipViewState state) {
    if (_attachedState == state) {
      _attachedState = null;
    }
  }

  void _updateMetrics({
    required int currentPage,
    required int pageCount,
    bool notify = false,
  }) {
    final safeCount = pageCount < 1 ? 1 : pageCount;
    final safePage = currentPage.clamp(0, safeCount - 1);
    final changed = safePage != _currentPage || safeCount != _pageCount;
    _currentPage = safePage;
    _pageCount = safeCount;
    if (notify && changed) {
      notifyListeners();
    }
  }

  Future<void> nextPage({
    Duration duration = const Duration(milliseconds: 360),
    Curve curve = Curves.easeOutCubic,
  }) async {
    await _attachedState?.animateToPage(
      _currentPage + 1,
      duration: duration,
      curve: curve,
    );
  }

  Future<void> previousPage({
    Duration duration = const Duration(milliseconds: 360),
    Curve curve = Curves.easeOutCubic,
  }) async {
    await _attachedState?.animateToPage(
      _currentPage - 1,
      duration: duration,
      curve: curve,
    );
  }

  Future<void> jumpToPage(int page) async {
    await _attachedState?.jumpToPageInternal(page);
  }

  Future<void> animateToPage(
    int page, {
    Duration duration = const Duration(milliseconds: 360),
    Curve curve = Curves.easeOutCubic,
  }) async {
    await _attachedState?.animateToPage(page, duration: duration, curve: curve);
  }
}

/// ويدجت التقليب الرئيسية داخل مكتبة MushafFlipKit مع تحكم كامل بالأبعاد
class MushafFlipView extends StatefulWidget {
  const MushafFlipView({
    super.key,
    required this.pageCount,
    required this.pageBuilder,
    this.controller,
    this.initialPage = 0,
    this.textDirection = TextDirection.rtl,
    this.bookMode = MushafBookMode.singlePage,
    this.onPageChanged,
    this.width,
    this.height,
    this.constraints,
    this.fillAvailableSpace = true,
    this.enableGesture = true,
    this.shadowColor = const Color(0x66000000),
    this.spineShadowColor = const Color(0x38000000),
    this.pageBackColor = const Color(0xFFFDFBF5),
    this.animationDuration = const Duration(milliseconds: 360),
  }) : assert(pageCount > 0, 'pageCount يجب أن يكون أكبر من صفر');

  final int pageCount;
  final Widget Function(BuildContext context, int index) pageBuilder;
  final MushafFlipController? controller;
  final int initialPage;
  final TextDirection textDirection;
  final MushafBookMode bookMode;
  final ValueChanged<int>? onPageChanged;

  /// تحكم مباشر بالأبعاد:
  /// عند تركها null مع fillAvailableSpace = true يملأ المساحة المتاحة بالكامل.
  final double? width;
  final double? height;
  final BoxConstraints? constraints;
  final bool fillAvailableSpace;

  final bool enableGesture;
  final Color shadowColor;
  final Color spineShadowColor;
  final Color pageBackColor;
  final Duration animationDuration;

  @override
  State<MushafFlipView> createState() => _MushafFlipViewState();
}

enum _TurnDirection {
  none,
  forward,
  backward,
}

class _MushafFlipViewState extends State<MushafFlipView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  late MushafFlipController _controller;
  bool _ownsController = false;

  late int _currentIndex;
  int? _targetIndex;
  _TurnDirection _turnDirection = _TurnDirection.none;

  double _dragProgress = 0.0; // من 0.0 إلى 1.0
  Offset _touchPoint = Offset.zero;
  Size _viewSize = Size.zero;

  final GlobalKey _currentSnapshotKey = GlobalKey();
  final GlobalKey _nextSnapshotKey = GlobalKey();
  ui.Image? _capturedFrontImage;
  ui.Image? _capturedBackImage;
  bool _isCapturing = false;

  bool get _isRtl => widget.textDirection == TextDirection.rtl;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ??
        MushafFlipController(initialPage: widget.initialPage);
    _currentIndex = _clampPage(
      _ownsController ? widget.initialPage : _controller.currentPage,
    );
    _controller._attach(this);
    _controller._updateMetrics(
      currentPage: _currentIndex,
      pageCount: widget.pageCount,
      notify: false,
    );

    _animController = AnimationController(
      vsync: this,
      duration: widget.animationDuration,
    )..addListener(_onAnimationTick);
  }

  @override
  void didUpdateWidget(covariant MushafFlipView oldWidget) {
    super.didUpdateWidget(oldWidget);
    _animController.duration = widget.animationDuration;

    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?._detach(this);
      if (_ownsController) {
        _controller.dispose();
      }
      _ownsController = widget.controller == null;
      _controller = widget.controller ??
          MushafFlipController(initialPage: _currentIndex);
      _controller._attach(this);
    }

    final clamped = _clampPage(_currentIndex);
    if (clamped != _currentIndex || oldWidget.pageCount != widget.pageCount) {
      _currentIndex = clamped;
      _controller._updateMetrics(
        currentPage: _currentIndex,
        pageCount: widget.pageCount,
        notify: true,
      );
    }
  }

  @override
  void dispose() {
    _animController.removeListener(_onAnimationTick);
    _animController.dispose();
    _releaseSnapshots();
    _controller._detach(this);
    if (_ownsController) {
      _controller.dispose();
    }
    super.dispose();
  }

  int _clampPage(int page) {
    final maxIdx = widget.pageCount - 1;
    if (maxIdx <= 0) return 0;
    return page.clamp(0, maxIdx);
  }

  void _releaseSnapshots() {
    _capturedFrontImage?.dispose();
    _capturedFrontImage = null;
    _capturedBackImage?.dispose();
    _capturedBackImage = null;
  }

  Future<ui.Image?> _captureBoundary(GlobalKey key) async {
    final boundary =
        key.currentContext?.findRenderObject() as RenderRepaintBoundary?;
    if (boundary == null || !boundary.attached) return null;
    final pixelRatio =
        (MediaQuery.maybeDevicePixelRatioOf(context) ?? 1.0).clamp(1.0, 2.5);
    if (boundary.debugNeedsPaint || boundary.size.isEmpty) {
      await WidgetsBinding.instance.endOfFrame;
    }
    if (!mounted || !boundary.attached) return null;
    try {
      return await boundary.toImage(pixelRatio: pixelRatio);
    } catch (_) {
      return null;
    }
  }

  Future<void> _prepareTurn(
    _TurnDirection direction,
    int targetPage,
    Offset touch,
  ) async {
    if (_isCapturing) return;
    _isCapturing = true;
    _releaseSnapshots();

    _turnDirection = direction;
    _targetIndex = targetPage;
    _touchPoint = touch;
    _dragProgress = 0.0;

    setState(() {});
    await WidgetsBinding.instance.endOfFrame;

    _capturedFrontImage = await _captureBoundary(_currentSnapshotKey);
    _capturedBackImage = await _captureBoundary(_nextSnapshotKey);

    _isCapturing = false;
    if (mounted) {
      setState(() {});
    }
  }

  void _onAnimationTick() {
    if (!mounted) return;
    setState(() {
      _dragProgress = _animController.value.clamp(0.0, 1.0);
    });
  }

  Future<void> jumpToPageInternal(int page) async {
    final target = _clampPage(page);
    if (_animController.isAnimating) {
      _animController.stop();
    }
    _releaseSnapshots();
    _turnDirection = _TurnDirection.none;
    _targetIndex = null;
    _dragProgress = 0.0;

    if (target != _currentIndex) {
      _currentIndex = target;
      _controller._updateMetrics(
        currentPage: _currentIndex,
        pageCount: widget.pageCount,
        notify: true,
      );
      widget.onPageChanged?.call(_currentIndex);
    }
    if (mounted) setState(() {});
  }

  Future<void> animateToPage(
    int page, {
    Duration duration = const Duration(milliseconds: 360),
    Curve curve = Curves.easeOutCubic,
  }) async {
    final target = _clampPage(page);
    if (target == _currentIndex) return;
    if (_animController.isAnimating) {
      _animController.stop();
    }

    final dir =
        target > _currentIndex ? _TurnDirection.forward : _TurnDirection.backward;
    final startTouch = _defaultTouchForDirection(dir, _viewSize);
    await _prepareTurn(dir, target, startTouch);
    if (!mounted) return;

    _animController.duration = duration;
    final curved = CurvedAnimation(parent: _animController, curve: curve);
    final tween = Tween<double>(begin: 0.0, end: 1.0).animate(curved);

    void listener() {
      if (!mounted) return;
      setState(() {
        _dragProgress = tween.value.clamp(0.0, 1.0);
      });
    }

    tween.addListener(listener);
    try {
      await _animController.forward(from: 0.0);
    } finally {
      tween.removeListener(listener);
    }

    _completeTurn(commit: true);
  }

  void _completeTurn({required bool commit}) {
    final completedTarget = _targetIndex;
    _releaseSnapshots();
    _turnDirection = _TurnDirection.none;
    _targetIndex = null;
    _dragProgress = 0.0;
    _animController.value = 0.0;

    if (commit && completedTarget != null && completedTarget != _currentIndex) {
      _currentIndex = _clampPage(completedTarget);
      _controller._updateMetrics(
        currentPage: _currentIndex,
        pageCount: widget.pageCount,
        notify: true,
      );
      widget.onPageChanged?.call(_currentIndex);
    }

    if (mounted) {
      setState(() {});
    }
  }

  Offset _defaultTouchForDirection(_TurnDirection dir, Size size) {
    if (size.isEmpty) return Offset.zero;
    final dy = size.height * 0.68;
    if (dir == _TurnDirection.forward) {
      final dx = _isRtl ? size.width * 0.92 : size.width * 0.08;
      return Offset(dx, dy);
    } else {
      final dx = _isRtl ? size.width * 0.08 : size.width * 0.92;
      return Offset(dx, dy);
    }
  }

  bool _isForwardDrag(double dx) {
    return dx < 0;
  }

  void _handlePanStart(DragStartDetails details) {
    if (!widget.enableGesture ||
        _viewSize.isEmpty ||
        _animController.isAnimating) {
      return;
    }
    _touchPoint = details.localPosition;
  }

  void _handlePanUpdate(DragUpdateDetails details) {
    if (!widget.enableGesture ||
        _viewSize.isEmpty ||
        _animController.isAnimating) {
      return;
    }

    _touchPoint = details.localPosition;
    final deltaDx = details.delta.dx;

    if (_turnDirection == _TurnDirection.none) {
      if (deltaDx.abs() < 1.5) return;
      final wantsForward = _isForwardDrag(deltaDx);
      if (wantsForward && _currentIndex < widget.pageCount - 1) {
        _prepareTurn(_TurnDirection.forward, _currentIndex + 1, _touchPoint);
      } else if (!wantsForward && _currentIndex > 0) {
        _prepareTurn(_TurnDirection.backward, _currentIndex - 1, _touchPoint);
      }
      return;
    }

    final width = _viewSize.width <= 1 ? 1.0 : _viewSize.width;
    double nextProgress = _dragProgress;

    if (_turnDirection == _TurnDirection.forward) {
      final signedStep = -deltaDx / width;
      nextProgress = (_dragProgress + signedStep).clamp(0.0, 1.0);
    } else if (_turnDirection == _TurnDirection.backward) {
      final signedStep = deltaDx / width;
      nextProgress = (_dragProgress + signedStep).clamp(0.0, 1.0);
    }

    if (nextProgress != _dragProgress) {
      setState(() {
        _dragProgress = nextProgress;
      });
    }
  }

  void _handlePanEnd(DragEndDetails details) {
    if (!widget.enableGesture || _turnDirection == _TurnDirection.none) {
      return;
    }

    final vx = details.velocity.pixelsPerSecond.dx;
    final fastFlingForward =
        _turnDirection == _TurnDirection.forward && vx < -320.0;
    final fastFlingBackward =
        _turnDirection == _TurnDirection.backward && vx > 320.0;

    final shouldCommit =
        _dragProgress >= 0.42 || fastFlingForward || fastFlingBackward;

    if (shouldCommit) {
      _animController.duration = widget.animationDuration;
      _animController.value = _dragProgress;
      _animController.forward(from: _dragProgress).whenComplete(() {
        _completeTurn(commit: true);
      });
    } else {
      _animController.duration = const Duration(milliseconds: 240);
      _animController.value = _dragProgress;
      _animController.reverse(from: _dragProgress).whenComplete(() {
        _completeTurn(commit: false);
      });
    }
  }

  BoxConstraints _resolveOuterConstraints(BoxConstraints incoming) {
    BoxConstraints effective = widget.constraints ?? incoming;

    final double resolvedMinW = widget.fillAvailableSpace
        ? (effective.hasBoundedWidth ? effective.maxWidth : effective.minWidth)
        : effective.minWidth;
    final double resolvedMaxW = widget.fillAvailableSpace
        ? (effective.hasBoundedWidth ? effective.maxWidth : double.infinity)
        : effective.maxWidth;

    final double resolvedMinH = widget.fillAvailableSpace
        ? (effective.hasBoundedHeight ? effective.maxHeight : effective.minHeight)
        : effective.minHeight;
    final double resolvedMaxH = widget.fillAvailableSpace
        ? (effective.hasBoundedHeight ? effective.maxHeight : double.infinity)
        : effective.maxHeight;

    effective = BoxConstraints(
      minWidth: math.max(0.0, resolvedMinW),
      maxWidth: math.max(0.0, resolvedMaxW),
      minHeight: math.max(0.0, resolvedMinH),
      maxHeight: math.max(0.0, resolvedMaxH),
    );

    if (widget.width != null) {
      final w = math.max(0.0, widget.width!);
      effective = effective.copyWith(minWidth: w, maxWidth: w);
    }
    if (widget.height != null) {
      final h = math.max(0.0, widget.height!);
      effective = effective.copyWith(minHeight: h, maxHeight: h);
    }

    return effective;
  }

  Size _resolveViewportSize(BoxConstraints innerConstraints) {
    final screen = MediaQuery.sizeOf(context);
    final double w = innerConstraints.hasBoundedWidth && innerConstraints.maxWidth.isFinite
        ? innerConstraints.maxWidth
        : (widget.width ?? screen.width);
    final double h = innerConstraints.hasBoundedHeight && innerConstraints.maxHeight.isFinite
        ? innerConstraints.maxHeight
        : (widget.height ?? screen.height);
    return Size(math.max(1.0, w), math.max(1.0, h));
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, incomingConstraints) {
        final resolved = _resolveOuterConstraints(incomingConstraints);

        return ConstrainedBox(
          constraints: resolved,
          child: LayoutBuilder(
            builder: (context, innerConstraints) {
              final Size viewportSize = _resolveViewportSize(innerConstraints);
              final double width = viewportSize.width;
              final double height = viewportSize.height;
              _viewSize = viewportSize;

              final bool isTurning = _turnDirection != _TurnDirection.none &&
                  _targetIndex != null &&
                  !_isCapturing;

              return SizedBox(
                width: width,
                height: height,
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onPanStart: _handlePanStart,
                  onPanUpdate: _handlePanUpdate,
                  onPanEnd: _handlePanEnd,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (_turnDirection != _TurnDirection.none &&
                          _targetIndex != null)
                        IgnorePointer(
                          child: Offstage(
                            offstage: false,
                            child: Opacity(
                              opacity: 0.001,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  RepaintBoundary(
                                    key: _currentSnapshotKey,
                                    child: SizedBox(
                                      width: width,
                                      height: height,
                                      child: widget.pageBuilder(
                                        context,
                                        _currentIndex,
                                      ),
                                    ),
                                  ),
                                  RepaintBoundary(
                                    key: _nextSnapshotKey,
                                    child: SizedBox(
                                      width: width,
                                      height: height,
                                      child: widget.pageBuilder(
                                        context,
                                        _targetIndex!,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      if (!isTurning)
                        SizedBox(
                          width: width,
                          height: height,
                          child: widget.pageBuilder(context, _currentIndex),
                        ),
                      if (isTurning)
                        Positioned.fill(
                          child: CustomPaint(
                            painter: _TurnablePagePainter(
                              size: _viewSize,
                              progress: _dragProgress,
                              touchPoint: _touchPoint,
                              direction: _turnDirection,
                              isRtl: _isRtl,
                              bookMode: widget.bookMode,
                              frontImage: _capturedFrontImage,
                              backImage: _capturedBackImage,
                              shadowColor: widget.shadowColor,
                              spineShadowColor: widget.spineShadowColor,
                              pageBackColor: widget.pageBackColor,
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}

class _TurnablePagePainter extends CustomPainter {
  _TurnablePagePainter({
    required this.size,
    required this.progress,
    required this.touchPoint,
    required this.direction,
    required this.isRtl,
    required this.bookMode,
    required this.frontImage,
    required this.backImage,
    required this.shadowColor,
    required this.spineShadowColor,
    required this.pageBackColor,
  });

  final Size size;
  final double progress;
  final Offset touchPoint;
  final _TurnDirection direction;
  final bool isRtl;
  final MushafBookMode bookMode;
  final ui.Image? frontImage;
  final ui.Image? backImage;
  final Color shadowColor;
  final Color spineShadowColor;
  final Color pageBackColor;

  @override
  void paint(Canvas canvas, Size canvasSize) {
    final w = canvasSize.width;
    final h = canvasSize.height;
    if (w <= 0 || h <= 0) return;

    final fullRect = Rect.fromLTWH(0, 0, w, h);

    if (backImage != null) {
      _drawImageCover(canvas, backImage!, fullRect);
    } else {
      canvas.drawRect(fullRect, Paint()..color = pageBackColor);
    }

    final p = progress.clamp(0.0, 1.0);
    final bool forwardFromRight =
        (direction == _TurnDirection.forward && isRtl) ||
            (direction == _TurnDirection.backward && !isRtl);

    final double foldX = forwardFromRight ? (w * (1.0 - p)) : (w * p);
    final double dyRatio =
        ((touchPoint.dy / (h == 0 ? 1 : h)) - 0.5).clamp(-0.5, 0.5);
    final double tiltOffset = dyRatio * 56.0 * math.sin(p * math.pi);

    final Offset topFold = Offset((foldX + tiltOffset).clamp(0.0, w), 0.0);
    final Offset bottomFold = Offset((foldX - tiltOffset).clamp(0.0, w), h);

    final Path remainingPath = Path();
    if (forwardFromRight) {
      remainingPath
        ..moveTo(0, 0)
        ..lineTo(topFold.dx, topFold.dy)
        ..lineTo(bottomFold.dx, bottomFold.dy)
        ..lineTo(0, h)
        ..close();
    } else {
      remainingPath
        ..moveTo(topFold.dx, topFold.dy)
        ..lineTo(w, 0)
        ..lineTo(w, h)
        ..lineTo(bottomFold.dx, bottomFold.dy)
        ..close();
    }

    canvas.save();
    canvas.clipPath(remainingPath);
    if (frontImage != null) {
      _drawImageCover(canvas, frontImage!, fullRect);
    } else {
      canvas.drawRect(fullRect, Paint()..color = pageBackColor);
    }
    canvas.restore();

    final double shadowWidth =
        (36.0 + 44.0 * math.sin(p * math.pi)).clamp(12.0, w * 0.35);
    final Rect shadowRect = forwardFromRight
        ? Rect.fromLTWH(
            (bottomFold.dx - shadowWidth).clamp(0.0, w),
            0,
            shadowWidth,
            h,
          )
        : Rect.fromLTWH(topFold.dx.clamp(0.0, w), 0, shadowWidth, h);

    final Gradient foldShadowGradient = LinearGradient(
      begin: forwardFromRight ? Alignment.centerRight : Alignment.centerLeft,
      end: forwardFromRight ? Alignment.centerLeft : Alignment.centerRight,
      colors: [
        shadowColor.withValues(
          alpha: (shadowColor.a * (0.35 + 0.65 * math.sin(p * math.pi)))
              .clamp(0.0, 1.0),
        ),
        shadowColor.withValues(alpha: 0.0),
      ],
    );
    canvas.drawRect(
      shadowRect,
      Paint()..shader = foldShadowGradient.createShader(shadowRect),
    );

    final double flapWidth =
        forwardFromRight ? (w - bottomFold.dx).abs() : topFold.dx.abs();

    if (flapWidth > 1.0 && p > 0.005) {
      final Path flapPath = Path();
      if (forwardFromRight) {
        final double outerTopX = (topFold.dx + flapWidth * 0.72).clamp(0.0, w);
        final double outerBottomX =
            (bottomFold.dx + flapWidth * 0.72).clamp(0.0, w);
        flapPath
          ..moveTo(topFold.dx, topFold.dy)
          ..lineTo(outerTopX, 0)
          ..lineTo(outerBottomX, h)
          ..lineTo(bottomFold.dx, bottomFold.dy)
          ..close();
      } else {
        final double outerTopX = (topFold.dx - flapWidth * 0.72).clamp(0.0, w);
        final double outerBottomX =
            (bottomFold.dx - flapWidth * 0.72).clamp(0.0, w);
        flapPath
          ..moveTo(topFold.dx, topFold.dy)
          ..lineTo(outerTopX, 0)
          ..lineTo(outerBottomX, h)
          ..lineTo(bottomFold.dx, bottomFold.dy)
          ..close();
      }

      canvas.save();
      canvas.clipPath(flapPath);

      final Gradient flapShade = LinearGradient(
        begin: forwardFromRight ? Alignment.centerLeft : Alignment.centerRight,
        end: forwardFromRight ? Alignment.centerRight : Alignment.centerLeft,
        colors: [
          Colors.black.withValues(alpha: 0.22),
          pageBackColor.withValues(alpha: 0.92),
          Colors.black.withValues(alpha: 0.10),
        ],
      );
      canvas.drawRect(
        fullRect,
        Paint()..shader = flapShade.createShader(fullRect),
      );

      if (frontImage != null) {
        canvas.save();
        canvas.translate(topFold.dx, 0);
        canvas.scale(forwardFromRight ? -0.35 : 0.35, 1.0);
        canvas.translate(-topFold.dx, 0);
        canvas.drawImageRect(
          frontImage!,
          Rect.fromLTWH(
            0,
            0,
            frontImage!.width.toDouble(),
            frontImage!.height.toDouble(),
          ),
          fullRect,
          Paint()..color = Colors.white.withValues(alpha: 0.22),
        );
        canvas.restore();
      }

      canvas.restore();

      canvas.drawLine(
        topFold,
        bottomFold,
        Paint()
          ..color = Colors.black.withValues(alpha: 0.28)
          ..strokeWidth = 1.4,
      );
    }

    if (bookMode == MushafBookMode.doublePage) {
      final double midX = w * 0.5;
      final Rect spineRect = Rect.fromLTWH(midX - 14.0, 0, 28.0, h);
      final Gradient spineGradient = LinearGradient(
        colors: [
          spineShadowColor.withValues(alpha: 0.0),
          spineShadowColor,
          spineShadowColor.withValues(alpha: 0.0),
        ],
      );
      canvas.drawRect(
        spineRect,
        Paint()..shader = spineGradient.createShader(spineRect),
      );
    }
  }

  void _drawImageCover(Canvas canvas, ui.Image image, Rect targetRect) {
    final srcRect = Rect.fromLTWH(
      0,
      0,
      image.width.toDouble(),
      image.height.toDouble(),
    );
    canvas.drawImageRect(
      image,
      srcRect,
      targetRect,
      Paint()..filterQuality = FilterQuality.high,
    );
  }

  @override
  bool shouldRepaint(covariant _TurnablePagePainter oldDelegate) {
    return oldDelegate.size != size ||
        oldDelegate.progress != progress ||
        oldDelegate.touchPoint != touchPoint ||
        oldDelegate.direction != direction ||
        oldDelegate.isRtl != isRtl ||
        oldDelegate.bookMode != bookMode ||
        oldDelegate.frontImage != frontImage ||
        oldDelegate.backImage != backImage ||
        oldDelegate.shadowColor != shadowColor ||
        oldDelegate.spineShadowColor != spineShadowColor ||
        oldDelegate.pageBackColor != pageBackColor;
  }
}
