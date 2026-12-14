import 'package:flutter/material.dart';
import '../models/place.dart';
import '../services/place_storage_service.dart';
import 'add_edit_place_screen.dart';

/// Temporary screen to test [AddEditPlaceScreen] in Add and Edit modes.
class AddEditPlacePreviewScreen extends StatefulWidget {
  const AddEditPlacePreviewScreen({super.key});

  @override
  State<AddEditPlacePreviewScreen> createState() =>
      _AddEditPlacePreviewScreenState();
}

class _AddEditPlacePreviewScreenState extends State<AddEditPlacePreviewScreen> {
  final PlaceStorageService _storage = PlaceStorageService();
  List<Place> _places = <Place>[];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadPlaces();
  }

  Future<void> _loadPlaces() async {
    final List<Place> loaded = await _storage.loadPlaces();
    if (!mounted) return;
    setState(() {
      _places = loaded;
      _loading = false;
    });
  }

  Future<void> _openForm({Place? existing}) async {
    final Place? result = await Navigator.of(context).push<Place>(
      MaterialPageRoute<Place>(
        builder: (_) => AddEditPlaceScreen(existingPlace: existing),
      ),
    );
    if (result == null) return;

    final List<Place> updated = existing == null
        ? <Place>[..._places, result]
        : _places.map((Place p) => p.id == result.id ? result : p).toList();

    await _storage.savePlaces(updated);
    if (!mounted) return;
    setState(() => _places = updated);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Feature 3: Add / Edit Form')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openForm(),
        icon: const Icon(Icons.add),
        label: const Text('Add Place'),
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
                    trailing: IconButton(
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _openForm(existing: place),
                    ),
                  ),
                );
              },
            ),
    );
  }
}