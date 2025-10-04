import 'package:flutter/material.dart';
import 'package:svg_flutter/svg.dart';

/// Main widget for mood selection interface
class MoodPicker extends StatefulWidget {
  const MoodPicker({super.key});

  @override
  State<MoodPicker> createState() => _MoodPickerState();
}

class _MoodPickerState extends State<MoodPicker> {
  Mood? _selectedMood;
  Offset? _selectedPosition;
  List<MoodLayoutData> _childPositions = [];

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(24)),
      ),
      child: GestureDetector(
        onTapDown: (details) => _handleMoodSelection(details.localPosition),
        onHorizontalDragUpdate: (details) =>
            _handleMoodSelection(details.localPosition),
        child: CustomPaint(
          painter: SelectorPainter(
            offset: _selectedPosition ?? Offset.zero
          ),
          child: CustomMultiChildLayout(
            delegate: MoodPickerLayoutDelegate(
              selectedMood: _selectedMood,
              onLayoutComplete: _updateChildPositions,
            ),
            children: _buildMoodWidgets(),
          ),
        ),
      ),
    );
  }

  /// Builds the list of mood widgets with proper z-ordering
  List<Widget> _buildMoodWidgets() {
    final widgets = <Widget>[];

    // Add unselected moods first
    for (final mood in Mood.values) {
      if (mood != _selectedMood) {
        widgets.add(_buildMoodWidget(mood));
      }
    }

    // Add selected mood last (on top)
    if (_selectedMood != null) {
      widgets.add(_buildMoodWidget(_selectedMood!));
    }

    return widgets;
  }

  Widget _buildMoodWidget(Mood mood) {
    return LayoutId(
      id: mood,
      child: MoodTile(mood: mood, isSelected: mood == _selectedMood),
    );
  }

  void _handleMoodSelection(Offset position) {
    for (final data in _childPositions) {
      if (data.boundingBox.contains(position)) {
        if (_selectedMood != data.mood) {
          _selectedMood = data.mood;
          _selectedPosition = data.boundingBox.center;
          setState((){} );
        }
        break;
      }
    }
  }

  void _updateChildPositions(List<MoodLayoutData> positions) {
    _childPositions = positions;
  }
}

/// Individual mood tile widget
class MoodTile extends StatelessWidget {
  const MoodTile({super.key, required this.mood, required this.isSelected});

  final Mood mood;
  final bool isSelected;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(mood.iconSmall);
  }
}

/// Custom layout delegate for positioning mood tiles
class MoodPickerLayoutDelegate extends MultiChildLayoutDelegate {
  MoodPickerLayoutDelegate({
    required this.selectedMood,
    required this.onLayoutComplete,
  });

  final Mood? selectedMood;
  final ValueChanged<List<MoodLayoutData>> onLayoutComplete;

  static const double _baseHeight = 60.0;
  static const double _selectedSizeIncrease = 26.0;

  @override
  void performLayout(Size size) {
    final moodCount = Mood.values.length;
    final baseWidth = size.width / moodCount;
    final childPositions = <MoodLayoutData>[];

    var currentOffset = Offset.zero;

    for (final mood in Mood.values) {
      final isSelected = mood == selectedMood;
      final dimensions = _calculateDimensions(baseWidth, isSelected);

      final childSize = layoutChild(
        mood,
        BoxConstraints.tightFor(
          width: dimensions.width,
          height: dimensions.height,
        ),
      );

      final adjustedOffset = _calculateOffset(
        currentOffset,
        dimensions,
        baseWidth,
        isSelected,
      );

      positionChild(mood, adjustedOffset);

      childPositions.add(
        MoodLayoutData(
          mood: mood,
          boundingBox: Rect.fromLTWH(
            adjustedOffset.dx,
            adjustedOffset.dy,
            childSize.width,
            childSize.height,
          ),
        ),
      );

      currentOffset += Offset(baseWidth, 0);
    }

    onLayoutComplete(childPositions);
  }

  @override
  Size getSize(BoxConstraints constraints) {
    return Size(constraints.maxWidth, _baseHeight);
  }

  _MoodDimensions _calculateDimensions(double baseWidth, bool isSelected) {
    if (isSelected) {
      return _MoodDimensions(
        width: baseWidth + _selectedSizeIncrease,
        height: _baseHeight + _selectedSizeIncrease,
      );
    }
    return _MoodDimensions(width: baseWidth, height: _baseHeight);
  }

