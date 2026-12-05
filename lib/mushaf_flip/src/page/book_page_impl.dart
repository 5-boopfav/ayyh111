import 'package:flutter/widgets.dart';
import '../enums/turnable_enums.dart';

class BookPageImpl {
  BookPageImpl({
    required this.index,
    this.child,
    this.density = PageDensity.soft,
    this.orientation = PageOrientation.right,
  });

  final int index;
  final Widget? child;
  final PageDensity density;
  final PageOrientation orientation;
}
