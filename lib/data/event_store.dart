
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/event.dart';
import '../models/guest.dart';

class EventStore extends ChangeNotifier {
  static const String _storageKey = 'saved_events';
  static const String _guestsStorageKey = 'saved_guests';

  final List<Event> _events = [];
  final List<Guest> _guests = [];

  bool _isLoaded = false;

  List<Event> get events => List.unmodifiable(_events);
  List<Guest> get guests => List.unmodifiable(_guests);
  bool get isLoaded => _isLoaded;

  Future<void> loadEvents() async {
    if (_isLoaded) return;

    final prefs = await SharedPreferences.getInstance();

    _events.clear();
    _guests.clear();

    try {
      final savedEvents = prefs.getString(_storageKey);

      if (savedEvents != null && savedEvents.isNotEmpty) {
        final decoded = jsonDecode(savedEvents) as List<dynamic>;

        _events.addAll(
          decoded.map(
            (item) => Event.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          ),
        );
      }

      final savedGuests = prefs.getString(_guestsStorageKey);

      if (savedGuests != null && savedGuests.isNotEmpty) {
        final decoded = jsonDecode(savedGuests) as List<dynamic>;

        _guests.addAll(
          decoded.map(
            (item) => Guest.fromJson(
              Map<String, dynamic>.from(item as Map),
            ),
          ),
        );
      }

      _isLoaded = true;
      notifyListeners();
    } catch (error) {
      _events.clear();
      _guests.clear();
      debugPrint('EventStore loading error: $error');
      rethrow;
    }
  }

  Future<void> _saveEvents() async {
    final prefs = await SharedPreferences.getInstance();

    final result = await prefs.setString(
      _storageKey,
      jsonEncode(_events.map((event) => event.toJson()).toList()),
    );

    if (!result) {
      throw StateError('Unable to save events.');
    }
  }

  Future<void> _saveGuests() async {
    final prefs = await SharedPreferences.getInstance();

    final result = await prefs.setString(
      _guestsStorageKey,
      jsonEncode(_guests.map((guest) => guest.toJson()).toList()),
    );

    if (!result) {
      throw StateError('Unable to save guests.');
    }
  }

  // EVENT OPERATIONS

  Future<void> addEvent(Event event) async {
    if (_events.any((item) => item.id == event.id)) {
      throw StateError('This event already exists.');
    }

    _events.add(event);
    notifyListeners();

    try {
      await _saveEvents();
    } catch (_) {
      _events.removeWhere((item) => item.id == event.id);
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateEvent(Event updatedEvent) async {
    final index = _events.indexWhere(
      (item) => item.id == updatedEvent.id,
    );

    if (index == -1) {
      throw StateError('Event not found.');
    }

    final previous = _events[index];
    _events[index] = updatedEvent;
    notifyListeners();

    try {
      await _saveEvents();
    } catch (_) {
      _events[index] = previous;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteEvent(String id) async {
    final index = _events.indexWhere((item) => item.id == id);

    if (index == -1) return;

    final previousEvent = _events[index];
    final previousGuests = List<Guest>.from(_guests);

    _events.removeAt(index);
    _guests.removeWhere((guest) => guest.eventId == id);
    notifyListeners();

    try {
      await _saveEvents();
      await _saveGuests();
    } catch (_) {
      _events.insert(index, previousEvent);
      _guests
        ..clear()
        ..addAll(previousGuests);

      try {
        await _saveEvents();
        await _saveGuests();
      } catch (error) {
        debugPrint('Event deletion rollback error: $error');
      }

      notifyListeners();
      rethrow;
    }
  }

  Event? getEventById(String id) {
    for (final event in _events) {
      if (event.id == id) return event;
    }
    return null;
  }

  // GUEST OPERATIONS

  List<Guest> getGuestsForEvent(String eventId) {
    return List.unmodifiable(
      _guests.where((guest) => guest.eventId == eventId),
    );
  }

  Guest? getGuestById(String id) {
    for (final guest in _guests) {
      if (guest.id == id) return guest;
    }
    return null;
  }

  Future<void> addGuest(Guest guest) async {
    if (getEventById(guest.eventId) == null) {
      throw StateError(
        'The selected event was not found. Please reopen the event.',
      );
    }

    if (_guests.any((item) => item.id == guest.id)) {
      throw StateError('A guest with this ID already exists.');
    }

    _guests.add(guest);
    notifyListeners();

    try {
      await _saveGuests();
    } catch (_) {
      _guests.removeWhere((item) => item.id == guest.id);
      notifyListeners();
      rethrow;
    }
  }

  Future<void> updateGuest(Guest updatedGuest) async {
    final index = _guests.indexWhere(
      (item) => item.id == updatedGuest.id,
    );

    if (index == -1) {
      throw StateError('Guest not found.');
    }

    if (getEventById(updatedGuest.eventId) == null) {
      throw StateError('The selected event was not found.');
    }

    final previous = _guests[index];
    _guests[index] = updatedGuest;
    notifyListeners();

    try {
      await _saveGuests();
    } catch (_) {
      _guests[index] = previous;
      notifyListeners();
      rethrow;
    }
  }

  Future<void> deleteGuest(String id) async {
    final index = _guests.indexWhere(
      (item) => item.id == id,
    );

    if (index == -1) return;

    final deletedGuest = _guests.removeAt(index);
    notifyListeners();

    try {
      await _saveGuests();
    } catch (_) {
      _guests.insert(index, deletedGuest);
      notifyListeners();
      rethrow;
    }
  }

  int get totalGuests => _guests.length;

  int get confirmedGuests =>
      _guests.where((guest) => guest.status == 'Confirmed').length;

  int get invitedGuests =>
      _guests.where((guest) => guest.status == 'Invited').length;

  int get declinedGuests =>
      _guests.where((guest) => guest.status == 'Declined').length;
}
