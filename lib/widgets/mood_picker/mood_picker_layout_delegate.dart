import 'package:flutter/material.dart';

import 'mood.dart';
import 'mood_layout_data.dart';

class MoodPickerLayoutDelegate extends MultiChildLayoutDelegate {
  MoodPickerLayoutDelegate({
    required this.iconSize,
    required this.onLayoutComplete,
  });

  final Size iconSize;
  final ValueChanged<List<MoodLayoutData>> onLayoutComplete;

  @override
  void performLayout(Size size) {
    final moods = Mood.values;
    final slotWidth = size.width / moods.length;
    final positions = <MoodLayoutData>[];

    for (int i = 0; i < moods.length; i++) {
      final mood = moods[i];
      final childSize = layoutChild(mood, BoxConstraints.tight(iconSize));

      // Compute horizontal position: center each icon in its slot
      final slotCenter = i * slotWidth + slotWidth / 2;
      final x = slotCenter - childSize.width / 2;

      // Vertically center the icon
      final y = (size.height - childSize.height) / 2;

      final offset = Offset(x, y);
      positionChild(mood, offset);

      positions.add(
        MoodLayoutData(mood: mood, boundingBox: offset & childSize),
      );
    }

    WidgetsBinding.instance.addPostFrameCallback(
          (_) => onLayoutComplete(positions),
    );
  }

  @override
  bool shouldRelayout(covariant MoodPickerLayoutDelegate oldDelegate) {
    return oldDelegate.onLayoutComplete != onLayoutComplete ||
        oldDelegate.iconSize != iconSize;
  }
}