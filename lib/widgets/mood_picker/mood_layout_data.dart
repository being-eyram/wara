import 'dart:ui';

import 'mood.dart';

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