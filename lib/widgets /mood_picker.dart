import 'package:flutter/material.dart';
import 'package:svg_flutter/svg.dart';

class MoodPicker extends StatefulWidget {
  const MoodPicker({super.key});

  @override
  State<MoodPicker> createState() => _MoodPickerState();
}

class _MoodPickerState extends State<MoodPicker>
    with SingleTickerProviderStateMixin {
  Mood? _selectedMood;
  Offset? _selectedPosition;
  List<MoodLayoutData> _childPositions = [];

  late AnimationController _animationController;
  late Animation<Offset> _offsetAnimation;

  @override
  void initState() {
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 60),
    );
    super.initState();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleMoodSelection(Offset position) {
    for (final data in _childPositions) {
      if (!data.boundingBox.contains(position)) continue;

      if (_selectedMood != data.mood) {
        // _selectedMood = data.mood;
        // _selectedPosition = data.boundingBox.center;
        // setState(() {});

        final oldPosition = _selectedPosition ?? position;
        _offsetAnimation =
            Tween<Offset>(
                begin: oldPosition,
                end: data.boundingBox.center,
              ).animate(
                CurvedAnimation(
                  parent: _animationController,
                  curve: Curves.easeInOut,
                ),
              )
              ..addListener(() {
                setState(() {
                  _selectedPosition = _offsetAnimation.value;
                });
              });

        _selectedMood = data.mood;
        _animationController.forward(from: 0);
      }

      break;
    }
  }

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
          painter: SelectorPainter(offset: _selectedPosition),
          child: CustomMultiChildLayout(
            delegate: MoodPickerLayoutDelegate(
              selectedMood: _selectedMood,
              onLayoutComplete: (positions) {
                _childPositions = positions;
              },
            ),
            children: [
              ...Mood.values.map((mood) {
                return LayoutId(
                  id: mood,
                  child: SvgPicture.asset(mood.iconSmall),
                );
              }),
            ],
          ),
        ),
      ),
    );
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

  @override
  void performLayout(Size size) {
    final moodCount = Mood.values.length;
    final baseWidth = size.width / moodCount;
    final childPositions = <MoodLayoutData>[];

    var currentOffset = Offset.zero;

    for (final mood in Mood.values) {
      final dimensions = _MoodDimensions(width: 44, height: 44);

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

  Offset _calculateOffset(
    Offset baseOffset,
    _MoodDimensions dimensions,
    double baseWidth,
  ) {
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

class SelectorPainter extends CustomPainter {
  final Offset? offset;
  final Color? color;

  SelectorPainter({required this.offset, this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color ?? Colors.red
      ..style = PaintingStyle.fill;

    if (offset == null) return;

    canvas.drawCircle(offset!, 35.0, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    //Find out why making this true allows the animation to occur.
    return true;
  }
}
