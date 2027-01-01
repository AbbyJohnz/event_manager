
import 'package:flutter/material.dart';

import 'data/event_store.dart';
import 'screens/auth_screen.dart';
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
  final DemoAuthService authService = DemoAuthService();

  late final Future<void> _initializeApp;

  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _initializeApp = _initialize();
  }

  Future<void> _initialize() async {
    await Future.wait([
      eventStore.loadEvents(),
      authService.loadAccounts(),
    ]);
  }

  void _handleAuthentication(String name) {
    setState(() {
      _isAuthenticated = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Event Manager',
      theme: AppTheme.lightTheme,
      home: FutureBuilder<void>(
        future: _initializeApp,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              body: Center(
                child: CircularProgressIndicator(),
              ),
            );
          }

          if (snapshot.hasError) {
            return Scaffold(
              body: Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Unable to initialize Event Manager.\n\n'
                    '${snapshot.error}',
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            );
          }

          if (!_isAuthenticated) {
            return AuthScreen(
              authService: authService,
              onAuthenticated: _handleAuthentication,
            );
          }

          return HomeScreen(
            eventStore: eventStore,
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    eventStore.dispose();
    super.dispose();
  }
}
