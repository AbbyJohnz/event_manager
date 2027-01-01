
import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  static const Color primaryColor = Color(0xFF5B4BDB);
  static const Color textColor = Color(0xFF25233A);
  static const Color mutedColor = Color(0xFF85839A);

  final List<Map<String, String>> members = const [
    {
      'name': 'Abednego Gideon Tebuye',
      'role': 'Project Integration & Main Navigation',
    },
    {
      'name': 'Mohammed Haji Mohammed',
      'role': 'Event Model & Data Management',
    },
    {
      'name': 'Emmanuel Julius Juma',
      'role': 'Home Screen Development',
    },
    {
      'name': 'Godrich Masaoe',
      'role': 'Add Event Form & Validation',
    },
    {
      'name': 'Hatibu Habil Msuya',
      'role': 'Event Details & Edit Event',
    },
    {
      'name': 'Epiphania Valeriani Simoni',
      'role': 'About Screen & Team Information',
    },
    {
      'name': 'Alphonce Boniface Mwakipolile',
      'role': 'Reusable Event Card Components',
    },
    {
      'name': 'Lucy January Lissu',
      'role': 'Search, Filtering & Testing',
    },
  ];

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 19,
          fontWeight: FontWeight.bold,
          color: textColor,
        ),
      ),
    );
  }

  Widget _featureItem(IconData icon, String title, String description) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(11),
            decoration: BoxDecoration(
              color: const Color(0xFFF0EEFF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: primaryColor, size: 22),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: textColor,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  description,
                  style: const TextStyle(
                    color: mutedColor,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _memberCard(int index, Map<String, String> member) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFECEBF3)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 23,
            backgroundColor: const Color(0xFFF0EEFF),
            child: Text(
              '${index + 1}',
              style: const TextStyle(
                color: primaryColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  member['name']!,
                  style: const TextStyle(
                    color: textColor,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  member['role']!,
                  style: const TextStyle(
                    color: mutedColor,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('About Event Manager'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [
                  Color(0xFF5B4BDB),
                  Color(0xFF8B7CF6),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(22),
            ),
            child: Column(
              children: [
                Container(
                  width: 75,
                  height: 75,
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Icon(
                    Icons.event_available_rounded,
                    color: Colors.white,
                    size: 42,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'Event Manager',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Plan, organize and manage your events easily.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 28),

          _sectionTitle('About the Project'),
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFFECEBF3)),
            ),
            child: const Text(
              'Event Manager is an event management application '
              'designed to help users create, organize, view, '
              'update and delete their events in one place. '
              'The application provides a simple and user-friendly '
              'interface for managing important activities.',
              style: TextStyle(
                color: mutedColor,
                fontSize: 14,
                height: 1.7,
              ),
            ),
          ),

          const SizedBox(height: 28),

          _sectionTitle('Key Features'),
          _featureItem(
            Icons.add_circle_outline_rounded,
            'Create Events',
            'Create events by entering their details.',
          ),
          _featureItem(
            Icons.visibility_outlined,
            'View Event Details',
            'View complete information about each event.',
          ),
          _featureItem(
            Icons.edit_outlined,
            'Update Events',
            'Edit existing event information.',
          ),
          _featureItem(
            Icons.delete_outline_rounded,
            'Delete Events',
            'Remove events that are no longer needed.',
          ),

          const SizedBox(height: 15),

          _sectionTitle('Development Team'),
          const Text(
            'Meet the team members who contributed to this project.',
            style: TextStyle(
              color: mutedColor,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 15),

          ...members.asMap().entries.map(
            (entry) => _memberCard(entry.key, entry.value),
          ),

          const SizedBox(height: 20),

          const Center(
            child: Column(
              children: [
                Icon(
                  Icons.favorite_rounded,
                  color: primaryColor,
                  size: 22,
                ),
                SizedBox(height: 8),
                Text(
                  'Developed with dedication by our team.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 12,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Event Manager © 2026',
                  style: TextStyle(
                    color: mutedColor,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
