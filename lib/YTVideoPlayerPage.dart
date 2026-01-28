import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:sign_learn_prototype/services/database.dart';

class YTVideoPlayerPage extends StatefulWidget {
  final String ytUrl;
  final String title;
  final int? videoId;

  const YTVideoPlayerPage({
    super.key,
    required this.ytUrl,
    this.title = "Video Lesson",
    this.videoId,
  });

  @override
  State<YTVideoPlayerPage> createState() => _YTVideoPlayerPageState();
}

class _YTVideoPlayerPageState extends State<YTVideoPlayerPage> {
  late YoutubePlayerController _ytController;
  late String videoID;
  final user = FirebaseAuth.instance.currentUser;
  bool _isWatched = false;

  @override
  void initState() {
    super.initState();
    String? id = YoutubePlayer.convertUrlToId(widget.ytUrl);
    videoID = id ?? "";
    _ytController = YoutubePlayerController(
      initialVideoId: videoID,
      flags: const YoutubePlayerFlags(
          autoPlay: false, mute: false, enableCaption: true),
    );
    _checkWatchedStatus();
  }

  Future<void> _checkWatchedStatus() async {
    if (user != null && widget.videoId != null) {
      bool watched =
          await DatabaseService().isVideoWatched(user!.uid, widget.videoId!);
      setState(() => _isWatched = watched);
    }
  }

  Future<void> _markAsWatched() async {
    if (user != null && widget.videoId != null && !_isWatched) {
      await DatabaseService().completeVideo(user!.uid, widget.videoId!);
      setState(() => _isWatched = true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text("Video Completed! +20 XP"),
            backgroundColor: Colors.green),
      );
    }
  }

  @override
  void dispose() {
    _ytController.dispose();
    super.dispose();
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
            colors: [Color(0xFFA8D5FF), Color(0xFF4695F1)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
                child: Row(
                  children: [
                    GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            shape: BoxShape.circle),
                        child: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Colors.white, size: 20),
                      ),
                    ),
                    const SizedBox(width: 20),
                    const Text(
                      "Now Playing",
                      style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          fontFamily: 'Poppins'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Center(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                          color: Colors.black.withOpacity(0.2),
                          blurRadius: 20,
                          offset: const Offset(0, 10)),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: YoutubePlayer(
                      controller: _ytController,
                      showVideoProgressIndicator: true,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 25),
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 30, vertical: 30),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.only(
                        topLeft: Radius.circular(40),
                        topRight: Radius.circular(40)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF2D3142),
                            fontFamily: 'Poppins'),
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          _buildBadge("Indian Sign Language"),
                          const SizedBox(width: 10),
                          _buildBadge("Lesson"),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Watch this video carefully to practice your signs. Repeat the gestures along with the instructor.",
                        style: TextStyle(
                            fontSize: 15,
                            color: Colors.grey[600],
                            fontFamily: 'Poppins',
                            height: 1.5),
                      ),
                      const Spacer(),
                      GestureDetector(
                        onTap: _markAsWatched,
                        child: Container(
                          height: 60,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: _isWatched
                                  ? [Colors.green[400]!, Colors.green[600]!]
                                  : [
                                      const Color(0xFF4695F1),
                                      const Color(0xFF3B82F6)
                                    ],
                            ),
                            borderRadius: BorderRadius.circular(20),
                            boxShadow: [
                              BoxShadow(
                                color: (_isWatched
                                        ? Colors.green
                                        : const Color(0xFF4695F1))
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
                                    _isWatched
                                        ? Icons.check_circle_rounded
                                        : Icons.star_rounded,
                                    color: Colors.white),
                                const SizedBox(width: 10),
                                Text(
                                  _isWatched ? "Watched" : "Mark as Watched",
                                  style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                      fontFamily: 'Poppins'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
          color: const Color(0xFF4695F1).withOpacity(0.1),
          borderRadius: BorderRadius.circular(12)),
      child: Text(text,
          style: const TextStyle(
              color: Color(0xFF4695F1),
              fontSize: 12,
              fontWeight: FontWeight.bold,
              fontFamily: 'Poppins')),
    );
  }
}
