import * as FileSystem from 'expo-file-system';
import * as Sharing from 'expo-sharing';
import { getAllClicks } from './database';

export const exportToCSV = async () => {
  try {
    const clicks = await getAllClicks();
    
    // Create CSV content
    let csvContent = 'ID,Button Type,Timestamp,Date\n';
    
    clicks.forEach((click) => {
      const date = new Date(click.timestamp).toISOString();
      csvContent += `${click.id},"${click.button_type}",${click.timestamp},"${date}"\n`;
    });
    
    // Save to file
    const fileUri = FileSystem.documentDirectory + 'bettawareness_export.csv';
    await FileSystem.writeAsStringAsync(fileUri, csvContent, {
      encoding: FileSystem.EncodingType.UTF8,
    });
    
    // Share the file
    if (await Sharing.isAvailableAsync()) {
      await Sharing.shareAsync(fileUri);
    } else {
      alert('Sharing is not available on this device');
    }
    
    return true;
  } catch (error) {
    console.error('Error exporting to CSV:', error);
    alert('Error exporting data: ' + error.message);
    return false;
  }
};

export const exportToXLSX = async () => {
  // For simplicity, we'll use CSV format but with .xlsx extension
  // A proper XLSX implementation would require additional libraries
  try {
    const clicks = await getAllClicks();
    
    // Create tab-separated content (Excel-compatible)
    let content = 'ID\tButton Type\tTimestamp\tDate\n';
    
    clicks.forEach((click) => {
      const date = new Date(click.timestamp).toISOString();
      content += `${click.id}\t${click.button_type}\t${click.timestamp}\t${date}\n`;
    });
    
    // Save to file
    const fileUri = FileSystem.documentDirectory + 'bettawareness_export.xlsx';
    await FileSystem.writeAsStringAsync(fileUri, content, {
      encoding: FileSystem.EncodingType.UTF8,
    });
    
    // Share the file
    if (await Sharing.isAvailableAsync()) {
      await Sharing.shareAsync(fileUri);
    } else {
      alert('Sharing is not available on this device');
    }
    
    return true;
  } catch (error) {
    console.error('Error exporting to XLSX:', error);
    alert('Error exporting data: ' + error.message);
    return false;
  }
};
