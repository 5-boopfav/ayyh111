import '../render/render_page.dart';

class AnimationProcess {
  final List<FrameAction> frames;
  final double duration;
  final double durationFrame;
  final AnimationSuccessAction onAnimateEnd;
  final double startedAt;

  const AnimationProcess({
    required this.frames,
    required this.duration,
    required this.durationFrame,
    required this.onAnimateEnd,
    this.startedAt = -1,
  });
}
