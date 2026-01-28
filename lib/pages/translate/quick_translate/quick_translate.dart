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
    // if (_isSessionInitialized) {
    //   _onnxSession.release(); // Ensure proper release if supported
    // }
    super.dispose();
  }

  // Handle model inference
  Future<void> detectSign() async {
    if (!_controller.value.isInitialized || !_isSessionInitialized) {
        return;
    }

    try {
        // Capture image or video frame
        XFile image = await _controller.takePicture();

        // Preprocess the image and send it to the ONNX model for inference
        final imageBytes = await image.readAsBytes();

        // Define the shape of the input tensor (adjust based on your model)
        // NOTE: This shape [1, length] looks suspicious for an image model (usually [1, 3, 224, 224] etc).
        // For now, keeping as provided but adding try-catch.
        final shape = [1, imageBytes.length];

        // Create a tensor from the input data
        final inputOrt = OrtValueTensor.createTensorWithDataList(imageBytes.toList(), shape);
        final inputs = {'input': inputOrt};

        // Run the inference
        final runOptions = OrtRunOptions();
        final outputs = await _onnxSession.runAsync(runOptions, inputs);

        // Check if outputs is not null before proceeding
        if (outputs != null) {
        // Handle the outputs from the model
        outputs.forEach((element) {
            element?.release();
        });
        }

        // Release resources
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
        routeName = '/dashboard'; // Default route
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
      appBar: AppBar(
        title: const Text('Sign Language Detector'),
      ),
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return CameraPreview(_controller);
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: detectSign,
        child: const Icon(Icons.camera),
      ),
      bottomNavigationBar: BottomNavBar(
        selectedIndex: _selectedIndex,
        onItemTapped: _onItemTapped,
      ),
    );
  }
}
