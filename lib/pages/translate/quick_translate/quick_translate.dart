import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:onnxruntime/onnxruntime.dart';
import 'dart:typed_data';
import 'package:flutter/services.dart';
import 'package:sign_learn_prototype/bottom_bar/bottom_bar.dart';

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

  // ONNX session for inference
  late OrtSession _onnxSession;
  bool _isSessionInitialized = false;

  @override
  void initState() {
    super.initState();

    _controller = CameraController(
      widget.camera,
      ResolutionPreset.medium,
    );
    _initializeControllerFuture = _controller.initialize();

    _initializeOnnxSession();
  }

  // Initialize the ONNX session by loading the model
  Future<void> _initializeOnnxSession() async {
    try {
      final sessionOptions = OrtSessionOptions();
      const modelPath = 'assets/ai/model/best.onnx';

      // Load the model as bytes from assets
      final rawAssetFile = await rootBundle.load(modelPath);
      final modelBytes = rawAssetFile.buffer.asUint8List();

      // Create an ONNX session from the model bytes
      _onnxSession = OrtSession.fromBuffer(modelBytes, sessionOptions);
      setState(() {
        _isSessionInitialized = true;
      });
    } catch (e) {
      debugPrint("Error initializing ONNX session: $e");
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Handle model inference
  Future<void> detectSign() async {
    if (!_controller.value.isInitialized || !_isSessionInitialized) {
      return;
    }

    try {
      XFile image = await _controller.takePicture();
      final imageBytes = await image.readAsBytes();
      final shape = [1, imageBytes.length];
      final inputOrt =
          OrtValueTensor.createTensorWithDataList(imageBytes.toList(), shape);
      final inputs = {'input': inputOrt};
      final runOptions = OrtRunOptions();
      final outputs = await _onnxSession.runAsync(runOptions, inputs);

      if (outputs != null) {
        outputs.forEach((element) {
          element?.release();
        });
      }

      inputOrt.release();
      runOptions.release();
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
          bottom: false,
          child: Column(
            children: [
              // --- Header Section ---
              Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 25, vertical: 20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Sign Detector",
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.bold,
                            fontFamily: 'Poppins',
                            color: Colors.white,
                          ),
                        ),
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
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              _isSessionInitialized
                                  ? "AI Active"
                                  : "Initializing...",
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.white.withOpacity(0.9),
                                fontFamily: 'Poppins',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.2),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.history_rounded,
                          color: Colors.white),
                    )
                  ],
                ),
              ),

              // --- Camera View with Guides ---
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(40),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 30,
                        offset: const Offset(0, 15),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(40),
                    child: FutureBuilder<void>(
                      future: _initializeControllerFuture,
                      builder: (context, snapshot) {
                        if (snapshot.connectionState == ConnectionState.done) {
                          return Stack(
                            fit: StackFit.expand,
                            children: [
                              CameraPreview(_controller),

                              // Hand Placement Guides (Corners)
                              _buildCorner(top: 100, left: 50, angle: 0),
                              _buildCorner(top: 100, right: 50, angle: 90),
                              _buildCorner(bottom: 100, left: 50, angle: 270),
                              _buildCorner(bottom: 100, right: 50, angle: 180),

                              // Scanner Mask overlay
                              Center(
                                child: Container(
                                  width: 250,
                                  height: 250,
                                  decoration: BoxDecoration(
                                    border: Border.all(
                                        color: Colors.white.withOpacity(0.2),
                                        width: 1),
                                    borderRadius: BorderRadius.circular(30),
                                  ),
                                ),
                              ),

                              // Simulated Scanning Line
                              Positioned(
                                top: 150,
                                left: 60,
                                right: 60,
                                child: Container(
                                  height: 3,
                                  decoration: BoxDecoration(
                                      boxShadow: [
                                        BoxShadow(
                                            color:
                                                Colors.white.withOpacity(0.8),
                                            blurRadius: 15,
                                            spreadRadius: 2)
                                      ],
                                      gradient: const LinearGradient(colors: [
                                        Colors.transparent,
                                        Colors.white,
                                        Colors.transparent
                                      ])),
                                ),
                              )
                            ],
                          );
                        } else {
                          return Container(
                            color: Colors.black54,
                            child: const Center(
                                child: CircularProgressIndicator(
                                    color: Colors.white)),
                          );
                        }
                      },
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 25),

              // --- Results Feedback Tray ---
              Container(
                margin: const EdgeInsets.fromLTRB(20, 0, 20, 100),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(35),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, -5),
                    ),
                  ],
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE3F2FD),
                            borderRadius: BorderRadius.circular(15),
                          ),
                          child: const Icon(Icons.translate_rounded,
                              color: Color(0xFF4695F1), size: 28),
                        ),
                        const SizedBox(width: 20),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "Live Translation",
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Colors.grey[400],
                                  fontWeight: FontWeight.w500,
                                  fontFamily: 'Poppins',
                                ),
                              ),
                              const Text(
                                "Steady your hand...",
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF2D3142),
                                  fontFamily: 'Poppins',
                                ),
                              ),
                            ],
                          ),
                        ),
                        GestureDetector(
                          onTap: detectSign,
                          child: Container(
                            height: 55,
                            width: 55,
                            decoration: BoxDecoration(
                                color: const Color(0xFF4695F1),
                                shape: BoxShape.circle,
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF4695F1)
                                        .withOpacity(0.4),
                                    blurRadius: 15,
                                    offset: const Offset(0, 8),
                                  )
                                ]),
                            child: const Icon(Icons.camera_rounded,
                                color: Colors.white, size: 28),
                          ),
                        )
                      ],
                    ),
                  ],
                ),
              ),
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

  Widget _buildCorner(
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
          width: 35,
          height: 35,
          decoration: const BoxDecoration(
            border: Border(
              top: BorderSide(color: Colors.white, width: 5),
              left: BorderSide(color: Colors.white, width: 5),
            ),
          ),
        ),
      ),
    );
  }
}
