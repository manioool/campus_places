import 'package:flutter/material.dart';
import '../models/place.dart';
import '../services/place_storage_service.dart';
import 'add_edit_place_screen.dart';
import 'place_detail_screen.dart';
import 'place_list_screen.dart';

/// Temporary preview screen to test [PlaceListScreen] end-to-end with
/// persistent storage, add/edit form, and detail view.
class PlaceListPreviewScreen extends StatefulWidget {
  const PlaceListPreviewScreen({super.key});

  @override
  State<PlaceListPreviewScreen> createState() => _PlaceListPreviewScreenState();
}

class _PlaceListPreviewScreenState extends State<PlaceListPreviewScreen> {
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

  Future<void> _persist(List<Place> updated) async {
    await _storage.savePlaces(updated);
    if (!mounted) return;
    setState(() => _places = updated);
  }

  Future<void> _addPlace() async {
    final Place? created = await Navigator.of(context).push<Place>(
      MaterialPageRoute<Place>(
        builder: (_) => const AddEditPlaceScreen(),
      ),
    );
    if (created == null) return;
    await _persist(<Place>[..._places, created]);
  }

  Future<void> _editPlace(Place target) async {
    final Place? updatedItem = await Navigator.of(context).push<Place>(
      MaterialPageRoute<Place>(
        builder: (_) => AddEditPlaceScreen(existingPlace: target),
      ),
    );
    if (updatedItem == null) return;
    final List<Place> updatedList = _places
        .map((Place p) => p.id == updatedItem.id ? updatedItem : p)
        .toList();
    await _persist(updatedList);
  }

  Future<void> _deletePlace(Place target) async {
    final List<Place> updatedList =
        _places.where((Place p) => p.id != target.id).toList();
    await _persist(updatedList);
  }

  Future<void> _toggleFavourite(int placeId) async {
    final List<Place> updatedList = _places.map((Place p) {
      if (p.id != placeId) return p;
      return p.copyWith(isFavourite: !p.isFavourite);
    }).toList();
    await _persist(updatedList);
  }

  void _openDetail(Place selected) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => StatefulBuilder(
          builder: (BuildContext context, StateSetter setDetailState) {
            final Place current = _places.firstWhere(
              (Place p) => p.id == selected.id,
              orElse: () => selected,
            );

            return PlaceDetailScreen(
              place: current,
              onToggleFavourite: () async {
                await _toggleFavourite(current.id);
                setDetailState(() {});
              },
              onEdit: () async {
                await _editPlace(current);
                setDetailState(() {});
              },
              onDeleteConfirmed: () async {
                await _deletePlace(current);
              },
            );
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return PlaceListScreen(
      places: _places,
      onAddPlace: _addPlace,
      onOpenDetail: _openDetail,
      onEditPlace: _editPlace,
      onDeletePlace: _deletePlace,
    );
  }
}