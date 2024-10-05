import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:sign_learn_prototype/authentication/auth_page.dart';
import 'package:sign_learn_prototype/pages/dashboard/dashboard.dart';
import 'package:sign_learn_prototype/pages/education/quick_translate_test.dart';
import 'package:sign_learn_prototype/pages/profile/profile_test.dart';
import 'package:sign_learn_prototype/pages/start_up/start_page_3.dart';
import 'package:sign_learn_prototype/pages/videoPages/video_section.dart';
import 'package:sign_learn_prototype/testing/test_home_page.dart';

import 'VideoList.dart';
import 'authentication/log_in_page.dart';
import 'authentication/sign_up_page.dart';
import 'authentication/sign_up_success.dart';
import 'lesson_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final int _selectedIndex = 0; // Initialize with QuickTranslate as default

  // Method to handle bottom navigation bar taps

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.lightBlue),
        useMaterial3: true,
      ),
      home: Scaffold(
        body: AuthPage(),

      ),
      routes: {
        '/startpage3': (context) => StartPage3(),
        '/loginpage': (context) => LoginPage(),
        '/signuppage': (context) => SignUpPage(),
        '/signupsuccess': (context) => SignUpSuccess(),
        '/dashboard': (context) => Dashboard(),
        '/testhomepage': (context) => TempHomePage(),
        '/videoslist': (context) => VideoPlaylistScreen(),
        '/profile': (context) => ProfileTest(),
        '/quicktranslate': (context) => QuickTranslateTest(),
        '/languageEssentials': (context) => VideoList(),
        '/communicationBasics': (context) => LessonPage(lessonTitle: 'Communication Basics'),
        '/signLanguagePractices': (context) => LessonPage(lessonTitle: 'Sign Language Practices'),
        '/talkBack': (context) => LessonPage(lessonTitle: 'Talk-back'),
        '/demo': (context) => LessonPage(lessonTitle: 'Demo'),
      },
    );
  }
}
