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
  Animation<Offset>? _offsetAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _handleMoodSelection(Offset localPosition) {
    for (final data in _childPositions) {
      if (!data.boundingBox.contains(localPosition)) continue;

      if (_selectedMood != data.mood) {
        final oldPosition = _selectedPosition ?? localPosition;
        final animCurve = CurvedAnimation(
          parent: _animationController,
          curve: Curves.easeInOut,
        );

        _offsetAnimation = Tween<Offset>(
          begin: oldPosition,
          end: data.boundingBox.center,
        ).animate(animCurve);

        setState(() {
          _selectedMood = data.mood;
          _selectedPosition = data.boundingBox.center;
        });

        _animationController.forward(from: 0);
      }

      break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 323,
      height: 52,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.all(Radius.circular(50)),
      ),
      child: GestureDetector(
        onTapDown: (details) => _handleMoodSelection(details.localPosition),
        onHorizontalDragUpdate: (details) =>
            _handleMoodSelection(details.localPosition),
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return CustomPaint(
              painter: SelectorPainter(
                offset: _offsetAnimation?.value ?? _selectedPosition,
                color: _selectedMood?.color,
              ),
              child: child,
            );
          },
          // This child is laid out once and is not affected by the animation.
          child: CustomMultiChildLayout(
            delegate: MoodPickerLayoutDelegate(
              iconSize: Size(44, 44),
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
    required this.iconSize, // <-- Pass child size in constructor
    required this.onLayoutComplete,
  });

  final Size iconSize;
  final ValueChanged<List<MoodLayoutData>> onLayoutComplete;

  @override
  void performLayout(Size size) {
    final moodCount = Mood.values.length;
    final slotWidth = size.width / moodCount;
    final childPositions = <MoodLayoutData>[];
    var currentOffset = Offset.zero;

    for (final mood in Mood.values) {

      final actualSize = layoutChild(mood, BoxConstraints.tight(iconSize));

      final dxShift = (slotWidth - actualSize.width) / 2;
      final dyShift = (size.height - actualSize.height) / 2;
      final adjustedOffset = currentOffset.translate(dxShift, dyShift);

      positionChild(mood, adjustedOffset);

      childPositions.add(
        MoodLayoutData(
          mood: mood,
          boundingBox: Rect.fromLTWH(
            adjustedOffset.dx,
            adjustedOffset.dy,
            actualSize.width,
            actualSize.height,
          ),
        ),
      );

      currentOffset += Offset(slotWidth, 0);
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      onLayoutComplete(childPositions);
    });
  }

  @override
  bool shouldRelayout(covariant MoodPickerLayoutDelegate oldDelegate) {
    return oldDelegate.onLayoutComplete != onLayoutComplete ||
        oldDelegate.iconSize != iconSize;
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
    Color(0xFFBEADF3),
    'Sad',
    'assets/icons/ic_sad_sm.svg',
    'assets/icons/ic_sad_lg.svg',
  ),

  rough(
    Color(0xFFFC923A),
    'Rough',
    'assets/icons/ic_rough_sm.svg',
    'assets/icons/ic_rough_lg.svg',
  ),

  okay(
    Color(0xFF66BAD8),
    'Okay',
    'assets/icons/ic_okay_sm.svg',
    'assets/icons/ic_okay_lg.svg',
  ),

  good(
    Color(0xFFFAC022),
    'Good',
    'assets/icons/ic_calm_sm.svg',
    'assets/icons/ic_calm_lg.svg',
  ),

  happy(
    Color(0xFF5EB425),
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

  SelectorPainter({this.offset, this.color});

  @override
  void paint(Canvas canvas, Size size) {
    // Return early if there's no position to draw at.
    if (offset == null) return;

    final paint = Paint()
      ..color = color ?? Colors.grey.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(offset!, 35.0, paint);
  }

  @override
  bool shouldRepaint(covariant SelectorPainter oldDelegate) {
    // This is the correct and efficient implementation.
    // The painter should only repaint if its properties (offset or color) have changed.
    // Making it always return `true` forces a repaint on every frame, which is unnecessary.
    // AnimatedBuilder works by passing a new `offset` value on each frame,
    // which causes this method to return true and trigger a repaint.
    return oldDelegate.offset != offset || oldDelegate.color != color;
  }
}
