import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../theme_constants.dart';
import '../providers/feeding_provider.dart';

class StatsScreen extends StatelessWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FeedingProvider>(context);
    final history = provider.history;
    
    // Calculate 7-day history
    final Map<String, double> last7Days = {};
    final now = DateTime.now();
    for (int i = 0; i < 7; i++) {
      final date = now.subtract(Duration(days: i));
      final dateStr = DateFormat('yyyy-MM-dd').format(date);
      last7Days[dateStr] = 0.0;
    }

    for (var entry in history) {
      final datePart = entry.timestamp.split(' ')[0];
      if (last7Days.containsKey(datePart)) {
        last7Days[datePart] = last7Days[datePart]! + (entry.amount / 1000); // Record in kg
      }
    }

    final double weeklyTotal = last7Days.values.fold(0, (a, b) => a + b);
    final double weeklyAvg = weeklyTotal / 7;
    final double maxVal = last7Days.values.fold(0.1, (a, b) => a > b ? a : b);

    // Order by day of week
    final List<MapEntry<String, double>> chartData = last7Days.entries.toList().reversed.toList();

    return Scaffold(
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 150),
        child: Column(
          children: [
            Row(
              children: [
                _buildStatCard(
                  icon: FontAwesomeIcons.weightScale,
                  iconColor: AppColors.primary,
                  label: 'TOTAL FED TODAY',
                  value: provider.totalFedToday.toStringAsFixed(2),
                  unit: 'kg',
                ),
                const SizedBox(width: 16),
                _buildStatCard(
                  icon: FontAwesomeIcons.chartLine,
                  iconColor: AppColors.emerald,
                  label: 'WEEKLY AVG',
                  value: weeklyAvg.toStringAsFixed(2),
                  unit: 'kg',
                ),
              ],
            ),
            const SizedBox(height: 20),
            _buildConsumptionChart(chartData, maxVal),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Consumption Data', style: AppTextStyles.subtitle.copyWith(color: AppColors.textMuted)),
          Text('Analytics', style: AppTextStyles.h2),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required String unit,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(32),
          border: Border.all(color: AppColors.slate100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            FaIcon(icon, color: iconColor, size: 20),
            const SizedBox(height: 8),
            Text(label, style: AppTextStyles.caption.copyWith(color: AppColors.textMuted, fontSize: 10)),
            const SizedBox(height: 4),
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(value, style: AppTextStyles.h2.copyWith(fontSize: 24)),
                Padding(
                  padding: const EdgeInsets.only(bottom: 4, left: 2),
                  child: Text(unit, style: AppTextStyles.bodyMedium.copyWith(color: AppColors.textMuted, fontSize: 14)),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildConsumptionChart(List<MapEntry<String, double>> data, double max) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.slate100),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('7-Day Consumption', style: AppTextStyles.bodyBold),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  'Past Week',
                  style: AppTextStyles.caption.copyWith(color: AppColors.primary, fontSize: 10),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          SizedBox(
            height: 140,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: data.map((e) {
                final dayName = DateFormat('E').format(DateTime.parse(e.key))[0];
                final isToday = e.key == DateFormat('yyyy-MM-dd').format(DateTime.now());
                return _buildBarItem(dayName, e.value / max, isToday);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBarItem(String label, double factor, bool highlight) {
    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: FractionallySizedBox(
                heightFactor: factor.clamp(0.05, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: highlight ? AppColors.primary : AppColors.slate100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(label, style: AppTextStyles.caption.copyWith(fontSize: 10, color: highlight ? AppColors.primary : AppColors.textMuted)),
        ],
      ),
    );
  }
}

