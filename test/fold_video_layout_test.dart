import 'dart:ui';

import 'package:PiliPlus/pages/video/models/fold_layout.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  FoldVideoLayoutResult resolve({
    Size size = const Size(832, 750),
    List<DisplayFeature> displayFeatures = const [],
    bool isAndroid = true,
    bool isFoldable = true,
    bool isFullScreen = false,
    bool isPipMode = false,
  }) => resolveFoldVideoLayout(
    size: size,
    displayFeatures: displayFeatures,
    isAndroid: isAndroid,
    isFoldable: isFoldable,
    isFullScreen: isFullScreen,
    isPipMode: isPipMode,
  );

  test('cover screen keeps the phone layout', () {
    final result = resolve(size: const Size(411, 914));

    expect(result.layout, FoldVideoLayout.none);
  });

  test('fully opened foldable uses an exact left/right half split', () {
    final result = resolve();

    expect(result.layout, FoldVideoLayout.sideBySide);
    expect(result.primaryExtent, 416);
    expect(result.secondaryOffset, 416);
    expect(result.isHalfOpened, isFalse);
  });

  test('portrait inner display still uses left/right halves', () {
    final result = resolve(size: const Size(750, 832));

    expect(result.layout, FoldVideoLayout.sideBySide);
    expect(result.primaryExtent, 375);
    expect(result.secondaryOffset, 375);
  });

  test('horizontal half-opened hinge uses top/bottom panes', () {
    final result = resolve(
      displayFeatures: const [
        DisplayFeature(
          bounds: Rect.fromLTRB(0, 372, 832, 378),
          type: DisplayFeatureType.hinge,
          state: DisplayFeatureState.postureHalfOpened,
        ),
      ],
    );

    expect(result.layout, FoldVideoLayout.topBottom);
    expect(result.primaryExtent, 372);
    expect(result.secondaryOffset, 378);
    expect(result.isHalfOpened, isTrue);
  });

  test('vertical half-opened hinge aligns panes to the hinge', () {
    final result = resolve(
      displayFeatures: const [
        DisplayFeature(
          bounds: Rect.fromLTRB(410, 0, 422, 750),
          type: DisplayFeatureType.fold,
          state: DisplayFeatureState.postureHalfOpened,
        ),
      ],
    );

    expect(result.layout, FoldVideoLayout.sideBySide);
    expect(result.primaryExtent, 410);
    expect(result.secondaryOffset, 422);
    expect(result.isHalfOpened, isTrue);
  });

  test('fullscreen and PiP do not use the fold layout', () {
    expect(resolve(isFullScreen: true).layout, FoldVideoLayout.none);
    expect(resolve(isPipMode: true).layout, FoldVideoLayout.none);
  });

  test('non-foldable tablets keep their existing layout', () {
    expect(resolve(isFoldable: false).layout, FoldVideoLayout.none);
    expect(resolve(isAndroid: false).layout, FoldVideoLayout.none);
  });
}
