import 'package:flutter/material.dart';

class LessonPage extends StatefulWidget {
  final String lessonTitle;

  const LessonPage({super.key, required this.lessonTitle});

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.blue[200]!, Colors.blue[300]!, Colors.blue[400]!],
        ),
      ),
      child: Scaffold(
        backgroundColor: Colors.transparent, // Makes scaffold transparent
        body: Center(
          // Centers content both vertically and horizontally
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Text(
              'Content for ${widget.lessonTitle}',
              style: TextStyle(fontSize: 24, fontFamily: 'Poppins'),
              textAlign: TextAlign.center, // Align the text centrally
              softWrap: true, // Wrap text to prevent overflow
            ),
          ),
        ),
      ),
    );
  }
}
