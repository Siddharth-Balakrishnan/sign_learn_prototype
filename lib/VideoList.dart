import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sign_learn_prototype/VideoDataModel.dart';
import 'package:sign_learn_prototype/YTVideoPlayerPage.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class VideoList extends StatelessWidget {
  const VideoList({super.key});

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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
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
    );
  }
}
