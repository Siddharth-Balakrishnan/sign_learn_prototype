import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sign_learn_prototype/services/database.dart';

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
        const SnackBar(
          content: Text("Lesson Completed! +100 XP"),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFA8D5FF), Color(0xFF4695F1)],
          ),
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
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Colors.white, size: 20),
                      ),
                    ),
                    const SizedBox(width: 20),
                    Expanded(
                      child: Text(
                        widget.lessonTitle,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          fontFamily: 'Poppins',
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
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                      topLeft: Radius.circular(40),
                      topRight: Radius.circular(40),
                    ),
                  ),
                  child: _isLoading
                      ? const Center(
                          child: CircularProgressIndicator(
                              color: Color(0xFF4695F1)))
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
          Icon(Icons.auto_stories_rounded, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 20),
          Text(
            "Content Coming Soon!",
            style: TextStyle(
                fontSize: 18, color: Colors.grey[500], fontFamily: 'Poppins'),
          ),
          const SizedBox(height: 10),
          Text(
            "We are currently crafting this lesson for you.",
            style: TextStyle(
                fontSize: 14, color: Colors.grey[400], fontFamily: 'Poppins'),
          ),
        ],
      ),
    );
  }

  Widget _buildLessonContent() {
    List steps = _lessonData!['steps'] ?? [];
    return SingleChildScrollView(
      padding: const EdgeInsets.all(30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _lessonData!['description'] ??
                "Learn the fundamentals of sign language.",
            style: TextStyle(
              fontSize: 16,
              color: Colors.grey[700],
              height: 1.6,
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 30),
          const Text(
            "Curriculum",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2D3142),
              fontFamily: 'Poppins',
            ),
          ),
          const SizedBox(height: 20),
          ...steps.asMap().entries.map((entry) {
            int idx = entry.key;
            var step = entry.value;
            return _buildStepItem(idx + 1, step['title'], step['content']);
          }),
          const SizedBox(height: 40),

          // Complete Button
          GestureDetector(
            onTap: _markAsCompleted,
            child: Container(
              height: 60,
              width: double.infinity,
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _isCompleted
                      ? [Colors.green[400]!, Colors.green[600]!]
                      : [const Color(0xFF4695F1), const Color(0xFF3B82F6)],
                ),
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color:
                        (_isCompleted ? Colors.green : const Color(0xFF4695F1))
                            .withOpacity(0.3),
                    blurRadius: 15,
                    offset: const Offset(0, 8),
                  )
                ],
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
                    const SizedBox(width: 10),
                    Text(
                      _isCompleted ? "Lesson Completed" : "Mark as Completed",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildStepItem(int index, String title, String content) {
    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF4695F1).withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              "$index",
              style: const TextStyle(
                color: Color(0xFF4695F1),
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
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3142),
                    fontFamily: 'Poppins',
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  content,
                  style: TextStyle(
                    fontSize: 14,
                    color: Colors.grey[600],
                    height: 1.4,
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
