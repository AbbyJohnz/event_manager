
import 'package:flutter/material.dart';

import '../data/event_store.dart';
import '../models/event.dart';
import 'add_edit_event_screen.dart';
import 'guest_management_screen.dart';

class EventDetailsScreen extends StatefulWidget {
  final Event event;
  final EventStore eventStore;

  const EventDetailsScreen({
    super.key,
    required this.event,
    required this.eventStore,
  });

  @override
  State<EventDetailsScreen> createState() => _EventDetailsScreenState();
}

class _EventDetailsScreenState extends State<EventDetailsScreen> {
  bool _isDeleting = false;

  Event get event => widget.event;

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  bool get isCompleted {
    return _dateOnly(event.date).isBefore(
      _dateOnly(DateTime.now()),
    );
  }

  String get eventStatus {
    return isCompleted ? 'Completed' : 'Upcoming';
  }

  Color get statusColor {
    return isCompleted
        ? const Color(0xFF77758B)
        : const Color(0xFF16834A);
  }

  Color get statusBackgroundColor {
    return isCompleted
        ? const Color(0xFFF0EFF5)
        : const Color(0xFFE9F8EF);
  }

  IconData get statusIcon {
    return isCompleted
        ? Icons.check_circle_rounded
        : Icons.upcoming_rounded;
  }

  String _formatDate(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'birthday':
        return Icons.cake_rounded;
      case 'wedding':
        return Icons.favorite_rounded;
      case 'graduation':
        return Icons.school_rounded;
      case 'meeting':
        return Icons.groups_rounded;
      case 'conference':
        return Icons.business_center_rounded;
      default:
        return Icons.event_rounded;
    }
  }

  Future<void> _editEvent() async {
    final updated = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditEventScreen(
          eventStore: widget.eventStore,
          event: event,
        ),
      ),
    );

    if (updated == true && mounted) {
      Navigator.pop(context);
    }
  }

  Future<void> _openGuestManagement() async {
    await Navigator.push<void>(
      context,
      MaterialPageRoute(
        builder: (_) => GuestManagementScreen(
          event: event,
          eventStore: widget.eventStore,
        ),
      ),
    );
  }

  Future<void> _deleteEvent() async {
    if (_isDeleting) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text('Delete Event'),
          content: const Text(
            'Are you sure you want to delete this event? '
            'This action cannot be undone.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _isDeleting = true;
    });

    try {
      await widget.eventStore.deleteEvent(event.id);

      if (!mounted) return;

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Event deleted and saved successfully!'),
          backgroundColor: Color(0xFF5B4BDB),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _isDeleting = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to delete event: $error'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Widget _statusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: statusBackgroundColor,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            statusIcon,
            color: statusColor,
            size: 16,
          ),
          const SizedBox(width: 6),
          Text(
            eventStatus,
            style: TextStyle(
              color: statusColor,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _informationCard({
    required IconData icon,
    required String title,
    required String value,
    Color iconColor = const Color(0xFF5B4BDB),
    Color iconBackground = const Color(0xFFF0EEFF),
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFECEBF3),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 45,
            height: 45,
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
              color: iconColor,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Color(0xFF85839A),
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  value,
                  style: const TextStyle(
                    color: Color(0xFF25233A),
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _guestManagementCard() {
    return AnimatedBuilder(
      animation: widget.eventStore,
      builder: (context, child) {
        final guests = widget.eventStore.getGuestsForEvent(
          event.id,
        );

        final confirmed = guests
            .where((guest) => guest.status == 'Confirmed')
            .length;

        return Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(
              color: const Color(0xFFECEBF3),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: const Color(0xFFF0EEFF),
                      borderRadius: BorderRadius.circular(13),
                    ),
                    child: const Icon(
                      Icons.groups_rounded,
                      color: Color(0xFF5B4BDB),
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 12),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Guest Management',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF25233A),
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          'Manage event invitations and guests',
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF85839A),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              Row(
                children: [
                  Expanded(
                    child: _guestCount(
                      title: 'Total Guests',
                      count: guests.length,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _guestCount(
                      title: 'Confirmed',
                      count: confirmed,
                      color: const Color(0xFF16834A),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 17),
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: _openGuestManagement,
                  icon: const Icon(
                    Icons.manage_accounts_rounded,
                  ),
                  label: const Text('Manage Guests'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF5B4BDB),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _guestCount({
    required String title,
    required int count,
    Color color = const Color(0xFF5B4BDB),
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: const Color(0xFFF8F7FC),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            style: const TextStyle(
              color: Color(0xFF85839A),
              fontSize: 11,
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
        title: const Text('Event Details'),
        actions: [
          IconButton(
            tooltip: 'Delete event',
            onPressed: _isDeleting ? null : _deleteEvent,
            icon: const Icon(
              Icons.delete_outline_rounded,
              color: Colors.red,
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Container(
              width: double.infinity,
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
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: 58,
                    height: 58,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Icon(
                      _categoryIcon(event.category),
                      color: Colors.white,
                      size: 30,
                    ),
                  ),
                  const SizedBox(height: 20),
                  Text(
                    event.category.toUpperCase(),
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    event.title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 25,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_today_rounded,
                        color: Colors.white70,
                        size: 16,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _formatDate(event.date),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  _statusBadge(),
                ],
              ),
            ),
            const SizedBox(height: 25),
            const Text(
              'Event Information',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF25233A),
              ),
            ),
            const SizedBox(height: 15),
            _informationCard(
              icon: Icons.category_rounded,
              title: 'Category',
              value: event.category,
            ),
            const SizedBox(height: 12),
            _informationCard(
              icon: Icons.location_on_rounded,
              title: 'Location',
              value: event.location,
            ),
            const SizedBox(height: 12),
            _informationCard(
              icon: Icons.calendar_month_rounded,
              title: 'Event Date',
              value: _formatDate(event.date),
            ),
            const SizedBox(height: 12),
            _informationCard(
              icon: statusIcon,
              title: 'Event Status',
              value: eventStatus,
              iconColor: statusColor,
              iconBackground: statusBackgroundColor,
            ),
            const SizedBox(height: 25),

            // Guest Management section.
            _guestManagementCard(),

            const SizedBox(height: 25),
            const Text(
              'Description',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF25233A),
              ),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: const Color(0xFFECEBF3),
                ),
              ),
              child: Text(
                event.description,
                style: const TextStyle(
                  color: Color(0xFF666477),
                  fontSize: 14,
                  height: 1.7,
                ),
              ),
            ),
            const SizedBox(height: 28),
            SizedBox(
              height: 54,
              child: ElevatedButton.icon(
                onPressed: _isDeleting ? null : _editEvent,
                icon: const Icon(Icons.edit_rounded),
                label: const Text('Edit Event'),
              ),
            ),
            const SizedBox(height: 15),
          ],
        ),
      ),
    );
  }
}
