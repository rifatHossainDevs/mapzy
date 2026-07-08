import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_compass/flutter_compass.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:geolocator/geolocator.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:hybrid_map_marker/hybrid_map_marker.dart';

import '../../model/map_type.dart';
import '../../utils.dart';

class MapScreen extends StatefulWidget {
  const MapScreen({super.key});

  @override
  State<MapScreen> createState() => _MapScreenState();
}

class _MapScreenState extends State<MapScreen> {
  GoogleMapController? _mapController;
  final TextEditingController _searchController = TextEditingController();
  double _heading = 0;
  StreamSubscription<CompassEvent>? _compassSubscription;

  @override
  void initState() {
    super.initState();
    //addCustomIcon();
    loadStyle();
    _listenCurrentLocation();
    _compassSubscription =
        FlutterCompass.events?.listen((event) {
          if (!mounted) return;

          setState(() {
            _heading = event.heading ?? 0;
          });
        });
  }

  Position? _currentPosition;
  StreamSubscription<Position>? _locationSubscriber;
  StreamSubscription<Position>? _currentLocationSubscriber;
  late LocationSettings _locationSettings;
  List<LatLng> _latLngList = [];
  bool isListening = false;

  MapTypeOption selectedMap = MapTypeOption.normal;
  bool isDark = false;

  double trackedDistance = 0.0;
  Duration trackedTime = Duration.zero;

  DateTime? _lastResumeTime;
  Timer? _trackingTimer;
  Duration _elapsedBeforePause = Duration.zero;

  String? darkStyle;
  String? lightStyle;
  final _hybridMapMarker = HybridMapMarker.instance;

