import React, { useState, useEffect } from 'react';
import { StyleSheet, Text, View, TouchableOpacity, ScrollView, Dimensions } from 'react-native';
import { Ionicons } from '@expo/vector-icons';
import { LineChart, BarChart } from 'react-native-chart-kit';
import { getAllClicks, getClicksGroupedByDate } from '../database';

const screenWidth = Dimensions.get('window').width;

export default function AnalyticsScreen({ navigation }) {
  const [clicksData, setClicksData] = useState([]);
  const [groupedData, setGroupedData] = useState([]);
  const [stats, setStats] = useState({
    total: 0,
    monkey: 0,
    muscle: 0,
  });

  useEffect(() => {
    loadData();
  }, []);

  const loadData = async () => {
    const clicks = await getAllClicks();
    const grouped = await getClicksGroupedByDate();
    
    setClicksData(clicks);
    setGroupedData(grouped);
    
    // Calculate stats
    const monkeyCount = clicks.filter(c => c.button_type === '🙈').length;
    const muscleCount = clicks.filter(c => c.button_type === '💪').length;
    
    setStats({
      total: clicks.length,
      monkey: monkeyCount,
      muscle: muscleCount,
    });
  };

  const getChartData = () => {
    // Get last 7 days of data
    const last7Days = groupedData.slice(0, 7).reverse();
    
    if (last7Days.length === 0) {
      return {
        labels: ['No Data'],
        datasets: [
          {
            data: [0],
            color: (opacity = 1) => `rgba(255, 107, 107, ${opacity})`,
          },
          {
            data: [0],
            color: (opacity = 1) => `rgba(78, 205, 196, ${opacity})`,
          },
        ],
      };
    }

    const labels = last7Days.map(d => {
      const date = new Date(d.date);
      return `${date.getMonth() + 1}/${date.getDate()}`;
    });
    
    const monkeyData = last7Days.map(d => 
      d.button_type === '🙈' ? d.count : 0
    );
    
    const muscleData = last7Days.map(d => 
      d.button_type === '💪' ? d.count : 0
    );

    return {
      labels,
      datasets: [
        {
          data: monkeyData.length > 0 ? monkeyData : [0],
          color: (opacity = 1) => `rgba(255, 107, 107, ${opacity})`,
        },
        {
          data: muscleData.length > 0 ? muscleData : [0],
          color: (opacity = 1) => `rgba(78, 205, 196, ${opacity})`,
        },
      ],
    };
  };

  return (
    <View style={styles.container}>
      {/* Back button */}
      <TouchableOpacity 
        style={styles.backButton}
        onPress={() => navigation.goBack()}
      >
        <Ionicons name="arrow-back" size={28} color="#333" />
      </TouchableOpacity>

      <ScrollView style={styles.content}>
        <Text style={styles.title}>Analytics</Text>

        {/* Stats Cards */}
        <View style={styles.statsContainer}>
          <View style={styles.statCard}>
            <Text style={styles.statValue}>{stats.total}</Text>
            <Text style={styles.statLabel}>Total Clicks</Text>
          </View>
          
          <View style={[styles.statCard, styles.monkeyCard]}>
            <Text style={styles.statEmoji}>🙈</Text>
            <Text style={styles.statValue}>{stats.monkey}</Text>
            <Text style={styles.statLabel}>Monkey</Text>
          </View>
          
          <View style={[styles.statCard, styles.muscleCard]}>
            <Text style={styles.statEmoji}>💪</Text>
            <Text style={styles.statValue}>{stats.muscle}</Text>
            <Text style={styles.statLabel}>Muscle</Text>
          </View>
        </View>

        {/* Chart Section */}
        <View style={styles.chartSection}>
          <Text style={styles.chartTitle}>Last 7 Days</Text>
          {clicksData.length > 0 ? (
            <LineChart
              data={getChartData()}
              width={screenWidth - 40}
              height={220}
              chartConfig={{
                backgroundColor: '#fff',
                backgroundGradientFrom: '#fff',
                backgroundGradientTo: '#fff',
                decimalPlaces: 0,
                color: (opacity = 1) => `rgba(0, 0, 0, ${opacity})`,
                labelColor: (opacity = 1) => `rgba(0, 0, 0, ${opacity})`,
                style: {
                  borderRadius: 16,
                },
                propsForDots: {
                  r: '6',
                  strokeWidth: '2',
                  stroke: '#ffa726',
                },
              }}
              bezier
              style={styles.chart}
            />
          ) : (
            <View style={styles.noDataContainer}>
              <Ionicons name="bar-chart-outline" size={64} color="#ccc" />
              <Text style={styles.noDataText}>No data yet</Text>
              <Text style={styles.noDataSubtext}>Start clicking buttons to see analytics!</Text>
            </View>
          )}
        </View>

        {/* Legend */}
        {clicksData.length > 0 && (
          <View style={styles.legend}>
            <View style={styles.legendItem}>
              <View style={[styles.legendColor, { backgroundColor: '#FF6B6B' }]} />
              <Text style={styles.legendText}>🙈 Monkey</Text>
            </View>
            <View style={styles.legendItem}>
              <View style={[styles.legendColor, { backgroundColor: '#4ECDC4' }]} />
              <Text style={styles.legendText}>💪 Muscle</Text>
            </View>
          </View>
        )}
      </ScrollView>
    </View>
  );
}

