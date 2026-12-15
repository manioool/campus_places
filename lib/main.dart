import 'package:flutter/material.dart';
import 'screens/place_detail_preview.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const CampusPlacesApp());
}

class CampusPlacesApp extends StatelessWidget {
  const CampusPlacesApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Campus Places',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      home: const PlaceDetailPreviewScreen(),
    );
  }
}