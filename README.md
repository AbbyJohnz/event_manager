# Event Manager

**Event Manager** is a Flutter-based application designed to simplify event planning, organization, and management. It provides an integrated platform where users can manage events, register guests, monitor attendance responses, generate event reports, prepare invitations, and manage event reminders through a user-friendly interface.

The application combines event management, guest management, reporting, and supporting event organization tools into one system.

## Project Overview

Event Manager aims to provide a centralized and organized platform for managing events and their related information.

Users can create and manage events, maintain guest records, monitor guest responses, view event statistics, prepare invitations, and manage reminders. The application also provides search and filtering functionality to make event information easier to access.

The application is developed using Flutter and Dart. Shared Preferences is used for local data persistence, allowing saved application data to remain available when the application is reopened.

## Project Objectives

- To simplify event creation, organization, and management.
- To provide a centralized platform for managing events and their guests.
- To allow users to create, view, update, and delete event information.
- To provide guest registration and RSVP status management.
- To simplify the preparation of guest invitations.
- To provide event reports and analytics for monitoring event information.
- To support event reminder management.
- To provide search and category filtering functionality.
- To maintain application data through local storage.
- To develop a responsive, organized, and user-friendly interface.

## Key Features

### 1. Event Management
- Create new events.
- View event information and details.
- Update existing events.
- Delete events.
- Organize events using categories.
- Distinguish between upcoming and past events.

### 2. Guest Management
- Add guests to specific events.
- View registered guests.
- Update guest information.
- Remove guests from events.
- Manage guest information, including names, phone numbers, and email addresses.

### 3. Guest RSVP Management
- Maintain guest invitation statuses.
- Track guests who are invited, confirmed, or declined.
- View guest attendance response summaries.

### 4. Dashboard and Event Statistics
- Display an overview of registered events.
- View upcoming and past event summaries.
- Display guest statistics.
- Provide an overview of event management activities.

### 5. Search and Category Filtering
- Search for events using relevant information.
- Filter events according to their categories.
- Find event information more easily.

### 6. Event Reports and Analytics
- Display total event statistics.
- View upcoming and past event summaries.
- Display total registered guests.
- Analyze confirmed, invited, and declined guest responses.
- Display event statistics according to categories.
- View upcoming event summaries.

### 7. Guest Invitations
- Generate invitation messages for registered guests.
- Include relevant event information in invitation messages.
- Copy invitation messages for sharing with guests.

### 8. Event Reminders
- View upcoming events.
- Enable or disable reminder preferences for individual events.
- Maintain reminder preferences locally.
- View event dates and remaining time before an event.

### 9. Local Data Persistence
- Store event information locally.
- Store guest information locally.
- Maintain saved data when the application is reopened.
- Store reminder preferences locally.

### 10. Application Navigation and Information
- Provide navigation between the main application sections.
- Access event management, guest management, reports, invitations, and reminders.
- Display application information and team member details through the About section.

### 11. Demo Authentication
- Provide a local demonstration authentication workflow where implemented.
- Support the application's demonstration user experience.

**Note:** Guest invitations currently generate messages that users can copy and share. They are not automatically delivered through SMS or email. Reminder preferences are saved locally, but actual scheduled device or browser notifications are not yet implemented.

## Technologies Used

- **Flutter:** Application development framework.
- **Dart:** Programming language.
- **Shared Preferences:** Local data persistence.
- **Material Design:** User interface components and design.
- **Git:** Version control.
- **GitHub:** Source code collaboration and project tracking.
- **Visual Studio Code:** Development environment.

## Team Members and Responsibilities

| No. | Team Member | Assigned Responsibilities |
|---|---|---|
| 1 | Abednego Gideon Tebuye | Project Integration, Application Architecture, Navigation, Application Theme, and Integration of Application Modules |
| 2 | Mohammed Haji Mohammed | Event and Guest Data Models, Data Management, CRUD Operations, Local Data Persistence, and Data Handling |
| 3 | Emmanuel Julius Juma | Home Screen, Dashboard, Event Statistics, Reports and Analytics, and Summary Displays |
| 4 | Godrich Masaoe | Add/Edit Event Forms, Guest Registration Forms, Input Validation, and Form Error Handling |
| 5 | Hatibu Habil Msuya | Event Details, Event Editing, Guest Management, Guest Information Updates, and RSVP Status Management |
| 6 | Epiphania Valeriani Simoni | About Screen, Team Members Information, Guest Invitations, and Invitation Message Generation |
| 7 | Alphonce Boniface Mwakipolipile | Reusable Event Cards, Guest Cards, Dashboard UI Components, Shared Widgets, and Responsive UI Design |
| 8 | Lucy January Lissu | Search Functionality, Category Filtering, Event Reminders, Application Testing, Documentation, and Quality Assurance |

## Project Structure

```text
lib/
├── data/
│   └── event_store.dart
├── models/
│   ├── event.dart
│   └── guest.dart
├── screens/
│   ├── home_screen.dart
│   ├── add_edit_event_screen.dart
│   ├── event_details_screen.dart
│   ├── guest_management_screen.dart
│   ├── reports_screen.dart
│   ├── invitations_screen.dart
│   ├── reminders_screen.dart
│   └── about_screen.dart
├── utils/
│   └── app_theme.dart
├── widgets/
│   └── event_card.dart
└── main.dart
```

## Installation and Setup

### Prerequisites

Ensure that the following tools are installed:

- Flutter SDK
- Dart SDK
- Visual Studio Code or another compatible IDE
- Git

### Installation Steps

1. Clone the repository:

```bash
git clone https://github.com/AbbyJohnz/event_manager.git
```

2. Navigate to the project directory:

```bash
cd event_manager
```

3. Install project dependencies:

```bash
flutter pub get
```

4. Run the application:

```bash
flutter run
```

To run the application using Google Chrome:

```bash
flutter run -d chrome --web-port=7357
```

## Testing and Code Analysis

Run Flutter static analysis to identify potential code errors and warnings:

```bash
flutter analyze
```

The application should be tested to verify:

- Event creation, editing, and deletion.
- Guest registration and management.
- Guest RSVP status updates.
- Search and category filtering.
- Dashboard statistics and reports.
- Invitation message generation and copying.
- Reminder preference management.
- Local data persistence.
- Navigation between application sections.

## Version Control and Collaboration

This project uses Git and GitHub for source code management, collaboration, and tracking individual team contributions.

**GitHub Repository: **
https://github.com/AbbyJohnz/event_manager

Team members contribute through assigned tasks, Git commits, branches, and Pull Requests. GitHub Issues are used to organize responsibilities, monitor progress, and track completed work.

## Project Status

Event Manager brings together event management, guest management, dashboard statistics, reports and analytics, guest invitations, reminder preferences, search and filtering, and local data persistence.

The application is being developed collaboratively, with each team member responsible for assigned application components. Testing and integration are carried out to ensure that the different components work together as one application.

Some advanced capabilities, including automatic invitation delivery and scheduled device notifications, remain potential future improvements.

## License

This project is developed for educational purposes.