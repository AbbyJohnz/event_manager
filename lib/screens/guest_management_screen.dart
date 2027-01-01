
import 'package:flutter/material.dart';

import '../data/event_store.dart';
import '../models/event.dart';
import '../models/guest.dart';

class GuestManagementScreen extends StatefulWidget {
  final Event event;
  final EventStore eventStore;

  const GuestManagementScreen({
    super.key,
    required this.event,
    required this.eventStore,
  });

  @override
  State<GuestManagementScreen> createState() =>
      _GuestManagementScreenState();
}

class _GuestManagementScreenState
    extends State<GuestManagementScreen> {
  static const Color primary = Color(0xFF5B4BDB);
  static const Color background = Color(0xFFF7F6FC);

  static const List<String> statuses = [
    'Invited',
    'Confirmed',
    'Declined',
  ];

  void _showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: error ? Colors.red : primary,
        ),
      );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Confirmed':
        return Colors.green;
      case 'Declined':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  Color _statusBackground(String status) {
    switch (status) {
      case 'Confirmed':
        return const Color(0xFFE9F8EF);
      case 'Declined':
        return const Color(0xFFFFEEEE);
      default:
        return const Color(0xFFFFF5E3);
    }
  }

  Future<void> _showGuestForm({Guest? guest}) async {
    final result = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) => _GuestFormDialog(
        guest: guest,
        eventId: widget.event.id,
        onSave: (newGuest) async {
          if (guest == null) {
            await widget.eventStore.addGuest(newGuest);
          } else {
            await widget.eventStore.updateGuest(newGuest);
          }
        },
      ),
    );

    if (!mounted || result != true) return;

    _showMessage(
      guest == null
          ? 'Guest added successfully!'
          : 'Guest updated successfully!',
    );
  }

  Future<void> _changeStatus(
    Guest guest,
    String newStatus,
  ) async {
    try {
      await widget.eventStore.updateGuest(
        guest.copyWith(status: newStatus),
      );

      _showMessage('Guest status updated successfully!');
    } catch (error) {
      _showMessage(
        'Unable to update guest status: $error',
        error: true,
      );
    }
  }

  Future<void> _deleteGuest(Guest guest) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Guest'),
        content: Text(
          'Are you sure you want to delete ${guest.name}?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    try {
      await widget.eventStore.deleteGuest(guest.id);
      _showMessage('Guest deleted successfully!');
    } catch (error) {
      _showMessage(
        'Unable to delete guest: $error',
        error: true,
      );
    }
  }

  Widget _statCard(
    String title,
    int count,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: const Color(0xFFECEBF3),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 9),
            Text(
              '$count',
              style: const TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              title,
              style: const TextStyle(
                fontSize: 11,
                color: Color(0xFF85839A),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _guestCard(Guest guest) {
    final color = _statusColor(guest.status);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFECEBF3),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                backgroundColor: const Color(0xFFECE9FF),
                child: Text(
                  guest.name.isNotEmpty
                      ? guest.name[0].toUpperCase()
                      : '?',
                  style: const TextStyle(
                    color: primary,
                    fontWeight: FontWeight.bold,
                  ),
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
                      style: const TextStyle(
                        color: Color(0xFF85839A),
                        fontSize: 12,
                      ),
                    ),
                    if (guest.email.isNotEmpty)
                      Text(
                        guest.email,
                        style: const TextStyle(
                          color: Color(0xFF85839A),
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                onSelected: (value) {
                  if (value == 'edit') {
                    _showGuestForm(guest: guest);
                  } else if (value == 'delete') {
                    _deleteGuest(guest);
                  }
                },
                itemBuilder: (_) => const [
                  PopupMenuItem(
                    value: 'edit',
                    child: Text('Edit Guest'),
                  ),
                  PopupMenuItem(
                    value: 'delete',
                    child: Text('Delete Guest'),
                  ),
                ],
              ),
            ],
          ),
          const Divider(height: 24),
          Row(
            children: [
              const Expanded(
                child: Text(
                  'RSVP Status',
                  style: TextStyle(
                    fontSize: 12,
                    color: Color(0xFF85839A),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: _statusBackground(guest.status),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  guest.status,
                  style: TextStyle(
                    color: color,
                    fontWeight: FontWeight.bold,
                    fontSize: 11,
                  ),
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Change status',
                icon: const Icon(
                  Icons.swap_horiz_rounded,
                  color: primary,
                ),
                onSelected: (value) {
                  _changeStatus(guest, value);
                },
                itemBuilder: (_) => statuses.map((status) {
                  return PopupMenuItem(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        title: const Text('Guest Management'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showGuestForm(),
        backgroundColor: primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.person_add_alt_1),
        label: const Text('Add Guest'),
      ),
      body: AnimatedBuilder(
        animation: widget.eventStore,
        builder: (context, child) {
          final guests = widget.eventStore.getGuestsForEvent(
            widget.event.id,
          );

          final confirmed = guests
              .where((guest) => guest.status == 'Confirmed')
              .length;

          final invited = guests
              .where((guest) => guest.status == 'Invited')
              .length;

          final declined = guests
              .where((guest) => guest.status == 'Declined')
              .length;

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF5B4BDB),
                      Color(0xFF8878F4),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'MANAGING GUESTS FOR',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 11,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      widget.event.title,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      widget.event.location,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              Row(
                children: [
                  _statCard(
                    'Total',
                    guests.length,
                    Icons.people_outline,
                    primary,
                  ),
                  const SizedBox(width: 9),
                  _statCard(
                    'Confirmed',
                    confirmed,
                    Icons.check_circle_outline,
                    Colors.green,
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  _statCard(
                    'Invited',
                    invited,
                    Icons.mail_outline,
                    Colors.orange,
                  ),
                  const SizedBox(width: 9),
                  _statCard(
                    'Declined',
                    declined,
                    Icons.cancel_outlined,
                    Colors.red,
                  ),
                ],
              ),
              const SizedBox(height: 25),
              Row(
                children: [
                  const Expanded(
                    child: Text(
                      'Guest List',
                      style: TextStyle(
                        fontSize: 19,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Text(
                    '${guests.length} Guests',
                    style: const TextStyle(
                      color: Color(0xFF85839A),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 13),
              if (guests.isEmpty)
                Container(
                  padding: const EdgeInsets.all(25),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.people_outline,
                        size: 45,
                        color: primary,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No Guests Added Yet',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      SizedBox(height: 6),
                      Text(
                        'Tap Add Guest to invite your first guest.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Color(0xFF85839A),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...guests.map(_guestCard),
              const SizedBox(height: 80),
            ],
          );
        },
      ),
    );
  }
}

// Separate dialog widget owns and disposes its controllers.
class _GuestFormDialog extends StatefulWidget {
  final Guest? guest;
  final String eventId;
  final Future<void> Function(Guest guest) onSave;

  const _GuestFormDialog({
    required this.guest,
    required this.eventId,
    required this.onSave,
  });

  @override
  State<_GuestFormDialog> createState() =>
      _GuestFormDialogState();
}

class _GuestFormDialogState extends State<_GuestFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late final TextEditingController _emailController;

  String _selectedStatus = 'Invited';
  bool _saving = false;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();

    _nameController = TextEditingController(
      text: widget.guest?.name ?? '',
    );

    _phoneController = TextEditingController(
      text: widget.guest?.phone ?? '',
    );

    _emailController = TextEditingController(
      text: widget.guest?.email ?? '',
    );

    _selectedStatus = widget.guest?.status ?? 'Invited';
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  Future<void> _saveGuest() async {
    if (_saving) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _errorMessage = null;
    });

    final guest = Guest(
      id: widget.guest?.id ??
          DateTime.now().microsecondsSinceEpoch.toString(),
      eventId: widget.eventId,
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      email: _emailController.text.trim(),
      status: _selectedStatus,
    );

    try {
      await widget.onSave(guest);

      if (!mounted) return;

      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _saving = false;
        _errorMessage = 'Unable to save guest. Please try again.';
      });

      debugPrint('Guest save error: $error');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
      ),
      title: Text(
        widget.guest == null ? 'Add New Guest' : 'Edit Guest',
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nameController,
                enabled: !_saving,
                textCapitalization: TextCapitalization.words,
                decoration: const InputDecoration(
                  labelText: 'Guest Name',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter guest name';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _phoneController,
                enabled: !_saving,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(
                  labelText: 'Phone Number',
                  prefixIcon: Icon(Icons.phone_outlined),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter phone number';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _emailController,
                enabled: !_saving,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(
                  labelText: 'Email Address (Optional)',
                  prefixIcon: Icon(Icons.email_outlined),
                ),
                validator: (value) {
                  final email = value?.trim() ?? '';

                  if (email.isNotEmpty &&
                      !RegExp(
                        r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
                      ).hasMatch(email)) {
                    return 'Enter a valid email';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _selectedStatus,
                decoration: const InputDecoration(
                  labelText: 'RSVP Status',
                  prefixIcon: Icon(Icons.how_to_reg_outlined),
                ),
                items: _GuestManagementScreenState.statuses
                    .map((status) {
                  return DropdownMenuItem(
                    value: status,
                    child: Text(status),
                  );
                }).toList(),
                onChanged: _saving
                    ? null
                    : (value) {
                        if (value != null) {
                          setState(() {
                            _selectedStatus = value;
                          });
                        }
                      },
              ),
              if (_errorMessage != null) ...[
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  style: const TextStyle(
                    color: Colors.red,
                    fontSize: 12,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: _saving
              ? null
              : () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _saving ? null : _saveGuest,
          style: ElevatedButton.styleFrom(
            backgroundColor: _GuestManagementScreenState.primary,
            foregroundColor: Colors.white,
          ),
          child: _saving
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Text('Save Guest'),
        ),
      ],
    );
  }
}
