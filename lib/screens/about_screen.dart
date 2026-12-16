import 'package:flutter/material.dart';
import 'member_profile_screen.dart';

/// Displays course details, app summary, and tappable Group Emulator member cards.
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const List<TeamMember> _teamMembers = <TeamMember>[
    TeamMember(
      fullName: 'Muhammad Umair Asyraaf Bin Samsuri',
      shortName: 'Umair Asyraaf',
      matricNo: '2317901',
      roleTitle: 'Home Screen & Navigation Lead',
      imageAsset: 'assets/team/umair.png',
      bio:
          'Designed the landing dashboard experience, quick search handoff, and multi-screen navigation shell connecting all core tabs.',
      responsibilities: <String>[
        'HomeScreen layout, quick search bar & action buttons',
        'Live Campus Places Summary stats card (Extension E3)',
        'MainShellScreen bottom NavigationBar & state coordination',
      ],
    ),
    TeamMember(
      fullName: 'Muhammad Aqil Hakimi Bin Nazari',
      shortName: 'Aqil Hakimi',
      matricNo: '2312477',
      roleTitle: 'Add / Edit Form & Validation Lead',
      imageAsset: 'assets/team/aqil.png',
      bio:
          'Built the dual-mode Add/Edit Place form with multi-rule validation and an interactive IIUM Gombak campus building picker.',
      responsibilities: <String>[
        'AddEditPlaceScreen form fields & rating slider (1.0–5.0)',
        'Multi-rule form validation (required & character length rules)',
        'Searchable IIUM Gombak map bottom-sheet building selector',
      ],
    ),
    TeamMember(
      fullName: 'Aiman Danial Bin Zainudin',
      shortName: 'Aiman Danial',
      matricNo: '2310765',
      roleTitle: 'Place List, Grouping & Storage Lead',
      imageAsset: 'assets/team/aiman.png',
      bio:
          'Engineered the category-grouped Place List view, local JSON persistence service, custom branding, and delete confirmation flow.',
      responsibilities: <String>[
        'Place model JSON serialization & SharedPreferencesAsync persistence',
        'PlaceListScreen grouped by category with edit & delete confirmation',
        'Reusable RatingPill widget & custom app icon branding',
      ],
    ),
    TeamMember(
      fullName: 'Zaid Bin Shamsuddin',
      shortName: 'Zaid Shamsuddin',
      matricNo: '2318825',
      roleTitle: 'Place Detail, Search & Filter Lead',
      imageAsset: 'assets/team/zaid.png',
      bio:
          'Developed the Place Detail screen, real-time multi-field search filtering, category/favourites chips, and sorting menu.',
      responsibilities: <String>[
        'PlaceDetailScreen info card, Edit/Delete actions & confirmation dialog',
        'Favourites toggle & Favourites filter chip (Extension E1)',
        'Real-time search & Highest Rating / A–Z sort menu (Extension E2)',
      ],
    ),
  ];

  void _openMemberProfile(BuildContext context, TeamMember member) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => MemberProfileScreen(member: member),
      ),
    );
  }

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
                      const Text(
                        'Course: CSCI 4311 – Mobile Application Development',
                      ),
                      const SizedBox(height: 4),
                      const Text('Section: 1 (Semester 1, 2026/2027)'),
                      const SizedBox(height: 4),
                      const Text('Lecturer: Mr. Ahammad Ali Poyilikandiyil'),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Text(
                    'Group Emulator (Topic 12)',
                    style: textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Tap member for details',
                    style: textTheme.labelSmall?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ..._teamMembers.map(
                (TeamMember member) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    leading: Hero(
                      tag: 'member_avatar_${member.matricNo}',
                      child: MemberAvatar(member: member, radius: 24),
                    ),
                    title: Text(
                      member.fullName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      '${member.matricNo} •${member.roleTitle}',
                    ),
                    trailing: const Icon(Icons.chevron_right_rounded),
                    onTap: () => _openMemberProfile(context, member),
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
