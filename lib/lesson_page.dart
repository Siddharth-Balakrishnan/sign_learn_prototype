import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sign_learn_prototype/services/database.dart';
import 'package:sign_learn_prototype/theme/app_theme.dart';
import 'package:animate_do/animate_do.dart';

class LessonPage extends StatefulWidget {
  final String lessonTitle;

  const LessonPage({super.key, required this.lessonTitle});

  @override
  State<LessonPage> createState() => _LessonPageState();
}

class _LessonPageState extends State<LessonPage> {
  final user = FirebaseAuth.instance.currentUser;
  bool _isCompleted = false;
  Map<String, dynamic>? _lessonData;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchLessonContent();
  }

  Future<void> _fetchLessonContent() async {
    final data = await DatabaseService().getLessonContent(widget.lessonTitle);
    if (user != null && data != null) {
      final completed =
          await DatabaseService().isLessonCompleted(user!.uid, data['id']);
      setState(() {
        _lessonData = data;
        _isCompleted = completed;
        _isLoading = false;
      });
    } else {
      setState(() => _isLoading = false);
    }
  }

  Future<void> _markAsCompleted() async {
    if (user != null && _lessonData != null && !_isCompleted) {
      await DatabaseService().completeLesson(user!.uid, _lessonData!['id']);
      setState(() => _isCompleted = true);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text("Lesson Completed! +100 XP"),
          backgroundColor: Colors.greenAccent[700],
          behavior: SnackBarBehavior.floating,
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: AppColors.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // --- Custom AppBar ---
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.05),
                          shape: BoxShape.circle,
                          border:
                              Border.all(color: Colors.white.withOpacity(0.1)),
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Colors.white, size: 20),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: FadeInLeft(
                        child: Text(
                          widget.lessonTitle,
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                            fontFamily: 'Poppins',
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // --- Main Content ---
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: const BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40),
                    ),
                  ),
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                              color: AppColors.primary))
                      : _lessonData == null
                          ? _buildEmptyState()
                          : _buildLessonContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.auto_stories_rounded,
              size: 80, color: Colors.white.withOpacity(0.1)),
          const SizedBox(height: 24),
          const Text(
            "Content Coming Soon!",
            style: TextStyle(
                fontSize: 20,
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins'),
          ),
          const SizedBox(height: 12),
          Text(
            "We are currently crafting this lesson for you.",
            textAlign: TextAlign.center,
            style: TextStyle(
                fontSize: 14,
                color: Colors.white.withOpacity(0.5),
                fontFamily: 'Poppins'),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonContent() {
    List modules = _lessonData!['steps'] ?? [];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FadeInUp(
            duration: const Duration(milliseconds: 600),
            child: Text(
              _lessonData!['description'] ??
                  "Learn the fundamentals of sign language.",
              style: TextStyle(
                fontSize: 16,
                color: Colors.white.withOpacity(0.7),
                height: 1.6,
                fontFamily: 'Poppins',
              ),
            ),
          ),
          const SizedBox(height: 40),
          FadeInUp(
            duration: const Duration(milliseconds: 600),
            delay: const Duration(milliseconds: 200),
            child: const Text(
              "Modules",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                fontFamily: 'Poppins',
              ),
            ),
          ),
          const SizedBox(height: 24),
          ...modules.asMap().entries.map((entry) {
            int idx = entry.key;
            var module = entry.value;
            return FadeInUp(
              duration: const Duration(milliseconds: 600),
              delay: Duration(milliseconds: 300 + (idx * 100)),
              child:
                  _buildModuleItem(idx + 1, module['title'], module['content']),
            );
          }),
          const SizedBox(height: 48),

          // Complete Button
          FadeInUp(
            duration: const Duration(milliseconds: 600),
            delay: Duration(milliseconds: 400 + (modules.length * 100)),
            child: GestureDetector(
              onTap: _markAsCompleted,
              child: Container(
                height: 65,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: _isCompleted
                      ? const LinearGradient(
                          colors: [Colors.green, Colors.teal])
                      : AppColors.primaryGradient,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: _isCompleted
                      ? [
                          BoxShadow(
                              color: Colors.green.withOpacity(0.3),
                              blurRadius: 15,
                              offset: const Offset(0, 8))
                        ]
                      : AppColors.glowShadow(AppColors.primary),
                ),
                child: Center(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                          _isCompleted
                              ? Icons.check_circle_rounded
                              : Icons.workspace_premium_rounded,
                          color: Colors.white),
                      const SizedBox(width: 12),
                      Text(
                        _isCompleted ? "Lesson Completed" : "Mark as Completed",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins',
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _buildModuleItem(int index, String title, String content) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.03),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white.withOpacity(0.05)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              index < 10 ? "0$index" : "$index",
              style: const TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontFamily: 'Poppins',
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.white.withOpacity(0.5),
                    height: 1.5,
                    fontFamily: 'Poppins',
                  ),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
