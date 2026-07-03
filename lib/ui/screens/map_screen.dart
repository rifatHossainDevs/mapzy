import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  late GoogleMapController _controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: GoogleMap(
        initialCameraPosition: CameraPosition(
          zoom: 16,
          target: LatLng(23.808307061524527, 90.37646746907932),
        ),
        //default: true.this control zoom in, zoom out button visibility
        zoomControlsEnabled: true,
        //default: true.this control zoom in, zoom out with finger
        zoomGesturesEnabled: true,
        onTap: (LatLng latLng) {
          debugPrint("On tap: $latLng");
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text("${latLng.latitude}, ${latLng.longitude}")),
          );
        },
        onLongPress: (LatLng latLng) {
          debugPrint("On LongPressed: $latLng");
        },
        mapType: MapType.satellite,
        trafficEnabled: true,
        myLocationEnabled: true,
        myLocationButtonEnabled: true,
        onMapCreated: (GoogleMapController controller) {
          _controller = controller;
        },
      ),
    );
  }

  void _updateCameraPosition() {
    /// this move camera without animation
    _controller.moveCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: LatLng(23.808307061524527, 90.37646746907932)),
      ),
    );

    /// this move camera with animation
    _controller.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(target: LatLng(23.808307061524527, 90.37646746907932)),
      ),
    );
  }
}