  Future<Set<Marker>> _createMarkers() async {
    await Future.wait([
      _hybridMapMarker.cacheSvg(path: "assets/images/location.svg"),
      _hybridMapMarker.cacheSvg(path: "assets/images/direction.svg"),
    ]);

    final size = Size(20, 20);

    final svgMarker = await _hybridMapMarker.createIcon(
      SvgPicture.asset("assets/images/location.svg", color: Colors.blueAccent),
      size: size,
    );

    final svgMarker2 = await _hybridMapMarker.createIcon(
      SvgPicture.asset("assets/images/direction.svg", color: Colors.blueAccent),
      size: size,
    );

    return {
      if (_currentPosition != null)
        Marker(
          markerId: MarkerId("current_location"),
          position: LatLng(
            _currentPosition!.latitude,
            _currentPosition!.longitude,
          ),
          icon: svgMarker2,
          rotation: _heading,
          flat: true,
          anchor: const Offset(.5, .5),
          infoWindow: InfoWindow(
            title: "My Current Location",
            snippet: _currentPosition == null
                ? "Fetching location..."
                : "Lat: ${_currentPosition!.latitude}, Lng: ${_currentPosition!.longitude}",
          ),

          /// this is for show or not show tap event.but it is not working
          consumeTapEvents: false,
        ),

      // Marker(
      //   onTap: () {
      //     print("Home tapped");
      //   },
      //   markerId: MarkerId("home"),
      //   position: LatLng(23.808325987058403, 90.37642423063517),
      //   icon: BitmapDescriptor.defaultMarkerWithHue(
      //     BitmapDescriptor.hueBlue,
      //   ),
      //   infoWindow: InfoWindow(
      //     title: "Home",
      //     snippet: "This is my Home",
      //     onTap: () {
      //       print("Home Info window tapped");
      //     },
      //   ),
      //
      //   /// this is for show or not show tap event.but it is not working
      //   consumeTapEvents: false,
      //
      //   /// this draggable make the marker draggable.
      //   /// user can move the marker.below dragg function will do the position event
      //   draggable: true,
      //
      //   onDragStart: (position) {
      //     print("Drag Start: $position");
      //   },
      //
      //   onDrag: (position) {
      //     print("Dragging: $position");
      //   },
      //
      //   onDragEnd: (position) {
      //     print("Drag End: $position");
      //   },
      // ),
      Marker(
        onTap: () {
          print("Office tapped");
        },
        markerId: MarkerId("office"),
        position: LatLng(23.807919856745922, 90.38296647369862),
        icon: BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed),
        infoWindow: InfoWindow(
          title: "Office",
          snippet: "This is my Office",
          onTap: () {
            print("Office Info window tapped");
          },
        ),

        /// this is for show or not show tap event.but it is not working
        consumeTapEvents: false,

        /// this draggable make the marker draggable.
        /// user can move the marker.below dragg function will do the position event
        draggable: true,

        onDragStart: (position) {
          print("Drag Start: $position");
        },

        onDrag: (position) {
          print("Dragging: $position");
        },

        onDragEnd: (position) {
          print("Drag End: $position");
        },
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: _createMarkers(),
      builder: (BuildContext context, AsyncSnapshot<dynamic> snapshot) {
        return AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle(
            statusBarColor: Colors.transparent,
            statusBarIconBrightness: isDark
                ? Brightness.light
                : Brightness.dark,
            statusBarBrightness: Brightness.light,
          ),
          child: Scaffold(
            body: Stack(
              alignment: Alignment.center,
              children: [
                GoogleMap(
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
                      SnackBar(
                        content: Text(
                          "Tapped: ${latLng.latitude}, ${latLng.longitude}",
                        ),
                      ),
                    );
                  },
                  onLongPress: (LatLng latLng) {
                    debugPrint("On LongPressed: $latLng");
                  },
                  mapType: switch (selectedMap) {
                    MapTypeOption.normal => MapType.normal,
                    MapTypeOption.hybrid => MapType.hybrid,
                    MapTypeOption.satellite => MapType.satellite,
                    MapTypeOption.terrain => MapType.terrain,
                  },
                  trafficEnabled: true,
                  // myLocationEnabled: true,
                  // myLocationButtonEnabled: true,
                  onMapCreated: (GoogleMapController controller) async {
                    _mapController = controller;

                    await _mapController?.setMapStyle(
                      isDark ? darkStyle : lightStyle,
                    );
                  },

                  /// Markers: It set a pin to specific location
                  markers: snapshot.data ?? {},

                  polylines: <Polyline>{
                    /// We can add many polyline
                    Polyline(
                      polylineId: PolylineId("walking_line"),
                      points: _latLngList,
                      onTap: () {},
                      color: Colors.red,
                      width: 5,
                      endCap: .roundCap,
                      startCap: .buttCap,
                      visible: true,
                      jointType: .round,
                    ),
                  },

                  /// Circles
                  circles: <Circle>{
                    /// we can make multiple circle
                    Circle(
                      circleId: CircleId("traffic_zone"),
                      center: LatLng(23.807097776394993, 90.36861263215542),
                      radius: 300,
                      strokeWidth: 5,
                      strokeColor: Colors.red,
                      fillColor: Colors.red.withAlpha(40),
                      onTap: () {
                        print('On tapped red zone');
                      },
                      consumeTapEvents: true,
                      visible: true,
                    ),
                  },

                  /// Polygon
                  polygons: <Polygon>{
                    //we can draw multiple polygon
                    Polygon(
                      polygonId: PolygonId("random_polygon"),
                      points: [
                        LatLng(23.800248246770213, 90.36527360911222),
                        LatLng(23.80048384095644, 90.36826695419083),
                        LatLng(23.80139676439232, 90.368824853632),
                        LatLng(23.802535455599592, 90.36711896880225),
                        LatLng(23.801936662329844, 90.36485518453132),
                      ],
                      fillColor: Colors.purple.withAlpha(40),
                      strokeColor: Colors.purple,
                      strokeWidth: 5,
                      onTap: () {
                        print("On tapped random polygon");
                      },
                      consumeTapEvents: true,
                      visible: true,
                    ),
                  },
                ),

                /// Search bar
                Positioned(
                  top: 40,
                  left: 16,
                  right: 16,
                  child: TextFormField(
                    controller: _searchController,
                    keyboardType: TextInputType.number,
                    cursorColor: Colors.white,
                    style: TextStyle(color: Colors.white),
                    decoration: InputDecoration(
                      filled: true,
                      fillColor: Color(0xFF5F6368),
                      hoverColor: Colors.transparent,
                      hintText: "Search here",
                      prefixIcon: Icon(Icons.location_on, color: Colors.white),

                      hintStyle: TextStyle(
                        color: Color(0xFFCFCFCF),
                        fontSize: 18,
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.transparent,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(32),
                      ),

                      suffixIcon: Icon(
                        Icons.keyboard_voice,
                        color: Colors.white,
                      ),

                      focusedBorder: OutlineInputBorder(
                        borderSide: BorderSide(
                          color: Colors.transparent,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(32),
                      ),

                      focusColor: Colors.white,
                    ),
                  ),
                ),

                /// Walking
                Positioned(
                  left: 6,
                  bottom: 24,
                  child: Column(
                    crossAxisAlignment: .start,
                    children: [
                      Card(
                        color: Colors.white,
                        child: Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: Column(
                            crossAxisAlignment: .start,
                            children: [
                              Text(
                                isListening ? "🚶 Walking" : "🚷 Not walking",
                              ),
                              Text("Distance: $formattedDistance"),
                              Text("Time: $formattedTime"),
                              Text(
                                _currentPosition == null
                                    ? "Avg Speed: Calculating..."
                                    : "Avg Speed: ${showSpeed()}",
                              ),
                            ],
                          ),
                        ),
                      ),
                      Row(
                        children: [
                          GestureDetector(
                            onTap: isListening
                                ? _stopListening
                                : _listenCurrentLocationForTracking,
                            child: Card(
                              elevation: 8,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadiusGeometry.circular(24),
                              ),
                              color: Colors.blue,
                              child: Padding(
                                padding: const EdgeInsets.all(8),
                                child: Row(
                                  children: [
                                    Icon(
                                      Icons.nordic_walking_sharp,
                                      color: Colors.white,
                                      size: 20,
                                    ),
                                    SizedBox(width: 8),
                                    Text(
                                      isListening
                                          ? "Stop Walking"
                                          : "Start Walking",
                                      style: GoogleFonts.ubuntu(
                                        fontSize: 16,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          InkWell(
                            onTap: _stopListeningAndClearList,
                            child: Card(
                              elevation: 6,
                              shape: CircleBorder(),
                              color: Colors.blue,
                              child: SizedBox(
                                height: 36,
                                width: 36,
                                child: Icon(
                                  Icons.refresh,
                                  size: 20,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                ///Map type and mode column
                Positioned(
                  right: 6,
                  top: 104,
                  child: Column(
                    children: [
                      /// Map type
                      GestureDetector(
                        onTap: _showBottomSheet,
                        child: Card(
                          shape: CircleBorder(),
                          elevation: 6,
                          color: Colors.white,
                          child: SizedBox(
                            width: 36,
                            height: 36,
                            child: Icon(
                              Icons.menu_open,
                              color: Colors.black,
                              size: 20,
                            ),
                          ),
                        ),
                      ),

                      /// Mode change
                      GestureDetector(
                        onTap: _changeMode,
                        child: Card(
                          shape: CircleBorder(),
                          elevation: 6,
                          color: Colors.white,
                          child: SizedBox(
                            width: 36,
                            height: 36,
                            child: Icon(
                              isDark ? Icons.light_mode : Icons.nightlight,
                              color: Colors.black,
                              size: 20,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                /// Home button
                Positioned(
                  right: 8,
                  bottom: 96,
                  child: Column(
                    children: [
                      InkWell(
                        onTap: _updateCameraPosition,
                        child: Card(
                          elevation: 6,
                          color: Colors.white,
                          child: Container(
                            width: 40,
                            height: 40,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Stack(
                              children: [
                                Center(
                                  child: CircleAvatar(
                                    radius: 14,
                                    backgroundColor: Colors.blue[200],
                                  ),
                                ),

                                Center(
                                  child: CircleAvatar(
                                    radius: 7,
                                    backgroundColor: Colors.white,
                                  ),
                                ),

                                Center(
                                  child: CircleAvatar(
                                    radius: 5,
                                    backgroundColor: Colors.blue[700],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String showSpeed() {
    if (_currentPosition!.speed > 2.00) {
      return "${_currentPosition!.speed.toStringAsFixed(2)} m/s";
    }
    return "0.00 m/s";
  }

  void _updateCameraPosition() {
    /// this move camera without animation
    // _mapController.moveCamera(
    //   CameraUpdate.newCameraPosition(
    //     CameraPosition(target: LatLng(23.808307061524527, 90.37646746907932), zoom: 16),
    //   ),
    // );

    /// this move camera with animation
    if (_currentPosition == null) return;
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          zoom: 16,
          target: LatLng(
            _currentPosition!.latitude,
            _currentPosition!.longitude,
          ),
        ),
      ),
      duration: Duration(milliseconds: 300),
    );
  }

  Future<void> _stopListening() async {
    _elapsedBeforePause = trackedTime;
    await _locationSubscriber?.cancel();
    _locationSubscriber = null;
    _trackingTimer?.cancel();

    _lastResumeTime = null;

    isListening = false;

    setState(() {});
  }

  Future<void> _stopListeningAndClearList() async {
    await _locationSubscriber?.cancel();
    _locationSubscriber = null;
    _trackingTimer?.cancel();

    isListening = false;

    _latLngList.clear();
    _elapsedBeforePause = Duration.zero;

    trackedDistance = 0;
    trackedTime = Duration.zero;

    _lastResumeTime = null;

    setState(() {});
  }

  Future<void> _listenCurrentLocation() async {
    handleLocationPermission(
      onSuccess: () {
        /// get real time location
        _currentLocationSubscriber = Geolocator.getPositionStream().listen(
          (Position newPosition) {
            //print(_currentPosition);

            setState(() {
              _currentPosition = newPosition;
            });
          },
          onError: (error) {
            debugPrint(error);
          },
        );
      },
    );
  }

  Future<void> _listenCurrentLocationForTracking() async {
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

        _lastResumeTime = DateTime.now();

        _trackingTimer = Timer.periodic(const Duration(seconds: 1), (_) {
          if (_lastResumeTime != null) {
            setState(() {
              trackedTime =
                  _elapsedBeforePause +
                  DateTime.now().difference(_lastResumeTime!);
            });
          }
        });

        /// get real time location
        _locationSubscriber =
            Geolocator.getPositionStream(
              locationSettings: _locationSettings,
            ).listen(
              (Position newPosition) {
                // _currentPosition = newPosition;
                // print(_currentPosition);
                _latLngList.add(
                  LatLng(newPosition.latitude, newPosition.longitude),
                );

                if (_latLngList.length > 1) {
                  final previous = _latLngList[_latLngList.length - 2];
                  final current = _latLngList.last;

                  final distance = Geolocator.distanceBetween(
                    previous.latitude,
                    previous.longitude,
                    current.latitude,
                    current.longitude,
                  );

                  if (distance >= 3) {
                    trackedDistance += distance;
                  }
                }

                //print(_latLngList);
                setState(() {});
              },
              onError: (error) {
                print(error);
                isListening = false;
                setState(() {});
              },
            );

        ///This is for stopped tracking in 1 minute
        // Future.delayed(const Duration(minutes: 1), () {
        //   _locationSubscriber?.cancel();
        //   print("Tracking stopped");
        // });
      },
    );
  }

  String get formattedDistance {
    if (trackedDistance < 1000) {
      return "${trackedDistance.toStringAsFixed(0)} m";
    } else {
      return "${(trackedDistance / 1000).toStringAsFixed(2)} km";
    }
  }

  String get formattedTime {
    String twoDigits(int n) => n.toString().padLeft(2, '0');

    final hours = twoDigits(trackedTime.inHours);
    final minutes = twoDigits(trackedTime.inMinutes.remainder(60));
    final seconds = twoDigits(trackedTime.inSeconds.remainder(60));

    return "$hours:$minutes:$seconds";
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

        showLocationServiceEnableDialog(
          title: 'Location Service Disabled',
          content:
              "Your device Location/GPS is turned off.Please turn it on to use this Mapzy app.",
          onSuccess: _openLocationSettings,
        );
      }
    } else {
      /// if no, then request permission
      bool requestPermission = await _requestPermission();
      if (requestPermission) {
        onSuccess();
      } else {
        showLocationServiceEnableDialog(
          title: 'Location Permission Denied',
          content:
              "You denied Location permission.Please give location permission to use this Mapzy app.",
          onSuccess: _openAppSettings,
        );
      }
    }
  }

  Future<void> _openAppSettings() async {
    Geolocator.openAppSettings();
  }

  Future<void> _openLocationSettings() async {
    Geolocator.openLocationSettings();
  }

  void showLocationServiceEnableDialog({
    required String title,
    required String content,
    required VoidCallback onSuccess,
  }) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: Text(
          content,
          style: GoogleFonts.ubuntu(fontSize: 18, color: Colors.black),
        ),
        actions: [
          TextButton(
            onPressed: onSuccess,
            child: Text(
              "Turn On",
              style: GoogleFonts.ubuntu(fontSize: 16, color: Colors.blue),
            ),
          ),
        ],
      ),
    );
  }

  Future<bool> _isPermissionEnabled() async {
    LocationPermission permission = await Geolocator.checkPermission();
    return permission == .always || permission == .whileInUse;
  }

  Future<bool> _requestPermission() async {
    LocationPermission permission = await Geolocator.requestPermission();
    return permission == .always || permission == .whileInUse;
  }

  Future<void> _changeMode() async {
    setState(() {
      isDark = !isDark;
    });

    await _mapController?.setMapStyle(isDark ? darkStyle : lightStyle);
  }

  Future<void> loadStyle() async {
    darkStyle = await rootBundle.loadString("assets/map_styles/dark.json");

    lightStyle = await rootBundle.loadString("assets/map_styles/light.json");
  }

  @override
  void dispose() {
    _mapController?.dispose();
    _locationSubscriber?.cancel();
    _currentLocationSubscriber?.cancel();
    _trackingTimer?.cancel();
    _searchController.dispose();
    _compassSubscription?.cancel();
    super.dispose();
  }

  void _showBottomSheet() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return StatefulBuilder(
          builder: (context, bottomSetState) {
            return Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Map Type",
                    style: GoogleFonts.ubuntu(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 20),

                  GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: mapTypes.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 16,
                          mainAxisSpacing: 16,
                          mainAxisExtent: 170,
                        ),
                    itemBuilder: (context, index) {
                      final item = mapTypes[index];
                      final isSelected = item.type == selectedMap;

                      return InkWell(
                        borderRadius: BorderRadius.circular(16),
                        onTap: () {
                          setState(() {
                            selectedMap = item.type;
                          });

                          bottomSetState(() {});
                        },
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 250),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected
                                  ? Colors.blue
                                  : Colors.grey.shade300,
                              width: isSelected ? 2.5 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.grey.withOpacity(.15),
                                blurRadius: 6,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Column(
                            children: [
                              Expanded(
                                child: Stack(
                                  children: [
                                    ClipRRect(
                                      borderRadius: const BorderRadius.vertical(
                                        top: Radius.circular(15),
                                      ),
                                      child: Image.asset(
                                        item.image,
                                        width: double.infinity,
                                        fit: BoxFit.cover,
                                      ),
                                    ),

                                    if (isSelected)
                                      const Positioned(
                                        top: 8,
                                        right: 8,
                                        child: CircleAvatar(
                                          radius: 11,
                                          backgroundColor: Colors.blue,
                                          child: Icon(
                                            Icons.check,
                                            color: Colors.white,
                                            size: 15,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),

                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 10,
                                ),
                                child: Text(
                                  item.title,
                                  style: GoogleFonts.ubuntu(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: isSelected
                                        ? Colors.blue
                                        : Colors.black87,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }
}
