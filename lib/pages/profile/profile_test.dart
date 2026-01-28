import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sign_learn_prototype/bottom_bar/bottom_bar.dart';
import 'package:sign_learn_prototype/services/database.dart';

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

  void _showPersonalDetails(Map<String, dynamic> userData) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(30),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Personal Details",
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins')),
            const SizedBox(height: 25),
            _buildDetailItem(Icons.person_outline, "Full Name",
                userData['name'] ?? 'Not set'),
            _buildDetailItem(
                Icons.email_outlined, "Email", user?.email ?? 'Not set'),
            _buildDetailItem(Icons.cake_outlined, "Age",
                "${userData['age'] ?? 'Not set'} years"),
            _buildDetailItem(
                Icons.wc_outlined, "Gender", userData['gender'] ?? 'Not set'),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showSecurity() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        padding: const EdgeInsets.all(30),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Security Settings",
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins')),
            const SizedBox(height: 25),
            ListTile(
              leading: const Icon(Icons.lock_reset_rounded, color: Colors.blue),
              title: const Text("Reset Password",
                  style: TextStyle(
                      fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
              subtitle: const Text("A reset link will be sent to your email",
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 12)),
              onTap: () async {
                if (user?.email != null) {
                  await FirebaseAuth.instance
                      .sendPasswordResetEmail(email: user!.email!);
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text("Password reset link sent!")));
                }
              },
            ),
            const SizedBox(height: 10),
            ListTile(
              leading:
                  const Icon(Icons.fingerprint_rounded, color: Colors.blue),
              title: const Text("Enable Biometrics",
                  style: TextStyle(
                      fontFamily: 'Poppins', fontWeight: FontWeight.w600)),
              subtitle: const Text("Use Fingerprint or FaceID to login",
                  style: TextStyle(fontFamily: 'Poppins', fontSize: 12)),
              trailing: Switch(value: false, onChanged: (v) {}),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  void _showSupportCenter() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        height: MediaQuery.of(context).size.height * 0.7,
        padding: const EdgeInsets.all(30),
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Support Center",
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    fontFamily: 'Poppins')),
            const SizedBox(height: 20),
            Expanded(
              child: ListView(
                children: [
                  _buildFaqItem("How do I earn XP?",
                      "You earn 100 XP per lesson and 20 XP per video lesson watched."),
                  _buildFaqItem("Is there an offline mode?",
                      "Currently, the app requires an internet connection for real-time sign detection."),
                  _buildFaqItem("How can I reset my progress?",
                      "Progress reset feature is coming soon in the next update."),
                  const SizedBox(height: 30),
                  const Text("Contact Us",
                      style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins')),
                  const SizedBox(height: 15),
                  ElevatedButton.icon(
                    onPressed: () {},
                    icon: const Icon(Icons.mail_rounded),
                    label: const Text("support@signlearn.com"),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue[50],
                      foregroundColor: Colors.blue,
                      elevation: 0,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailItem(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey[400], size: 20),
          const SizedBox(width: 15),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label,
                  style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[500],
                      fontFamily: 'Poppins')),
              Text(value,
                  style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      fontFamily: 'Poppins')),
            ],
          )
        ],
      ),
    );
  }

  Widget _buildFaqItem(String question, String answer) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(question,
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontFamily: 'Poppins',
                  color: Colors.blue)),
          const SizedBox(height: 5),
          Text(answer,
              style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                  fontFamily: 'Poppins')),
        ],
      ),
    );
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
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFFA8D5FF), Color(0xFF4695F1)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: SafeArea(
                bottom: false,
                child: Column(
                  children: [
                    // Header
                    Padding(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 25, vertical: 20),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text("My Profile",
                                  style: TextStyle(
                                      fontSize: 28,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins',
                                      color: Colors.white)),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    shape: BoxShape.circle),
                                child: const Icon(Icons.settings_rounded,
                                    color: Colors.white),
                              )
                            ],
                          ),
                          const SizedBox(height: 20),
                          Stack(
                            alignment: Alignment.bottomRight,
                            children: [
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.3),
                                    shape: BoxShape.circle),
                                child: const CircleAvatar(
                                    radius: 55,
                                    backgroundColor: Colors.white,
                                    child: Icon(Icons.person_rounded,
                                        size: 60, color: Color(0xFF4695F1))),
                              ),
                              Container(
                                padding: const EdgeInsets.all(8),
                                decoration: const BoxDecoration(
                                    color: Colors.amber,
                                    shape: BoxShape.circle),
                                child: const Icon(Icons.bolt_rounded,
                                    color: Colors.white, size: 20),
                              )
                            ],
                          ),
                          const SizedBox(height: 15),
                          Text(
                            userData['name']?.toString().toUpperCase() ??
                                user?.email?.split('@')[0].toUpperCase() ??
                                "GUEST USER",
                            style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                fontFamily: 'Poppins',
                                color: Colors.white),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            "${userData['gender'] ?? 'N/A'} • ${userData['age'] ?? '??'} yrs",
                            style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                                fontFamily: 'Poppins'),
                          ),
                          const SizedBox(height: 10),
                          Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(20)),
                            child: Text(level,
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Poppins')),
                          ),
                        ],
                      ),
                    ),

                    // Content Card
                    Expanded(
                      child: Container(
                        width: double.infinity,
                        decoration: const BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.only(
                                topLeft: Radius.circular(40),
                                topRight: Radius.circular(40))),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(30),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text("Your Progress",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins',
                                      color: Color(0xFF2D3142))),
                              const SizedBox(height: 20),
                              Row(
                                children: [
                                  _buildStatCard(
                                      "$completedCount",
                                      "Lessons",
                                      Colors.blue[50]!,
                                      const Color(0xFF4695F1)),
                                  const SizedBox(width: 15),
                                  _buildStatCard("0h", "Practice",
                                      Colors.orange[50]!, Colors.orange),
                                  const SizedBox(width: 15),
                                  _buildStatCard("$points", "EXP",
                                      Colors.purple[50]!, Colors.purple),
                                ],
                              ),
                              const SizedBox(height: 40),
                              const Text("Account Management",
                                  style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins',
                                      color: Color(0xFF2D3142))),
                              const SizedBox(height: 20),
                              _buildMenuTile(
                                  Icons.account_circle_outlined,
                                  "Personal Details",
                                  "Update your basic info",
                                  () => _showPersonalDetails(userData)),
                              _buildMenuTile(
                                  Icons.notifications_active_outlined,
                                  "Learning Reminders",
                                  "Set your study schedule",
                                  () {}),
                              _buildMenuTile(
                                  Icons.shield_moon_outlined,
                                  "Security",
                                  "Password and biometric",
                                  _showSecurity),
                              _buildMenuTile(
                                  Icons.help_outline_rounded,
                                  "Support Center",
                                  "FAQ and contact us",
                                  _showSupportCenter),
                              const SizedBox(height: 20),
                              Center(
                                child: TextButton.icon(
                                  onPressed: _signOut,
                                  icon: const Icon(Icons.logout_rounded,
                                      color: Colors.grey),
                                  label: const Text("Sign Out",
                                      style: TextStyle(
                                          color: Colors.grey,
                                          fontFamily: 'Poppins')),
                                ),
                              ),
                              const SizedBox(height: 80),
                            ],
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

  Widget _buildStatCard(
      String value, String label, Color bgColor, Color iconColor) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
            color: bgColor, borderRadius: BorderRadius.circular(20)),
        child: Column(
          children: [
            Text(value,
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: iconColor,
                    fontFamily: 'Poppins')),
            const SizedBox(height: 4),
            Text(label,
                style: TextStyle(
                    fontSize: 12,
                    color: iconColor.withOpacity(0.7),
                    fontFamily: 'Poppins')),
          ],
        ),
      ),
    );
  }

  Widget _buildMenuTile(
      IconData icon, String title, String subtitle, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 20),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: Colors.grey[100],
                  borderRadius: BorderRadius.circular(15)),
              child: Icon(icon, color: const Color(0xFF2D3142), size: 24),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                          color: Color(0xFF2D3142))),
                  Text(subtitle,
                      style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[500],
                          fontFamily: 'Poppins')),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 14, color: Colors.grey[300]),
          ],
        ),
      ),
    );
  }
}
