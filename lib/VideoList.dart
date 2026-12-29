import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:animate_do/animate_do.dart';
import 'package:sign_learn_prototype/VideoDataModel.dart';
import 'package:sign_learn_prototype/YTVideoPlayerPage.dart';
import 'package:sign_learn_prototype/bottom_bar/bottom_bar.dart';
import 'package:sign_learn_prototype/services/database.dart';
import 'package:sign_learn_prototype/theme/app_theme.dart';

class VideoList extends StatefulWidget {
  const VideoList({super.key});

  @override
  State<VideoList> createState() => _VideoListState();
}

class _VideoListState extends State<VideoList> {
  int _selectedIndex = 1;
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
          child: Column(
            children: [
              // Header
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 25, vertical: 25),
                child: FadeInDown(
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            "Video Lessons",
                            style: TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                                color: Colors.white),
                          ),
                          Text(
                            "Visual learning made easy",
                            style: TextStyle(
                                fontSize: 14,
                                color: Colors.white.withOpacity(0.5)),
                          )
                        ],
                      ),
                      IconButton(
                          onPressed: () async {
                            await DatabaseService().uploadInitialData();
                            if (!mounted) return;
                            ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                    backgroundColor: AppColors.surface,
                                    content: Text('Synced with Cloud!')));
                          },
                          icon: Container(
                              padding: const EdgeInsets.all(8),
                              decoration: AppColors.glassDecoration(
                                  opacity: 0.1, blur: 5),
                              child: const Icon(Icons.sync_rounded,
                                  color: Colors.white)))
                    ],
                  ),
                ),
              ),

              // Progress status + list
              Expanded(
                child: StreamBuilder<DocumentSnapshot>(
                    stream: user != null
                        ? DatabaseService().getUserData(user!.uid)
                        : null,
                    builder: (context, userSnapshot) {
                      List watchedVideos = [];
                      if (userSnapshot.hasData && userSnapshot.data!.exists) {
                        watchedVideos = (userSnapshot.data!.data()
                                as Map<String, dynamic>)['watchedVideos'] ??
                            [];
                      }

                      return StreamBuilder<List<VideoDataModel>>(
                          stream: DatabaseService().getVideos(),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                ConnectionState.waiting) {
                              return const Center(
                                  child: CircularProgressIndicator(
                                      color: AppColors.primary));
                            }
                            if (!snapshot.hasData || snapshot.data!.isEmpty) {
                              return const Center(
                                  child: Text("No videos found. Tap Sync.",
                                      style: TextStyle(
                                          color: AppColors.textSecondary)));
                            }

                            var items = snapshot.data!;
                            return ListView.builder(
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 25)
                                      .copyWith(bottom: 120),
                              itemCount: items.length,
                              itemBuilder: (context, index) {
                                bool isWatched =
                                    watchedVideos.contains(items[index].id);
                                return FadeInUp(
                                  duration: const Duration(milliseconds: 500),
                                  delay: Duration(milliseconds: 100 * index),
                                  child: GestureDetector(
                                    onTap: () {
                                      if (items[index].videoUrl != null) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                              builder: (builder) =>
                                                  YTVideoPlayerPage(
                                                    ytUrl:
                                                        items[index].videoUrl!,
                                                    title: items[index].title ??
                                                        "Video Lesson ${index + 1}",
                                                    videoId: items[index].id,
                                                  )),
                                        );
                                      }
                                    },
                                    child: Container(
                                      margin: const EdgeInsets.only(bottom: 18),
                                      padding: const EdgeInsets.all(18),
                                      decoration: AppColors.glassDecoration(
                                          opacity: 0.1, blur: 10),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 55,
                                            height: 55,
                                            decoration: BoxDecoration(
                                              color: isWatched
                                                  ? Colors.green
                                                      .withOpacity(0.1)
                                                  : AppColors.primary
                                                      .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(18),
                                            ),
                                            child: Icon(
                                                isWatched
                                                    ? Icons.check_circle_rounded
                                                    : Icons
                                                        .play_circle_fill_rounded,
                                                color: isWatched
                                                    ? Colors.greenAccent
                                                    : AppColors.primary,
                                                size: 32),
                                          ),
                                          const SizedBox(width: 20),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  items[index].title ??
                                                      'No Title',
                                                  style: const TextStyle(
                                                      fontSize: 17,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                      color: Colors.white),
                                                ),
                                                const SizedBox(height: 5),
                                                Text(
                                                  isWatched
                                                      ? "Completed"
                                                      : "Tap to Play",
                                                  style: TextStyle(
                                                      fontSize: 13,
                                                      color: isWatched
                                                          ? Colors.greenAccent
                                                          : Colors.white54),
                                                ),
                                              ],
                                            ),
                                          ),
                                          const Icon(
                                              Icons.arrow_forward_ios_rounded,
                                              color: Colors.white24,
                                              size: 16),
                                        ],
                                      ),
                                    ),
                                  ),
                                );
                              },
                            );
                          });
                    }),
              )
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
          selectedIndex: _selectedIndex, onItemTapped: _onItemTapped),
    );
  }
}
