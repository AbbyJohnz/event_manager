
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/event_store.dart';
import '../models/event.dart';
import '../models/guest.dart';

class InvitationsScreen extends StatefulWidget {
  final EventStore eventStore;

  const InvitationsScreen({
    super.key,
    required this.eventStore,
  });

  @override
  State<InvitationsScreen> createState() =>
      _InvitationsScreenState();
}

class _InvitationsScreenState extends State<InvitationsScreen> {
  String? selectedEventId;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.eventStore,
      builder: (context, child) {
        final events = widget.eventStore.events;

        if (events.isEmpty) {
          return _emptyState(
            icon: Icons.event_busy,
            title: 'No Events Available',
            message:
                'Create an event before preparing guest invitations.',
          );
        }

        final matchingEvents = events.where(
          (event) => event.id == selectedEventId,
        );

        final Event event = matchingEvents.isNotEmpty
            ? matchingEvents.first
            : events.first;

        if (selectedEventId != event.id) {
          selectedEventId = event.id;
        }

        final guests =
            widget.eventStore.getGuestsForEvent(event.id);

        return _buildContent(event, guests);
      },
    );
  }

  Widget _buildContent(Event event, List<Guest> guests) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(),
          const SizedBox(height: 22),
          _buildEventSelector(),
          const SizedBox(height: 20),
          _buildSummary(guests),
          const SizedBox(height: 24),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Guest Invitations',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(
                '${guests.length} Guests',
                style: const TextStyle(
                  color: Colors.grey,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (guests.isEmpty)
            _emptyState(
              icon: Icons.people_outline,
              title: 'No Guests Yet',
              message:
                  'Add guests to this event before preparing invitations.',
            )
          else
            ...guests.map(
              (guest) => _guestCard(guest, event),
            ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Guest Invitations',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Prepare and copy invitation messages for your guests.',
          style: TextStyle(
            color: Colors.grey.shade600,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  Widget _buildEventSelector() {
    final events = widget.eventStore.events;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Select Event',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            initialValue: selectedEventId,
            isExpanded: true,
            decoration: InputDecoration(
              prefixIcon: const Icon(
                Icons.event,
                color: Colors.deepPurple,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
            items: events.map((event) {
              return DropdownMenuItem<String>(
                value: event.id,
                child: Text(
                  event.title,
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (value) {
              setState(() {
                selectedEventId = value;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSummary(List<Guest> guests) {
    final invited = guests
        .where((guest) => guest.status == 'Invited')
        .length;

    final confirmed = guests
        .where((guest) => guest.status == 'Confirmed')
        .length;

    return Row(
      children: [
        Expanded(
          child: _summaryCard(
            'Total Guests',
            guests.length.toString(),
            Icons.people,
            Colors.deepPurple,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            'Invited',
            invited.toString(),
            Icons.mail_outline,
            Colors.orange,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _summaryCard(
            'Confirmed',
            confirmed.toString(),
            Icons.check_circle_outline,
            Colors.green,
          ),
        ),
      ],
    );
  }

  Widget _summaryCard(
    String title,
    String value,
    IconData icon,
    Color color,
  ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 21),
          const SizedBox(height: 10),
          Text(
            value,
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
              fontSize: 11,
              color: Colors.black54,
            ),
          ),
        ],
      ),
    );
  }

  Widget _guestCard(Guest guest, Event event) {
    final statusColor = guest.status == 'Confirmed'
        ? Colors.green
        : guest.status == 'Declined'
            ? Colors.red
            : Colors.orange;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.deepPurple.shade50,
                child: const Icon(
                  Icons.person,
                  color: Colors.deepPurple,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      guest.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      guest.phone,
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  guest.status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () => _copyInvitation(guest, event),
              icon: const Icon(Icons.copy),
              label: const Text('Copy Invitation Message'),
              style: OutlinedButton.styleFrom(
                foregroundColor: Colors.deepPurple,
                side: const BorderSide(
                  color: Colors.deepPurple,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _copyInvitation(Guest guest, Event event) {
    final date =
        '${event.date.day.toString().padLeft(2, '0')}/'
        '${event.date.month.toString().padLeft(2, '0')}/'
        '${event.date.year}';

    final message = '''
Hello ${guest.name},

You are warmly invited to attend our event.

Event: ${event.title}
Category: ${event.category}
Date: $date
Location: ${event.location}

${event.description}

We would be delighted to have you join us.

Best regards,
Event Management Team
''';

    Clipboard.setData(
      ClipboardData(text: message),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Invitation for ${guest.name} copied successfully!',
        ),
        backgroundColor: Colors.green,
      ),
    );
  }

  Widget _emptyState({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Icon(
            icon,
            size: 48,
            color: Colors.deepPurple.shade300,
          ),
          const SizedBox(height: 12),
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }
}
