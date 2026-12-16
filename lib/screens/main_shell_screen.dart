import 'package:flutter/material.dart';
import '../models/place.dart';
import '../services/place_image_service.dart';
import '../services/place_storage_service.dart';
import 'about_screen.dart';
import 'add_edit_place_screen.dart';
import 'home_screen.dart';
import 'place_detail_screen.dart';
import 'place_list_screen.dart';

/// Root navigation shell managing persistent [Place] state and connecting
/// Home, Places, Favourites, About, Detail, and Add/Edit screens.
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  final PlaceStorageService _storage = PlaceStorageService();
  final PlaceImageService _imageService = PlaceImageService();

  List<Place> _places = <Place>[];
  bool _isLoading = true;
  int _selectedIndex = 0;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadInitialPlaces();
  }

  Future<void> _loadInitialPlaces() async {
    final List<Place> loaded = await _storage.loadPlaces();
    if (!mounted) return;
    setState(() {
      _places = loaded;
      _isLoading = false;
    });
  }

  Future<void> _saveAndRefresh(List<Place> updated) async {
    await _storage.savePlaces(updated);
    if (!mounted) return;
    setState(() {
      _places = updated;
    });
  }

  Future<void> _openAddPlace() async {
    final Place? created = await Navigator.of(context).push<Place>(
      MaterialPageRoute<Place>(
        builder: (_) => const AddEditPlaceScreen(),
      ),
    );
    if (created == null) return;

    await _saveAndRefresh(<Place>[..._places, created]);
  }

  Future<void> _openEditPlace(Place target) async {
    final Place? edited = await Navigator.of(context).push<Place>(
      MaterialPageRoute<Place>(
        builder: (_) => AddEditPlaceScreen(existingPlace: target),
      ),
    );
    if (edited == null) return;

    final List<Place> updated = _places
        .map((Place p) => p.id == edited.id ? edited : p)
        .toList();
    await _saveAndRefresh(updated);
  }

  Future<void> _deletePlace(Place target) async {
    final List<Place> updated =
        _places.where((Place p) => p.id != target.id).toList();
    await _saveAndRefresh(updated);
    // Clean up the deleted place's photo files after the list is saved.
    await _imageService.deleteImages(target.imagePaths);
  }

  Future<void> _updateImages(int placeId, List<String> imagePaths) async {
    final List<Place> updated = _places.map((Place p) {
      if (p.id != placeId) return p;
      return p.copyWith(imagePaths: imagePaths);
    }).toList();
    await _saveAndRefresh(updated);
  }

  Future<void> _toggleFavourite(int placeId) async {
    final List<Place> updated = _places.map((Place p) {
      if (p.id != placeId) return p;
      return p.copyWith(isFavourite: !p.isFavourite);
    }).toList();
    await _saveAndRefresh(updated);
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
                await _openEditPlace(current);
                setDetailState(() {});
              },
              onDeleteConfirmed: () async {
                await _deletePlace(current);
              },
              onImagesChanged: (List<String> imagePaths) async {
                await _updateImages(current.id, imagePaths);
                setDetailState(() {});
              },
              imageService: _imageService,
            );
          },
        ),
      ),
    );
  }

  void _navigateToList(String query, {bool favouritesOnly = false}) {
    setState(() {
      _searchQuery = query;
      _selectedIndex = favouritesOnly ? 2 : 1;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final List<Widget> screens = <Widget>[
      HomeScreen(
        places: _places,
        onNavigateToList: _navigateToList,
        onAddPlace: _openAddPlace,
      ),
      PlaceListScreen(
        key: ValueKey<String>('places_$_searchQuery'),
        places: _places,
        initialSearchQuery: _searchQuery,
        onlyFavourites: false,
        onAddPlace: _openAddPlace,
        onOpenDetail: _openDetail,
        onEditPlace: _openEditPlace,
        onDeletePlace: _deletePlace,
      ),
      PlaceListScreen(
        key: const ValueKey<String>('favourites_tab'),
        places: _places,
        onlyFavourites: true,
        onAddPlace: _openAddPlace,
        onOpenDetail: _openDetail,
        onEditPlace: _openEditPlace,
        onDeletePlace: _deletePlace,
      ),
      const AboutScreen(),
    ];

    return Scaffold(
      body: screens[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (int index) {
          setState(() {
            if (index == 1) {
              _searchQuery = '';
            }
            _selectedIndex = index;
          });
        },
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.place_outlined),
            selectedIcon: Icon(Icons.place),
            label: 'Places',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_outline),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favourites',
          ),
          NavigationDestination(
            icon: Icon(Icons.info_outline),
            selectedIcon: Icon(Icons.info),
            label: 'About',
          ),
        ],
      ),
    );
  }
}