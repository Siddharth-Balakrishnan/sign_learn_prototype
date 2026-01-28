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
              Color(0xFFA8D5FF), // Top color
              Color(0xFF4695F1), // Bottom color
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: FutureBuilder<List<VideoDataModel>>(
          future: readJsonData(),
          builder: (context, data) {
            if (data.hasError) {
              return Center(
                child: Text('Error: ${data.error}'),
              );
            } else if (data.connectionState == ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            } else if (data.hasData && data.data!.isNotEmpty) {
              var items = data.data!;
              return ListView.builder(
                padding: const EdgeInsets.only(
                    bottom: 100), // Add padding for navbar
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
                              ytUrl: videoUrl, // Pass the video URL safely
                            ),
                          ),
                        );
                      } else {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Invalid video URL')),
                        );
                      }
                    },
                    child: Card(
                      elevation: 8,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                      shadowColor: Colors.black.withOpacity(0.3),
                      child: Container(
                        decoration: BoxDecoration(
                          color: const Color(0xFF395371),
                          // Using the color from the image
                          borderRadius: BorderRadius.circular(15),
                        ),
                        padding: const EdgeInsets.all(15),
                        child: Center(
                          // Added to center the text
                          child: Text(
                            items[index].title ?? 'No Title',
                            style: const TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ),
                  );
                },
              );
            } else {
              return const Center(
                child: Text('No data available.'),
              );
            }
          },
        ),
      ),
      bottomNavigationBar: BottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}
