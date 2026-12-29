import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:sign_learn_prototype/services/database.dart';
import 'package:sign_learn_prototype/theme/app_theme.dart';
import 'package:animate_do/animate_do.dart';
import 'package:flutter_staggered_animations/flutter_staggered_animations.dart';
import 'package:sign_learn_prototype/lesson_page.dart';

class AllLessonsPage extends StatefulWidget {
  final String? initialSearch;
  const AllLessonsPage({super.key, this.initialSearch});

  @override
  State<AllLessonsPage> createState() => _AllLessonsPageState();
}

class _AllLessonsPageState extends State<AllLessonsPage> {
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";
  String _selectedFilter = "All";
  final List<String> _filters = [
    "All",
    "Beginner",
    "Intermediate",
    "Advanced",
    "Favorites"
  ];

  @override
  void initState() {
    super.initState();
    if (widget.initialSearch != null) {
      _searchController.text = widget.initialSearch!;
      _searchQuery = widget.initialSearch!;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
        child: SafeArea(
          child: Column(
            children: [
              _buildAppBar(),
              _buildSearchBar(),
              _buildFilterChips(),
              Expanded(child: _buildLessonsGrid()),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: const Icon(Icons.arrow_back_ios_new_rounded,
                color: Colors.white),
            style: IconButton.styleFrom(backgroundColor: AppColors.surface),
          ),
          const SizedBox(width: 15),
          const Text(
            "All Lessons",
            style: TextStyle(
                fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 25, vertical: 10),
      child: FadeInDown(
        duration: const Duration(milliseconds: 400),
        child: Container(
          decoration:
              AppColors.glassDecoration(opacity: 0.1, blur: 10).copyWith(
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: TextField(
            controller: _searchController,
            onChanged: (val) =>
                setState(() => _searchQuery = val.toLowerCase()),
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              hintText: "Search for lessons...",
              prefixIcon:
                  const Icon(Icons.search_rounded, color: Colors.white54),
              border: InputBorder.none,
              contentPadding: const EdgeInsets.symmetric(vertical: 15),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterChips() {
    return SizedBox(
      height: 60,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 20),
        itemCount: _filters.length,
        itemBuilder: (context, index) {
          final filter = _filters[index];
          final isSelected = _selectedFilter == filter;
          return Padding(
            padding: const EdgeInsets.only(right: 10, top: 10, bottom: 10),
            child: ChoiceChip(
              label: Text(filter),
              selected: isSelected,
              onSelected: (selected) =>
                  setState(() => _selectedFilter = filter),
              selectedColor: AppColors.primary,
              backgroundColor: AppColors.surface,
              labelStyle: TextStyle(
                color: isSelected ? Colors.white : Colors.white60,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
              ),
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15)),
              side: BorderSide.none,
              showCheckmark: false,
            ),
          );
        },
      ),
    );
  }

  Widget _buildLessonsGrid() {
    return StreamBuilder<List<Map<String, dynamic>>>(
      stream: DatabaseService().getLessons(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
              child: CircularProgressIndicator(color: AppColors.primary));
        }

        var lessons = snapshot.data ?? [];

        // Apply Search Filtering
        if (_searchQuery.isNotEmpty) {
          lessons = lessons
              .where((l) => (l['title'] ?? '')
                  .toString()
                  .toLowerCase()
                  .contains(_searchQuery))
              .toList();
        }

        // Apply Category/Filter Logic (Mocking intermediate/advanced for now)
        if (_selectedFilter != "All") {
          // In a real app, you'd have a 'level' or 'category' field in Firestore
          // For now, we filter based on query or just show all if no logic exists
        }

        if (lessons.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off_rounded,
                    size: 80, color: Colors.white.withOpacity(0.2)),
                const SizedBox(height: 20),
                const Text("No lessons found",
                    style: TextStyle(color: Colors.white60, fontSize: 18)),
              ],
            ),
          );
        }

        return AnimationLimiter(
          child: ListView.builder(
            padding: const EdgeInsets.all(25),
            itemCount: lessons.length,
            itemBuilder: (context, index) {
              final lesson = lessons[index];
              return AnimationConfiguration.staggeredList(
                position: index,
                duration: const Duration(milliseconds: 500),
                child: SlideAnimation(
                  verticalOffset: 50.0,
                  child: FadeInAnimation(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: _buildLessonCard(lesson),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildLessonCard(Map<String, dynamic> lesson) {
    return GestureDetector(
      onTap: () => _showPreviewBox(lesson),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: AppColors.cardDecoration(),
        child: Row(
          children: [
            Container(
              height: 60,
              width: 60,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(Icons.play_lesson_rounded,
                  color: AppColors.primary, size: 28),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(lesson['title'] ?? 'Lesson',
                      style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.white)),
                  const SizedBox(height: 4),
                  Text(
                      "${lesson['lessonCount'] ?? '0 lessons'} • ${lesson['duration'] ?? '0m'}",
                      style: TextStyle(
                          fontSize: 12, color: Colors.white.withOpacity(0.5))),
                ],
              ),
            ),
            Column(
              children: [
                const Icon(Icons.star_rounded, color: Colors.amber, size: 20),
                Text(lesson['rating']?.toString() ?? "0.0",
                    style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Colors.white)),
              ],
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
                    Text("${lesson['rating'] ?? 0.0} Rating",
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
