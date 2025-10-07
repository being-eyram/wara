// mood_animation_controller.dart
import 'package:flutter/material.dart';
import 'mood_layout_data.dart';

class MoodAnimationController extends ChangeNotifier {
  MoodAnimationController({required TickerProvider vsync}) {
    _controller = AnimationController(
      vsync: vsync,
      duration: const Duration(milliseconds: 220),
    );

    _controller.addListener(() {
      notifyListeners();
    });

    _squishAnimation = TweenSequence([
      TweenSequenceItem(tween: Tween(begin: 1.0, end: 1.15), weight: 50),
      TweenSequenceItem(tween: Tween(begin: 1.15, end: 1.0), weight: 50),
    ]).animate(CurvedAnimation(parent: _controller, curve: Curves.easeInOut));
  }

  late final AnimationController _controller;

  late Animation<double> _squishAnimation;

  Animation<Offset>? _offsetAnimation;
  Animation<Color?>? _colorAnimation;
  Animation<Color?>? _iconTintAnimation;

  double get scale => _squishAnimation.value;

  Offset? get offset => _offsetAnimation?.value;

  Color? get color => _colorAnimation?.value;

  Color? get iconTint => _iconTintAnimation?.value;

  void animate({required MoodLayoutData from, required MoodLayoutData to}) {
    final curve = CurvedAnimation(parent: _controller, curve: Curves.easeInOut);

    _offsetAnimation = Tween<Offset>(
      begin: from.center,
      end: to.center,
    ).animate(curve);

    _colorAnimation = ColorTween(
      begin: from.color,
      end: to.color,
    ).animate(curve);

    _iconTintAnimation = ColorTween(
      begin: from.iconTint,
      end: to.iconTint,
    ).animate(curve);

    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }
}
