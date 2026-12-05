import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

enum MushafFlipMode {
  single,
  double,
}

class MushafFlipController extends ChangeNotifier {
  int _index = 0;
  int _pageCount = 1;
  void Function(int targetIndex, {required Duration duration})? _onAnimateTo;
  void Function(int targetIndex)? _onJumpTo;

  int get currentIndex => _index;
  int get pageCount => _pageCount;

  void attach({
    required int pageCount,
    required int initialIndex,
    required void Function(int targetIndex, {required Duration duration})
        onAnimateTo,
    required void Function(int targetIndex) onJumpTo,
  }) {
    _pageCount = math.max(1, pageCount);
    _index = initialIndex.clamp(0, _pageCount - 1);
    _onAnimateTo = onAnimateTo;
    _onJumpTo = onJumpTo;
  }

  void detach() {
    _onAnimateTo = null;
    _onJumpTo = null;
  }

  void updatePageCount(int count, {int? keepIndex}) {
    _pageCount = math.max(1, count);
    if (keepIndex != null) {
      _index = keepIndex.clamp(0, _pageCount - 1);
    } else {
      _index = _index.clamp(0, _pageCount - 1);
    }
  }

  void setIndexInternal(int newIndex) {
    final int clamped = newIndex.clamp(0, math.max(0, _pageCount - 1));
    if (clamped == _index) return;
    _index = clamped;
    notifyListeners();
  }

  void jumpToPage(int index) {
    final int clamped = index.clamp(0, math.max(0, _pageCount - 1));
    _index = clamped;
    _onJumpTo?.call(clamped);
    notifyListeners();
  }

  void animateToPage(
    int index, {
    Duration duration = const Duration(milliseconds: 340),
  }) {
    final int clamped = index.clamp(0, math.max(0, _pageCount - 1));
    if (_onAnimateTo != null) {
      _onAnimateTo!(clamped, duration: duration);
    } else {
      _index = clamped;
      notifyListeners();
    }
  }

  void nextPage({Duration duration = const Duration(milliseconds: 340)}) {
    if (_index + 1 < _pageCount) {
      animateToPage(_index + 1, duration: duration);
    }
  }

  void previousPage({Duration duration = const Duration(milliseconds: 340)}) {
    if (_index - 1 >= 0) {
      animateToPage(_index - 1, duration: duration);
    }
  }
}

class MushafFlipView extends StatefulWidget {
  final MushafFlipController controller;
  final int pageCount;
  final TextDirection textDirection;
  final MushafFlipMode flipMode;
  final Color paperColor;
  final ValueChanged<int>? onPageChanged;
  final Widget Function(
    BuildContext context,
    int index,
    BoxConstraints constraints,
  ) builder;

  const MushafFlipView({
    super.key,
    required this.controller,
    required this.pageCount,
    required this.builder,
    this.textDirection = TextDirection.rtl,
    this.flipMode = MushafFlipMode.single,
    this.paperColor = const Color(0xFFFBF7EE),
    this.onPageChanged,
  });

  @override
  State<MushafFlipView> createState() => _MushafFlipViewState();
}

