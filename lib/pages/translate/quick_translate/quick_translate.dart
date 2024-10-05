import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:onnxruntime/onnxruntime.dart';
import 'dart:typed_data';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Get the list of available cameras.
  final cameras = await availableCameras();

  // Pass the first camera to the app.
  runApp(SignLanguageApp(camera: cameras.first));
}

class SignLanguageApp extends StatelessWidget {
  final CameraDescription camera;

  SignLanguageApp({required this.camera});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sign Language Detector',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: SignDetectionPage(camera: camera),
      routes: {
        '/dashboard': (context) => DashboardPage(),
        '/videolist': (context) => VideoListPage(),
        '/quicktranslate': (context) => QuickTranslatePage(),
        '/profile': (context) => ProfilePage(),
      },
    );
  }
}

class SignDetectionPage extends StatefulWidget {
  final CameraDescription camera;

  SignDetectionPage({required this.camera});

  @override
  _SignDetectionPageState createState() => _SignDetectionPageState();
}

class _SignDetectionPageState extends State<SignDetectionPage> {
  late CameraController _controller;
  late Future<void> _initializeControllerFuture;
  int _selectedIndex = 0;

  // ONNX session for inference
  late OrtSession _onnxSession;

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
    final sessionOptions = OrtSessionOptions();
    const modelPath = 'assets/ai/model/best.onnx';

    // Load the model as bytes from assets
    final rawAssetFile = await rootBundle.load(modelPath);
    final modelBytes = rawAssetFile.buffer.asUint8List();

    // Create an ONNX session from the model bytes
    _onnxSession = OrtSession.fromBuffer(modelBytes, sessionOptions);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  // Handle model inference
  Future<void> detectSign() async {
    // Capture image or video frame
    XFile image = await _controller.takePicture();

    // Preprocess the image and send it to the ONNX model for inference
    final imageBytes = await image.readAsBytes();

    // Define the shape of the input tensor (adjust based on your model)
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

    setState(() {
      _selectedIndex = index;
    });
    Navigator.pushReplacementNamed(context, routeName);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Sign Language Detector'),
      ),
      body: FutureBuilder<void>(
        future: _initializeControllerFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.done) {
            return CameraPreview(_controller);
          } else {
            return Center(child: CircularProgressIndicator());
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: detectSign,
        child: Icon(Icons.camera),
      ),
      bottomNavigationBar: ClipRRect(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(30),
          topRight: Radius.circular(30),
        ),
        child: BottomNavigationBar(
          currentIndex: _selectedIndex,
          onTap: _onItemTapped,
          backgroundColor: Colors.white.withOpacity(0.8),
          elevation: 50,
          showSelectedLabels: false,
          showUnselectedLabels: false,
          selectedItemColor: Colors.black,
          unselectedItemColor: Colors.grey[700],
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: Icon(Icons.home),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.school),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.file_copy),
              label: '',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person),
              label: '',
            ),
          ],
        ),
      ),
    );
  }
}

// Placeholder pages for routes
class DashboardPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Dashboard')),
      body: Center(child: Text('Dashboard Page')),
    );
  }
}

class VideoListPage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Video List')),
      body: Center(child: Text('Video List Page')),
    );
  }
}

class QuickTranslatePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Quick Translate')),
      body: Center(child: Text('Quick Translate Page')),
    );
  }
}

class ProfilePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Profile')),
      body: Center(child: Text('Profile Page')),
    );
  }
}
