import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:onnxruntime/onnxruntime.dart';
import 'package:flutter/services.dart';
import 'package:animate_do/animate_do.dart';
import 'package:sign_learn_prototype/bottom_bar/bottom_bar.dart';
import 'package:sign_learn_prototype/theme/app_theme.dart';

class SignDetectionPage extends StatefulWidget {
  final CameraDescription camera;

  const SignDetectionPage({super.key, required this.camera});

  @override
  _SignDetectionPageState createState() => _SignDetectionPageState();
}

class _SignDetectionPageState extends State<SignDetectionPage> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  int _selectedIndex = 2; // Default to this page (Quick Translate)

  late OrtSession _onnxSession;
  bool _isSessionInitialized = false;

  @override
  void initState() {
    super.initState();
    _controller = CameraController(widget.camera, ResolutionPreset.medium);
    _initializeControllerFuture = _controller.initialize();
    _initializeOnnxSession();
  }

  Future<void> _initializeOnnxSession() async {
    try {
      final sessionOptions = OrtSessionOptions();
      const modelPath = 'assets/ai/model/best.onnx';
      final rawAssetFile = await rootBundle.load(modelPath);
      final modelBytes = rawAssetFile.buffer.asUint8List();
      _onnxSession = OrtSession.fromBuffer(modelBytes, sessionOptions);
      setState(() => _isSessionInitialized = true);
    } catch (e) {
      debugPrint("Error initializing ONNX session: $e");
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> detectSign() async {
    if (!_controller.value.isInitialized || !_isSessionInitialized) return;
    try {
      await _controller
          .takePicture(); // Take picture without storing in unused variable
      // Inference logic here
    } catch (e) {
      debugPrint("Error during inference: $e");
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
      setState(() => _selectedIndex = index);
      Navigator.pushReplacementNamed(context, routeName);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      body: Container(
        decoration: const BoxDecoration(gradient: AppColors.backgroundGradient),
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
                          const Text("Sign Detector",
                              style: TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.white)),
                          Row(
                            children: [
                              Container(
                                width: 8,
                                height: 8,
                                decoration: BoxDecoration(
                                    color: _isSessionInitialized
                                        ? Colors.greenAccent
                                        : Colors.orangeAccent,
                                    shape: BoxShape.circle,
                                    boxShadow: [
                                      BoxShadow(
                                          color: (_isSessionInitialized
                                                  ? Colors.greenAccent
                                                  : Colors.orangeAccent)
                                              .withOpacity(0.5),
                                          blurRadius: 10)
                                    ]),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                  _isSessionInitialized
                                      ? "AI Active"
                                      : "Initializing...",
                                  style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.white.withOpacity(0.6))),
                            ],
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration:
                            AppColors.glassDecoration(opacity: 0.1, blur: 5),
                        child: const Icon(Icons.history_rounded,
                            color: Colors.white),
                      )
                    ],
                  ),
                ),
              ),

              // Camera View
              Expanded(
                child: ZoomIn(
                  duration: const Duration(milliseconds: 600),
                  child: Container(
                    margin: const EdgeInsets.symmetric(horizontal: 25),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(40),
                      boxShadow: AppColors.premiumShadow,
                    ),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(40),
                      child: FutureBuilder<void>(
                        future: _initializeControllerFuture,
                        builder: (context, snapshot) {
                          if (snapshot.connectionState ==
                              ConnectionState.done) {
                            return Stack(
                              fit: StackFit.expand,
                              children: [
                                CameraPreview(_controller),
                                _buildCornerGuide(top: 100, left: 50, angle: 0),
                                _buildCornerGuide(
                                    top: 100, right: 50, angle: 90),
                                _buildCornerGuide(
                                    bottom: 150, left: 50, angle: 270),
                                _buildCornerGuide(
                                    bottom: 150, right: 50, angle: 180),

                                // Scanning line
                                Center(
                                  child: FadeIn(
                                    duration: const Duration(seconds: 2),
                                    child: Container(
                                      width: 280,
                                      height: 280,
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                            color:
                                                Colors.white.withOpacity(0.2),
                                            width: 1.5),
                                        borderRadius: BorderRadius.circular(35),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            );
                          } else {
                            return const Center(
                                child: CircularProgressIndicator(
                                    color: AppColors.primary));
                          }
                        },
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 30),

              // Control Tray
              FadeInUp(
                delay: const Duration(milliseconds: 500),
                child: Container(
                  margin: const EdgeInsets.fromLTRB(25, 0, 25, 120),
                  padding: const EdgeInsets.all(25),
                  decoration:
                      AppColors.glassDecoration(opacity: 0.15, blur: 20),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                            color: AppColors.primary.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(15)),
                        child: const Icon(Icons.translate_rounded,
                            color: AppColors.primary, size: 28),
                      ),
                      const SizedBox(width: 20),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text("Ready to Detect",
                                style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary)),
                            Text("Steady your hand",
                                style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white)),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: detectSign,
                        child: Container(
                          height: 60,
                          width: 60,
                          decoration: BoxDecoration(
                              gradient: AppColors.primaryGradient,
                              shape: BoxShape.circle,
                              boxShadow:
                                  AppColors.glowShadow(AppColors.primary)),
                          child: const Icon(Icons.camera_rounded,
                              color: Colors.white, size: 30),
                        ),
                      )
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavBar(
          selectedIndex: _selectedIndex, onItemTapped: _onItemTapped),
    );
  }

  Widget _buildCornerGuide(
      {double? top,
      double? bottom,
      double? left,
      double? right,
      required double angle}) {
    return Positioned(
      top: top,
      bottom: bottom,
      left: left,
      right: right,
      child: Transform.rotate(
        angle: angle * 3.14159 / 180,
        child: Container(
          width: 40,
          height: 40,
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: Colors.white70, width: 4),
              left: BorderSide(color: Colors.white70, width: 4),
            ),
          ),
        ),
      ),
    );
  }
}
