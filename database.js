import * as SQLite from 'expo-sqlite';

let db = null;

export const initDatabase = async () => {
  try {
    db = await SQLite.openDatabaseAsync('bettawareness.db');
    
    await db.execAsync(`
      CREATE TABLE IF NOT EXISTS button_clicks (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        button_type TEXT NOT NULL,
        timestamp INTEGER NOT NULL
      );
    `);
    
    console.log('Database initialized successfully');
  } catch (error) {
    console.error('Error initializing database:', error);
  }
};

export const logButtonClick = async (buttonType) => {
  if (!db) {
    await initDatabase();
  }
  
  try {
    const timestamp = Date.now();
    await db.runAsync(
      'INSERT INTO button_clicks (button_type, timestamp) VALUES (?, ?)',
      [buttonType, timestamp]
    );
    console.log(`Logged ${buttonType} button click at ${timestamp}`);
  } catch (error) {
    console.error('Error logging button click:', error);
  }
};

export const getAllClicks = async () => {
  if (!db) {
    await initDatabase();
  }
  
  try {
    const result = await db.getAllAsync('SELECT * FROM button_clicks ORDER BY timestamp DESC');
    return result;
  } catch (error) {
    console.error('Error getting clicks:', error);
    return [];
  }
};

export const getClicksGroupedByDate = async () => {
  if (!db) {
    await initDatabase();
  }
  
  try {
    const result = await db.getAllAsync(`
      SELECT 
        DATE(timestamp/1000, 'unixepoch') as date,
        button_type,
        COUNT(*) as count
      FROM button_clicks
      GROUP BY date, button_type
      ORDER BY date DESC
    `);
    return result;
  } catch (error) {
    console.error('Error getting grouped clicks:', error);
    return [];
  }
};
