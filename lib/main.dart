
import 'package:flutter/material.dart';

import 'data/event_store.dart';
import 'screens/home_screen.dart';
import 'utils/app_theme.dart';

void main() {
  runApp(const EventManagerApp());
}

class EventManagerApp extends StatefulWidget {
  const EventManagerApp({super.key});

  @override
  State<EventManagerApp> createState() => _EventManagerAppState();
}

class _EventManagerAppState extends State<EventManagerApp> {
  final EventStore eventStore = EventStore();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Event Manager',
      theme: AppTheme.lightTheme,
      home: HomeScreen(eventStore: eventStore),
    );
  }

  @override
  void dispose() {
    eventStore.dispose();
    super.dispose();
  }
}
