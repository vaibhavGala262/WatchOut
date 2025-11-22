import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class NavigationScreen extends StatelessWidget {
  const NavigationScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<AppProvider>(
      builder: (context, provider, child) {
        return Scaffold(
          appBar: AppBar(
            title: const Text('Navigating'),
            leading: IconButton(
              icon: const Icon(Icons.close),
              onPressed: () {
                provider.stopNavigation();
                Navigator.pop(context);
              },
            ),
          ),
          body: Column(
            children: [
              // Camera Preview (Top Half)
              Expanded(
                flex: 1,
                child:
                    provider.cameraService.controller != null &&
                        provider.cameraService.controller!.value.isInitialized
                    ? CameraPreview(provider.cameraService.controller!)
                    : const Center(child: Text("Camera Loading...")),
              ),
              // Instructions & Map (Bottom Half)
              Expanded(
                flex: 1,
                child: Container(
                  color: Colors.black87,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        provider.currentInstruction,
                        style: const TextStyle(
                          color: Colors.yellow,
                          fontSize: 28,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),
                      Text(
                        "Scene: ${provider.sceneDescription}",
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                        ),
                      ),
                      const Spacer(),
                      // Mini Map (Optional, but requested "Access to Google Maps SDK")
                      if (provider.currentPosition != null)
                        SizedBox(
                          height: 150,
                          child: GoogleMap(
                            initialCameraPosition: CameraPosition(
                              target: LatLng(
                                provider.currentPosition!.latitude,
                                provider.currentPosition!.longitude,
                              ),
                              zoom: 15,
                            ),
                            polylines: {
                              Polyline(
                                polylineId: const PolylineId("route"),
                                points: provider.routePolyline,
                                color: Colors.blue,
                                width: 5,
                              ),
                            },
                            myLocationEnabled: true,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
