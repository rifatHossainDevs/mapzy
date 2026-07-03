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
  late GoogleMapController _mapController;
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
                    content: Text("${latLng.latitude}, ${latLng.longitude}"),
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

                await _mapController.setMapStyle(
                  isDark ? darkStyle : lightStyle,
                );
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

            /// Map type
            Positioned(
              right: 6,
              top: 104,
              child: GestureDetector(
                onTap: _showBottomSheet,
                child: Card(
                  shape: CircleBorder(),
                  elevation: 6,
                  color: Colors.white,
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(Icons.menu_open, color: Colors.black, size: 20),
                  ),
                ),
              ),
            ),

            /// Mode change
            Positioned(
              right: 6,
              top: 152,
              child: GestureDetector(
                onTap: _changeMode,
                child: Card(
                  shape: CircleBorder(),
                  elevation: 6,
                  color: Colors.white,
                  child: SizedBox(
                    width: 36,
                    height: 36,
                    child: Icon(Icons.lightbulb, color: Colors.black, size: 20),
                  ),
                ),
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
    // _controller.moveCamera(
    //   CameraUpdate.newCameraPosition(
    //     CameraPosition(target: LatLng(23.808307061524527, 90.37646746907932)),
    //   ),
    // );

    /// this move camera with animation
    _mapController.animateCamera(
      CameraUpdate.newCameraPosition(
        CameraPosition(
          zoom: 16,
          target: LatLng(23.808307061524527, 90.37646746907932),
        ),
      ),
    );
  }

  Future<void> _changeMode() async {
    setState(() {
      isDark = !isDark;
    });

    await _mapController.setMapStyle(isDark ? darkStyle : lightStyle);
  }

  String? darkStyle;
  String? lightStyle;

  Future<void> loadStyle() async {
    darkStyle = await rootBundle.loadString("assets/map_styles/dark.json");

    lightStyle = await rootBundle.loadString("assets/map_styles/light.json");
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
