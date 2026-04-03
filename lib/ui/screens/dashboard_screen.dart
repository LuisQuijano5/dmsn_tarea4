import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:firebase_auth/firebase_auth.dart'; 
import 'package:tarea4/data/database/services_db.dart'; 

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late Future<Map<String, dynamic>> _dashboardData;

  @override
  void initState() {
    super.initState();
    _dashboardData = _loadDashboardStats();
  }

  Future<Map<String, dynamic>> _loadDashboardStats() async {
    final db = ServicesDB();
    final clients = await db.getTotalClients();
    final services = await db.getActiveServices();
    final statusMap = await db.getOrdersByStatus();
    final monthsMap = await db.getOrdersByMonth();

    return {
      'clients': clients,
      'services': services,
      'status': statusMap,
      'months': monthsMap,
    };
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final userEmail = FirebaseAuth.instance.currentUser?.email ?? "Admin";

    return Scaffold(
      backgroundColor: colorScheme.surface,
      body: SafeArea(
        child: FutureBuilder<Map<String, dynamic>>(
          future: _dashboardData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text("Error loading data: ${snapshot.error}"));
            }

            final data = snapshot.data!;
            final statusData = data['status'] as Map<String, int>;
            final monthData = data['months'] as Map<int, int>;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Hi, $userEmail",
                    style: TextStyle(
                      fontSize: 16,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                  Text(
                    "Dashboard",
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: colorScheme.onSurface,
                    ),
                  ),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Expanded(
                        child: _buildKpiCard(
                          title: "Total Clients",
                          value: data['clients'].toString(),
                          icon: Icons.people_alt,
                          color: Colors.blue,
                          colorScheme: colorScheme,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: _buildKpiCard(
                          title: "Services",
                          value: data['services'].toString(),
                          icon: Icons.build_circle,
                          color: Colors.orange,
                          colorScheme: colorScheme,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 30),

                  Text(
                    "Orders per Month",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorScheme.onSurface),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    height: 200,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceVariant.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: LineChart(_buildLineChartData(colorScheme, monthData)),
                  ),
                  const SizedBox(height: 30),

                  Text(
                    "Sales Status",
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: colorScheme.onSurface),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    height: 200,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: colorScheme.surfaceVariant.withOpacity(0.3),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: BarChart(_buildBarChartData(colorScheme, statusData)),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          }
        ),
      ),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required ColorScheme colorScheme,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surfaceVariant.withOpacity(0.3),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 28),
          const SizedBox(height: 12),
          Text(
            value,
            style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: colorScheme.onSurface),
          ),
          Text(
            title,
            style: TextStyle(fontSize: 14, color: colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }

  LineChartData _buildLineChartData(ColorScheme colorScheme, Map<int, int> monthData) {
    List<FlSpot> spots = [];
    if (monthData.isEmpty) {
      spots = const [FlSpot(1, 0)]; 
    } else {
      monthData.forEach((month, count) {
        spots.add(FlSpot(month.toDouble(), count.toDouble()));
      });
      spots.sort((a, b) => a.x.compareTo(b.x));
    }

    final titleStyle = TextStyle(
      color: colorScheme.onSurfaceVariant, 
      fontWeight: FontWeight.bold, 
      fontSize: 10
    );

    return LineChartData(
      gridData: const FlGridData(show: false),
      minX: 1,
      maxX: 12,
      minY: 0,
      titlesData: FlTitlesData(
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true, 
            reservedSize: 30, 
            interval: 5,
            getTitlesWidget: (value, meta) {
              return SideTitleWidget(
                meta: meta,
                child: Text(value.toInt().toString(), style: titleStyle),
              );
            },
          ),
        ),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true, 
            reservedSize: 22, 
            interval: 1,
            getTitlesWidget: (value, meta) {
              return SideTitleWidget(
                meta: meta,
                child: Text(value.toInt().toString(), style: titleStyle),
              );
            },
          ),
        ), 
      ),
      borderData: FlBorderData(show: false),
      lineBarsData: [
        LineChartBarData(
          spots: spots,
          isCurved: true,
          color: colorScheme.primary,
          barWidth: 4,
          isStrokeCapRound: true,
          belowBarData: BarAreaData(show: true, color: colorScheme.primary.withOpacity(0.2)),
        ),
      ],
    );
  }

  BarChartData _buildBarChartData(ColorScheme colorScheme, Map<String, int> statusData) {
    int completados = _getSumFromMap(statusData, ['completed', 'completado', 'cumplido']);
    int enProceso = _getSumFromMap(statusData, ['pending', 'en proceso', 'por cumplir']);
    int cancelados = _getSumFromMap(statusData, ['canceled', 'cancelado']);

    final titleStyle = TextStyle(
      color: colorScheme.onSurfaceVariant, 
      fontWeight: FontWeight.bold, 
      fontSize: 10
    );

    return BarChartData(
      gridData: const FlGridData(show: false),
      titlesData: FlTitlesData(
        rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        leftTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
        bottomTitles: AxisTitles(
          sideTitles: SideTitles(
            showTitles: true,
            getTitlesWidget: (double value, TitleMeta meta) {
              Widget text;
              switch (value.toInt()) {
                case 0:
                  text = Text('Completed', style: titleStyle);
                  break;
                case 1:
                  text = Text('Pending', style: titleStyle);
                  break;
                case 2:
                  text = Text('Canceled', style: titleStyle);
                  break;
                default:
                  text = const Text('');
                  break;
              }
              return SideTitleWidget(
                meta: meta,
                child: text,
              );
            },
          ),
        ),
      ),
      borderData: FlBorderData(show: false),
      barGroups: [
        BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: completados.toDouble(), color: Colors.green, width: 20, borderRadius: BorderRadius.circular(4))]),
        BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: enProceso.toDouble(), color: Colors.orange, width: 20, borderRadius: BorderRadius.circular(4))]),
        BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: cancelados.toDouble(), color: Colors.red, width: 20, borderRadius: BorderRadius.circular(4))]),
      ],
    );
  }

  int _getSumFromMap(Map<String, int> data, List<String> targetKeys) {
    int sum = 0;
    data.forEach((key, value) {
      if (targetKeys.contains(key.toLowerCase())) {
        sum += value;
      }
    });
    return sum;
  } 
}