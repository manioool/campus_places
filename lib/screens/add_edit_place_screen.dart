import 'package:flutter/material.dart';
import '../models/place.dart';

/// Form screen used both to create a new [Place] and to edit an existing one.
///
/// Pops and returns the validated [Place] when saved, or `null` if cancelled.
class AddEditPlaceScreen extends StatefulWidget {
  final Place? existingPlace;

  const AddEditPlaceScreen({
    super.key,
    this.existingPlace,
  });

  @override
  State<AddEditPlaceScreen> createState() => _AddEditPlaceScreenState();
}

class _AddEditPlaceScreenState extends State<AddEditPlaceScreen> {
  static const List<String> _categories = <String>[
    'Cafes',
    'Study Areas',
    'Recreation',
    'Prayer & Rest',
    'Other',
  ];

  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _buildingController;
  late final TextEditingController _locationController;
  late final TextEditingController _notesController;

  late String _selectedCategory;
  late double _rating;

  bool get _isEditing => widget.existingPlace != null;

  @override
  void initState() {
    super.initState();
    final Place? place = widget.existingPlace;

    _nameController = TextEditingController(text: place?.name ?? '');
    _selectedCategory =
        (place != null && _categories.contains(place.category))
            ? place.category
            : _categories.first;
    _buildingController = TextEditingController(text: place?.building ?? '');
    _locationController = TextEditingController(text: place?.location ?? '');
    _rating = (place?.rating ?? 4.0).clamp(1.0, 5.0);
    _notesController = TextEditingController(text: place?.notes ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _buildingController.dispose();
    _locationController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  /// Validates all form fields and returns a new or updated [Place] object.
  void _handleSave() {
    if (!_formKey.currentState!.validate()) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please fix the highlighted fields before saving.'),
        ),
      );
      return;
    }

    final Place savedPlace = Place(
      id: widget.existingPlace?.id ?? DateTime.now().millisecondsSinceEpoch,
      name: _nameController.text.trim(),
      category: _selectedCategory,
      building: _buildingController.text.trim(),
      location: _locationController.text.trim(),
      rating: double.parse(_rating.toStringAsFixed(1)),
      notes: _notesController.text.trim(),
      isFavourite: widget.existingPlace?.isFavourite ?? false,
    );

    Navigator.of(context).pop(savedPlace);
  }

  String? _validateName(String? value) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Place name is required.';
    }
    if (trimmed.length < 3) {
      return 'Place name must be at least 3 characters.';
    }
    if (trimmed.length > 60) {
      return 'Place name must be 60 characters or fewer.';
    }
    return null;
  }

  String? _validateBuilding(String? value) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Building is required.';
    }
    if (trimmed.length < 2) {
      return 'Building must be at least 2 characters.';
    }
    return null;
  }

  String? _validateLocation(String? value) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.isEmpty) {
      return 'Location / floor is required.';
    }
    if (trimmed.length < 2) {
      return 'Location must be at least 2 characters.';
    }
    return null;
  }

  String? _validateNotes(String? value) {
    final String trimmed = value?.trim() ?? '';
    if (trimmed.length > 250) {
      return 'Notes cannot exceed 250 characters.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Place' : 'Add Place'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Place Name *',
                    hintText: 'e.g., Kulliyyah Cafe',
                    prefixIcon: Icon(Icons.place_outlined),
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: _validateName,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _selectedCategory,
                  decoration: const InputDecoration(
                    labelText: 'Category *',
                    prefixIcon: Icon(Icons.category_outlined),
                    border: OutlineInputBorder(),
                  ),
                  items: _categories
                      .map(
                        (String category) => DropdownMenuItem<String>(
                          value: category,
                          child: Text(category),
                        ),
                      )
                      .toList(),
                  onChanged: (String? value) {
                    if (value != null) {
                      setState(() => _selectedCategory = value);
                    }
                  },
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _buildingController,
                  decoration: const InputDecoration(
                    labelText: 'Building *',
                    hintText: 'e.g., Block A',
                    prefixIcon: Icon(Icons.apartment_outlined),
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: _validateBuilding,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Location / Floor *',
                    hintText: 'e.g., Level 2, Near Lift',
                    prefixIcon: Icon(Icons.room_outlined),
                    border: OutlineInputBorder(),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: _validateLocation,
                ),
                const SizedBox(height: 18),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: <Widget>[
                    Text(
                      'Rating',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '${_rating.toStringAsFixed(1)} / 5.0',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
                Slider(
                  value: _rating,
                  min: 1.0,
                  max: 5.0,
                  divisions: 8,
                  label: _rating.toStringAsFixed(1),
                  onChanged: (double value) {
                    setState(() => _rating = value);
                  },
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _notesController,
                  maxLines: 3,
                  decoration: const InputDecoration(
                    labelText: 'Notes',
                    hintText: 'Any tips about seating, power sockets, or hours...',
                    alignLabelWithHint: true,
                    border: OutlineInputBorder(),
                  ),
                  validator: _validateNotes,
                ),
                const SizedBox(height: 24),
                Row(
                  children: <Widget>[
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Cancel'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton(
                        onPressed: _handleSave,
                        child: const Text('Save'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}