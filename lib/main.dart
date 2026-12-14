import 'package:flutter/material.dart';
import 'models/place.dart';
import 'services/place_storage_service.dart';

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
      home: const _StorageTestScreen(),
    );
  }
}

/// Temporary screen to verify Feature 1 (Place model + shared_preferences storage).
class _StorageTestScreen extends StatefulWidget {
  const _StorageTestScreen();

  @override
  State<_StorageTestScreen> createState() => _StorageTestScreenState();
}

class _StorageTestScreenState extends State<_StorageTestScreen> {
  final PlaceStorageService _storage = PlaceStorageService();
  List<Place> _places = <Place>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final List<Place> items = await _storage.loadPlaces();
    if (!mounted) return;
    setState(() {
      _places = items;
      _loading = false;
    });
  }

  Future<void> _addSamplePlace() async {
    final Place newPlace = Place(
      id: DateTime.now().millisecondsSinceEpoch,
      name: 'Test Spot #${_places.length + 1}',
      category: 'Study Areas',
      building: 'KICT',
      location: 'Level 3',
      rating: 4.5,
      notes: 'Added to verify persistence across app restarts.',
    );

    final List<Place> updated = <Place>[..._places, newPlace];
    await _storage.savePlaces(updated);
    setState(() => _places = updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Feature 1: Storage Check')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addSamplePlace,
        icon: const Icon(Icons.add),
        label: const Text('Test Save'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _places.length,
              itemBuilder: (BuildContext context, int index) {
                final Place place = _places[index];
                return Card(
                  child: ListTile(
                    title: Text(place.name),
                    subtitle: Text('${place.category} • ${place.building}'),
                    trailing: Text('★ ${place.rating.toStringAsFixed(1)}'),
                  ),
                );
              },
            ),
    );
  }
}