import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;

Future<List<Map<String, dynamic>>> loadLessonData() async {
  final jsonString = await rootBundle.loadString('assets/lesson_data.json');
  final List<dynamic> jsonResponse = json.decode(jsonString);
  return jsonResponse.map((data) => data as Map<String, dynamic>).toList();
}
