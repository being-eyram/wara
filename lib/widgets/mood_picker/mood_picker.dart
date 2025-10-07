// mood_picker.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:svg_flutter/svg.dart';
import 'package:wara/widgets/mood_picker/mood_selection_painter.dart';
import 'mood.dart';
import 'mood_animation_controller.dart';
import 'mood_layout_data.dart';
import 'mood_picker_layout_delegate.dart';
import 'mood_toast_manager.dart'; // Import the new controller

class MoodPicker extends StatefulWidget {
  const MoodPicker({super.key});

  @override
  State<MoodPicker> createState() => _MoodPickerState();
}

class _MoodPickerState extends State<MoodPicker>
    with SingleTickerProviderStateMixin {
  late final MoodAnimationController _animationController;
  late List<MoodLayoutData> _childPositions;

  MoodLayoutData? _selectedMood;

  @override
  void initState() {
    super.initState();
    _childPositions = [];
    _animationController = MoodAnimationController(vsync: this);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  void _onMoodSelected(Offset localPosition) {
    if (_childPositions.isEmpty) return;

    final tappedMood = _childPositions.firstWhere(
      (data) => data.boundingBox.contains(localPosition),
      orElse: () => _selectedMood ?? _childPositions.first,
    );

    if (_selectedMood == tappedMood) return;

    final previousMood = _selectedMood ?? tappedMood;
    _animationController.animate(from: previousMood, to: tappedMood);

    setState(() {
      _selectedMood = tappedMood;
    });

    HapticFeedback.selectionClick();
    final renderBox = context.findRenderObject() as RenderBox;
    MoodToastManager.show(context, "You feel ${tappedMood.mood.displayName}!", renderBox);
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
        // AnimatedBuilder now listens to our new controller.
        child: AnimatedBuilder(
          animation: _animationController,
          builder: (context, child) {
            return CustomPaint(
              // The painter gets its values directly from the controller.
              painter: MoodSelectionPainter(
                offset: _animationController.offset,
                color: _animationController.color,
                scale: _animationController.scale,
              ),
              child: CustomMultiChildLayout(
                delegate: MoodPickerLayoutDelegate(
                  iconSize: const Size(44, 44),
                  onLayoutComplete: (positions) => _childPositions = positions,
                ),
                children: [
                  ...Mood.values.map((mood) {
                    final isSelected = _selectedMood?.mood == mood;
                    return LayoutId(
                      id: mood,
                      child: SvgPicture.asset(
                        mood.iconSmall,
                        colorFilter: ColorFilter.mode(
                          // The logic for tinting selected vs. unselected
                          // icons remains here, as it's purely view logic.
                          isSelected
                              ? _animationController.iconTint ?? mood.iconTint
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
