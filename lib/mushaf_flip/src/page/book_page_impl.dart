import 'package:flutter/widgets.dart';
import '../enums/turnable_enums.dart';

class BookPageImpl {
  BookPageImpl({
    required this.index,
    this.child,
    this.density = PageDensity.soft,
    this.orientation = PageOrientation.right,
    this.frontCoverSideIndex,
    this.backCoverSideIndex,
  });

  final int index;
  final Widget? child;
  final PageDensity density;
  final PageOrientation orientation;
  final int? frontCoverSideIndex;
  final int? backCoverSideIndex;

  static BookPageImpl blank({
    int index = 0,
    PageDensity density = PageDensity.soft,
    PageOrientation orientation = PageOrientation.right,
  }) {
    return BookPageImpl(
      index: index,
      child: const SizedBox.shrink(),
      density: density,
      orientation: orientation,
    );
  }

  BookPageImpl createDetachedCopy() {
    return BookPageImpl(
      index: index,
      child: child,
      density: density,
      orientation: orientation,
      frontCoverSideIndex: frontCoverSideIndex,
      backCoverSideIndex: backCoverSideIndex,
    );
  }
}
