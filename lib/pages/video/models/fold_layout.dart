import 'dart:ui'
    show DisplayFeature, DisplayFeatureState, DisplayFeatureType, Rect, Size;

enum FoldVideoLayout { none, sideBySide, topBottom }

class FoldVideoLayoutResult {
  const FoldVideoLayoutResult({
    required this.layout,
    this.primaryExtent = 0,
    this.secondaryOffset = 0,
    this.hingeBounds,
    this.isHalfOpened = false,
  });

  static const none = FoldVideoLayoutResult(layout: FoldVideoLayout.none);

  final FoldVideoLayout layout;

  /// Width of the left pane, or height of the top pane, in window logical
  /// pixels. For a half-opened device this is the hinge's leading edge.
  final double primaryExtent;

  /// Start of the right/bottom pane in window logical pixels. This differs
  /// from [primaryExtent] when the physical hinge occupies space.
  final double secondaryOffset;
  final Rect? hingeBounds;
  final bool isHalfOpened;

  bool get isActive => layout != FoldVideoLayout.none;
}

/// Resolves the foldable-specific video layout without depending on widgets.
///
/// A half-opened hinge takes priority so tabletop/book postures align with
/// the physical fold. A fully opened foldable uses an exact 50/50 split.
/// Non-foldables, the cover screen, fullscreen and PiP keep existing layouts.
FoldVideoLayoutResult resolveFoldVideoLayout({
  required Size size,
  required List<DisplayFeature> displayFeatures,
  required bool isAndroid,
  required bool isFoldable,
  required bool isFullScreen,
  required bool isPipMode,
}) {
  if (!isAndroid ||
      !isFoldable ||
      isFullScreen ||
      isPipMode ||
      size.width <= 0 ||
      size.height <= 0) {
    return FoldVideoLayoutResult.none;
  }

  for (final feature in displayFeatures) {
    if (feature.state != DisplayFeatureState.postureHalfOpened ||
        (feature.type != DisplayFeatureType.hinge &&
            feature.type != DisplayFeatureType.fold)) {
      continue;
    }

    final bounds = feature.bounds;
    final separatesHorizontally =
        bounds.width >= size.width * 0.8 &&
        bounds.top >= 180 &&
        size.height - bounds.bottom >= 180;
    if (separatesHorizontally) {
      return FoldVideoLayoutResult(
        layout: FoldVideoLayout.topBottom,
        primaryExtent: bounds.top,
        secondaryOffset: bounds.bottom,
        hingeBounds: bounds,
        isHalfOpened: true,
      );
    }

    final separatesVertically =
        bounds.height >= size.height * 0.8 &&
        bounds.left >= 240 &&
        size.width - bounds.right >= 240;
    if (separatesVertically) {
      return FoldVideoLayoutResult(
        layout: FoldVideoLayout.sideBySide,
        primaryExtent: bounds.left,
        secondaryOffset: bounds.right,
        hingeBounds: bounds,
        isHalfOpened: true,
      );
    }
  }

  // The Z Fold cover screen is phone-sized. Its inner display has a shortest
  // side well above 600dp in either orientation, including when Android does
  // not expose a flat hinge through MediaQuery.
  if (size.shortestSide >= 600 && size.width >= 700) {
    final halfWidth = size.width / 2;
    return FoldVideoLayoutResult(
      layout: FoldVideoLayout.sideBySide,
      primaryExtent: halfWidth,
      secondaryOffset: halfWidth,
    );
  }

  return FoldVideoLayoutResult.none;
}
