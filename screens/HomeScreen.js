import React from 'react';
import { StyleSheet, Text, View, TouchableOpacity } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { logButtonClick } from '../database';

export default function HomeScreen({ navigation }) {
  const handleButtonPress = async (buttonType) => {
    await logButtonClick(buttonType);
    // Optional: Show feedback
    console.log(`Button ${buttonType} pressed`);
  };

  return (
    <View style={styles.container}>
      {/* Settings button in top right */}
      <TouchableOpacity 
        style={styles.settingsButton}
        onPress={() => navigation.navigate('Settings')}
      >
        <Ionicons name="settings" size={32} color="#333" />
      </TouchableOpacity>

      {/* Main content - two large emoji buttons */}
      <View style={styles.buttonContainer}>
        <TouchableOpacity 
          style={[styles.emojiButton, styles.leftButton]}
          onPress={() => handleButtonPress('🙈')}
        >
          <Text style={styles.emoji}>🙈</Text>
        </TouchableOpacity>

        <TouchableOpacity 
          style={[styles.emojiButton, styles.rightButton]}
          onPress={() => handleButtonPress('💪')}
        >
          <Text style={styles.emoji}>💪</Text>
        </TouchableOpacity>
      </View>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f5f5f5',
  },
  settingsButton: {
    position: 'absolute',
    top: 50,
    right: 20,
    zIndex: 10,
    padding: 10,
  },
  buttonContainer: {
    flex: 1,
    flexDirection: 'row',
    alignItems: 'center',
    justifyContent: 'center',
    paddingHorizontal: 20,
  },
  emojiButton: {
    width: 140,
    height: 140,
    borderRadius: 20,
    alignItems: 'center',
    justifyContent: 'center',
    margin: 10,
    shadowColor: '#000',
    shadowOffset: {
      width: 0,
      height: 2,
    },
    shadowOpacity: 0.25,
    shadowRadius: 3.84,
    elevation: 5,
  },
  leftButton: {
    backgroundColor: '#FFE5E5',
  },
  rightButton: {
    backgroundColor: '#E5F5FF',
  },
  emoji: {
    fontSize: 70,
  },
});
