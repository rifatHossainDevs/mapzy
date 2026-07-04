import 'package:flutter/material.dart';
import 'package:mapzy/ui/screens/map_screen.dart';
import 'package:mapzy/ui/screens/my_Location.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Mapzy',
      home: MyLocation(),
      theme: ThemeData(),
    );
  }
}
