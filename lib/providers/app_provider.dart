import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import '../services/camera_service.dart';
import '../services/gemini_service.dart';
import '../services/location_service.dart';
import '../services/navigation_service.dart';
import '../services/speech_service.dart';
import '../services/tts_service.dart';

enum AppState { idle, navigating }

class AppProvider with ChangeNotifier {
  final LocationService _locationService = LocationService();
  final TtsService _ttsService = TtsService();
  final GeminiService _geminiService = GeminiService();
  final NavigationService _navigationService = NavigationService();
  final CameraService _cameraService = CameraService();
  final SpeechService _speechService = SpeechService();

  AppState _state = AppState.idle;
  AppState get state => _state;

  Position? _currentPosition;
  Position? get currentPosition => _currentPosition;

  List<LatLng> _routePolyline = [];
  List<LatLng> get routePolyline => _routePolyline;

  String _currentInstruction = "Ready to go";
  String get currentInstruction => _currentInstruction;

  String _sceneDescription = "";
  String get sceneDescription => _sceneDescription;

  StreamSubscription<Position>? _positionSubscription;
  Timer? _cameraTimer;

  // Getters for services
  CameraService get cameraService => _cameraService;
  SpeechService get speechService => _speechService;

  Future<void> init() async {
    await _locationService.requestPermission();
    await _ttsService.init();
    _geminiService.init();
    await _cameraService.init();
    await _speechService.init();

    _currentPosition = await _locationService.getCurrentLocation();
    notifyListeners();

    _ttsService.speak("WatchOut initialized. Where do you want to go?");
  }

  Future<void> startNavigation(String destination) async {
    if (_currentPosition == null) {
      _currentPosition = await _locationService.getCurrentLocation();
    }

    _state = AppState.navigating;
    _currentInstruction = "Calculating route to $destination";
    notifyListeners();
    await _ttsService.speak(_currentInstruction);

    final directions = await _navigationService.getDirections(
      LatLng(_currentPosition!.latitude, _currentPosition!.longitude),
      destination,
    );

    if (directions != null) {
      // Parse route (simplified for prototype)
      final routes = directions['routes'] as List;
      if (routes.isNotEmpty) {
        final overviewPolyline = routes[0]['overview_polyline']['points'];
        _routePolyline = _navigationService.decodePolyline(overviewPolyline);

        final legs = routes[0]['legs'] as List;
        if (legs.isNotEmpty) {
          final steps = legs[0]['steps'] as List;
          if (steps.isNotEmpty) {
            // In a real app, we'd parse all steps.
            // For now, just grab the first instruction.
            String htmlInstruction = steps[0]['html_instructions'];
            _currentInstruction = _stripHtml(htmlInstruction);
            await _ttsService.speak(
              "Starting navigation. $_currentInstruction",
            );
          }
        }
      }
    } else {
      _state = AppState.idle;
      _currentInstruction = "Could not find route.";
      await _ttsService.speak(_currentInstruction);
      notifyListeners();
      return;
    }

    _startLocationTracking();
    _startCameraAnalysis();
    notifyListeners();
  }

  void stopNavigation() {
    _state = AppState.idle;
    _positionSubscription?.cancel();
    _cameraTimer?.cancel();
    _currentInstruction = "Navigation stopped";
    _routePolyline = [];
    notifyListeners();
    _ttsService.speak(_currentInstruction);
  }

  void _startLocationTracking() {
    _positionSubscription = _locationService.getPositionStream().listen((
      position,
    ) {
      _currentPosition = position;
      // In a real app, we would check proximity to the next step here
      // and update instructions accordingly.
      notifyListeners();
    });
  }

  bool _isAnalyzing = false;

  void _startCameraAnalysis() {
    // Wait 2 seconds before starting to allow UI to settle
    Future.delayed(const Duration(seconds: 2), () {
      _cameraTimer = Timer.periodic(const Duration(seconds: 10), (timer) async {
        if (_state != AppState.navigating) {
          timer.cancel();
          return;
        }

        if (_isAnalyzing) {
          print("Skipping analysis: Previous analysis still in progress");
          return;
        }

        _isAnalyzing = true;
        try {
          print("Taking picture...");
          final image = await _cameraService.takePicture();
          if (image != null) {
            print("Picture taken. Analyzing...");
            final bytes = await File(image.path).readAsBytes();
            final description = await _geminiService.analyzeImage(bytes);
            if (description != null) {
              print("Analysis result: $description");
              _sceneDescription = description;
              notifyListeners();
              await _ttsService.speak(description);
            } else {
              print("Analysis failed: No description returned");
            }
          } else {
            print("Failed to take picture");
          }
        } catch (e) {
          print("Error during camera analysis: $e");
        } finally {
          _isAnalyzing = false;
        }
      });
    });
  }

  String _stripHtml(String html) {
    return html.replaceAll(RegExp(r'<[^>]*>|&[^;]+;'), ' ');
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _cameraTimer?.cancel();
    _cameraService.dispose();
    super.dispose();
  }
}
