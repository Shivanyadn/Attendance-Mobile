// ignore_for_file: avoid_print, deprecated_member_use

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera/camera.dart';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:vibration/vibration.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:google_ml_kit/google_ml_kit.dart';

class CameraScreen extends StatefulWidget {
  final String employeeId; // Add employeeId parameter

  const CameraScreen({super.key, required this.employeeId});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with SingleTickerProviderStateMixin {
  CameraController? _controller;
  Future<void>? _initializeControllerFuture;
  XFile? capturedImage;
  bool isSubmitting = false;
  bool isFaceDetected = false;
  bool isFlashOn = false;
  bool isUsingFrontCamera = true; // Add this line to track camera selection
  final stt.SpeechToText _speechToText = stt.SpeechToText(); // Initialize Speech to Text
  final FaceDetector _faceDetector = GoogleMlKit.vision.faceDetector(); // Initialize Face Detector
  late AnimationController _animationController;
  late Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _initializeCamera();
    _initializeSpeech();
    
    // Initialize animation controller for pulse effect
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
    
    _animation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );
  }

  Future<void> _initializeCamera() async {
    try {
      final cameras = await availableCameras();
      
      // Select camera based on isUsingFrontCamera flag
      final selectedCamera = cameras.firstWhere(
        (camera) => camera.lensDirection == 
            (isUsingFrontCamera ? CameraLensDirection.front : CameraLensDirection.back),
        orElse: () => cameras.first,
      );

      final controller = CameraController(selectedCamera, ResolutionPreset.high);
      _initializeControllerFuture = controller.initialize();

      await _initializeControllerFuture;

      if (mounted) {
        setState(() {
          _controller = controller;
        });
      }
    } catch (e) {
      print("Camera initialization error: $e");
    }
  }
  
  // Add this method to switch between front and back cameras
  void _toggleCamera() async {
    if (_controller == null) return;
    
    // Dispose current camera controller
    await _controller!.dispose();
    
    // Toggle camera selection
    setState(() {
      isUsingFrontCamera = !isUsingFrontCamera;
      _controller = null; // Set to null to show loading indicator
    });
    
    // Initialize the new camera
    _initializeCamera();
  }
  
  void _initializeSpeech() async {
    await _speechToText.initialize();
    _startListening();
  }

  void _startListening() {
    _speechToText.listen(onResult: (result) {
      if (result.recognizedWords.toLowerCase() == "capture") {
        _takePhoto();
      }
    });
    setState(() {});
  }

  void _toggleFlash() async {
    if (_controller == null) return;
    
    try {
      if (isFlashOn) {
        await _controller!.setFlashMode(FlashMode.off);
      } else {
        await _controller!.setFlashMode(FlashMode.torch);
      }
      
      setState(() {
        isFlashOn = !isFlashOn;
      });
    } catch (e) {
      print("Error toggling flash: $e");
    }
  }

  @override
  void dispose() {
    _controller?.dispose();
    _speechToText.stop();
    _faceDetector.close();
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        title: const Text(
          'Capture Attendance',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: Color(0xFF2D3142),
          ),
        ),
        backgroundColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(color: Color(0xFF2D3142)),
        actions: [
          // Add camera toggle button
          IconButton(
            icon: Icon(
              isUsingFrontCamera ? Icons.camera_rear : Icons.camera_front,
              color: const Color(0xFF2D3142),
            ),
            onPressed: _toggleCamera,
          ),
          IconButton(
            icon: Icon(
              isFlashOn ? Icons.flash_on : Icons.flash_off,
              color: isFlashOn ? const Color(0xFF4361EE) : const Color(0xFF2D3142),
            ),
            onPressed: _toggleFlash,
          ),
        ],
      ),
      body: _controller == null
          ? _buildLoadingView()
          : Stack(
              fit: StackFit.expand,
              children: [
                // Camera preview or captured image
                capturedImage == null
                    ? _buildCameraPreview()
                    : _buildCapturedImageView(),
                
                // Overlay elements
                _buildOverlayElements(),
                
                // Loading overlay
                if (isSubmitting) _buildLoadingOverlay(),
              ],
            ),
    );
  }

  Widget _buildLoadingView() {
    return Container(
      color: Colors.white,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4361EE)),
            ),
            const SizedBox(height: 20),
            Text(
              "Initializing camera...",
              style: TextStyle(
                color: Colors.grey[700],
                fontSize: 16,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCameraPreview() {
    return Stack(
      fit: StackFit.expand,
      children: [
        // Camera preview
        CameraPreview(_controller!),
        
        // Face detection guide overlay
        Center(
          child: AnimatedBuilder(
            animation: _animationController,
            builder: (context, child) {
              return Container(
                width: 250 * _animation.value,
                height: 250 * _animation.value,
                decoration: BoxDecoration(
                  border: Border.all(
                    color: isFaceDetected ? const Color(0xFF4CAF50) : const Color(0xFF4361EE),
                    width: 2,
                  ),
                  borderRadius: BorderRadius.circular(150),
                ),
                child: Center(
                  child: Icon(
                    Icons.face,
                    size: 40,
                    color: isFaceDetected ? const Color(0xFF4CAF50) : const Color(0xFF4361EE),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildCapturedImageView() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: const Color(0xFF4361EE),
          width: 2,
        ),
        borderRadius: BorderRadius.circular(12),
      ),
      margin: const EdgeInsets.all(16),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: kIsWeb
            ? Image.network(capturedImage!.path, fit: BoxFit.contain)
            : Image.file(File(capturedImage!.path), fit: BoxFit.contain),
      ),
    );
  }

  Widget _buildOverlayElements() {
    return SafeArea(
      child: Column(
        children: [
          // Top info panel
          if (capturedImage == null)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.8),
                  borderRadius: BorderRadius.circular(12),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 10,
                      spreadRadius: 0,
                    ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.info_outline, color: const Color(0xFF4361EE), size: 18),
                    const SizedBox(width: 8),
                    Text(
                      isUsingFrontCamera 
                          ? "Position your face in the circle" 
                          : "Position the subject in the circle",
                      style: TextStyle(
                        color: Colors.grey[800],
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          
          const Spacer(),
          
          // Bottom controls
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.white.withOpacity(0),
                  Colors.white.withOpacity(0.9),
                ],
              ),
            ),
            child: capturedImage == null
                ? _buildCaptureButton()
                : _buildConfirmationControls(),
          ),
        ],
      ),
    );
  }

  Widget _buildCaptureButton() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          "Say \"CAPTURE\" or tap the button",
          style: TextStyle(
            color: Colors.grey[800],
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 20),
        GestureDetector(
          onTap: _takePhoto,
          child: Container(
            height: 80,
            width: 80,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF4361EE).withOpacity(0.3),
                  blurRadius: 10,
                  spreadRadius: 2,
                ),
              ],
            ),
            child: Center(
              child: Container(
                height: 60,
                width: 60,
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: Color(0xFF4361EE),
                ),
                child: const Icon(
                  Icons.camera_alt,
                  color: Colors.white,
                  size: 30,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConfirmationControls() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        _buildActionButton(
          icon: Icons.refresh,
          label: "Retake",
          color: const Color(0xFFE63946),
          onTap: () {
            setState(() {
              capturedImage = null;
              isSubmitting = false;
              isFaceDetected = false;
            });
          },
        ),
        _buildActionButton(
          icon: Icons.check,
          label: "Submit",
          color: const Color(0xFF4CAF50),
          onTap: _submitAttendance,
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 60,
            width: 60,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
              border: Border.all(color: color, width: 2),
              boxShadow: [
                BoxShadow(
                  color: color.withOpacity(0.2),
                  blurRadius: 8,
                  spreadRadius: 1,
                ),
              ],
            ),
            child: Icon(
              icon,
              color: color,
              size: 30,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(
              color: const Color(0xFF2D3142),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Container(
      color: Colors.white.withOpacity(0.8),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    spreadRadius: 0,
                  ),
                ],
              ),
              child: Column(
                children: [
                  const SizedBox(
                    width: 50,
                    height: 50,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF4361EE)),
                      strokeWidth: 4,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    "Submitting Attendance...",
                    style: TextStyle(
                      color: Color(0xFF2D3142),
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    "Please wait while we process your request",
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _takePhoto() async {
    try {
      if (_controller == null) return;
      
      // Visual feedback before capture
      setState(() {
        // Flash effect could be added here
      });
      
      final image = await _controller!.takePicture();
      
      // Haptic feedback
      if (await Vibration.hasVibrator()) {
        Vibration.vibrate(duration: 100);
      }
      
      setState(() {
        capturedImage = image;
      });
      
      // Detect faces
      _detectFaces(image);
      
    } catch (e) {
      print("Error capturing photo: $e");
      _showError("Failed to capture photo. Please try again.");
    }
  }

  Future<void> _detectFaces(XFile image) async {
    try {
      // Check if we're on a platform that supports face detection
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        final inputImage = InputImage.fromFilePath(image.path);
        try {
          final faces = await _faceDetector.processImage(inputImage);
          
          setState(() {
            isFaceDetected = faces.isNotEmpty;
          });
          
          if (!isFaceDetected) {
            _showError("No face detected. Please retake the photo.");
          }
        } catch (e) {
          print("Face detection processing error: $e");
          // If face detection fails, assume face is present to allow continuing
          setState(() {
            isFaceDetected = true;
          });
        }
      } else {
        // For web or unsupported platforms, skip face detection
        setState(() {
          isFaceDetected = true;
        });
      }
    } catch (e) {
      print("Face detection setup error: $e");
      // If face detection setup fails, assume face is present
      setState(() {
        isFaceDetected = true;
      });
    }
  }

  Future<void> _submitAttendance() async {
    if (capturedImage == null) return;

    if (!isFaceDetected) {
      _showError("No face detected in the image. Please retake the photo.");
      return;
    }

    setState(() {
      isSubmitting = true;
    });

    try {
      // Check and request location permission
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
        if (permission == LocationPermission.deniedForever) {
          _showError("Location permissions are permanently denied.");
          setState(() {
            isSubmitting = false;
          });
          return;
        }
      }

      // Get live location
      Position position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      // Convert photo to Base64
      List<int> imageBytes = await capturedImage!.readAsBytes();
      String base64Image = base64Encode(imageBytes);

      // Use the actual employee ID from the widget
      String employeeId = widget.employeeId;

      // Submit attendance
      final response = await http.post(
        Uri.parse('https://cafm.zenapi.co.in/api/attendance/$employeeId/mark-with-photo'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'photo': "data:image/png;base64,$base64Image",
          'latitude': position.latitude,
          'longitude': position.longitude,
        }),
      );

      if (response.statusCode == 200) {
        _showSuccessPopup();
      } else {
        // Check if the response is JSON
        if (response.headers['content-type']?.contains('application/json') == true) {
          try {
            final responseBody = jsonDecode(response.body);
            _showError("Failed to submit attendance: ${responseBody['message']}");
          } catch (e) {
            print("JSON parsing error: $e");
            _showError("Failed to submit attendance. Please try again later.");
          }
        } else {
          // Handle non-JSON responses
          print("Unexpected response: ${response.body}");
          _showError("Failed to submit attendance. Unexpected server response.");
        }
      }
    } catch (e) {
      print("Network error: $e");
      _showError("Failed to submit attendance. Please check your internet connection.");
    } finally {
      setState(() {
        isSubmitting = false;
      });
    }
  }

  void _showSuccessPopup() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 10,
                spreadRadius: 0,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(15),
                decoration: BoxDecoration(
                  color: const Color(0xFF4CAF50).withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.check_circle,
                  color: Color(0xFF4CAF50),
                  size: 60,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                "Success!",
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3142),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "Your attendance has been recorded successfully",
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () {
                  Navigator.pop(context); // Close popup
                  Navigator.pushReplacementNamed(context, '/attendance'); // Navigate to attendance screen
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4361EE),
                  foregroundColor: Colors.white,
                  minimumSize: const Size(double.infinity, 50),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 0,
                ),
                child: const Text(
                  "Done",
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.white),
            const SizedBox(width: 10),
            Expanded(child: Text(message)),
          ],
        ),
        backgroundColor: const Color(0xFFE63946),
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        duration: const Duration(seconds: 4),
      ),
    );
  }
}