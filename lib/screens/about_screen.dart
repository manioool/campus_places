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
      roleTitle: 'List, Detail & Navigation',
      imageAsset: 'assets/team/umair.png',
      bio:
          'Built the places list, detail screen, and bottom navigation between screens.',
      responsibilities: <String>[
        'Places list grouped by category',
        'Place detail screen and favourite toggle',
        'Bottom navigation bar and screen routing',
      ],
    ),
    TeamMember(
      fullName: 'Muhammad Aqil Hakimi Bin Nazari',
      shortName: 'Aqil Hakimi',
      matricNo: '2312477',
      roleTitle: 'Add Form & Validation',
      imageAsset: 'assets/team/aqil.png',
      bio:
          'Built the add place form, validation checks, and IIUM building picker.',
      responsibilities: <String>[
        'Add place form fields and rating slider',
        'Required and length validation rules',
        'Searchable IIUM map building picker',
      ],
    ),
    TeamMember(
      fullName: 'Aiman Danial Bin Zainudin',
      shortName: 'Aiman Danial',
      matricNo: '2310765',
      roleTitle: 'Edit, Delete & Storage',
      imageAsset: 'assets/team/aiman.png',
      bio:
          'Built editing, delete confirmation popups, local saving, and app icon branding.',
      responsibilities: <String>[
        'Edit place flow and JSON model saving',
        'Delete confirmation dialog',
        'Local storage (shared_preferences) and app icon',
      ],
    ),
    TeamMember(
      fullName: 'Zaid Bin Shamsuddin',
      shortName: 'Zaid Shamsuddin',
      matricNo: '2318825',
      roleTitle: 'Search, Photos & Restart Check',
      imageAsset: 'assets/team/zaid.png',
      bio:
          'Built search, filters, sorting, photo attachments, home stats, and restart testing.',
      responsibilities: <String>[
        'Search, category/favourites filters, and sort menu',
        'Photo picker, gallery, and full-screen zoom viewer',
        'Home stats card, about/profile screens, and restart check',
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
                children: [
                  const Expanded(
                    child: Text(
                      'Group Emulator (Topic 12)',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  const Flexible(
                    child: Text(
                      'Tap member for details',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      softWrap: false,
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
                    subtitle: Text('${member.matricNo}\n${member.roleTitle}'),
                    isThreeLine: true,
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