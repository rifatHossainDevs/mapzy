import 'package:flutter/material.dart';

import 'model/map_type.dart';

const List<MapTypeModel> mapTypes = [
  MapTypeModel(
    title: "Default",
    image: "assets/images/static.png",
    type: MapTypeOption.normal,
  ),
  MapTypeModel(
    title: "Hybrid",
    image: "assets/images/hybid.png",
    type: MapTypeOption.hybrid,
  ),
  MapTypeModel(
    title: "Satellite",
    image: "assets/images/satelite.png",
    type: MapTypeOption.satellite,
  ),
  MapTypeModel(
    title: "Terrain",
    image: "assets/images/terrain.png",
    type: MapTypeOption.terrain,
  ),
];

void showMessage(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
}
