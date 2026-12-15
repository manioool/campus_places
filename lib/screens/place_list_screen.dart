import 'package:flutter/material.dart';
import '../models/place.dart';
import '../widgets/rating_pill.dart';

/// Sorting options supported on [PlaceListScreen] (Extension E2).
enum PlaceSortOption {
  highestRating,
  alphabetical,
}

/// Displays campus places grouped by category with real-time search,
/// category/favourites filtering, rating/alphabetical sorting, and CRUD actions.
class PlaceListScreen extends StatefulWidget {
  final List<Place> places;
  final String initialSearchQuery;
  final String initialCategory;
  final bool onlyFavourites;
  final VoidCallback onAddPlace;
  final ValueChanged<Place> onOpenDetail;
  final ValueChanged<Place> onEditPlace;
  final ValueChanged<Place> onDeletePlace;

  const PlaceListScreen({
    super.key,
    required this.places,
    this.initialSearchQuery = '',
    this.initialCategory = 'All',
    this.onlyFavourites = false,
    required this.onAddPlace,
    required this.onOpenDetail,
    required this.onEditPlace,
    required this.onDeletePlace,
  });

  @override
  State<PlaceListScreen> createState() => _PlaceListScreenState();
}

class _PlaceListScreenState extends State<PlaceListScreen> {
  static const List<String> _filterCategories = <String>[
    'All',
    'Cafes',
    'Study Areas',
    'Recreation',
    'Prayer & Rest',
    'Other',
  ];

