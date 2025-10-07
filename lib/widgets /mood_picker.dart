import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:svg_flutter/svg.dart';

class MoodPicker extends StatefulWidget {
  const MoodPicker({super.key});

  @override
  State<MoodPicker> createState() => _MoodPickerState();
}

class _MoodPickerState extends State<MoodPicker>
    with SingleTickerProviderStateMixin {
  MoodLayoutData? _selectedMood;
  MoodLayoutData? _previousMood;

  Animation<Offset>? _offsetAnimation;
  Animation<double>? _squishAnimation;
  Animation<Color?>? _colorAnimation;
  Animation<Color?>? _iconTintAnimation;

  late List<MoodLayoutData> _childPositions;
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 220),
    );

    final curve = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    _squishAnimation = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.15), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 50),
    ]).animate(curve);
  }

  void _onMoodSelected(Offset localPosition) {
    if (_childPositions.isEmpty) return;

    final tappedMood = _childPositions.firstWhere(
      (data) => data.boundingBox.contains(localPosition),
      orElse: () => _selectedMood ?? _childPositions.first,
    );

    if (_selectedMood == tappedMood) return;

    _previousMood = _selectedMood ?? tappedMood;
    final previousCenter = _previousMood!.center;
    final curve = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );

    // Animate selector position
    _offsetAnimation = Tween<Offset>(
      begin: previousCenter,
      end: tappedMood.center,
    ).animate(curve);

    // Animate selector fill color
    _colorAnimation = ColorTween(
      begin: _previousMood?.color ?? tappedMood.color,
      end: tappedMood.color,
    ).animate(curve);

    // 🟢 Animate icon tint instead of manual lerp
    _iconTintAnimation = ColorTween(
      begin: _previousMood?.iconTint ?? tappedMood.iconTint,
      end: tappedMood.iconTint,
    ).animate(curve);

    _animationController.forward(from: 0);

    setState(() => _selectedMood = tappedMood);

    HapticFeedback.selectionClick();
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
        onTapDown: (details) => _onMoodSelected(details.localPosition),
        onHorizontalDragUpdate: (details) =>
            _onMoodSelected(details.localPosition),
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            final currentColor =
                _colorAnimation?.value ??
                _selectedMood?.color ??
                Colors.transparent;
            final currentTint =
                _iconTintAnimation?.value ?? _selectedMood?.iconTint;

            return CustomPaint(
              painter: SelectorPainter(
                offset: _offsetAnimation?.value ?? _selectedMood?.center,
                color: currentColor,
                scale: _squishAnimation?.value ?? 1.0,
              ),
              child: CustomMultiChildLayout(
                delegate: MoodPickerLayoutDelegate(
                  iconSize: const Size(44, 44),
                  onLayoutComplete: (positions) {
                    _childPositions = positions;
                  },
                ),
                children: [
                  ...Mood.values.map((mood) {
                    final isSelected = _selectedMood?.mood == mood;

                    return LayoutId(
                      id: mood,
                      child: SvgPicture.asset(
                        mood.iconSmall,
                        colorFilter: ColorFilter.mode(
                          isSelected
                              ? currentTint ?? mood.iconTint
                              : const Color(0xFFD9D9D9),
                          BlendMode.srcIn,
                        ),
                      ),
                    );
                  }),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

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

/// Data class for mood layout information
class MoodLayoutData {
  const MoodLayoutData({required this.mood, required this.boundingBox});

  final Mood mood;
  final Rect boundingBox;

  Offset get center => boundingBox.center;

  Color get color => mood.color;

  Color get iconTint => mood.iconTint;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MoodLayoutData &&
        other.mood == mood &&
        other.boundingBox == boundingBox;
  }

  @override
  int get hashCode => mood.hashCode ^ boundingBox.hashCode;
}

enum Mood {
  sad(
    Color(0xFFBEADF3),
    Color(0xFF504966),
    'Sad',
    'assets/icons/ic_sad_sm.svg',
  ),
  rough(
    Color(0xFFFC923A),
    Color(0xFF942F10),
    'Rough',
    'assets/icons/ic_rough_sm.svg',
  ),
  okay(
    Color(0xFF66BAD8),
    Color(0xFF0F5F81),
    'Okay',
    'assets/icons/ic_okay_sm.svg',
  ),
  good(
    Color(0xFFFAC022),
    Color(0xFF8F400F),
    'Good',
    'assets/icons/ic_calm_sm.svg',
  ),
  happy(
    Color(0xFF5EB425),
    Color(0xFF2B6306),
    'Happy',
    'assets/icons/ic_happy_sm.svg',
  );

  const Mood(this.color, this.iconTint, this.displayName, this.iconSmall);

  final Color color;
  final Color iconTint;
  final String displayName;
  final String iconSmall;
}

class SelectorPainter extends CustomPainter {
  final Offset? offset;
  final Color? color;
  final double scale;

  SelectorPainter({this.offset, this.color, this.scale = 1.0});

  @override
  void paint(Canvas canvas, Size size) {
    if (offset == null) return;

    final paint = Paint()
      ..color = color ?? Colors.grey.withOpacity(0.5)
      ..style = PaintingStyle.fill;

    // 🟢 Squish/stretch effect (scale > 1.0 makes it slightly elongated)
    final radiusX = 35.0 * scale;
    final radiusY = 35.0 / scale;

    canvas.save();
    canvas.translate(offset!.dx, offset!.dy);
    canvas.scale(scale, 1 / scale);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset.zero,
        width: radiusX * 2,
        height: radiusY * 2,
      ),
      paint,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant SelectorPainter oldDelegate) {
    return oldDelegate.offset != offset ||
        oldDelegate.color != color ||
        oldDelegate.scale != scale;
  }
}
