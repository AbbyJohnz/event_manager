
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/event_store.dart';
import '../models/event.dart';

class RemindersScreen extends StatefulWidget {
  final EventStore eventStore;

  const RemindersScreen({
    super.key,
    required this.eventStore,
  });

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  static const String _remindersKey = 'enabled_event_reminders';

  Set<String> _enabledReminders = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadReminders();
  }

  Future<void> _loadReminders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedReminders = prefs.getStringList(_remindersKey) ?? [];

      if (!mounted) return;

      setState(() {
        _enabledReminders = savedReminders.toSet();
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _toggleReminder(Event event) async {
    final updatedReminders = Set<String>.from(_enabledReminders);

    if (updatedReminders.contains(event.id)) {
      updatedReminders.remove(event.id);
    } else {
      updatedReminders.add(event.id);
    }

    setState(() {
      _enabledReminders = updatedReminders;
    });

    try {
      final prefs = await SharedPreferences.getInstance();

      final success = await prefs.setStringList(
        _remindersKey,
        updatedReminders.toList(),
      );

      if (!success) {
        throw Exception('Failed to save reminder settings.');
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            updatedReminders.contains(event.id)
                ? 'Reminder enabled for ${event.title}'
                : 'Reminder disabled for ${event.title}',
          ),
          behavior: SnackBarBehavior.floating,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _enabledReminders = Set<String>.from(_enabledReminders)
          ..removeWhere(
            (id) =>
                id == event.id &&
                !updatedReminders.contains(id),
          );

        if (!updatedReminders.contains(event.id)) {
          _enabledReminders.add(event.id);
        }
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not save reminder. Please try again.'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  List<Event> _getUpcomingEvents() {
    final now = DateTime.now();

    final upcomingEvents = widget.eventStore.events
        .where((event) => event.date.isAfter(now))
        .toList();

    upcomingEvents.sort(
      (a, b) => a.date.compareTo(b.date),
    );

    return upcomingEvents;
  }

  String _getTimeRemaining(DateTime date) {
    final difference = date.difference(DateTime.now());

    if (difference.inDays > 0) {
      return '${difference.inDays} day(s) remaining';
    }

    if (difference.inHours > 0) {
      return '${difference.inHours} hour(s) remaining';
    }

    if (difference.inMinutes > 0) {
      return '${difference.inMinutes} minute(s) remaining';
    }

    return 'Starting soon';
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '${date.day} ${months[date.month - 1]} ${date.year} • $hour:$minute';
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.eventStore,
      builder: (context, child) {
        final upcomingEvents = _getUpcomingEvents();

        final enabledCount = upcomingEvents
            .where((event) => _enabledReminders.contains(event.id))
            .length;

        return Scaffold(
          backgroundColor: const Color(0xFFF6F7FB),
          body: SafeArea(
            child: _isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Event Reminders',
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF25234A),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Manage reminders for your upcoming events.',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                          ),
                        ),
                        const SizedBox(height: 24),

                        _buildSummaryCard(
                          upcomingEvents.length,
                          enabledCount,
                        ),

                        const SizedBox(height: 28),

                        const Text(
                          'Upcoming Events',
                          style: TextStyle(
                            fontSize: 19,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF25234A),
                          ),
                        ),

                        const SizedBox(height: 14),

                        if (upcomingEvents.isEmpty)
                          _buildEmptyState()
                        else
                          ...upcomingEvents.map(
                            (event) => _buildEventCard(event),
                          ),
                      ],
                    ),
                  ),
          ),
        );
      },
    );
  }

  Widget _buildSummaryCard(int totalEvents, int enabledCount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF6558D3),
            Color(0xFF8A70E8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF6558D3).withValues(alpha: 0.20),
            blurRadius: 15,
            offset: const Offset(0, 7),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _summaryItem(
              'Upcoming Events',
              totalEvents.toString(),
              Icons.event_available,
            ),
          ),
          Container(
            height: 55,
            width: 1,
            color: Colors.white30,
          ),
          Expanded(
            child: _summaryItem(
              'Active Reminders',
              enabledCount.toString(),
              Icons.notifications_active,
            ),
          ),
        ],
      ),
    );
  }

  Widget _summaryItem(String title, String value, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: Colors.white, size: 27),
        const SizedBox(height: 10),
        Text(
          value,
          style: const TextStyle(
            fontSize: 25,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          title,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 12,
            color: Colors.white70,
          ),
        ),
      ],
    );
  }

  Widget _buildEventCard(Event event) {
    final isEnabled = _enabledReminders.contains(event.id);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: isEnabled
              ? const Color(0xFF6558D3).withValues(alpha: 0.35)
              : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: const Color(0xFF6558D3).withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.event,
                  color: Color(0xFF6558D3),
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF25234A),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      event.category,
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),
              Switch(
                value: isEnabled,
                activeThumbColor: const Color(0xFF6558D3),
                onChanged: (_) => _toggleReminder(event),
              ),
            ],
          ),

          const SizedBox(height: 15),
          Divider(color: Colors.grey.shade200),
          const SizedBox(height: 10),

          _detailRow(
            Icons.calendar_today,
            _formatDate(event.date),
          ),

          const SizedBox(height: 9),

          _detailRow(
            Icons.location_on_outlined,
            event.location,
          ),

          const SizedBox(height: 9),

          _detailRow(
            Icons.hourglass_bottom,
            _getTimeRemaining(event.date),
          ),

          const SizedBox(height: 14),

          Row(
            children: [
              Icon(
                isEnabled
                    ? Icons.notifications_active
                    : Icons.notifications_off_outlined,
                size: 17,
                color: isEnabled
                    ? const Color(0xFF6558D3)
                    : Colors.grey,
              ),
              const SizedBox(width: 7),
              Text(
                isEnabled ? 'Reminder enabled' : 'Reminder disabled',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isEnabled
                      ? const Color(0xFF6558D3)
                      : Colors.grey.shade600,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _detailRow(IconData icon, String value) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: Colors.grey.shade500,
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        vertical: 40,
        horizontal: 20,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          Icon(
            Icons.notifications_none,
            size: 55,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 15),
          const Text(
            'No Upcoming Events',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Color(0xFF25234A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Create an event to start managing reminders.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
