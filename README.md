# Event Manager

**Event Manager** is a Flutter-based application designed to simplify event organization and management. The application allows users to create, view, update, search, categorize, and manage events through a user-friendly interface.

## Project Overview

Event Manager aims to provide a simple and organized platform for managing event information, including event titles, descriptions, categories, locations, and dates.

The application is developed using Flutter and Dart, with local data persistence to ensure that saved events remain available when the application is reopened.

## Objectives

- To simplify event creation and management.
- To provide an organized platform for viewing upcoming and past events.
- To enable users to update and delete event information.
- To provide search and category filtering functionality.
- To develop a responsive and user-friendly interface.

## Key Features

- **Event Creation:** Add new events with relevant information.
- **Event Management:** View, edit, and delete existing events.
- **Event Categories:** Organize events according to their categories.
- **Search Functionality:** Search for events using relevant information.
- **Event Status:** Distinguish between upcoming and completed events.
- **Local Data Persistence:** Save event information locally.
- **Dashboard:** View event statistics and summaries.
- **Navigation:** Navigate between application screens.

## Technologies Used

- Flutter
- Dart
- Shared Preferences
- Git and GitHub
- Visual Studio Code

## Team Members and Responsibilities

| No. | Team Member | Assigned Responsibility |
|---|---|---|
| 1 | Abednego Gideon Tebuye | Project Integration, Navigation and Application Theme |
| 2 | Mohammed Haji Mohammed | Event Model and CRUD Data Management |
| 3 | Emmanuel Julius Juma | Home Screen and Dashboard |
| 4 | Godrich Masaoe | Add Event Form and Form Validation |
| 5 | Hatibu Habil Msuya | Event Details and Edit Event |
| 6 | Epiphania Valeriani Simoni | About Screen and Team Members Information |
| 7 | Alphonce Boniface Mwakipolipile | Reusable Event Card and UI Components |
| 8 | Lucy January Lissu | Search, Category Filtering, Testing and Documentation |

## Project Structure

```text
lib/
├── data/
│   └── event_store.dart
├── models/
│   └── event.dart
├── screens/
│   ├── home_screen.dart
│   ├── add_edit_event_screen.dart
│   ├── event_details_screen.dart
│   └── about_screen.dart
├── utils/
│   └── app_theme.dart
├── widgets/
│   └── event_card.dart
└── main.dart
```

## Installation and Setup

1. Clone the repository:

```bash
git clone https://github.com/AbbyJohnz/event_manager.git
```

2. Navigate to the project directory:

```bash
cd event_manager
```

3. Install dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

## Testing

Run Flutter static analysis:

```bash
flutter analyze
```

## Version Control

This project uses Git and GitHub for source code management, collaboration, and project tracking.

Repository: https://github.com/AbbyJohnz/event_manager

## Project Status

The application includes the main event management functionality, navigation, user interface, and local data persistence. Further improvements and testing may be carried out as development continues.

## License

This project is developed for educational purposes.