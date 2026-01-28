import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sign_learn_prototype/bottom_bar/bottom_bar.dart';
import 'package:sign_learn_prototype/services/database.dart';
import 'package:sign_learn_prototype/lesson_page.dart';

class Dashboard extends StatefulWidget {
  const Dashboard({super.key});

  @override
  _DashboardState createState() => _DashboardState();
}

class _DashboardState extends State<Dashboard> {
  final user = FirebaseAuth.instance.currentUser;
  int _selectedIndex = 0;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = "";

  void _onItemTapped(int index) {
    if (index == _selectedIndex) return;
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
    setState(() {
      _selectedIndex = index;
    });
    Navigator.pushReplacementNamed(context, routeName);
  }

  void _showPreviewBox(BuildContext context, String title, String lessonCount,
      String duration, double rating, String description) {
    showGeneralDialog(
      context: context,
      barrierDismissible: true,
      barrierLabel: '',
      transitionDuration: const Duration(milliseconds: 300),
      pageBuilder: (context, anim1, anim2) {
        return const SizedBox.shrink();
      },
      transitionBuilder: (context, anim1, anim2, child) {
        return Transform.scale(
          scale: anim1.value,
          child: Opacity(
            opacity: anim1.value,
            child: AlertDialog(
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20)),
              title: Text(title,
                  style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'Poppins')),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(description,
                      style: TextStyle(
                          fontSize: 14,
                          fontFamily: 'Poppins',
                          color: Colors.grey[700])),
                  const SizedBox(height: 20),
                  Text('Lessons: $lessonCount',
                      style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Poppins',
                          color: Colors.grey[700])),
                  const SizedBox(height: 10),
                  Text('Duration: $duration',
                      style: TextStyle(
                          fontSize: 16,
                          fontFamily: 'Poppins',
                          color: Colors.grey[700])),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.yellow, size: 16),
                      const SizedBox(width: 4),
                      Text(rating.toString(),
                          style: const TextStyle(
                              color: Colors.black, fontFamily: 'Poppins')),
                    ],
                  ),
                ],
              ),
              actions: [
                TextButton(
                  child: const Text('Proceed',
                      style: TextStyle(
                          color: Colors.blue,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins')),
                  onPressed: () {
                    Navigator.pop(context);
                    Navigator.push(
                        context,
                        MaterialPageRoute(
                            builder: (context) =>
                                LessonPage(lessonTitle: title)));
                  },
                ),
                TextButton(
                  child: const Text('Cancel',
                      style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins')),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0xFFA8D5FF), Color(0xFF4695F1)],
              ),
            ),
          ),
          if (user != null)
            StreamBuilder<DocumentSnapshot>(
              stream: DatabaseService().getUserData(user!.uid),
              builder: (context, userSnapshot) {
                Map<String, dynamic> userData = {};
                if (userSnapshot.hasData && userSnapshot.data!.exists) {
                  userData = userSnapshot.data!.data() as Map<String, dynamic>;
                }

                int points = userData['totalPoints'] ?? 0;
                double progressCount = (points % 500) / 500;
                int percent = (progressCount * 100).toInt();
                String displayName =
                    userData['name'] ?? user?.email?.split('@')[0] ?? 'Guest';

                return SafeArea(
                  bottom: false,
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  "Hi, $displayName",
                                  style: const TextStyle(
                                      fontSize: 26,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins',
                                      color: Colors.white),
                                ),
                                const Text(
                                  "Let's learn something new today!",
                                  style: TextStyle(
                                      fontSize: 14,
                                      fontFamily: 'Poppins',
                                      color: Colors.white70),
                                ),
                              ],
                            ),
                            Container(
                              padding: const EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle),
                              child: const Icon(
                                  Icons.notifications_none_rounded,
                                  color: Colors.white),
                            )
                          ],
                        ),

                        const SizedBox(height: 25),

                        // Search Bar
                        Container(
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [
                              BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4))
                            ],
                          ),
                          child: TextField(
                            controller: _searchController,
                            onChanged: (value) {
                              setState(() {
                                _searchQuery = value.toLowerCase();
                              });
                            },
                            decoration: InputDecoration(
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 20, vertical: 15),
                              border: InputBorder.none,
                              hintText: 'Search for lessons...',
                              hintStyle: TextStyle(
                                  color: Colors.grey[400],
                                  fontFamily: 'Poppins'),
                              suffixIcon:
                                  Icon(Icons.search, color: Colors.blue[400]),
                            ),
                          ),
                        ),

                        const SizedBox(height: 25),

                        // Progress Card
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 800),
                          builder: (context, value, child) {
                            return Opacity(
                                opacity: value,
                                child: Transform.translate(
                                    offset: Offset(0, 20 * (1 - value)),
                                    child: child));
                          },
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                                color: Colors.white.withOpacity(0.95),
                                borderRadius: BorderRadius.circular(20),
                                boxShadow: [
                                  BoxShadow(
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 15,
                                      offset: const Offset(0, 5))
                                ]),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text("Daily Progress",
                                          style: TextStyle(
                                              fontSize: 16,
                                              fontWeight: FontWeight.bold,
                                              fontFamily: 'Poppins',
                                              color: Colors.grey[800])),
                                      const SizedBox(height: 5),
                                      Text(
                                          points < 500
                                              ? "Level 1 Explorer"
                                              : "Advancing to next level!",
                                          style: TextStyle(
                                              fontSize: 12,
                                              fontFamily: 'Poppins',
                                              color: Colors.grey[500])),
                                      const SizedBox(height: 15),
                                      LinearProgressIndicator(
                                        value: progressCount,
                                        backgroundColor: Colors.blue[50],
                                        valueColor:
                                            const AlwaysStoppedAnimation<Color>(
                                                Color(0xFF4695F1)),
                                        minHeight: 8,
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 20),
                                Stack(
                                  alignment: Alignment.center,
                                  children: [
                                    SizedBox(
                                        width: 60,
                                        height: 60,
                                        child: CircularProgressIndicator(
                                            value: progressCount,
                                            strokeWidth: 6,
                                            backgroundColor: Colors.blue[50],
                                            valueColor:
                                                const AlwaysStoppedAnimation<
                                                    Color>(Color(0xFF4695F1)))),
                                    Text("$percent%",
                                        style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Colors.grey[800],
                                            fontSize: 14))
                                  ],
                                )
                              ],
                            ),
                          ),
                        ),

                        const SizedBox(height: 30),

                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text("Popular Lessons",
                                style: TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: 'Poppins',
                                    color: Colors.white)),
                            GestureDetector(
                              onTap: () =>
                                  Navigator.pushNamed(context, '/videolist'),
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 12, vertical: 6),
                                decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(20)),
                                child: const Text("View All",
                                    style: TextStyle(
                                        fontSize: 12,
                                        fontFamily: 'Poppins',
                                        color: Colors.white)),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 15),

                        StreamBuilder<List<Map<String, dynamic>>>(
                            stream: DatabaseService().getLessons(),
                            builder: (context, lessonSnapshot) {
                              if (lessonSnapshot.connectionState ==
                                  ConnectionState.waiting) {
                                return const Center(
                                    child: CircularProgressIndicator(
                                        color: Colors.white));
                              }
                              if (!lessonSnapshot.hasData ||
                                  lessonSnapshot.data!.isEmpty) {
                                return const Text("No lessons yet.",
                                    style: TextStyle(color: Colors.white70));
                              }

                              var lessons = lessonSnapshot.data!
                                  .where((l) => (l['title'] ?? '')
                                      .toString()
                                      .toLowerCase()
                                      .contains(_searchQuery))
                                  .toList();

                              if (lessons.isEmpty) {
                                return const Padding(
                                  padding: EdgeInsets.all(20.0),
                                  child: Text(
                                      "No results found for your search.",
                                      style: TextStyle(
                                          color: Colors.white70,
                                          fontFamily: 'Poppins')),
                                );
                              }

                              return SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                clipBehavior: Clip.none,
                                child: Row(
                                  children:
                                      lessons.asMap().entries.map((entry) {
                                    int idx = entry.key;
                                    var lesson = entry.value;
                                    return TweenAnimationBuilder<double>(
                                      tween: Tween(begin: 0, end: 1),
                                      duration: Duration(
                                          milliseconds: 400 + (idx * 100)),
                                      builder: (context, value, child) {
                                        return Opacity(
                                            opacity: value,
                                            child: Transform.translate(
                                                offset:
                                                    Offset(50 * (1 - value), 0),
                                                child: child));
                                      },
                                      child: GestureDetector(
                                        onTap: () => _showPreviewBox(
                                            context,
                                            lesson['title'] ?? '',
                                            lesson['lessonCount'] ?? '',
                                            lesson['duration'] ?? '',
                                            (lesson['rating'] ?? 0.0)
                                                .toDouble(),
                                            "Learn ${lesson['title']} with step-by-step guidance."),
                                        child: LessonCard(
                                            title: lesson['title'] ?? '',
                                            imageUrl: lesson['imageUrl'] ??
                                                'assets/images/apple.png',
                                            lessonCount:
                                                lesson['lessonCount'] ?? '',
                                            duration: lesson['duration'] ?? '',
                                            rating: (lesson['rating'] ?? 0.0)
                                                .toDouble()),
                                      ),
                                    );
                                  }).toList(),
                                ),
                              );
                            }),

                        const SizedBox(height: 35),

                        // Pro Tip Card with animation
                        TweenAnimationBuilder<double>(
                          tween: Tween(begin: 0, end: 1),
                          duration: const Duration(milliseconds: 1000),
                          builder: (context, value, child) {
                            return Opacity(
                                opacity: value,
                                child: Transform.scale(
                                    scale: 0.8 + (0.2 * value), child: child));
                          },
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(25),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                  colors: [
                                    Colors.white.withOpacity(0.9),
                                    Colors.white.withOpacity(0.8)
                                  ],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight),
                              borderRadius: BorderRadius.circular(25),
                              boxShadow: [
                                BoxShadow(
                                    color: Colors.black.withOpacity(0.05),
                                    blurRadius: 20,
                                    offset: const Offset(0, 10))
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Icon(Icons.lightbulb_outline_rounded,
                                        color: Colors.amber[700], size: 28),
                                    const SizedBox(width: 10),
                                    Text("Pro Tip",
                                        style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                            fontFamily: 'Poppins',
                                            color: Colors.grey[800])),
                                  ],
                                ),
                                const SizedBox(height: 15),
                                Text(
                                    "Consistent daily practice for just 10 minutes is 5x more effective than one long session per week!",
                                    style: TextStyle(
                                        fontSize: 15,
                                        fontFamily: 'Poppins',
                                        color: Colors.grey[700],
                                        height: 1.5)),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            )
          else
            const Center(child: CircularProgressIndicator(color: Colors.white)),
        ],
      ),
      bottomNavigationBar: BottomNavBar(
          selectedIndex: _selectedIndex, onItemTapped: _onItemTapped),
    );
  }
}

