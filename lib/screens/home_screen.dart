import 'package:flutter/material.dart';
import '../models/place.dart';

/// Main landing screen featuring a quick search bar, navigation actions to
/// Browse All Places and Favourites, and a live Campus Stats summary card (E3).
class HomeScreen extends StatefulWidget {
  final List<Place> places;
  final void Function(String query, {bool favouritesOnly}) onNavigateToList;
  final VoidCallback onAddPlace;

  const HomeScreen({
    super.key,
    required this.places,
    required this.onNavigateToList,
    required this.onAddPlace,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _submitSearch() {
    widget.onNavigateToList(_searchController.text.trim());
  }

  @override
  Widget build(BuildContext context) {
    final int totalSaved = widget.places.length;
    final int totalFavourites =
        widget.places.where((Place p) => p.isFavourite).length;
    final int totalCategories =
        widget.places.map((Place p) => p.category).toSet().length;

    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: <Widget>[
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.asset(
                'assets/icon/app_icon.png',
                width: 28,
                height: 28,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Campus Places'),
          ],
        ),
      ),

      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Text(
                'Discover IIUM Gombak',
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Find study lounges, cafes, prayer spots, and recreation areas across campus.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 16),

              // Quick search bar forwarding query to PlaceListScreen
              TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: (_) => _submitSearch(),
                decoration: InputDecoration(
                  hintText: 'Search places, buildings, or notes...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    tooltip: 'Search',
                    icon: const Icon(Icons.arrow_forward),
                    onPressed: _submitSearch,
                  ),
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 20),

              // Primary navigation buttons
              FilledButton.icon(
                onPressed: () => widget.onNavigateToList(''),
                icon: const Icon(Icons.explore_outlined),
                label: const Text('Browse All Places'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: () =>
                    widget.onNavigateToList('', favouritesOnly: true),
                icon: const Icon(Icons.favorite_outline),
                label: const Text('Favourites'),
              ),
              const SizedBox(height: 12),
              OutlinedButton.icon(
                onPressed: widget.onAddPlace,
                icon: const Icon(Icons.add_location_alt_outlined),
                label: const Text('Add New Campus Place'),
              ),
              const SizedBox(height: 24),

              // Extension E3: Live Campus Stats Card
              Card(
                elevation: 0,
                color: colorScheme.secondaryContainer.withValues(alpha: 0.45),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: colorScheme.outlineVariant),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Icon(
                            Icons.insights_rounded,
                            color: colorScheme.primary,
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Campus Places Summary',
                            style: textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: <Widget>[
                          Expanded(
                            child: _StatTile(
                              label: 'Total places saved',
                              value: '$totalSaved',
                              icon: Icons.place_outlined,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatTile(
                              label: 'Favourites',
                              value: '$totalFavourites',
                              icon: Icons.favorite_rounded,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _StatTile(
                              label: 'Categories',
                              value: '$totalCategories',
                              icon: Icons.category_outlined,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  final IconData icon;

  const _StatTile({
    required this.label,
    required this.value,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: <Widget>[
          Icon(icon, size: 20, color: colorScheme.primary),
          const SizedBox(height: 6),
          Text(
            value,
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: textTheme.labelSmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }
}