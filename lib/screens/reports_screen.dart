
import 'package:flutter/material.dart';

import '../data/event_store.dart';
import '../models/event.dart';

class ReportsScreen extends StatelessWidget {
  final EventStore eventStore;

  const ReportsScreen({
    super.key,
    required this.eventStore,
  });

  static const Color primary = Color(0xFF5B4BDB);
  static const Color background = Color(0xFFF7F6FC);

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  String _formatDate(DateTime date) {
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];

    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  Widget _summaryCard({
    required String title,
    required int value,
    required IconData icon,
    required Color color,
    required Color lightColor,
  }) {
    return Container(
      width: 155,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFECEBF3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: lightColor,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(height: 15),
          Text(
            '$value',
            style: const TextStyle(
              fontSize: 27,
              fontWeight: FontWeight.bold,
              color: Color(0xFF25233A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              fontSize: 12,
              color: Color(0xFF85839A),
            ),
          ),
        ],
      ),
    );
  }

  Widget _sectionTitle(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, color: primary, size: 21),
        const SizedBox(width: 9),
        Text(
          title,
          style: const TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.bold,
            color: Color(0xFF25233A),
          ),
        ),
      ],
    );
  }

  Widget _rsvpRow({
    required String label,
    required int count,
    required int total,
    required Color color,
  }) {
    final percentage = total == 0 ? 0.0 : count / total;

    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ),
              Text(
                '$count (${(percentage * 100).toStringAsFixed(1)}%)',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                  color: Color(0xFF55536A),
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 9,
              backgroundColor: const Color(0xFFECEBF3),
              valueColor: AlwaysStoppedAnimation<Color>(color),
            ),
          ),
        ],
      ),
    );
  }

  Widget _categoryRow(
    String category,
    int count,
    int total,
  ) {
    final percentage = total == 0 ? 0.0 : count / total;

    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  category,
                  style: const TextStyle(fontSize: 13),
                ),
              ),
              Text(
                '$count Events',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 7),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: percentage,
              minHeight: 7,
              backgroundColor: const Color(0xFFECEBF3),
              valueColor: const AlwaysStoppedAnimation<Color>(primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _upcomingEventCard(Event event) {
    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFECEBF3)),
      ),
      child: Row(
        children: [
          Container(
            height: 45,
            width: 45,
            decoration: BoxDecoration(
              color: const Color(0xFFECE9FF),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.event_available_rounded,
              color: primary,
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
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '${event.category} • ${_formatDate(event.date)}',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF85839A),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  event.location,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF85839A),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: const Color(0xFFECEBF3)),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF85839A),
          fontSize: 13,
        ),
      ),
    );
  }

  Widget _buildReports() {
    final events = eventStore.events;
    final guests = eventStore.guests;

    final today = _dateOnly(DateTime.now());

    final upcoming = events.where(
      (event) => !_dateOnly(event.date).isBefore(today),
    ).toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    final completed = events.where(
      (event) => _dateOnly(event.date).isBefore(today),
    ).length;

    final confirmed = guests.where(
      (guest) => guest.status == 'Confirmed',
    ).length;

    final invited = guests.where(
      (guest) => guest.status == 'Invited',
    ).length;

    final declined = guests.where(
      (guest) => guest.status == 'Declined',
    ).length;

    final confirmationRate = guests.isEmpty
        ? 0.0
        : confirmed / guests.length * 100;

    final categoryCounts = <String, int>{};

    for (final event in events) {
      categoryCounts[event.category] =
          (categoryCounts[event.category] ?? 0) + 1;
    }

    final sortedCategories = categoryCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        const Text(
          'EVENT ANALYTICS',
          style: TextStyle(
            color: primary,
            fontWeight: FontWeight.bold,
            fontSize: 12,
            letterSpacing: 2,
          ),
        ),
        const SizedBox(height: 7),
        const Text(
          'Reports & Analytics',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: Color(0xFF25233A),
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'Understand your events and guest participation.',
          style: TextStyle(
            color: Color(0xFF85839A),
            fontSize: 13,
          ),
        ),

        const SizedBox(height: 24),

        _sectionTitle('Event Overview', Icons.dashboard_outlined),
        const SizedBox(height: 14),

        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            _summaryCard(
              title: 'Total Events',
              value: events.length,
              icon: Icons.event_note_rounded,
              color: primary,
              lightColor: const Color(0xFFECE9FF),
            ),
            _summaryCard(
              title: 'Upcoming Events',
              value: upcoming.length,
              icon: Icons.calendar_month_rounded,
              color: Colors.green,
              lightColor: const Color(0xFFE9F8EF),
            ),
            _summaryCard(
              title: 'Completed Events',
              value: completed,
              icon: Icons.history_rounded,
              color: Colors.blueGrey,
              lightColor: const Color(0xFFEFF1F4),
            ),
            _summaryCard(
              title: 'Total Guests',
              value: guests.length,
              icon: Icons.people_outline_rounded,
              color: Colors.orange,
              lightColor: const Color(0xFFFFF5E3),
            ),
          ],
        ),

        const SizedBox(height: 28),

        _sectionTitle('Guest RSVP Analytics', Icons.people_alt_outlined),
        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFECEBF3)),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Confirmation Rate',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Text(
                    '${confirmationRate.toStringAsFixed(1)}%',
                    style: const TextStyle(
                      color: primary,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 15),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: confirmationRate / 100,
                  minHeight: 11,
                  backgroundColor: const Color(0xFFECEBF3),
                  valueColor: const AlwaysStoppedAnimation<Color>(
                    primary,
                  ),
                ),
              ),
              const SizedBox(height: 23),
              _rsvpRow(
                label: 'Confirmed',
                count: confirmed,
                total: guests.length,
                color: Colors.green,
              ),
              _rsvpRow(
                label: 'Invited',
                count: invited,
                total: guests.length,
                color: Colors.orange,
              ),
              _rsvpRow(
                label: 'Declined',
                count: declined,
                total: guests.length,
                color: Colors.red,
              ),
            ],
          ),
        ),

        const SizedBox(height: 28),

        _sectionTitle('Events by Category', Icons.category_outlined),
        const SizedBox(height: 14),

        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFECEBF3)),
          ),
          child: sortedCategories.isEmpty
              ? const Text(
                  'No event category data available yet.',
                  style: TextStyle(
                    color: Color(0xFF85839A),
                    fontSize: 13,
                  ),
                )
              : Column(
                  children: sortedCategories.map((entry) {
                    return _categoryRow(
                      entry.key,
                      entry.value,
                      events.length,
                    );
                  }).toList(),
                ),
        ),

        const SizedBox(height: 28),

        _sectionTitle(
          'Upcoming Events',
          Icons.upcoming_rounded,
        ),
        const SizedBox(height: 14),

        if (upcoming.isEmpty)
          _emptyMessage('There are no upcoming events.')
        else
          ...upcoming.take(5).map(_upcomingEventCard),

        const SizedBox(height: 30),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: AnimatedBuilder(
          animation: eventStore,
          builder: (context, child) {
            return _buildReports();
          },
        ),
      ),
    );
  }
}
