import 'package:flutter/material.dart';

/// Immutable data holder for a Group Emulator team member.
class TeamMember {
  final String fullName;
  final String shortName;
  final String matricNo;
  final String roleTitle;
  final String imageAsset;
  final String bio;
  final List<String> responsibilities;

  const TeamMember({
    required this.fullName,
    required this.shortName,
    required this.matricNo,
    required this.roleTitle,
    required this.imageAsset,
    required this.bio,
    required this.responsibilities,
  });
}

/// Reusable circular avatar that loads [imageAsset] and gracefully falls back
/// to initials if the image file has not been added yet.
class MemberAvatar extends StatelessWidget {
  final TeamMember member;
  final double radius;

  const MemberAvatar({
    super.key,
    required this.member,
    required this.radius,
  });

  String get _initials {
    final List<String> parts = member.shortName.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    return member.shortName.isNotEmpty
        ? member.shortName[0].toUpperCase()
        : '?';
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final double diameter = radius * 2;

    return CircleAvatar(
      radius: radius,
      backgroundColor: colorScheme.primaryContainer,
      child: ClipOval(
        child: Image.asset(
          member.imageAsset,
          width: diameter,
          height: diameter,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => Center(
            child: Text(
              _initials,
              style: TextStyle(
                fontSize: radius * 0.68,
                fontWeight: FontWeight.bold,
                color: colorScheme.onPrimaryContainer,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Detailed profile screen opened when tapping a team member card on [AboutScreen].
class MemberProfileScreen extends StatelessWidget {
  final TeamMember member;

  const MemberProfileScreen({
    super.key,
    required this.member,
  });

  @override
  Widget build(BuildContext context) {
    final ColorScheme colorScheme = Theme.of(context).colorScheme;
    final TextTheme textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: Text(member.shortName),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              // Portrait header with Hero transition
              Center(
                child: Hero(
                  tag: 'member_avatar_${member.matricNo}',
                  child: Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colorScheme.primary,
                        width: 2.5,
                      ),
                    ),
                    child: MemberAvatar(member: member, radius: 56),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                member.fullName,
                style: textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 6),
              Center(
                child: Wrap(
                  spacing: 8,
                  runSpacing: 6,
                  alignment: WrapAlignment.center,
                  children: <Widget>[
                    Chip(
                      avatar: const Icon(Icons.badge_outlined, size: 18),
                      label: Text('Matric: ${member.matricNo}'),
                    ),
                    Chip(
                      avatar: const Icon(Icons.school_outlined, size: 18),
                      label: const Text('KICT • IIUM Gombak'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    member.roleTitle,
                    style: textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSecondaryContainer,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Bio & Contribution Card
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
                      Text(
                        'Role Overview',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        member.bio,
                        style: textTheme.bodyMedium,
                      ),
                      const Divider(height: 24),
                      Text(
                        'Key Modules Built',
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      ...member.responsibilities.map(
                        (String item) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Icon(
                                Icons.check_circle_outline_rounded,
                                size: 18,
                                color: colorScheme.primary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  item,
                                  style: textTheme.bodyMedium,
                                ),
                              ),
                            ],
                          ),
                        ),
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
