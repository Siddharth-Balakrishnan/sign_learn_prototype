import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sign_learn_prototype/VideoDataModel.dart';
import 'package:sign_learn_prototype/YTVideoPlayerPage.dart';
import 'package:sign_learn_prototype/bottom_bar/bottom_bar.dart';

class VideoList extends StatefulWidget {
  const VideoList({super.key});

  @override
  State<VideoList> createState() => _VideoListState();
}

class _VideoListState extends State<VideoList> {
  int _selectedIndex = 1; // Learn tab index

  Future<List<VideoDataModel>> readJsonData() async {
    try {
      final jsonData =
          await rootBundle.loadString('assets/jsonFile/videolist.json');
      final videoList = json.decode(jsonData) as List<dynamic>;
      return videoList.map((e) => VideoDataModel.fromJson(e)).toList();
    } catch (e) {
      return [];
    }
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
          gradient: LinearGradient(
            colors: [
              Color(0xFFA8D5FF),
              Color(0xFF4695F1),
            ],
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
                            color: Colors.white,
                          ),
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
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child:
                          const Icon(Icons.sort_rounded, color: Colors.white),
                    )
                  ],
                ),
              ),

              // List
              Expanded(
                child: FutureBuilder<List<VideoDataModel>>(
                  future: readJsonData(),
                  builder: (context, data) {
                    if (data.connectionState == ConnectionState.waiting) {
                      return const Center(
                          child:
                              CircularProgressIndicator(color: Colors.white));
                    } else if (data.hasData && data.data!.isNotEmpty) {
                      var items = data.data!;
                      return ListView.builder(
                        padding: const EdgeInsets.only(
                            top: 10, left: 20, right: 20, bottom: 120),
                        itemCount: items.length,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              String videoUrl = items[index].videoUrl ?? '';
                              if (videoUrl.isNotEmpty) {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                      builder: (builder) => YTVideoPlayerPage(
                                            ytUrl: videoUrl,
                                            title: items[index].title ??
                                                "Video Lesson ${index + 1}",
                                          )),
                                );
                              } else {
                                ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                        content: Text('Invalid video URL')));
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
                                      color: Colors.black.withOpacity(0.05),
                                      blurRadius: 10,
                                      offset: const Offset(0, 4),
                                    )
                                  ]),
                              child: Row(
                                children: [
                                  // Icon Box
                                  Container(
                                    width: 50,
                                    height: 50,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE3F2FD),
                                      borderRadius: BorderRadius.circular(15),
                                    ),
                                    child: const Icon(
                                        Icons.play_circle_fill_rounded,
                                        color: Color(0xFF4695F1),
                                        size: 28),
                                  ),
                                  const SizedBox(width: 15),

                                  // Text Info
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          items[index].title ?? 'No Title',
                                          style: const TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.black87,
                                            fontFamily: 'Poppins',
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          "Video Lesson ${index + 1}",
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey[500],
                                            fontFamily: 'Poppins',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                  // Arrow
                                  Icon(Icons.arrow_forward_ios_rounded,
                                      color: Colors.grey[300], size: 16),
                                ],
                              ),
                            ),
                          );
                        },
                      );
                    } else {
                      return const Center(
                          child: Text("No videos found",
                              style: TextStyle(color: Colors.white)));
                    }
                  },
                ),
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