  late final TextEditingController _searchController;
  late String _selectedCategory;
  late bool _favouritesOnly;
  PlaceSortOption _sortOption = PlaceSortOption.highestRating;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.initialSearchQuery);
    _selectedCategory = _filterCategories.contains(widget.initialCategory)
        ? widget.initialCategory
        : 'All';
    _favouritesOnly = widget.onlyFavourites;
  }

  @override
  void didUpdateWidget(covariant PlaceListScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.initialSearchQuery != oldWidget.initialSearchQuery &&
        widget.initialSearchQuery != _searchController.text) {
      _searchController.text = widget.initialSearchQuery;
    }
    if (widget.initialCategory != oldWidget.initialCategory) {
      _selectedCategory = _filterCategories.contains(widget.initialCategory)
          ? widget.initialCategory
          : 'All';
    }
    if (widget.onlyFavourites != oldWidget.onlyFavourites) {
      _favouritesOnly = widget.onlyFavourites;
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Filters places by search query, favourites flag, and category, then sorts.
  List<Place> get _filteredAndSortedPlaces {
    final String query = _searchController.text.trim().toLowerCase();

    final List<Place> filtered = widget.places.where((Place place) {
      if (_favouritesOnly && !place.isFavourite) {
        return false;
      }

      if (_selectedCategory != 'All' &&
          place.category.toLowerCase() != _selectedCategory.toLowerCase()) {
        return false;
      }

      if (query.isNotEmpty) {
        final bool matchesName = place.name.toLowerCase().contains(query);
        final bool matchesBuilding =
            place.building.toLowerCase().contains(query);
        final bool matchesLocation =
            place.location.toLowerCase().contains(query);
        final bool matchesNotes = place.notes.toLowerCase().contains(query);
        final bool matchesCategory =
            place.category.toLowerCase().contains(query);

        if (!matchesName &&
            !matchesBuilding &&
            !matchesLocation &&
            !matchesNotes &&
            !matchesCategory) {
          return false;
        }
      }

      return true;
    }).toList();

    filtered.sort((Place a, Place b) {
      if (_sortOption == PlaceSortOption.highestRating) {
        final int ratingComparison = b.rating.compareTo(a.rating);
        if (ratingComparison != 0) {
          return ratingComparison;
        }
      }
      return a.name.toLowerCase().compareTo(b.name.toLowerCase());
    });

    return filtered;
  }

  /// Groups filtered places by category while preserving insertion order.
  Map<String, List<Place>> _groupByCategory(List<Place> places) {
    final Map<String, List<Place>> grouped = <String, List<Place>>{};
    for (final Place place in places) {
      grouped.putIfAbsent(place.category, () => <Place>[]).add(place);
    }
    return grouped;
  }

  /// Shows a confirmation dialog before calling [widget.onDeletePlace].
  Future<void> _confirmDelete(Place place) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: Icon(
            Icons.warning_amber_rounded,
            color: Theme.of(dialogContext).colorScheme.error,
          ),
          title: const Text('Delete Campus Place?'),
          content: Text(
            'Are you sure you want to delete "${place.name}"?',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: Theme.of(dialogContext).colorScheme.error,
                foregroundColor: Theme.of(dialogContext).colorScheme.onError,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed == true) {
      widget.onDeletePlace(place);
    }
  }

  void _clearFilters() {
    _searchController.clear();
    setState(() {
      _selectedCategory = 'All';
      _favouritesOnly = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Place> visiblePlaces = _filteredAndSortedPlaces;
    final Map<String, List<Place>> groupedPlaces = _groupByCategory(visiblePlaces);
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(_favouritesOnly ? 'Favourite Places' : 'All Places'),
        actions: <Widget>[
          PopupMenuButton<PlaceSortOption>(
            tooltip: 'Sort places',
            initialValue: _sortOption,
            icon: const Icon(Icons.sort),
            onSelected: (PlaceSortOption selected) {
              setState(() => _sortOption = selected);
            },
            itemBuilder: (BuildContext context) => const <PopupMenuEntry<PlaceSortOption>>[
              PopupMenuItem<PlaceSortOption>(
                value: PlaceSortOption.highestRating,
                child: Text('Sort: Highest Rating'),
              ),
              PopupMenuItem<PlaceSortOption>(
                value: PlaceSortOption.alphabetical,
                child: Text('Sort: Alphabetical (A–Z)'),
              ),
            ],
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: widget.onAddPlace,
        icon: const Icon(Icons.add),
        label: const Text('Add'),
      ),
      body: SafeArea(
        child: Column(
          children: <Widget>[
            // Real-time search bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: 'Search name, building, or notes...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.clear),
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                        ),
                  border: const OutlineInputBorder(),
                ),
              ),
            ),

            // Favourites & category filter chips
            SizedBox(
              height: 44,
              child: ListView.separated(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                itemCount: _filterCategories.length + 1,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (BuildContext context, int index) {
                  if (index == 0) {
                    return FilterChip(
                      selected: _favouritesOnly,
                      avatar: const Icon(Icons.favorite, size: 16),
                      label: const Text('Favourites'),
                      onSelected: (bool selected) {
                        setState(() => _favouritesOnly = selected);
                      },
                    );
                  }

                  final String category = _filterCategories[index - 1];
                  return ChoiceChip(
                    selected: !_favouritesOnly && _selectedCategory == category,
                    label: Text(category),
                    onSelected: (_) {
                      setState(() {
                        _favouritesOnly = false;
                        _selectedCategory = category;
                      });
                    },
                  );
                },
              ),
            ),
            const SizedBox(height: 8),

            // Grouped list or empty state
            Expanded(
              child: groupedPlaces.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            Icon(
                              Icons.search_off_rounded,
                              size: 48,
                              color: colorScheme.outline,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'No matching campus places found.',
                              style: textTheme.titleMedium,
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Try clearing your search or switching category filters.',
                              style: textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 16),
                            OutlinedButton.icon(
                              onPressed: _clearFilters,
                              icon: const Icon(Icons.refresh),
                              label: const Text('Reset Filters'),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                      itemCount: groupedPlaces.keys.length,
                      itemBuilder: (BuildContext context, int groupIndex) {
                        final String categoryName =
                            groupedPlaces.keys.elementAt(groupIndex);
                        final List<Place> categoryItems =
                            groupedPlaces[categoryName]!;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Padding(
                              padding: const EdgeInsets.only(
                                top: 10,
                                bottom: 6,
                              ),
                              child: Row(
                                children: <Widget>[
                                  Text(
                                    '• $categoryName',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.bold,
                                      color: colorScheme.primary,
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    '(${categoryItems.length})',
                                    style: textTheme.bodyMedium?.copyWith(
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ...categoryItems.map(
                              (Place place) => Card(
                                margin: const EdgeInsets.only(bottom: 8),
                                child: ListTile(
                                  contentPadding: const EdgeInsets.only(
                                    left: 16,
                                    right: 4,
                                  ),
                                  title: Text(
                                    place.name,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                  subtitle: Text(
                                    '${place.building} • ${place.location}',
                                  ),
                                  trailing: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      if (place.isFavourite)
                                        const Padding(
                                          padding: EdgeInsets.only(right: 4),
                                          child: Icon(
                                            Icons.favorite_rounded,
                                            size: 16,
                                            color: Colors.redAccent,
                                          ),
                                        ),
                                      RatingPill(
                                        rating: place.rating,
                                        compact: true,
                                      ),
                                      IconButton(
                                        tooltip: 'Edit',
                                        icon: const Icon(Icons.edit_outlined),
                                        onPressed: () =>
                                            widget.onEditPlace(place),
                                      ),
                                      IconButton(
                                        tooltip: 'Delete',
                                        icon: const Icon(Icons.delete_outline),
                                        onPressed: () => _confirmDelete(place),
                                      ),
                                    ],
                                  ),
                                  onTap: () => widget.onOpenDetail(place),
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}