const styles = StyleSheet.create({
  container: {
    flex: 1,
    backgroundColor: '#f5f5f5',
  },
  backButton: {
    position: 'absolute',
    top: 50,
    left: 20,
    zIndex: 10,
    padding: 10,
  },
  content: {
    flex: 1,
    paddingTop: 100,
    paddingHorizontal: 20,
  },
  title: {
    fontSize: 32,
    fontWeight: 'bold',
    marginBottom: 20,
    color: '#333',
  },
  statsContainer: {
    flexDirection: 'row',
    justifyContent: 'space-between',
    marginBottom: 20,
  },
  statCard: {
    flex: 1,
    backgroundColor: '#fff',
    borderRadius: 12,
    padding: 16,
    marginHorizontal: 4,
    alignItems: 'center',
    shadowColor: '#000',
    shadowOffset: {
      width: 0,
      height: 1,
    },
    shadowOpacity: 0.1,
    shadowRadius: 2,
    elevation: 2,
  },
  monkeyCard: {
    backgroundColor: '#FFE5E5',
  },
  muscleCard: {
    backgroundColor: '#E5F5FF',
  },
  statEmoji: {
    fontSize: 24,
    marginBottom: 4,
  },
  statValue: {
    fontSize: 24,
    fontWeight: 'bold',
    color: '#333',
  },
  statLabel: {
    fontSize: 12,
    color: '#666',
    marginTop: 4,
  },
  chartSection: {
    backgroundColor: '#fff',
    borderRadius: 12,
    padding: 16,
    marginBottom: 20,
    shadowColor: '#000',
    shadowOffset: {
      width: 0,
      height: 1,
    },
    shadowOpacity: 0.1,
    shadowRadius: 2,
    elevation: 2,
  },
  chartTitle: {
    fontSize: 18,
    fontWeight: '600',
    marginBottom: 16,
    color: '#333',
  },
  chart: {
    marginVertical: 8,
    borderRadius: 16,
  },
  noDataContainer: {
    alignItems: 'center',
    paddingVertical: 40,
  },
  noDataText: {
    fontSize: 18,
    fontWeight: '600',
    color: '#999',
    marginTop: 16,
  },
  noDataSubtext: {
    fontSize: 14,
    color: '#ccc',
    marginTop: 8,
  },
  legend: {
    flexDirection: 'row',
    justifyContent: 'center',
    marginBottom: 20,
  },
  legendItem: {
    flexDirection: 'row',
    alignItems: 'center',
    marginHorizontal: 12,
  },
  legendColor: {
    width: 12,
    height: 12,
    borderRadius: 6,
    marginRight: 8,
  },
  legendText: {
    fontSize: 14,
    color: '#666',
  },
});
