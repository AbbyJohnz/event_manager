
import 'package:flutter/material.dart';

import 'about_screen.dart';
import '../data/event_store.dart';
import '../models/event.dart';
import 'add_edit_event_screen.dart';
import 'event_details_screen.dart';
import 'guest_management_screen.dart';
import 'reports_screen.dart';
import 'invitations_screen.dart';
import 'reminders_screen.dart';

class HomeScreen extends StatefulWidget {
  final EventStore eventStore;

  const HomeScreen({
    super.key,
    required this.eventStore,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String selectedCategory = 'All';
  int selectedIndex = 0;
  String searchQuery = '';

  final TextEditingController searchController =
      TextEditingController();

  final List<String> categories = const [
    'All',
    'Birthday',
    'Wedding',
    'Graduation',
    'Meeting',
    'Conference',
  ];

  DateTime _dateOnly(DateTime date) {
    return DateTime(date.year, date.month, date.day);
  }

  List<Event> get filteredEvents {
    final query = searchQuery.trim().toLowerCase();

    return widget.eventStore.events.where((event) {
      final matchesCategory =
          selectedCategory == 'All' ||
          event.category == selectedCategory;

      final matchesSearch = query.isEmpty ||
          event.title.toLowerCase().contains(query) ||
          event.category.toLowerCase().contains(query) ||
          event.location.toLowerCase().contains(query) ||
          event.description.toLowerCase().contains(query);

      return matchesCategory && matchesSearch;
    }).toList();
  }

  List<Event> get upcomingEvents {
    final today = _dateOnly(DateTime.now());

    final events = filteredEvents
        .where(
          (event) => !_dateOnly(event.date).isBefore(today),
        )
        .toList();

    events.sort((a, b) => a.date.compareTo(b.date));

    return events;
  }

  List<Event> get pastEvents {
    final today = _dateOnly(DateTime.now());

    final events = filteredEvents
        .where(
          (event) => _dateOnly(event.date).isBefore(today),
        )
        .toList();

    events.sort((a, b) => b.date.compareTo(a.date));

    return events;
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // --------------------------------------------------
  // NAVIGATION METHODS
  // --------------------------------------------------

  void openAddEventScreen() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AddEditEventScreen(
          eventStore: widget.eventStore,
        ),
      ),
    );
  }

