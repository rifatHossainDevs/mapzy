import 'dart:async';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:mapzy/utils.dart';

class MyLocation extends StatefulWidget {
  const MyLocation({super.key});

  @override
  State<MyLocation> createState() => _MyLocationState();
}

class _MyLocationState extends State<MyLocation> {
  Position? _currentPosition;
  StreamSubscription<Position>? _locationSubscriber;
  late LocationSettings _locationSettings;
  List<LatLng> _latLngList = [];
  bool isListening = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.purple,
        title: Text("My Location"),
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: .center,
          children: [
            Text(
              "My Current Location: ${_currentPosition?.latitude}, ${_currentPosition?.longitude}",
            ),
            FilledButton(
              onPressed: _getCurrentLocation,
              child: Text("Get Location"),
            ),

            FilledButton(
              onPressed: isListening? _stopListening: _listenCurrentLocation,
              child: Text(isListening? "Stop Listening": "Listen Current Location"),
            ),

            // Visibility(
            //   visible: isListening,
            //   child: FilledButton(
            //     onPressed: _stopListening,
            //     child: Text("Stop Listening"),
            //   ),
            // ),
          ],
        ),
      ),
    );
  }

  Future<void> _getCurrentLocation() async {
    handleLocationPermission(
      onSuccess: () async {
        /// get current location
        Position currentPosition = await Geolocator.getCurrentPosition();
        print(currentPosition.isMocked);
        _currentPosition = currentPosition;
        setState(() {});
      },
    );
  }

  Future<void> _stopListening() async {
    _locationSubscriber?.cancel();
    isListening = false;
    print("Stop listening");
    setState(() {});
  }

  Future<void> _listenCurrentLocation() async {
    if (isListening) return;

    handleLocationPermission(
      onSuccess: () {
        setState(() {
          isListening = true;
        });
        _locationSettings = AndroidSettings(
          intervalDuration: Duration(seconds: 10),
          timeLimit: Duration(minutes: 1),
        );

        /// get real time location
        _locationSubscriber =
            Geolocator.getPositionStream(
              locationSettings: _locationSettings,
            ).listen(
              (Position newPosition) {
                _currentPosition = newPosition;
                //print(_currentPosition);
                _latLngList.add(
                  LatLng(newPosition.latitude, newPosition.longitude),
                );

                print(_latLngList);
                setState(() {});
              },
              onError: (error) {
                print(error);
                isListening = false;
                setState(() {});
              },
            );

        // Future.delayed(const Duration(minutes: 1), () {
        //   _locationSubscriber?.cancel();
        //   print("Tracking stopped");
        // });
      },
    );
  }

  Future<void> handleLocationPermission({
    required VoidCallback onSuccess,
  }) async {
    /// Check if location permission enabled
    bool isPermissionEnabled = await _isPermissionEnabled();
    if (isPermissionEnabled) {
      /// check if location service enabled
      bool isLocationServiceEnabled =
          await Geolocator.isLocationServiceEnabled();
      if (isLocationServiceEnabled) {
        /// Action
        onSuccess();
      } else {
        /// if no, then ask to enable location service by open location settings
        Geolocator.openLocationSettings();
      }
    } else {
      /// if no, then request permission
      bool requestPermission = await _requestPermission();
      if (requestPermission) {
        onSuccess();
      } else {
        showMessage(context, "Please give location permission");
        Geolocator.openAppSettings();
      }
    }
  }

  Future<bool> _isPermissionEnabled() async {
    LocationPermission permission = await Geolocator.checkPermission();
    return permission == .always || permission == .whileInUse;
  }

  Future<bool> _requestPermission() async {
    LocationPermission permission = await Geolocator.requestPermission();
    return permission == .always || permission == .whileInUse;
  }

  @override
  void dispose() {
    _locationSubscriber?.cancel();
    super.dispose();
  }
}