class LessonCard extends StatelessWidget {
  final String title;
  final String imageUrl;
  final String lessonCount;
  final String duration;
  final double rating;

  const LessonCard(
      {super.key,
      required this.title,
      required this.imageUrl,
      required this.lessonCount,
      required this.duration,
      required this.rating});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 200,
      margin: const EdgeInsets.only(right: 20, bottom: 10),
      decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(25),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 15,
                offset: const Offset(0, 8))
          ]),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 110,
            decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(25)),
                image: DecorationImage(
                    image: AssetImage(imageUrl), fit: BoxFit.cover)),
            child: Center(
                child: Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.3),
                        shape: BoxShape.circle),
                    child: const Icon(Icons.play_arrow_rounded,
                        color: Colors.white, size: 30))),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        fontFamily: 'Poppins',
                        color: Color(0xFF2D3142))),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Text(lessonCount,
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                            fontFamily: 'Poppins')),
                    const SizedBox(width: 8),
                    Icon(Icons.circle, size: 4, color: Colors.grey[300]),
                    const SizedBox(width: 8),
                    Text(duration,
                        style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[500],
                            fontFamily: 'Poppins')),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(Icons.star_rounded,
                        color: Colors.amber, size: 18),
                    const SizedBox(width: 4),
                    Text(rating.toString(),
                        style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                            fontSize: 13))
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
