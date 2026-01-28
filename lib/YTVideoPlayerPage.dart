import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

class YTVideoPlayerPage extends StatefulWidget {
  final String ytUrl;

  YTVideoPlayerPage({super.key, required this.ytUrl});

  @override
  State<YTVideoPlayerPage> createState() => _YTVideoPlayerPageState();
}

class _YTVideoPlayerPageState extends State<YTVideoPlayerPage> {
  late YoutubePlayerController _ytController;
  late String videoID;

  @override
  void initState() {
    super.initState();
    String? id = YoutubePlayer.convertUrlToId(widget.ytUrl);
    if (id == null) {
      // Handle invalid URL - maybe just use empty safety or pop. 
      // Since we can't pop in initState easily without scheduler binding, we'll set a flag or dummy.
      videoID = ""; 
      // In production, you'd show an error.
    } else {
        videoID = id;
    }
    
    _ytController = YoutubePlayerController(
      initialVideoId: videoID,
      flags: const YoutubePlayerFlags(
        autoPlay: false,
        mute: true,
        showLiveFullscreenButton: false,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (videoID.isEmpty) {
        return Scaffold(
            appBar: AppBar(title: const Text("Error")),
            body: const Center(child: Text("Invalid Video URL")),
        );
    }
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
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(10.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    GestureDetector(
                      onTap: () {
                        Navigator.pop(context); // Navigate back to the previous page
                      },
                      child: Container(
                        decoration: BoxDecoration(
                          color: Color(0xFF395371), // Box color
                          borderRadius: BorderRadius.circular(8),
                        ),
                        padding: const EdgeInsets.all(8.0),
                        child: const Icon(
                          Icons.arrow_back, // White back arrow
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Center(
                  child: YoutubePlayer(
                    controller: _ytController,
                    showVideoProgressIndicator: true,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ytController.dispose();
    super.dispose();
  }
}
