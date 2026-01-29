import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:sign_learn_prototype/authentication/auth_page.dart';
import 'package:sign_learn_prototype/pages/dashboard/dashboard.dart';
import 'package:sign_learn_prototype/pages/profile/profile_test.dart';
import 'package:sign_learn_prototype/pages/start_up/start_page_3.dart';
import 'package:sign_learn_prototype/pages/translate/quick_translate/quick_translate.dart';

import 'VideoList.dart';
import 'authentication/log_in_page.dart';
import 'authentication/sign_up_page.dart';
import 'authentication/sign_up_success.dart';
import 'lesson_page.dart';
import 'pages/lessons/all_lessons_page.dart';
import 'theme/app_theme.dart';

List<CameraDescription> cameras = [];

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  try {
    cameras = await availableCameras();
  } on CameraException catch (e) {
    debugPrint("Camera error: $e");
  }
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  // Method to handle bottom navigation bar taps

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.darkTheme,
      home: const Scaffold(
        body: AuthPage(),
      ),
      routes: {
        '/startpage3': (context) => StartPage3(),
        '/loginpage': (context) => LoginPage(),
        '/signuppage': (context) => SignUpPage(),
        '/signupsuccess': (context) => SignUpSuccess(),
        '/dashboard': (context) => Dashboard(),

        '/videolist': (context) => VideoList(), // Standardized route name
        '/profile': (context) => ProfileTest(),
        '/quicktranslate': (context) => SignDetectionPage(
            camera: cameras.isNotEmpty
                ? cameras.first
                : const CameraDescription(
                    name: 'test',
                    lensDirection: CameraLensDirection.back,
                    sensorOrientation: 0)), // Use camera
        '/languageEssentials': (context) => VideoList(),
        '/communicationBasics': (context) =>
            LessonPage(lessonTitle: 'Communication Basics'),
        '/signLanguagePractices': (context) =>
            LessonPage(lessonTitle: 'Sign Language Practices'),
        '/talkBack': (context) => LessonPage(lessonTitle: 'Talk-back'),
        '/demo': (context) => LessonPage(lessonTitle: 'Demo'),
        '/allLessons': (context) => const AllLessonsPage(),
      },
    );
  }
}
