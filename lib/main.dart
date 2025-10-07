import 'package:flutter/material.dart';
import 'package:wara/widgets/mood_picker/mood_picker.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: Scaffold(
        backgroundColor: Color(0xFFF5F5F7),
        body: Center(
          child: MoodPicker(),
        ),
      ),
    );
  }
}