  Offset _calculateOffset(
    Offset baseOffset,
    _MoodDimensions dimensions,
    double baseWidth,
    bool isSelected,
  ) {
    if (!isSelected) return baseOffset;

    final dxShift = -(dimensions.width - baseWidth) / 2;
    final dyShift = -(dimensions.height - _baseHeight) / 2;

    return baseOffset.translate(dxShift, dyShift);
  }

  @override
  bool shouldRelayout(covariant MoodPickerLayoutDelegate oldDelegate) {
    return oldDelegate.selectedMood != selectedMood;
  }
}

/// Data class for mood layout information
class MoodLayoutData {
  const MoodLayoutData({required this.mood, required this.boundingBox});

  final Mood mood;
  final Rect boundingBox;
}

/// Helper class for mood dimensions
class _MoodDimensions {
  const _MoodDimensions({required this.width, required this.height});

  final double width;
  final double height;
}

/// Enum representing different mood states
enum Mood {
  sad(
    Colors.black,
    'Sad',
    'assets/icons/ic_sad_sm.svg',
    'assets/icons/ic_sad_lg.svg',
  ),
  good(
    Colors.yellowAccent,
    'Good',
    'assets/icons/ic_sad_sm.svg',
    'assets/icons/ic_sad_lg.svg',
  ),
  okay(
    Colors.blueAccent,
    'Okay',
    'assets/icons/ic_okay_sm.svg',
    'assets/icons/ic_okay_lg.svg',
  ),
  rough(
    Colors.redAccent,
    'Rough',
    'assets/icons/ic_rough_sm.svg',
    'assets/icons/ic_rough_lg.svg',
  ),
  happy(
    Colors.orangeAccent,
    'Happy',
    'assets/icons/ic_happy_sm.svg',
    'assets/icons/ic_happy_lg.svg',
  );

  const Mood(this.color, this.displayName, this.iconSmall, this.iconLarge);

  final Color color;
  final String displayName;
  final String iconSmall;
  final String iconLarge;
}

// class FooDelegate extends FlowDelegate {
//   static const double _baseHeight = 60.0;
//
//   @override
//   void paintChildren(FlowPaintingContext context) {
//     for (int i = 0; i < context.childCount; i++) {
//       final childSize = context.getChildSize(i)!;
//       final xShift = (childSize.width + 20) * i;
//       final yShift = (_baseHeight - childSize.height) / 2;
//
//       context.paintChild(
//         i,
//         transform: Matrix4.translationValues(xShift, yShift, 0),
//       );
//     }
//   }
//
//   @override
//   bool shouldRepaint(covariant FlowDelegate oldDelegate) {
//     return false;
//   }
//
//   @override
//   BoxConstraints getConstraintsForChild(int i, BoxConstraints constraints) {
//     return super.getConstraintsForChild(i, constraints);
//   }
//
//   @override
//   Size getSize(BoxConstraints constraints) {
//     return Size(constraints.maxWidth, _baseHeight);
//   }
// }
//
// class FlowMoodPicker extends StatefulWidget {
//   const FlowMoodPicker({super.key});
//
//   @override
//   State<FlowMoodPicker> createState() => _FlowMoodPickerState();
// }
//
// class _FlowMoodPickerState extends State<FlowMoodPicker>
//     with SingleTickerProviderStateMixin {
//   late AnimationController _controller;
//
//   @override
//   void initState() {
//     super.initState();
//     _controller = AnimationController(vsync: this);
//   }
//
//   @override
//   void dispose() {
//     _controller.dispose();
//     super.dispose();
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Container(
//       decoration: BoxDecoration(color: Colors.white),
//       child: CustomPaint(
//         painter: BehindPainter(),
//         child: Flow(
//           delegate: FooDelegate(),
//           children: [
//             ...Mood.values.map((mood) => MoodTile(mood: mood, isSelected: false)),
//           ],
//         ),
//       ),
//     );
//   }
// }

class SelectorPainter extends CustomPainter {
  final Offset offset;

  SelectorPainter({required this.offset});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.red
      ..style = PaintingStyle.fill;

    // Draw a circle behind the child text

    canvas.drawCircle(offset, 35.0, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false;
  }
}
