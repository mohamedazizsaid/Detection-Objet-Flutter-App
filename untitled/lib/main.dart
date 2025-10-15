import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:camera/camera.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Obtenir les caméras disponibles
  final cameras = await availableCameras();
  runApp(MyApp(cameras));
}

class MyApp extends StatelessWidget {
  final List<CameraDescription> cameras;
  MyApp(this.cameras);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: ObjectDetectionScreen(cameras),
    );
  }
}

class ObjectDetectionScreen extends StatefulWidget {
  final List<CameraDescription> cameras;
  ObjectDetectionScreen(this.cameras);

  @override
  _ObjectDetectionScreenState createState() => _ObjectDetectionScreenState();
}

class _ObjectDetectionScreenState extends State<ObjectDetectionScreen> {
  CameraController? _controller;
  List<dynamic> _detections = [];
  bool _isDetecting = false;

  @override
  void initState() {
    super.initState();
    // Initialiser la caméra en utilisant la première caméra disponible
    _controller = CameraController(widget.cameras[0], ResolutionPreset.high);
    _controller!.initialize().then((_) {
      if (!mounted) return;
      setState(() {});
      _startDetection();
    });
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  Future<void> _startDetection() async {
    if (_isDetecting) return;

    _isDetecting = true;

    while (_isDetecting) {
      if (!_controller!.value.isInitialized) continue;

      final image = await _controller!.takePicture();
      final imageFile = File(image.path);

      var request = http.MultipartRequest(
        'POST',
        Uri.parse('http://192.168.1.48:5000/detect'),
      );
      request.files.add(await http.MultipartFile.fromPath('image', imageFile.path));

      var response = await request.send();
      var responseData = await response.stream.bytesToString();

      setState(() {
        _detections = json.decode(responseData)['detections'];
      });

      // Supprimer l'image temporaire
      await imageFile.delete();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller!.value.isInitialized) {
      return Scaffold(
        appBar: AppBar(title: Text('Détection d\'objets en temps réel')),
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text('Détection d\'objets en temps réel')),
      body: Column(
        children: [
          // Afficher la caméra
          AspectRatio(
            aspectRatio: _controller!.value.aspectRatio,
            child: CameraPreview(_controller!),
          ),
          // Afficher les objets détectés
          Expanded(
            child: _detections.isEmpty
                ? Center(child: Text("Aucun objet détecté"))
                : ListView.builder(
              shrinkWrap: true,
              physics: NeverScrollableScrollPhysics(),
              itemCount: _detections.length,
              itemBuilder: (context, index) {
                var obj = _detections[index];
                return ListTile(
                  title: Text("${obj['class']} - ${obj['confidence'].toStringAsFixed(2)}"),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}