class _MushafFlipViewState extends State<MushafFlipView>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  Animation<double>? _curlAnimation;

  int _currentIndex = 0;
  int? _targetIndex;
  int _dragDirection = 0; // +1 للتقدم، -1 للرجوع
  double _dragProgress = 0.0; // من 0.0 إلى 1.0
  double _cornerFactor = 0.25; // لتأثير سحب الزاوية أو الحافة
  Size _viewSize = Size.zero;

  bool get _isRtl => widget.textDirection == TextDirection.rtl;

  @override
  void initState() {
    super.initState();
    _currentIndex =
        widget.controller.currentIndex.clamp(0, math.max(0, widget.pageCount - 1));
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 340),
    )..addListener(_onAnimationTick);

    _bindController(widget.controller);
  }

  @override
  void didUpdateWidget(covariant MushafFlipView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.detach();
      _bindController(widget.controller);
    }
    final int maxIdx = math.max(0, widget.pageCount - 1);
    final int nextIdx = _currentIndex.clamp(0, maxIdx);
    widget.controller.updatePageCount(widget.pageCount, keepIndex: nextIdx);
    if (nextIdx != _currentIndex) {
      _currentIndex = nextIdx;
    }
  }

  @override
  void dispose() {
    widget.controller.detach();
    _animController.removeListener(_onAnimationTick);
    _animController.dispose();
    super.dispose();
  }

  void _bindController(MushafFlipController ctrl) {
    ctrl.attach(
      pageCount: widget.pageCount,
      initialIndex: _currentIndex,
      onAnimateTo: _handleAnimateTo,
      onJumpTo: _handleJumpTo,
    );
  }

  void _handleJumpTo(int targetIndex) {
    final int clamped = targetIndex.clamp(0, math.max(0, widget.pageCount - 1));
    _animController.stop();
    setState(() {
      _currentIndex = clamped;
      _targetIndex = null;
      _dragDirection = 0;
      _dragProgress = 0.0;
    });
    widget.onPageChanged?.call(_currentIndex);
  }

  void _handleAnimateTo(int targetIndex, {required Duration duration}) {
    final int clamped = targetIndex.clamp(0, math.max(0, widget.pageCount - 1));
    if (clamped == _currentIndex) return;

    _animController.stop();
    _animController.duration = duration;

    final bool forward = clamped > _currentIndex;
    setState(() {
      _targetIndex = clamped;
      _dragDirection = forward ? 1 : -1;
      _cornerFactor = forward ? 0.35 : 0.65;
    });

    final double startVal = _dragProgress;
    _curlAnimation = Tween<double>(begin: startVal, end: 1.0).animate(
      CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
    );
    _animController.forward(from: 0.0);
  }

  void _onAnimationTick() {
    if (_curlAnimation == null) return;
    setState(() {
      _dragProgress = _curlAnimation!.value.clamp(0.0, 1.0);
    });
    if (_animController.isCompleted) {
      final int completedIndex =
          (_targetIndex ?? _currentIndex).clamp(0, math.max(0, widget.pageCount - 1));
      setState(() {
        _currentIndex = completedIndex;
        _targetIndex = null;
        _dragDirection = 0;
        _dragProgress = 0.0;
      });
      widget.controller.setIndexInternal(_currentIndex);
      widget.onPageChanged?.call(_currentIndex);
    }
  }

  bool _canStep(int direction) {
    if (direction > 0) return _currentIndex + 1 < widget.pageCount;
    if (direction < 0) return _currentIndex - 1 >= 0;
    return false;
  }

  void _onPanStart(DragStartDetails details) {
    if (_animController.isAnimating) {
      _animController.stop();
    }
    final double h = math.max(1.0, _viewSize.height);
    _cornerFactor = (details.localPosition.dy / h).clamp(0.05, 0.95);
    setState(() {
      _dragDirection = 0;
      _dragProgress = 0.0;
      _targetIndex = null;
    });
  }

  void _onPanUpdate(DragUpdateDetails details) {
    final double w = math.max(1.0, _viewSize.width);
    final double h = math.max(1.0, _viewSize.height);
    _cornerFactor = (details.localPosition.dy / h).clamp(0.05, 0.95);

    // في RTL: السحب نحو اليسار (dx < 0) يقدّم للصفحة التالية (+1)
    // والسحب نحو اليمين (dx > 0) يرجع للصفحة السابقة (-1)
    final double dx = details.delta.dx;
    if (_dragDirection == 0) {
      if (dx.abs() < 1.5) return;
      final int intended = _isRtl ? (dx < 0 ? 1 : -1) : (dx > 0 ? 1 : -1);
      if (!_canStep(intended)) return;
      _dragDirection = intended;
      _targetIndex = _currentIndex + intended;
    }

    final double signedStep = _isRtl
        ? (-details.primaryDelta! * _dragDirection)
        : (details.primaryDelta! * _dragDirection);
    final double nextProgress =
        (_dragProgress + signedStep / (w * 0.88)).clamp(0.0, 1.0);

    setState(() {
      _dragProgress = nextProgress;
    });
  }

  void _onPanEnd(DragEndDetails details) {
    if (_dragDirection == 0 || _targetIndex == null) {
      setState(() {
        _dragDirection = 0;
        _dragProgress = 0.0;
        _targetIndex = null;
      });
      return;
    }

    final double vx = details.velocity.pixelsPerSecond.dx;
    final bool flickForward = _isRtl
        ? ((_dragDirection > 0 && vx < -220) || (_dragDirection < 0 && vx > 220))
        : ((_dragDirection > 0 && vx > 220) || (_dragDirection < 0 && vx < -220));

    final bool shouldComplete = _dragProgress >= 0.34 || flickForward;

    _animController.stop();
    _animController.duration = const Duration(milliseconds: 260);

    if (shouldComplete) {
      _curlAnimation = Tween<double>(begin: _dragProgress, end: 1.0).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
      );
      _animController.forward(from: 0.0).whenComplete(() {
        if (!mounted) return;
        final int finalIdx =
            (_targetIndex ?? _currentIndex).clamp(0, math.max(0, widget.pageCount - 1));
        setState(() {
          _currentIndex = finalIdx;
          _targetIndex = null;
          _dragDirection = 0;
          _dragProgress = 0.0;
        });
        widget.controller.setIndexInternal(_currentIndex);
        widget.onPageChanged?.call(_currentIndex);
      });
    } else {
      final int? pendingTarget = _targetIndex;
      _curlAnimation = Tween<double>(begin: _dragProgress, end: 0.0).animate(
        CurvedAnimation(parent: _animController, curve: Curves.easeOutCubic),
      );
      _animController.forward(from: 0.0).whenComplete(() {
        if (!mounted) return;
        if (pendingTarget != _targetIndex) return;
        setState(() {
          _targetIndex = null;
          _dragDirection = 0;
          _dragProgress = 0.0;
        });
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double width = constraints.maxWidth;
        final double height = constraints.maxHeight;
        _viewSize = Size(width, height);

        final BoxConstraints sheetConstraints = BoxConstraints(
          minWidth: width,
          maxWidth: width,
          minHeight: height,
          maxHeight: height,
        );

        final int safeCurrent =
            _currentIndex.clamp(0, math.max(0, widget.pageCount - 1));
        final bool isFlipping =
            _dragDirection != 0 && _targetIndex != null && _dragProgress > 0.001;
        final int nextIdx = isFlipping
            ? _targetIndex!.clamp(0, math.max(0, widget.pageCount - 1))
            : safeCurrent;

        final Widget basePage = SizedBox(
          width: width,
          height: height,
          child: widget.builder(context, safeCurrent, sheetConstraints),
        );

        return ColoredBox(
          color: widget.paperColor,
          child: SizedBox(
            width: width,
            height: height,
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onPanStart: _onPanStart,
              onPanUpdate: _onPanUpdate,
              onPanEnd: _onPanEnd,
              child: ClipRect(
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    basePage,
                    if (isFlipping) ...[
                      Positioned.fill(
                        child: widget.builder(
                          context,
                          nextIdx,
                          sheetConstraints,
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: CustomPaint(
                            painter: _MushafPageCurlPainter(
                              progress: _dragProgress,
                              direction: _dragDirection,
                              isRtl: _isRtl,
                              cornerFactor: _cornerFactor,
                              paperColor: widget.paperColor,
                              isDoubleMode:
                                  widget.flipMode == MushafFlipMode.double,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _MushafPageCurlPainter extends CustomPainter {
  final double progress;
  final int direction;
  final bool isRtl;
  final double cornerFactor;
  final Color paperColor;
  final bool isDoubleMode;

  _MushafPageCurlPainter({
    required this.progress,
    required this.direction,
    required this.isRtl,
    required this.cornerFactor,
    required this.paperColor,
    required this.isDoubleMode,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (size.width <= 0 || size.height <= 0 || progress <= 0.0) return;

    final double w = size.width;
    final double h = size.height;

    // تحديد اتجاه تقدم حافة الطي بصرياً
    // في RTL مع progress يزداد من 0 إلى 1:
    // عند التقدم (+1): الورقة اليمنى تنثني نحو اليسار (من اليمين نحو اليسار).
    // عند الرجوع (-1): الورقة اليسرى تنثني نحو اليمين.
    final bool foldFromRightToLeft =
        isRtl ? (direction > 0) : (direction < 0);

    final double foldX = foldFromRightToLeft
        ? (w * (1.0 - progress)).clamp(0.0, w)
        : (w * progress).clamp(0.0, w);

    final double bendOffset =
        math.sin(progress * math.pi) * (isDoubleMode ? 18.0 : 26.0);
    final double topX =
        (foldX + (cornerFactor - 0.5) * bendOffset).clamp(0.0, w);
    final double bottomX =
        (foldX - (cornerFactor - 0.5) * bendOffset).clamp(0.0, w);

    final Path foldPath = Path();
    if (foldFromRightToLeft) {
      foldPath
        ..moveTo(topX, 0)
        ..quadraticBezierTo(foldX, h * 0.5, bottomX, h)
        ..lineTo(w, h)
        ..lineTo(w, 0)
        ..close();
    } else {
      foldPath
        ..moveTo(topX, 0)
        ..quadraticBezierTo(foldX, h * 0.5, bottomX, h)
        ..lineTo(0, h)
        ..lineTo(0, 0)
        ..close();
    }

    // ظل الورقة المنثنية فوق الصفحة التالية
    final double shadowWidth = (isDoubleMode ? 28.0 : 42.0) *
        math.sin(progress * math.pi).clamp(0.2, 1.0);
    final Rect shadowRect = foldFromRightToLeft
        ? Rect.fromLTRB((foldX - shadowWidth).clamp(0.0, w), 0, foldX, h)
        : Rect.fromLTRB(foldX, 0, (foldX + shadowWidth).clamp(0.0, w), h);

    if (shadowRect.width > 0.5) {
      final Paint shadowPaint = Paint()
        ..shader = ui.Gradient.linear(
          Offset(foldFromRightToLeft ? shadowRect.right : shadowRect.left, 0),
          Offset(foldFromRightToLeft ? shadowRect.left : shadowRect.right, 0),
          [
            Colors.black.withValues(alpha: 0.28),
            Colors.black.withValues(alpha: 0.08),
            Colors.transparent,
          ],
          const [0.0, 0.45, 1.0],
        );
      canvas.drawRect(shadowRect, shadowPaint);
    }

    // طيّة الورقة نفسها بإضاءة وتدرج خفيف للورق
    canvas.save();
    canvas.clipPath(foldPath);

    final Paint curlSurfacePaint = Paint()
      ..shader = ui.Gradient.linear(
        Offset(topX, 0),
        Offset(
          foldFromRightToLeft
              ? (topX + 48.0).clamp(0.0, w)
              : (topX - 48.0).clamp(0.0, w),
          0,
        ),
        [
          Color.alphaBlend(Colors.white.withValues(alpha: 0.52), paperColor),
          Color.alphaBlend(Colors.black.withValues(alpha: 0.14), paperColor),
          paperColor.withValues(alpha: 0.0),
        ],
        const [0.0, 0.35, 1.0],
      );
    canvas.drawRect(Rect.fromLTWH(0, 0, w, h), curlSurfacePaint);

    // خط حافة الطي الواضح
    canvas.drawLine(
      Offset(topX, 0),
      Offset(bottomX, h),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.22)
        ..strokeWidth = 1.4,
    );

    canvas.restore();

    // في الوضع المزدوج (صفحتان أفقياً)، نرسم ظل التجليد في المنتصف
    if (isDoubleMode) {
      final double midX = w * 0.5;
      final Rect spineRect = Rect.fromLTRB(
        (midX - 10.0).clamp(0.0, w),
        0,
        (midX + 10.0).clamp(0.0, w),
        h,
      );
      canvas.drawRect(
        spineRect,
        Paint()
          ..shader = ui.Gradient.linear(
            Offset(spineRect.left, 0),
            Offset(spineRect.right, 0),
            [
              Colors.transparent,
              Colors.black.withValues(alpha: 0.14),
              Colors.black.withValues(alpha: 0.22),
              Colors.black.withValues(alpha: 0.14),
              Colors.transparent,
            ],
            const [0.0, 0.3, 0.5, 0.7, 1.0],
          ),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _MushafPageCurlPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.direction != direction ||
      oldDelegate.isRtl != isRtl ||
      oldDelegate.cornerFactor != cornerFactor ||
      oldDelegate.paperColor != paperColor ||
      oldDelegate.isDoubleMode != isDoubleMode;
}
