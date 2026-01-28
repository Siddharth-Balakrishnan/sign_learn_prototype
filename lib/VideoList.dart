import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:sign_learn_prototype/VideoDataModel.dart';
import 'package:sign_learn_prototype/YTVideoPlayerPage.dart';
import 'package:sign_learn_prototype/bottom_bar/bottom_bar.dart';
import 'package:sign_learn_prototype/services/database.dart';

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
          gradient: LinearGradient(
            colors: [Color(0xFFA8D5FF), Color(0xFF4695F1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Video Lessons",
                          style: TextStyle(
                              fontSize: 26,
                              fontWeight: FontWeight.bold,
                              fontFamily: 'Poppins',
                              color: Colors.white),
                        ),
                        Text(
                          "Pick a lesson to start",
                          style: TextStyle(
                              fontSize: 14,
                              color: Colors.white.withOpacity(0.8),
                              fontFamily: 'Poppins'),
                        )
                      ],
                    ),
                    IconButton(
                        onPressed: () async {
                          await DatabaseService().uploadInitialData();
                          if (!mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                  content: Text('Synced with Firestore!')));
                        },
                        icon:
                            const Icon(Icons.sync_rounded, color: Colors.white))
                  ],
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
                                      color: Colors.white));
                            }
                            if (!snapshot.hasData || snapshot.data!.isEmpty) {
                              return const Center(
                                  child: Text(
                                      "No videos found. Tap Sync to upload.",
                                      style: TextStyle(color: Colors.white)));
                            }

                            var items = snapshot.data!;
                            return ListView.builder(
                              padding: const EdgeInsets.only(
                                  top: 10, left: 20, right: 20, bottom: 120),
                              itemCount: items.length,
                              itemBuilder: (context, index) {
                                bool isWatched =
                                    watchedVideos.contains(items[index].id);
                                return GestureDetector(
                                  onTap: () {
                                    if (items[index].videoUrl != null) {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                            builder: (builder) =>
                                                YTVideoPlayerPage(
                                                  ytUrl: items[index].videoUrl!,
                                                  title: items[index].title ??
                                                      "Video Lesson ${index + 1}",
                                                  videoId: items[index].id,
                                                )),
                                      );
                                    }
                                  },
                                  child: Container(
                                    margin: const EdgeInsets.only(bottom: 15),
                                    padding: const EdgeInsets.all(15),
                                    decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(20),
                                        boxShadow: [
                                          BoxShadow(
                                              color: Colors.black
                                                  .withOpacity(0.05),
                                              blurRadius: 10,
                                              offset: const Offset(0, 4))
                                        ]),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 50,
                                          height: 50,
                                          decoration: BoxDecoration(
                                            color: isWatched
                                                ? Colors.green[50]
                                                : const Color(0xFFE3F2FD),
                                            borderRadius:
                                                BorderRadius.circular(15),
                                          ),
                                          child: Icon(
                                              isWatched
                                                  ? Icons.check_circle_rounded
                                                  : Icons
                                                      .play_circle_fill_rounded,
                                              color: isWatched
                                                  ? Colors.green
                                                  : const Color(0xFF4695F1),
                                              size: 28),
                                        ),
                                        const SizedBox(width: 15),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                items[index].title ??
                                                    'No Title',
                                                style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    color: Colors.black87,
                                                    fontFamily: 'Poppins'),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                isWatched
                                                    ? "Completed"
                                                    : "Lesson ${index + 1}",
                                                style: TextStyle(
                                                    fontSize: 12,
                                                    color: isWatched
                                                        ? Colors.green
                                                        : Colors.grey[500],
                                                    fontFamily: 'Poppins'),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Icon(Icons.arrow_forward_ios_rounded,
                                            color: Colors.grey[300], size: 16),
                                      ],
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
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}
