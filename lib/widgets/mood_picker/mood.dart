import 'dart:ui';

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