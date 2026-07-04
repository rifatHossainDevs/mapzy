import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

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

  @override
  void initState() {
    super.initState();
    loadStyle();
  }

  MapTypeOption selectedMap = MapTypeOption.normal;
  bool isDark = false;

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: isDark ? Brightness.light : Brightness.dark,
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
              myLocationEnabled: true,
              myLocationButtonEnabled: true,
              onMapCreated: (GoogleMapController controller) async {
                _mapController = controller;

                await _mapController?.setMapStyle(
                  isDark ? darkStyle : lightStyle,
                );
              },

              /// Markers: It set a pin to specific location
              markers: <Marker>{
                Marker(
                  onTap: () {
                    print("Home tapped");
                  },
                  markerId: MarkerId("home"),
                  position: LatLng(23.808325987058403, 90.37642423063517),
                  icon: BitmapDescriptor.defaultMarkerWithHue(
                    BitmapDescriptor.hueBlue,
                  ),
                  infoWindow: InfoWindow(
                    title: "Home",
                    snippet: "This is my Home",
                    onTap: () {
                      print("Home Info window tapped");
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
                Marker(
                  onTap: () {
                    print("Office tapped");
                  },
                  markerId: MarkerId("office"),
                  position: LatLng(23.807919856745922, 90.38296647369862),
                  icon: BitmapDescriptor.defaultMarkerWithHue(
                    BitmapDescriptor.hueRed,
                  ),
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
              },

              polylines: <Polyline>{
                /// We can add many polyline
                Polyline(
                  polylineId: PolylineId("home_to_office"),
                  points: [
                    //home
                    LatLng(23.808325987058403, 90.37642423063517),
                    //office
                    LatLng(23.807919856745922, 90.38296647369862),
                    LatLng(23.810948319047448, 90.37813950330019),
                    LatLng(23.810881143347935, 90.38287226110697),
                    //home
                    LatLng(23.808325987058403, 90.37642423063517),
                  ],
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

                  hintStyle: TextStyle(color: Color(0xFFCFCFCF), fontSize: 18),
                  enabledBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.transparent, width: 1),
                    borderRadius: BorderRadius.circular(32),
                  ),

                  suffixIcon: Icon(Icons.keyboard_voice, color: Colors.white),

                  focusedBorder: OutlineInputBorder(
                    borderSide: BorderSide(color: Colors.transparent, width: 1),
                    borderRadius: BorderRadius.circular(32),
                  ),

                  focusColor: Colors.white,
                ),
              ),
            ),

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
  }

  void _updateCameraPosition() {
    /// this move camera without animation
    // _mapController.moveCamera(
    //   CameraUpdate.newCameraPosition(
    //     CameraPosition(target: LatLng(23.808307061524527, 90.37646746907932), zoom: 16),
    //   ),
    // );

    /// this move camera with animation
    _mapController?.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          zoom: 16,
          target: LatLng(23.808307061524527, 90.37646746907932),
        ),
      ),
      duration: Duration(milliseconds: 300),
    );
  }

  Future<void> _changeMode() async {
    setState(() {
      isDark = !isDark;
    });

    await _mapController?.setMapStyle(isDark ? darkStyle : lightStyle);
  }

  String? darkStyle;
  String? lightStyle;

  Future<void> loadStyle() async {
    darkStyle = await rootBundle.loadString("assets/map_styles/dark.json");

    lightStyle = await rootBundle.loadString("assets/map_styles/light.json");
  }

  @override
  void dispose() {
    _mapController?.dispose();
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