  void openEventDetails(Event event) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => EventDetailsScreen(
          event: event,
          eventStore: widget.eventStore,
        ),
      ),
    );
  }

  void openGuestManagement(Event event) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GuestManagementScreen(
          event: event,
          eventStore: widget.eventStore,
        ),
      ),
    );
  }

  // --------------------------------------------------
  // HOME SCREEN
  // --------------------------------------------------

  Widget _buildSearchBar() {
    return TextField(
      controller: searchController,
      onChanged: (value) {
        setState(() {
          searchQuery = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Search events by title, category or location...',
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: Color(0xFF5B4BDB),
        ),
        suffixIcon: searchQuery.isNotEmpty
            ? IconButton(
                tooltip: 'Clear search',
                onPressed: () {
                  setState(() {
                    searchController.clear();
                    searchQuery = '';
                  });
                },
                icon: const Icon(Icons.close_rounded),
              )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: Color(0xFFE8E7F0),
          ),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: Color(0xFFE8E7F0),
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: Color(0xFF5B4BDB),
            width: 1.5,
          ),
        ),
      ),
    );
  }

  Widget _buildHomeScreen() {
    final allFilteredEvents = filteredEvents;
    final upcoming = upcomingEvents;
    final past = pastEvents;

    return SafeArea(
      child: CustomScrollView(
        slivers: [
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
            sliver: SliverToBoxAdapter(
              child: _buildHeader(),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            sliver: SliverToBoxAdapter(
              child: _buildDashboardCard(),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            sliver: SliverToBoxAdapter(
              child: _buildSearchBar(),
            ),
          ),

          SliverPadding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 12),
            sliver: SliverToBoxAdapter(
              child: _buildSectionTitle(),
            ),
          ),

          SliverToBoxAdapter(
            child: _buildCategoryFilters(),
          ),

          if (allFilteredEvents.isEmpty)
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 30),
              sliver: SliverToBoxAdapter(
                child: _buildEmptyState(),
              ),
            )
          else ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 12),
              sliver: SliverToBoxAdapter(
                child: _buildEventSectionHeader(
                  title: 'Upcoming Events',
                  count: upcoming.length,
                  icon: Icons.calendar_month_rounded,
                  color: const Color(0xFF16834A),
                  backgroundColor: const Color(0xFFE9F8EF),
                ),
              ),
            ),

            if (upcoming.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                sliver: SliverToBoxAdapter(
                  child: _buildSectionEmptyMessage(
                    'There are no upcoming events.',
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 12),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final event = upcoming[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _EventCard(
                          event: event,
                          onTap: () => openEventDetails(event),
                        ),
                      );
                    },
                    childCount: upcoming.length,
                  ),
                ),
              ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 12),
              sliver: SliverToBoxAdapter(
                child: _buildEventSectionHeader(
                  title: 'Past Events',
                  count: past.length,
                  icon: Icons.history_rounded,
                  color: const Color(0xFF77758B),
                  backgroundColor: const Color(0xFFF0EFF5),
                ),
              ),
            ),

            if (past.isEmpty)
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                sliver: SliverToBoxAdapter(
                  child: _buildSectionEmptyMessage(
                    'There are no past events.',
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 30),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final event = past[index];

                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _EventCard(
                          event: event,
                          onTap: () => openEventDetails(event),
                        ),
                      );
                    },
                    childCount: past.length,
                  ),
                ),
              ),
          ],
        ],
      ),
    );
  }

  // --------------------------------------------------
  // GUESTS LANDING SCREEN
  // --------------------------------------------------

  Widget _buildGuestsScreen() {
    final events = widget.eventStore.events;

    return Scaffold(
      backgroundColor: const Color(0xFFF6F7FB),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Guest Management',
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF25233A),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Select an event to manage its guests.',
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 22),

              Expanded(
                child: events.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.people_outline_rounded,
                              size: 65,
                              color: Colors.grey.shade400,
                            ),
                            const SizedBox(height: 15),
                            const Text(
                              'No Events Available',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Create an event before managing guests.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: Colors.grey.shade600,
                              ),
                            ),
                            const SizedBox(height: 18),
                            ElevatedButton.icon(
                              onPressed: () {
                                setState(() {
                                  selectedIndex = 0;
                                });
                              },
                              icon: const Icon(Icons.home),
                              label: const Text('Go to Home'),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: events.length,
                        itemBuilder: (context, index) {
                          final event = events[index];

                          final guestCount = widget.eventStore
                              .getGuestsForEvent(event.id)
                              .length;

                          return Card(
                            color: Colors.white,
                            elevation: 1,
                            margin: const EdgeInsets.only(bottom: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(16),
                            ),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(15),
                              leading: Container(
                                height: 48,
                                width: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFECE9FF),
                                  borderRadius: BorderRadius.circular(13),
                                ),
                                child: const Icon(
                                  Icons.event_rounded,
                                  color: Color(0xFF5B4BDB),
                                ),
                              ),
                              title: Text(
                                event.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              subtitle: Padding(
                                padding: const EdgeInsets.only(top: 7),
                                child: Text(
                                  '$guestCount guest(s) • ${event.category}',
                                  style: TextStyle(
                                    color: Colors.grey.shade600,
                                    fontSize: 12,
                                  ),
                                ),
                              ),
                              trailing: const Icon(
                                Icons.chevron_right_rounded,
                                color: Color(0xFF5B4BDB),
                              ),
                              onTap: () => openGuestManagement(event),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // --------------------------------------------------
  // NAVIGATION BAR
  // --------------------------------------------------

  Widget _buildNavigationBar() {
    return NavigationBar(
      selectedIndex: selectedIndex,
      onDestinationSelected: (index) {
        setState(() {
          selectedIndex = index;
        });
      },
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFFECE9FF),
      labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.people_outline_rounded),
          selectedIcon: Icon(Icons.people_rounded),
          label: 'Guests',
        ),
        NavigationDestination(
          icon: Icon(Icons.analytics_outlined),
          selectedIcon: Icon(Icons.analytics_rounded),
          label: 'Reports',
        ),
        NavigationDestination(
          icon: Icon(Icons.mail_outline_rounded),
          selectedIcon: Icon(Icons.mail_rounded),
          label: 'Invitations',
        ),
        NavigationDestination(
          icon: Icon(Icons.notifications_none_rounded),
          selectedIcon: Icon(Icons.notifications_active_rounded),
          label: 'Reminders',
        ),
        NavigationDestination(
          icon: Icon(Icons.info_outline_rounded),
          selectedIcon: Icon(Icons.info_rounded),
          label: 'About',
        ),
      ],
    );
  }

  // --------------------------------------------------
  // MAIN BUILD
  // --------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.eventStore,
      builder: (context, child) {
        return Scaffold(
          body: IndexedStack(
            index: selectedIndex,
            children: [
              _buildHomeScreen(),
              _buildGuestsScreen(),
              ReportsScreen(
                eventStore: widget.eventStore,
              ),
              InvitationsScreen(
                eventStore: widget.eventStore,
              ),
              RemindersScreen(
                eventStore: widget.eventStore,
              ),
              const AboutScreen(),
            ],
          ),

          bottomNavigationBar: _buildNavigationBar(),

          floatingActionButton: selectedIndex == 0
              ? FloatingActionButton.extended(
                  onPressed: openAddEventScreen,
                  icon: const Icon(Icons.add),
                  label: const Text('Add Event'),
                )
              : null,
        );
      },
    );
  }

  // --------------------------------------------------
  // HOME UI COMPONENTS
  // --------------------------------------------------

  Widget _buildHeader() {
    return const Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'EVENT MANAGER',
                style: TextStyle(
                  color: Color(0xFF5B4BDB),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              SizedBox(height: 7),
              Text(
                'Manage Your Events',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF25233A),
                ),
              ),
              SizedBox(height: 5),
              Text(
                'Plan, organize and keep track of everything.',
                style: TextStyle(
                  fontSize: 13,
                  color: Color(0xFF85839A),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDashboardCard() {
    final totalEvents = widget.eventStore.events.length;
    final upcomingCount = upcomingEvents.length;
    final pastCount = pastEvents.length;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF5B4BDB),
            Color(0xFF8878F4),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF5B4BDB).withAlpha(45),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'TOTAL EVENTS',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(
                      '$totalEvents',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 38,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 5),
                    const Text(
                      'Events in your collection',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                height: 65,
                width: 65,
                decoration: BoxDecoration(
                  color: Colors.white.withAlpha(35),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Icon(
                  Icons.event_available_rounded,
                  color: Colors.white,
                  size: 34,
                ),
              ),
            ],
          ),

          const SizedBox(height: 20),

          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(28),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Row(
              children: [
                Expanded(
                  child: _DashboardStat(
                    label: 'Upcoming',
                    count: upcomingCount,
                    icon: Icons.upcoming_rounded,
                  ),
                ),
                Container(
                  height: 34,
                  width: 1,
                  color: Colors.white30,
                ),
                Expanded(
                  child: _DashboardStat(
                    label: 'Past',
                    count: pastCount,
                    icon: Icons.history_rounded,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle() {
    return const Text(
      'Explore Categories',
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF25233A),
      ),
    );
  }

  Widget _buildCategoryFilters() {
    return SizedBox(
      height: 43,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        separatorBuilder: (_, _) => const SizedBox(width: 9),
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = selectedCategory == category;

          return GestureDetector(
            onTap: () {
              setState(() {
                selectedCategory = category;
              });
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              padding: const EdgeInsets.symmetric(horizontal: 17),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isSelected
                    ? const Color(0xFF5B4BDB)
                    : Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: isSelected
                      ? const Color(0xFF5B4BDB)
                      : const Color(0xFFE8E7F0),
                ),
              ),
              child: Text(
                category,
                style: TextStyle(
                  color: isSelected
                      ? Colors.white
                      : const Color(0xFF77758B),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildEventSectionHeader({
    required String title,
    required int count,
    required IconData icon,
    required Color color,
    required Color backgroundColor,
  }) {
    return Row(
      children: [
        Container(
          height: 38,
          width: 38,
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 20),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF25233A),
            ),
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 11,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: backgroundColor,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Text(
            '$count',
            style: TextStyle(
              color: color,
              fontSize: 12,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionEmptyMessage(String message) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 18,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFECEBF3),
        ),
      ),
      child: Text(
        message,
        style: const TextStyle(
          fontSize: 13,
          color: Color(0xFF85839A),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    final hasSearch = searchQuery.trim().isNotEmpty;

    final message = hasSearch
        ? 'Try another search term or clear the search to see your events.'
        : selectedCategory == 'All'
            ? 'You have not added any events yet. Start by creating your first event.'
            : 'There are no $selectedCategory events available.';

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 24,
        vertical: 35,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: const Color(0xFFECEBF3),
        ),
      ),
      child: Column(
        children: [
          Container(
            height: 75,
            width: 75,
            decoration: const BoxDecoration(
              color: Color(0xFFECE9FF),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.event_note_rounded,
              size: 37,
              color: Color(0xFF5B4BDB),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            'No Events Found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: Color(0xFF25233A),
            ),
          ),
          const SizedBox(height: 8),
          Text(
            message,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              height: 1.6,
              color: Color(0xFF85839A),
            ),
          ),
          if (!hasSearch && selectedCategory == 'All') ...[
            const SizedBox(height: 20),
            ElevatedButton.icon(
              onPressed: openAddEventScreen,
              icon: const Icon(Icons.add),
              label: const Text('Create Event'),
            ),
          ],
        ],
      ),
    );
  }
}

// --------------------------------------------------
// DASHBOARD STAT
// --------------------------------------------------

class _DashboardStat extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;

  const _DashboardStat({
    required this.label,
    required this.count,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          icon,
          color: Colors.white,
          size: 18,
        ),
        const SizedBox(width: 7),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$count',
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 11,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

// --------------------------------------------------
// EVENT CARD
// --------------------------------------------------

class _EventCard extends StatelessWidget {
  final Event event;
  final VoidCallback onTap;

  const _EventCard({
    required this.event,
    required this.onTap,
  });

  DateTime get _dateOnly {
    return DateTime(
      event.date.year,
      event.date.month,
      event.date.day,
    );
  }

  bool get isCompleted {
    final today = DateTime.now();

    final todayOnly = DateTime(
      today.year,
      today.month,
      today.day,
    );

    return _dateOnly.isBefore(todayOnly);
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

  String get formattedDate {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${event.date.day} ${months[event.date.month - 1]} ${event.date.year}';
  }

  IconData get categoryIcon {
    switch (event.category) {
      case 'Birthday':
        return Icons.cake_rounded;
      case 'Wedding':
        return Icons.favorite_rounded;
      case 'Graduation':
        return Icons.school_rounded;
      case 'Meeting':
        return Icons.groups_rounded;
      case 'Conference':
        return Icons.business_center_rounded;
      default:
        return Icons.event_rounded;
    }
  }

  Widget _buildStatusBadge() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 5,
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
            size: 12,
          ),
          const SizedBox(width: 4),
          Text(
            eventStatus,
            style: TextStyle(
              color: statusColor,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(19),
            border: Border.all(
              color: const Color(0xFFECEBF3),
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withAlpha(8),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                height: 52,
                width: 52,
                decoration: BoxDecoration(
                  color: const Color(0xFFECE9FF),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  categoryIcon,
                  color: const Color(0xFF5B4BDB),
                  size: 25,
                ),
              ),
              const SizedBox(width: 14),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      event.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF25233A),
                      ),
                    ),
                    const SizedBox(height: 7),

                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            event.category,
                            style: const TextStyle(
                              color: Color(0xFF5B4BDB),
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        _buildStatusBadge(),
                      ],
                    ),

                    const SizedBox(height: 7),

                    Row(
                      children: [
                        const Icon(
                          Icons.location_on_outlined,
                          size: 14,
                          color: Color(0xFF85839A),
                        ),
                        const SizedBox(width: 3),
                        Expanded(
                          child: Text(
                            event.location,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFF85839A),
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 5),

                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 13,
                          color: Color(0xFF85839A),
                        ),
                        const SizedBox(width: 5),
                        Text(
                          formattedDate,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF85839A),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 5),

              const Icon(
                Icons.chevron_right_rounded,
                color: Color(0xFFB2B0C0),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
