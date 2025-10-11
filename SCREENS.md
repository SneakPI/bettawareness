# App Screens Documentation

## 1. Home Screen (Main Screen)

The home screen is the default screen when the app starts.

**Features:**
- Two large emoji buttons centered on the screen:
  - 🙈 (left button) - Pink background (#FFE5E5)
  - 💪 (right button) - Blue background (#E5F5FF)
- Settings gear icon (⚙️) in the top right corner
- Each button press is automatically logged to the database

**Behavior:**
- Tapping either emoji button logs the click with a timestamp
- Tapping the gear icon navigates to the Settings screen

## 2. Settings Screen

Accessed by tapping the gear icon from the Home screen.

**Features:**
- Back button (←) in the top left corner
- Export Data section with two options:
  - Export as CSV (with document icon)
  - Export as XLSX (with spreadsheet icon)
- Analytics section:
  - View Analytics button (navigates to Analytics screen)
- About section with app description and version

**Behavior:**
- Export buttons create and share files with all logged data
- View Analytics button navigates to the Analytics screen
- Back button returns to the Home screen

## 3. Analytics Screen

Shows visual statistics of button clicks.

**Features:**
- Back button (←) in the top left corner
- Statistics cards showing:
  - Total clicks
  - 🙈 Monkey button clicks
  - 💪 Muscle button clicks
- Line chart displaying the last 7 days of activity
- Legend showing color coding for each button type

**Behavior:**
- Loads data from the database on screen load
- Displays "No data yet" message if no clicks are logged
- Back button returns to the previous screen

## Database Schema

```sql
CREATE TABLE button_clicks (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  button_type TEXT NOT NULL,  -- Either '🙈' or '💪'
  timestamp INTEGER NOT NULL  -- Unix timestamp in milliseconds
);
```

## Export Format

### CSV Format
```
ID,Button Type,Timestamp,Date
1,"🙈",1697000000000,"2024-10-11T12:00:00.000Z"
2,"💪",1697000060000,"2024-10-11T12:01:00.000Z"
```

### XLSX Format
Tab-separated values that can be opened in Excel or similar applications.

## Navigation Flow

```
Home Screen
    ↓
    ├── Settings Button (⚙️)
    │   ↓
    │   Settings Screen
    │       ↓
    │       ├── Export as CSV → Share CSV file
    │       ├── Export as XLSX → Share XLSX file
    │       └── View Analytics
    │           ↓
    │           Analytics Screen
    │               ↓
    │               Back Button → Settings Screen
    │
    └── Emoji Buttons (🙈/💪)
        ↓
        Log to Database
```

## Color Scheme

- Background: #f5f5f5 (light gray)
- Monkey button: #FFE5E5 (light pink)
- Muscle button: #E5F5FF (light blue)
- Cards/Panels: #ffffff (white)
- Text: #333333 (dark gray)
- Secondary text: #666666, #999999, #cccccc (various grays)
- Chart colors:
  - Monkey (🙈): #FF6B6B (red)
  - Muscle (💪): #4ECDC4 (teal)
