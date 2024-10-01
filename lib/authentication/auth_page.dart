import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sign_learn_prototype/pages/dashboard/dashboard.dart';
import 'package:sign_learn_prototype/pages/start_up/start_page_3.dart';
import 'package:sign_learn_prototype/pages/start_up/start_up_page.dart';
import 'package:sign_learn_prototype/testing/test_home_page.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator()); // Show loading indicator while waiting for data
          }
          if (snapshot.hasData) {
            return TempHomePage();
          } else {
            return StartUpPage();
          }
        },
      ),
    );
  }
}
