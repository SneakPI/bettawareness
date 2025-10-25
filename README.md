# bettawareness

Track habits by checking how often you reached your goal

## Overview

Bettawareness is a mobile habit tracking app built with Flutter that helps you monitor your progress with a simple two-button interface. Track your achievements and setbacks with customizable emoji buttons and analyze your progress over time.

## Features

- **Simple Interface**: Two large customizable emoji buttons for quick logging
- **Project Management**: Create and manage multiple habit tracking projects
- **Automatic Logging**: Every button press is logged with timestamp in a local SQLite database
- **Data Export**: Export your data as CSV files for external analysis
- **Visual Analytics**: View your progress with interactive charts showing absolute values or percentages
- **Time Frame Analysis**: Analyze your data by days, weeks, or months
- **Customization**: Choose your own emojis and colors for each button per project
- **Cross-Platform**: Runs on iOS, Android, Web, Windows, macOS, and Linux

## Installation

### Prerequisites

- Flutter SDK (3.0+)
- Dart SDK
- Android Studio (for Android development)
- Xcode (for iOS development, macOS only)

### Setup

1. Clone the repository:

   ```bash
   git clone https://github.com/SneakPI/bettawareness.git
   cd bettawareness
   ```

2. Install dependencies:

   ```bash
   flutter pub get
   ```

3. Run the app:

   ```bash
   flutter run
   ```

   Or for specific platforms:

   - iOS: `flutter run -d ios`
   - Android: `flutter run -d android`
   - Web: `flutter run -d chrome`
   - Desktop: `flutter run -d windows|macos|linux`

## How to Use

### Main Screen

- **Project Selection**: Tap the project name in the app bar to switch between projects
- **Two Action Buttons**:
  - Left button (customizable emoji): Track one type of behavior
  - Right button (customizable emoji): Track the alternative behavior
- Each button press is automatically logged with a timestamp
- Access settings via the gear icon (⚙️) in the top right

### Analytics Screen

- **Interactive Charts**: View your data as line charts with customizable time frames
- **Toggle View**: Switch between absolute numbers and percentage distribution
- **Time Frames**: Analyze data by days, weeks, or months
- **Legend**: Color-coded visualization with your custom emojis

### Data Management Screen

- **Entry Table**: View, edit, and delete individual entries
- **Bulk Operations**: Select multiple entries for batch editing or deletion
- **Export Functionality**: Export data as CSV files for external analysis

### Settings Screen

- **Emoji Customization**: Choose custom emojis for your left and right buttons
- **Color Themes**: Customize colors for each button
- **Data Export**: Quick access to export your tracking data
- **Project Management**: Create, rename, or delete projects

### Project Management

- **Multiple Projects**: Track different habits separately
- **Project-Specific Settings**: Each project has its own emoji, color, and percentage chart settings
- **Easy Switching**: Quick project selection from the main screen

## Technology Stack

- **Flutter**: Cross-platform UI framework
- **Dart**: Programming language
- **SQLite**: Local database for data persistence (via sqflite package)
- **SharedPreferences**: Settings and project configuration storage
- **FL Chart**: Interactive chart visualization
- **Material Design 3**: Modern UI design system

## Architecture

- **Service Layer**: Centralized business logic with ProjectService and DatabaseService
- **Screen Components**: Modular screen structure with HomeContent, ChartContent, and DataContent
- **Widget Library**: Reusable components for dialogs, tables, and UI elements
- **Constants**: Centralized configuration and theming

## License

This project is licensed under the GNU General Public License v3.0 - see the [LICENSE](LICENSE) file for details.

## Contributing

Feel free to contribute ideas for future features! 🚀
