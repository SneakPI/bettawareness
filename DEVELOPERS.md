# Developer Guide

## Project Structure

```
bettawareness/
├── App.js                      # Main app component with navigation
├── database.js                 # SQLite database utilities
├── export.js                   # CSV/XLSX export functionality
├── screens/
│   ├── HomeScreen.js          # Main screen with emoji buttons
│   ├── SettingsScreen.js      # Settings and export options
│   └── AnalyticsScreen.js     # Visual analytics and charts
├── assets/                     # App icons and images
├── package.json               # Dependencies and scripts
└── README.md                  # User documentation
```

## Key Dependencies

- **expo**: Framework for React Native development
- **expo-sqlite**: Local SQLite database
- **expo-file-system**: File system access for exports
- **expo-sharing**: Share files with other apps
- **@react-navigation/native**: Navigation framework
- **@react-navigation/native-stack**: Stack navigation
- **react-native-chart-kit**: Charts and graphs
- **react-native-svg**: SVG rendering (required by chart-kit)

## Development Setup

1. **Prerequisites:**
   - Node.js 14+ and npm
   - iOS Simulator (macOS only) or Android Emulator
   - Expo Go app on physical device (optional)

2. **Install dependencies:**
   ```bash
   npm install
   ```

3. **Start development server:**
   ```bash
   npm start
   ```

4. **Run on platform:**
   - iOS: `npm run ios` (macOS required)
   - Android: `npm run android`
   - Web: Install web deps first: `npx expo install react-dom react-native-web`, then `npm run web`

## Database Management

The app uses SQLite for local data storage. The database is automatically initialized on app start.

**Location:** The database file is stored in the app's document directory.

**Schema:**
```sql
CREATE TABLE button_clicks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  button_type TEXT NOT NULL,
  timestamp INTEGER NOT NULL
);
```

**Functions:**
- `initDatabase()`: Creates the database and tables
- `logButtonClick(buttonType)`: Inserts a new click record
- `getAllClicks()`: Returns all clicks ordered by timestamp
- `getClicksGroupedByDate()`: Returns aggregated data by date and button type

## Adding New Features

### Adding a New Screen

1. Create a new file in `screens/` directory
2. Import and add to the Stack Navigator in `App.js`
3. Navigate using `navigation.navigate('ScreenName')`

### Adding New Database Tables

1. Modify the `initDatabase()` function in `database.js`
2. Add corresponding query functions
3. Update export functions if needed

### Modifying Charts

Charts are rendered using `react-native-chart-kit`. See the AnalyticsScreen component for examples.

Common chart types:
- LineChart
- BarChart
- PieChart
- ProgressChart

## Export Functionality

The export system creates CSV or XLSX files from the database and shares them using the device's native sharing dialog.

**CSV Format:** Standard comma-separated values
**XLSX Format:** Tab-separated values (compatible with Excel)

Both formats include:
- ID
- Button Type (emoji)
- Timestamp (Unix milliseconds)
- Date (ISO 8601 format)

## Customization

### Changing Button Emojis

Edit `screens/HomeScreen.js`:
```javascript
<Text style={styles.emoji}>🙈</Text>  // Change to your emoji
```

And update the database logging:
```javascript
await logButtonClick('🙈');  // Change to match your emoji
```

### Changing Colors

Edit the StyleSheet in each screen file. Key colors:
- `styles.leftButton.backgroundColor`: Left button color
- `styles.rightButton.backgroundColor`: Right button color
- Chart colors in AnalyticsScreen

### Modifying Chart Duration

Edit `getChartData()` in `screens/AnalyticsScreen.js`:
```javascript
const last7Days = groupedData.slice(0, 7);  // Change 7 to desired number of days
```

## Troubleshooting

**Database not initializing:**
- Check console logs for error messages
- Ensure SQLite permissions are granted
- Try clearing app data and restarting

**Export not working:**
- Verify file system permissions
- Check if device supports sharing
- Ensure data exists in database

**Charts not displaying:**
- Check if data is available
- Verify react-native-svg is installed
- Look for console errors

## Building for Production

### iOS (requires macOS)
```bash
npm install -g eas-cli
eas build --platform ios
```

### Android
```bash
npm install -g eas-cli
eas build --platform android
```

For detailed build instructions, see [Expo Build Documentation](https://docs.expo.dev/build/introduction/).

## Testing

Currently, there is no automated test suite. Manual testing checklist:

- [ ] Both emoji buttons log clicks correctly
- [ ] Settings screen opens from home screen
- [ ] Analytics screen opens from settings screen
- [ ] Back buttons navigate correctly
- [ ] CSV export creates and shares file
- [ ] XLSX export creates and shares file
- [ ] Charts display correctly with data
- [ ] "No data" state shows when database is empty
- [ ] Statistics cards show correct counts

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly on both iOS and Android if possible
5. Submit a pull request

## License

GNU General Public License v3.0
