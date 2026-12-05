enum FlipDirection { forward, back }

enum FlipCorner { top, bottom }

enum PageViewMode { single, double, auto }

enum BookOrientation { portrait, landscape }

enum PageOrientation { left, right }

enum PageDensity { hard, soft }

enum FlippingState { read, userFold, foldCorner, flipping }

enum CoverSide { front, back }

enum SizeType { fixed, stretch }

enum PageFlipEvent {
  turn,
  flip,
  changeState,
  animationComplete,
}
