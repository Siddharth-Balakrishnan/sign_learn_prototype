import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:animate_do/animate_do.dart';
import 'package:sign_learn_prototype/services/database.dart';
import 'package:sign_learn_prototype/theme/app_theme.dart';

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
          autoPlay: true, mute: false, enableCaption: true),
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
        SnackBar(
            content: const Text("Video Completed! +20 XP"),
            backgroundColor: Colors.greenAccent.withOpacity(0.8),
            behavior: SnackBarBehavior.floating),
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
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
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
                        decoration:
                            AppColors.glassDecoration(opacity: 0.1, blur: 5),
                        child: const Icon(Icons.arrow_back_ios_new_rounded,
                            color: Colors.white, size: 20),
                      ),
                    ),
                    const SizedBox(width: 20),
                    const Text("Now Playing",
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 20,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              FadeInDown(
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 20),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(25),
                      boxShadow: AppColors.premiumShadow,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(25),
                      child: YoutubePlayer(
                        controller: _ytController,
                        showVideoProgressIndicator: true,
                        progressIndicatorColor: AppColors.primary,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 30),
              Expanded(
                child: FadeInUp(
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(35),
                    decoration: const BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(50),
                          topRight: Radius.circular(50)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(widget.title,
                            style: const TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.white)),
                        const SizedBox(height: 15),
                        Row(
                          children: [
                            _buildBadge("ISL Academy", AppColors.primary),
                            const SizedBox(width: 10),
                            _buildBadge("Level 1", AppColors.secondary),
                          ],
                        ),
                        const SizedBox(height: 25),
                        Text(
                          "Master the nuances of Indian Sign Language with this detailed walkthrough. Follow the instructor's hand placements and facial expressions closely.",
                          style: TextStyle(
                              fontSize: 15,
                              color: Colors.white.withOpacity(0.5),
                              height: 1.6),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: _markAsWatched,
                          child: BounceInUp(
                            child: Container(
                              height: 65,
                              width: double.infinity,
                              decoration: BoxDecoration(
                                gradient: _isWatched
                                    ? null
                                    : AppColors.primaryGradient,
                                color: _isWatched
                                    ? Colors.greenAccent.withOpacity(0.1)
                                    : null,
                                borderRadius: BorderRadius.circular(25),
                                border: _isWatched
                                    ? Border.all(
                                        color:
                                            Colors.greenAccent.withOpacity(0.3))
                                    : null,
                                boxShadow: _isWatched
                                    ? null
                                    : AppColors.glowShadow(AppColors.primary),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                      _isWatched
                                          ? Icons.check_circle_rounded
                                          : Icons.star_rounded,
                                      color: _isWatched
                                          ? Colors.greenAccent
                                          : Colors.white),
                                  const SizedBox(width: 12),
                                  Text(
                                    _isWatched ? "Completed" : "Collect 20 XP",
                                    style: TextStyle(
                                        color: _isWatched
                                            ? Colors.greenAccent
                                            : Colors.white,
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold),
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
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(15)),
      child: Text(text,
          style: TextStyle(
              color: color, fontSize: 13, fontWeight: FontWeight.bold)),
    );
  }
}
