import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:animate_do/animate_do.dart';
import '../services/hospital_service.dart';
import '../utils/theme.dart';

class ResourceScreen extends StatelessWidget {
  const ResourceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final service = context.watch<HospitalService>();
    
    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('COMMAND CENTER METRICS', 
              style: Theme.of(context).textTheme.titleLarge?.copyWith(letterSpacing: 2, color: AppColors.textSecondary)),
            const SizedBox(height: 8),
            Text('Real-time Hospital Performance', 
              style: Theme.of(context).textTheme.displayLarge?.copyWith(fontSize: 32)),
            const SizedBox(height: 32),
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 24,
                mainAxisSpacing: 24,
                childAspectRatio: 1.5,
                children: [
                  _buildOccupancyChart(context, service),
                  _buildOxygenTrend(context),
                  _buildStaffPerformance(context),
                  _buildQuickStats(service),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOccupancyChart(BuildContext context, HospitalService service) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('ICU BED OCCUPANCY', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: PieChart(
                      PieChartData(
                        sections: [
                          PieChartSectionData(
                            color: AppColors.primary,
                            value: (service.totalICU - service.availableICU).toDouble(),
                            title: 'Occupied',
                            radius: 50,
                            titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                          PieChartSectionData(
                            color: AppColors.bg3,
                            value: service.availableICU.toDouble(),
                            title: 'Free',
                            radius: 50,
                            titleStyle: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 24),
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildLegend(AppColors.primary, 'Occupied: ${service.totalICU - service.availableICU}'),
                      const SizedBox(height: 8),
                      _buildLegend(AppColors.bg3, 'Available: ${service.availableICU}'),
                    ],
                  )
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildOxygenTrend(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('OXYGEN CONSUMPTION TREND', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            Expanded(
              child: LineChart(
                LineChartData(
                  gridData: const FlGridData(show: false),
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  lineBarsData: [
                    LineChartBarData(
                      spots: [
                        const FlSpot(0, 3),
                        const FlSpot(2, 2),
                        const FlSpot(4, 5),
                        const FlSpot(6, 3.1),
                        const FlSpot(8, 4),
                        const FlSpot(10, 3),
                      ],
                      isCurved: true,
                      color: AppColors.green,
                      barWidth: 4,
                      belowBarData: BarAreaData(show: true, color: AppColors.green.withOpacity(0.1)),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStaffPerformance(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('STAFF ON DUTY BY DEPT', style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textSecondary)),
            const SizedBox(height: 24),
            Expanded(
              child: BarChart(
                BarChartData(
                  barGroups: [
                    BarChartGroupData(x: 0, barRods: [BarChartRodData(toY: 8, color: AppColors.blue)]),
                    BarChartGroupData(x: 1, barRods: [BarChartRodData(toY: 12, color: AppColors.primary)]),
                    BarChartGroupData(x: 2, barRods: [BarChartRodData(toY: 4, color: AppColors.amber)]),
                    BarChartGroupData(x: 3, barRods: [BarChartRodData(toY: 6, color: AppColors.secondary)]),
                  ],
                  titlesData: const FlTitlesData(show: false),
                  borderData: FlBorderData(show: false),
                  gridData: const FlGridData(show: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickStats(HospitalService service) {
    return Column(
      children: [
        Expanded(
          child: Row(
            children: [
              Expanded(child: _buildStatCard('ADMISSIONS (24h)', '42', Icons.trending_up, AppColors.green)),
              const SizedBox(width: 24),
              Expanded(child: _buildStatCard('AVG ETA', '7.5m', Icons.timer, AppColors.amber)),
            ],
          ),
        ),
        const SizedBox(height: 24),
        Expanded(
          child: Row(
            children: [
              Expanded(child: _buildStatCard('SUCCESS RATE', '98.2%', Icons.check_circle, AppColors.blue)),
              const SizedBox(width: 24),
              Expanded(child: _buildStatCard('ACTIVE AMB', '8', Icons.emergency, AppColors.primary)),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: color, size: 24),
            const SizedBox(height: 8),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(value, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
            ),
            const SizedBox(height: 2),
            Text(title, 
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 9, color: AppColors.textSecondary)),
          ],
        ),
      ),
    );
  }

  Widget _buildLegend(Color color, String text) {
    return Row(
      children: [
        Container(width: 12, height: 12, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3))),
        const SizedBox(width: 8),
        Text(text, style: const TextStyle(fontSize: 12, color: AppColors.textSecondary)),
      ],
    );
  }
}
