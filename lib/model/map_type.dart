class MapTypeModel {
  final String title;
  final String image;
  final MapTypeOption type;

  const MapTypeModel({
    required this.title,
    required this.image,
    required this.type,
  });
}

enum MapTypeOption {
  normal,
  satellite,
  terrain,
  hybrid,
}