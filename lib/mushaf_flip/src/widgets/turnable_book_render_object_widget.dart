// lib/mushaf_flip/src/widgets/turnable_book_render_object_widget.dart
import 'package:flutter/widgets.dart';
import '../collection/page_collection_impl.dart';
import '../flip/flip_settings.dart';
import '../page/page_flip.dart';
import '../render/render_turnable_book.dart';

class TurnableBookRenderObjectWidget extends MultiChildRenderObjectWidget {
  final int pageCount;
  final FlipSettings settings;
  final PageFlip pageFlip;
  final bool isZoomed;
  final int coverSideCount;

  const TurnableBookRenderObjectWidget({
    super.key,
    required this.pageCount,
    required this.settings,
    required this.pageFlip,
    required this.isZoomed,
    required this.coverSideCount,
    required super.children,
  });

  @override
  RenderObject createRenderObject(BuildContext context) {
    final renderBox = RenderTurnableBook(settings, pageFlip)
      ..coverSideCount = coverSideCount
      ..isZoomed = isZoomed;
    renderBox.collection = PageCollectionImpl(pageFlip, renderBox, pageCount);
    pageFlip.pages = renderBox.collection;
    return renderBox;
  }

  @override
  void updateRenderObject(
    BuildContext context,
    covariant RenderTurnableBook renderObject,
  ) {
    renderObject
      ..coverSideCount = coverSideCount
      ..isZoomed = isZoomed
      ..updateSettings(settings);
  }
}
