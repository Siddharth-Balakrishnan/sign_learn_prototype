import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:sign_learn_prototype/pages/start_up/start_up_page.dart';
import 'package:sign_learn_prototype/pages/dashboard/dashboard.dart';
import 'package:sign_learn_prototype/services/database.dart';
import 'package:sign_learn_prototype/theme/app_theme.dart';

class AuthPage extends StatelessWidget {
  const AuthPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: StreamBuilder<User?>(
        stream: FirebaseAuth.instance.authStateChanges(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
                child: CircularProgressIndicator(color: AppColors.primary));
          }
          if (snapshot.hasData) {
            // Sync user profile background
            DatabaseService().syncUserProfile(snapshot.data!);
            return const Dashboard();
          } else {
            return const StartUpPage();
          }
        },
      ),
    );
  }
}
