import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sign_learn_prototype/bottom_bar/bottom_bar.dart';
import 'package:sign_learn_prototype/pages/lessons/all_lessons_page.dart';
import 'package:sign_learn_prototype/services/database.dart';
import 'package:sign_learn_prototype/theme/app_theme.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:sign_learn_prototype/lesson_page.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  _DashboardState createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  int _selectedIndex = 0;
  final user = FirebaseAuth.instance.currentUser;

  @override
  void initState() {
    super.initState();
    if (user != null) {
      DatabaseService().updateStreak(user!.uid);
      // Optional: Initialize first_sign achievement for demo if not present
      _initializeDemoAchievements();
    }
  }

  Future<void> _initializeDemoAchievements() async {
    if (user == null) return;
    // For demo purposes, we can unlock the "First Sign" and "Fast Learner" automatically
    await DatabaseService().addAchievement(user!.uid, 'first_sign');
    await DatabaseService().addAchievement(user!.uid, 'quick_learner');

    // Also initialize some learning path progress if it's empty
    await DatabaseService()
        .updateLearningPath(user!.uid, 'basics', 'Completed');
    await DatabaseService()
        .updateLearningPath(user!.uid, 'greetings', 'In Progress');
  }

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          bottom: false,
          child: StreamBuilder<DocumentSnapshot>(
            stream: user != null
                ? FirebaseFirestore.instance
                    .collection('users')
                    .doc(user!.uid)
                    .snapshots()
                : null,
            builder: (context, snapshot) {
              String userName = "Explorer";
              int points = 0;
              if (snapshot.hasData && snapshot.data!.exists) {
                userName = snapshot.data!.get('name') ?? "Explorer";
                points = snapshot.data!.get('totalPoints') ?? 0;
              }

              return AnimationLimiter(
                child: ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 25),
                  children: AnimationConfiguration.toStaggeredList(
                    duration: const Duration(milliseconds: 600),
                    childAnimationBuilder: (widget) => SlideAnimation(
                      verticalOffset: 50.0,
                      child: FadeInAnimation(child: widget),
                    ),
                    children: [
                      const SizedBox(height: 30),
                      _buildHeader(userName),
                      const SizedBox(height: 30),
                      _buildHeroStats(
                        points: points,
                        streak: snapshot.data?.get('streak') ?? 0,
                        unlockedAchievements:
                            snapshot.data?.get('achievements') ?? [],
                      ),
                      const SizedBox(height: 35),
                      _buildSignOfTheDay(),
                      const SizedBox(height: 35),
                      _buildSectionTitle("Learning Path", showViewAll: false),
                      const SizedBox(height: 20),
                      _buildLearningRoadmap(
                          snapshot.data?.get('learningPath') ?? {}),
                      const SizedBox(height: 35),
                      _buildSectionTitle("Popular Lessons"),
                      const SizedBox(height: 20),
                      StreamBuilder<List<Map<String, dynamic>>>(
                        stream: DatabaseService().getLessons(),
                        builder: (context, lessonSnapshot) {
                          if (lessonSnapshot.connectionState ==
                              ConnectionState.waiting) {
                            return const SizedBox(
                                height: 200,
                                child: Center(
                                    child: CircularProgressIndicator(
                                        color: AppColors.primary)));
                          }
                          final lessonsData = lessonSnapshot.data ?? [];
                          return _buildHorizontalLessonsList(lessonsData);
                        },
                      ),
                      const SizedBox(height: 35),
                      _buildProTip(),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }

  Widget _buildHeader(String name) {
    return FadeInDown(
      duration: const Duration(milliseconds: 500),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Hello, $name 👋",
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  fontFamily: 'Poppins',
                ),
              ),
              const SizedBox(height: 4),
              Text(
                "Ready to learn today?",
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.white.withOpacity(0.6),
                  fontFamily: 'Poppins',
                ),
              ),
            ],
          ),
          GestureDetector(
            onTap: () => _showSearchPopup(),
            child: Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: Colors.white.withOpacity(0.05),
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white.withOpacity(0.1)),
              ),
              child: const Icon(Icons.search_rounded,
                  color: Colors.white, size: 26),
            ),
          ),
        ],
      ),
    );
  }

  void _showSearchPopup() {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: "Search",
      pageBuilder: (context, anim1, anim2) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: FadeInDown(
          child: AlertDialog(
            backgroundColor: AppColors.surface,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            contentPadding: const EdgeInsets.all(20),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 15),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.05),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: TextField(
                    autofocus: true,
                    style: const TextStyle(color: Colors.white),
                    onSubmitted: (val) {
                      if (val.trim().isNotEmpty) {
                        Navigator.pop(context);
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) =>
                                  AllLessonsPage(initialSearch: val)),
                        );
                      }
                    },
                    decoration: InputDecoration(
                      hintText: "Search signs...",
                      hintStyle:
                          TextStyle(color: Colors.white.withOpacity(0.3)),
                      border: InputBorder.none,
                      icon: const Icon(Icons.search_rounded,
                          color: AppColors.primary),
                      suffixIcon: GestureDetector(
                        onTap: () {
                          Navigator.pop(context);
                          Navigator.pushNamed(context, '/allLessons');
                        },
                        child: const Icon(Icons.tune_rounded,
                            color: AppColors.primary),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeroStats({
    required int points,
    required int streak,
    required List unlockedAchievements,
  }) {
    return FadeInDown(
      duration: const Duration(milliseconds: 800),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Left: Progress Bubble
          Expanded(
            flex: 4,
            child: _buildProgressBubble(points, streak),
          ),
          const SizedBox(width: 15),
          // Right: Achievement Stack
          Expanded(
            flex: 6,
            child: AchievementStack(unlockedAchievements: unlockedAchievements),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressBubble(int points, int streak) {
    double progress = (points % 500) / 500;
    return Container(
      height: 160,
      padding: const EdgeInsets.all(20),
      decoration: AppColors.glassDecoration(opacity: 0.08, blur: 20).copyWith(
        border: Border.all(color: AppColors.primary.withOpacity(0.15)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                height: 70,
                width: 70,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 6,
                  backgroundColor: Colors.white.withOpacity(0.05),
                  valueColor:
                      const AlwaysStoppedAnimation<Color>(AppColors.primary),
                ),
              ),
              Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.bolt_rounded, color: Colors.amber, size: 16),
                  Text(
                    "${(progress * 100).toInt()}%",
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 15),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.local_fire_department_rounded,
                  color: Colors.orange, size: 16),
              const SizedBox(width: 4),
              Text(
                "$streak Days",
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title, {bool showViewAll = true}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontFamily: 'Poppins',
          ),
        ),
        if (showViewAll)
          TextButton(
            onPressed: () => Navigator.pushNamed(context, '/allLessons'),
            child: const Text(
              "View All",
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildHorizontalLessonsList(List<Map<String, dynamic>> lessonsData) {
    return SizedBox(
      height: 200,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        itemCount: lessonsData.length,
        itemBuilder: (context, index) {
          final lesson = lessonsData[index];
          return FadeInRight(
            delay: Duration(milliseconds: index * 100),
            child: Container(
              width: 160,
              margin: const EdgeInsets.only(right: 20),
              child: LessonCard(
                title: lesson['title'] ?? 'Lesson',
                subTitle: "${lesson['duration'] ?? '0m'}",
                rating: lesson['rating']?.toDouble() ?? 0.0,
                icon: Icons.play_lesson_rounded,
                onTap: () => _showPreviewBox(lesson),
                isHorizontal: true,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildSignOfTheDay() {
    return FadeInRight(
      duration: const Duration(milliseconds: 600),
      delay: const Duration(milliseconds: 600),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: AppColors.glassDecoration(opacity: 0.1, blur: 20).copyWith(
          gradient: LinearGradient(
            colors: [
              AppColors.secondary.withOpacity(0.2),
              AppColors.secondary.withOpacity(0.0),
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
          border: Border.all(color: AppColors.secondary.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              height: 100,
              width: 100,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                image: const DecorationImage(
                  image: AssetImage('assets/images/sign_of_the_day.png'),
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      color: AppColors.secondary.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      "SIGN OF THE DAY",
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: AppColors.secondary,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    "Hello / I Love You",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "The most essential sign to start any conversation!",
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.white.withOpacity(0.5),
                    ),
                  ),
                  const SizedBox(height: 15),
                  ElevatedButton(
                    onPressed: () =>
                        Navigator.pushNamed(context, '/quicktranslate'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.secondary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                          horizontal: 20, vertical: 10),
                      minimumSize: const Size(0, 0),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text("Try it Now",
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.bold)),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLearningRoadmap(Map learningPath) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 30),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: RoadmapPainter(
                lineColor: AppColors.primary.withOpacity(0.3),
                nodeCount: 4,
              ),
            ),
          ),
          Column(
            children: [
              _buildStaggeredNode(
                title: "Basics",
                subtitle: "Alphabets & Numbers",
                status: learningPath['basics'] ?? "Completed",
                icon: Icons.abc_rounded,
                color: Colors.greenAccent,
                alignment: Alignment.centerLeft,
                delay: 0,
              ),
              const SizedBox(height: 60),
              _buildStaggeredNode(
                title: "Greetings",
                subtitle: "Common social signs",
                status: learningPath['greetings'] ?? "In Progress",
                icon: Icons.waving_hand_rounded,
                color: AppColors.primary,
                alignment: Alignment.centerRight,
                delay: 200,
              ),
              const SizedBox(height: 60),
              _buildStaggeredNode(
                title: "Emotions",
                subtitle: "Expressing feelings",
                status: learningPath['emotions'] ?? "Locked",
                icon: Icons.sentiment_satisfied_alt_rounded,
                color: AppColors.violet,
                alignment: Alignment.centerLeft,
                delay: 400,
              ),
              const SizedBox(height: 60),
              _buildStaggeredNode(
                title: "Emergency",
                subtitle: "Vital communication",
                status: learningPath['emergency'] ?? "Locked",
                icon: Icons.emergency_rounded,
                color: AppColors.accent,
                alignment: Alignment.centerRight,
                delay: 600,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildStaggeredNode({
    required String title,
    required String subtitle,
    required String status,
    required IconData icon,
    required Color color,
    required Alignment alignment,
    required int delay,
  }) {
    bool isLocked = status == "Locked";
    bool isLeft = alignment == Alignment.centerLeft;

    return FadeInUp(
      delay: Duration(milliseconds: delay),
      child: Align(
        alignment: alignment,
        child: FractionallySizedBox(
          widthFactor: 0.85,
          child: Row(
            mainAxisAlignment:
                isLeft ? MainAxisAlignment.start : MainAxisAlignment.end,
            children: [
              if (!isLeft) ...[
                _buildNodeInfo(title, subtitle, status, isLeft, isLocked),
                const SizedBox(width: 20),
              ],
              _buildNodeCircle(icon, color, isLocked),
              if (isLeft) ...[
                const SizedBox(width: 20),
                _buildNodeInfo(title, subtitle, status, isLeft, isLocked),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNodeCircle(IconData icon, Color color, bool isLocked) {
    return Container(
      width: 70,
      height: 70,
      decoration: BoxDecoration(
        color:
            isLocked ? Colors.white.withOpacity(0.05) : color.withOpacity(0.15),
        shape: BoxShape.circle,
        border: Border.all(
          color: isLocked ? Colors.white.withOpacity(0.1) : color,
          width: 3,
        ),
        boxShadow: isLocked ? [] : AppColors.glowShadow(color),
      ),
      child: Icon(
        isLocked ? Icons.lock_rounded : icon,
        color: isLocked ? Colors.white.withOpacity(0.3) : color,
        size: 32,
      ),
    );
  }

  Widget _buildNodeInfo(String title, String subtitle, String status,
      bool isLeft, bool isLocked) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: AppColors.glassDecoration(opacity: 0.05, blur: 15).copyWith(
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: Column(
          crossAxisAlignment:
              isLeft ? CrossAxisAlignment.start : CrossAxisAlignment.end,
          children: [
            Text(
              title,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: isLocked ? Colors.white.withOpacity(0.3) : Colors.white,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              subtitle,
              textAlign: isLeft ? TextAlign.left : TextAlign.right,
              style: TextStyle(
                fontSize: 12,
                color: Colors.white.withOpacity(isLocked ? 0.2 : 0.5),
              ),
            ),
            if (status == "In Progress") ...[
              const SizedBox(height: 8),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  "CURRENT",
                  style: TextStyle(
                      fontSize: 8,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildProTip() {
    return BounceInUp(
      duration: const Duration(milliseconds: 600),
      delay: const Duration(milliseconds: 800),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: AppColors.glassDecoration(opacity: 0.05, blur: 10),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.amber.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.lightbulb_outline_rounded,
                  color: Colors.amber, size: 24),
            ),
            const SizedBox(width: 15),
            const Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Pro Tip",
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    "Practice 10 mins daily to master sign language faster!",
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showPreviewBox(Map<String, dynamic> lesson) {
    showDialog(
      context: context,
      builder: (context) => BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: ElasticIn(
          child: AlertDialog(
            backgroundColor: AppColors.surface,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
            title: Text(lesson['title'] ?? 'Lesson',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.white)),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(lesson['description'] ?? 'No description available',
                    style: const TextStyle(color: AppColors.textSecondary)),
                const SizedBox(height: 20),
                Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        color: Colors.amber, size: 20),
                    const SizedBox(width: 5),
                    Text("${lesson['rating']} Rating",
                        style: const TextStyle(color: Colors.white70)),
                  ],
                ),
              ],
            ),
            actions: [
              TextButton(
                child: const Text("Cancel",
                    style: TextStyle(color: AppColors.textSecondary)),
                onPressed: () => Navigator.pop(context),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(15)),
                ),
                child: const Text("Start Lesson"),
                onPressed: () {
                  Navigator.pop(context);
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          LessonPage(lessonTitle: lesson['title']),
                    ),
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class LessonCard extends StatelessWidget {
  final String title;
  final String subTitle;
  final double rating;
  final IconData icon;
  final VoidCallback onTap;
  final bool isHorizontal;

  const LessonCard({
    super.key,
    required this.title,
    required this.subTitle,
    required this.rating,
    required this.icon,
    required this.onTap,
    this.isHorizontal = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        margin: EdgeInsets.only(bottom: isHorizontal ? 0 : 20),
        padding: const EdgeInsets.all(15),
        decoration: AppColors.cardDecoration().copyWith(
          color:
              isHorizontal ? Colors.white.withOpacity(0.03) : AppColors.surface,
          border: Border.all(color: Colors.white.withOpacity(0.05)),
        ),
        child: isHorizontal
            ? Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    height: 80,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(icon, color: AppColors.primary, size: 35),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const Spacer(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        subTitle,
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.white.withOpacity(0.5),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(Icons.star_rounded,
                              color: Colors.amber, size: 14),
                          Text(
                            rating.toString(),
                            style: const TextStyle(
                                fontSize: 10, color: Colors.white),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              )
            : Row(
                children: [
                  Container(
                    height: 50,
                    width: 50,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Icon(icon, color: AppColors.primary, size: 24),
                  ),
                  const SizedBox(width: 15),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subTitle,
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.5),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    children: [
                      const Icon(Icons.star_rounded,
                          color: Colors.amber, size: 18),
                      Text(
                        rating.toString(),
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
      ),
    );
  }
}

class RoadmapPainter extends CustomPainter {
  final Color lineColor;
  final int nodeCount;

  RoadmapPainter({required this.lineColor, required this.nodeCount});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = lineColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final glowPaint = Paint()
      ..color = lineColor.withOpacity(0.15)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 12
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 8);

    double nodeSpacing = (size.height - 70) / (nodeCount - 1);
    double circleRadius = 35;
    double padding = 25;

    for (int i = 0; i < nodeCount - 1; i++) {
      bool isEven = i % 2 == 0;
      double startX =
          isEven ? padding + circleRadius : size.width - padding - circleRadius;
      double startY = (i * nodeSpacing) + circleRadius;

      double endX =
          isEven ? size.width - padding - circleRadius : padding + circleRadius;
      double endY = ((i + 1) * nodeSpacing) + circleRadius;

      final path = Path();
      path.moveTo(startX, startY);

      // Improved S-curve for better flow
      path.cubicTo(
        startX,
        startY + nodeSpacing * 0.6,
        endX,
        endY - nodeSpacing * 0.6,
        endX,
        endY,
      );

      canvas.drawPath(path, glowPaint);
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class AchievementStack extends StatefulWidget {
  final List unlockedAchievements;
  const AchievementStack({super.key, required this.unlockedAchievements});

  @override
  State<AchievementStack> createState() => _AchievementStackState();
}

class _AchievementStackState extends State<AchievementStack> {
  final List<Map<String, dynamic>> allAchievements = [
    {
      'id': 'first_sign',
      'icon': Icons.stars_rounded,
      'label': 'First Sign',
      'color': Colors.amber,
      'desc': 'You completed your first lesson!'
    },
    {
      'id': 'streak_3',
      'icon': Icons.bolt_rounded,
      'label': '3 Day Streak',
      'color': Colors.orange,
      'desc': '3 days of consistent practice!'
    },
    {
      'id': 'quick_learner',
      'icon': Icons.timer_rounded,
      'label': 'Fast Learner',
      'color': Colors.cyan,
      'desc': 'Completed 5 signs in a day!'
    },
    {
      'id': 'master_signer',
      'icon': Icons.emoji_events_rounded,
      'label': 'Master Signer',
      'color': Colors.purpleAccent,
      'desc': 'Finished the Basic course!'
    },
  ];

  late List<Map<String, dynamic>> stackedAchievements;

  @override
  void initState() {
    super.initState();
    stackedAchievements = List.from(allAchievements);
  }

  void _onSwipe() {
    setState(() {
      // Remove the top card (index 0) and move it to the back
      final top = stackedAchievements.removeAt(0);
      stackedAchievements.add(top);
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onPanEnd: (details) {
        if (details.velocity.pixelsPerSecond.dx.abs() > 500 ||
            details.velocity.pixelsPerSecond.dy.abs() > 500) {
          _onSwipe();
        }
      },
      child: SizedBox(
        height: 160,
        child: Stack(
          children: stackedAchievements
              .asMap()
              .entries
              .map((entry) {
                int index = entry.key;
                Map<String, dynamic> ach = entry.value;
                bool isUnlocked =
                    widget.unlockedAchievements.contains(ach['id']);

                // index 0 is the top card
                double revIndex = index.toDouble();
                double scale = 1.0 - (revIndex * 0.08);
                double topOffset = revIndex * 15;
                double slideOffset = revIndex * 10;

                // Only show top 3 for performance
                if (revIndex > 2) return const SizedBox.shrink();

                return AnimatedPositioned(
                  duration: const Duration(milliseconds: 300),
                  top: topOffset,
                  left: slideOffset,
                  right: slideOffset,
                  bottom: -topOffset,
                  child: AnimatedScale(
                    scale: scale,
                    duration: const Duration(milliseconds: 300),
                    child: Opacity(
                      opacity: 1.0 - (revIndex * 0.15),
                      child: Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                          color: AppColors.surface,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: (isUnlocked
                                    ? ach['color'] as Color
                                    : Colors.white)
                                .withOpacity(isUnlocked ? 0.6 : 0.3),
                            width: 1.5,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 300),
                              padding: EdgeInsets.all(revIndex == 0 ? 0 : 10),
                              child: Icon(
                                ach['icon'],
                                color: isUnlocked
                                    ? ach['color']
                                    : Colors.white.withOpacity(0.4),
                                size: revIndex == 0 ? 40 : 50,
                              ),
                            ),
                            if (revIndex == 0) ...[
                              const SizedBox(height: 10),
                              Text(
                                ach['label'],
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: isUnlocked
                                      ? Colors.white
                                      : Colors.white.withOpacity(0.5),
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                ach['desc'],
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.white
                                      .withOpacity(isUnlocked ? 1.0 : 0.6),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              })
              .toList()
              .reversed
              .toList(), // Reversed to put top card last in Stack
        ),
      ),
    );
  }
}
