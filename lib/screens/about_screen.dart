import 'package:flutter/material.dart';

/// Displays course, app purpose, and Group Emulator team member details.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('About Campus Places'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              Card(
                elevation: 0,
                color: colorScheme.surfaceContainerLow,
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
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.asset(
                              'assets/icon/app_icon.png',
                              width: 44,
                              height: 44,
                              fit: BoxFit.cover,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Campus Places',
                            style: textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 10),
                      const Text(
                        'An offline-ready IIUM Gombak campus directory for saving, rating, filtering, and organizing study areas, cafes, prayer spaces, and recreation spots.',
                      ),
                      const Divider(height: 24),
                      const Text('Course: CSCI 4311 – Mobile Application Development'),
                      const SizedBox(height: 4),
                      const Text('Section: 1 (Semester 1, 2026/2027)'),
                      const SizedBox(height: 4),
                      const Text('Lecturer: Mr. Ahammad Ali Poyilikandiyil'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'Group Emulator (Topic 12)',
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Card(
                child: ListTile(
                  leading: Icon(Icons.person_outline),
                  title: Text('Muhammad Umair Asyraaf Bin Samsuri'),
                  subtitle: Text('2317901 • Home Screen & Navigation'),
                ),
              ),
              const Card(
                child: ListTile(
                  leading: Icon(Icons.person_outline),
                  title: Text('Muhammad Aqil Hakimi Bin Nazari'),
                  subtitle: Text('2312477 • Add/Edit Form & Validation'),
                ),
              ),
              const Card(
                child: ListTile(
                  leading: Icon(Icons.person_outline),
                  title: Text('Aiman Danial Bin Zainudin'),
                  subtitle: Text('2310765 • Place List, Grouping & Delete'),
                ),
              ),
              const Card(
                child: ListTile(
                  leading: Icon(Icons.person_outline),
                  title: Text('Zaid Bin Shamsuddin'),
                  subtitle: Text('2318825 • Place Detail & Search/Filter'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}