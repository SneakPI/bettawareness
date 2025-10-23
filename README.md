# bettawareness

Track habits by checking how often you reached your goal

## Overview

Bettawareness is a mobile habit tracking app that helps you monitor your progress with a simple two-button interface. Track your achievements (💪) and setbacks (🙈) with just a tap.

## Features

- **Simple Interface**: Two large emoji buttons (🙈 and 💪) for quick logging
- **Automatic Logging**: Every button press is logged with a timestamp in a local SQLite database
- **Data Export**: Export your data as CSV or XLSX files for external analysis
- **Visual Analytics**: View your progress with interactive charts and statistics
- **Settings**: Access export options and analytics from the settings screen

## Installation

1. Clone the repository:
   ```bash
   git clone https://github.com/SneakPI/bettawareness.git
   cd bettawareness
   ```

2. Install dependencies:
   ```bash
   npm install
   ```

3. Start the development server:
   ```bash
   npm start
   ```

4. Run on your device:
   - Install the Expo Go app on your iOS or Android device
   - Scan the QR code shown in the terminal
   
   Or run on a simulator:
   - iOS: `npm run ios` (requires macOS)
   - Android: `npm run android` (requires Android Studio)
   - Web: `npm run web`

## How to Use

### Main Screen
- When you open the app, you'll see two large buttons in the center:
  - **🙈 (left button)**: Track setbacks or missed goals
  - **💪 (right button)**: Track achievements or reached goals
- Each button press is automatically logged with a timestamp
- Tap the gear icon (⚙️) in the top right to access settings

### Settings Screen
- **Export Data**: Export your logged data as CSV or XLSX files
- **View Analytics**: Navigate to the analytics screen to see your progress

### Analytics Screen
- View total clicks and breakdown by button type
- See a line chart of your activity over the last 7 days
- Track trends and patterns in your habit formation

## Technology Stack

- **React Native**: Cross-platform mobile development
- **Expo**: Development framework and tooling
- **SQLite**: Local database for data persistence
- **React Navigation**: Screen navigation
- **React Native Chart Kit**: Data visualization
- **Expo File System & Sharing**: Data export functionality

## License

This project is licensed under the GNU General Public License v3.0 - see the [LICENSE](LICENSE) file for details.
