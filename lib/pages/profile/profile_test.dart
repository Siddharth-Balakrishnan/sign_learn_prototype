import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:animate_do/animate_do.dart';
import 'package:sign_learn_prototype/bottom_bar/bottom_bar.dart';
import 'package:sign_learn_prototype/services/database.dart';
import 'package:sign_learn_prototype/theme/app_theme.dart';

class ProfileTest extends StatefulWidget {
  const ProfileTest({super.key});

  @override
  _ProfileTestState createState() => _ProfileTestState();
}

class _ProfileTestState extends State<ProfileTest> {
  int _selectedIndex = 3;
  final user = FirebaseAuth.instance.currentUser;

  void _onItemTapped(int index) {
    String routeName;
    switch (index) {
      case 0:
        routeName = '/dashboard';
        break;
      case 1:
        routeName = '/videolist';
        break;
      case 2:
        routeName = '/quicktranslate';
        break;
      case 3:
        routeName = '/profile';
        break;
      default:
        routeName = '/dashboard';
        break;
    }
    if (index != _selectedIndex) {
      setState(() {
        _selectedIndex = index;
      });
      Navigator.pushReplacementNamed(context, routeName);
    }
  }

  Future<void> _signOut() async {
    await FirebaseAuth.instance.signOut();
    Navigator.pushReplacementNamed(context, '/loginpage');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: StreamBuilder<DocumentSnapshot>(
          stream:
              user != null ? DatabaseService().getUserData(user!.uid) : null,
          builder: (context, snapshot) {
            Map<String, dynamic> userData = {};
            if (snapshot.hasData && snapshot.data!.exists) {
              userData = snapshot.data!.data() as Map<String, dynamic>;
            }

            int completedCount = userData['lessonsCompleted'] ?? 0;
            int points = userData['totalPoints'] ?? 0;
            String level = points < 500
                ? "Level 1 Explorer"
                : points < 1500
                    ? "Level 2 Apprentice"
                    : "Level 3 Master";

            return Container(
              decoration:
                  const BoxDecoration(gradient: AppColors.backgroundGradient),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    // Modern Header with Avatar
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 25, vertical: 20),
                      child: Column(
                        children: [
                          FadeInDown(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text("My Profile",
                                    style: TextStyle(
                                        fontSize: 28,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                                Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: AppColors.glassDecoration(
                                      opacity: 0.1, blur: 5),
                                  child: const Icon(Icons.settings_rounded,
                                      color: Colors.white),
                                )
                              ],
                            ),
                          ),
                          const SizedBox(height: 30),
                          ZoomIn(
                            delay: const Duration(milliseconds: 200),
                            child: Stack(
                              alignment: Alignment.bottomRight,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(4),
                                  decoration: BoxDecoration(
                                      color: AppColors.primary.withOpacity(0.3),
                                      shape: BoxShape.circle),
                                  child: const CircleAvatar(
                                      radius: 60,
                                      backgroundColor: AppColors.surface,
                                      child: Icon(Icons.person_rounded,
                                          size: 70, color: AppColors.primary)),
                                ),
                                Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                      gradient: AppColors.primaryGradient,
                                      shape: BoxShape.circle,
                                      boxShadow: AppColors.glowShadow(
                                          AppColors.primary)),
                                  child: const Icon(Icons.bolt_rounded,
                                      color: Colors.white, size: 22),
                                )
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          FadeIn(
                            delay: const Duration(milliseconds: 400),
                            child: Column(
                              children: [
                                Text(
                                  userData['name']?.toString().toUpperCase() ??
                                      "GUEST USER",
                                  style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white),
                                ),
                                const SizedBox(height: 6),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 14, vertical: 6),
                                  decoration: AppColors.glassDecoration(
                                      opacity: 0.1, blur: 10),
                                  child: Text(level,
                                      style: const TextStyle(
                                          color: AppColors.secondary,
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Modern Content Card
                    Expanded(
                      child: FadeInUp(
                        delay: const Duration(milliseconds: 500),
                        child: Container(
                          width: double.infinity,
                          decoration: const BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(50),
                                  topRight: Radius.circular(50))),
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(35),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text("Overview",
                                    style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                                const SizedBox(height: 20),
                                Row(
                                  children: [
                                    _buildStatCard("$completedCount", "Lessons",
                                        AppColors.primary),
                                    const SizedBox(width: 15),
                                    _buildStatCard(
                                        "0h", "Practice", Colors.orangeAccent),
                                    const SizedBox(width: 15),
                                    _buildStatCard(
                                        "$points", "EXP", AppColors.violet),
                                  ],
                                ),
                                const SizedBox(height: 40),
                                const Text("Account Settings",
                                    style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white)),
                                const SizedBox(height: 20),
                                _buildMenuTile(
                                    Icons.account_circle_outlined,
                                    "Personal Profile",
                                    "Manage your details",
                                    () {}),
                                _buildMenuTile(
                                    Icons.notifications_active_outlined,
                                    "Notifications",
                                    "Learning reminders",
                                    () {}),
                                _buildMenuTile(
                                    Icons.security_rounded,
                                    "Privacy & Security",
                                    "Password & Protection",
                                    () {}),
                                _buildMenuTile(Icons.help_outline_rounded,
                                    "Support", "FAQ & Contact", () {}),
                                const SizedBox(height: 30),
                                Center(
                                  child: TextButton.icon(
                                    onPressed: _signOut,
                                    icon: const Icon(Icons.logout_rounded,
                                        color: AppColors.accent),
                                    label: const Text("Sign Out",
                                        style: TextStyle(
                                            color: AppColors.accent,
                                            fontWeight: FontWeight.bold)),
                                  ),
                                ),
                                const SizedBox(height: 100),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          }),
      bottomNavigationBar: BottomNavBar(
          selectedIndex: _selectedIndex, onItemTapped: _onItemTapped),
    );
  }

  Widget _buildStatCard(String value, String label, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 22),
        decoration: BoxDecoration(
          color: color.withOpacity(0.08),
          borderRadius: BorderRadius.circular(25),
          border: Border.all(color: color.withOpacity(0.2)),
        ),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 22, fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(fontSize: 12, color: color.withOpacity(0.6))),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile(
      IconData icon, String title, String subtitle, VoidCallback onTap) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surfaceLight.withOpacity(0.3),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(icon, color: AppColors.primary, size: 22),
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white)),
                    Text(subtitle,
                        style: const TextStyle(
                            fontSize: 12, color: AppColors.textSecondary)),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right_rounded, color: Colors.white24),
            ],
          ),
        ),
      ),
    );
  }
}
