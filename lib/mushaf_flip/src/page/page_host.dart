// lib/mushaf_flip/src/page/page_host.dart
import 'package:flutter/widgets.dart';
import '../render/turnable_parent_data.dart';

class PageHost extends ParentDataWidget<TurnableParentData> {
  final int index;

  const PageHost({
    super.key,
    required this.index,
    required super.child,
  });

  @override
  void applyParentData(RenderObject renderObject) {
    final parentData = renderObject.parentData as TurnableParentData;
    if (parentData.pageIndex != index) {
      parentData.pageIndex = index;
      renderObject.parent?.markNeedsLayout();
    }
  }

  @override
  Type get debugTypicalAncestorWidgetClass => PageHost;
}
