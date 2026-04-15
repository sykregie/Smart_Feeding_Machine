import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme_constants.dart';

class WaterScreen extends StatelessWidget {
  const WaterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: AppColors.textMain),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pen Analytics', style: AppTextStyles.subtitle.copyWith(color: AppColors.textMuted)),
            Text('Water Monitoring', style: AppTextStyles.h2),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
        child: Column(
          children: [
            _buildWaterLevelIndicator(),
            const SizedBox(height: 24),
            _buildActionsRow(),
            const SizedBox(height: 28),
            Text('Consumption Analytics', style: AppTextStyles.bodyBold),
            const SizedBox(height: 12),
            _buildConsumptionChart(),
          ],
        ),
      ),
    );
  }

  Widget _buildWaterLevelIndicator() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.slate100),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: Column(
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              SizedBox(
                width: 150,
                height: 150,
                child: CircularProgressIndicator(
                  value: 0.85,
                  strokeWidth: 12,
                  backgroundColor: AppColors.slate100,
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.blue.shade400),
                ),
              ),
              Column(
                children: [
                  FaIcon(FontAwesomeIcons.droplet, color: Colors.blue.shade400, size: 24),
                  const SizedBox(height: 8),
                  Text('85%', style: AppTextStyles.h1.copyWith(fontSize: 32, color: Colors.blue.shade600)),
                ],
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('TANK LEVEL', style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
          const SizedBox(height: 4),
          Text('Status: Excellent', style: AppTextStyles.bodyBold.copyWith(color: AppColors.emerald)),
        ],
      ),
    );
  }

  Widget _buildActionsRow() {
    return Row(
      children: [
        _buildActionButton(FontAwesomeIcons.faucetDrip, 'Flush Lines', Colors.blue),
        const SizedBox(width: 16),
        _buildActionButton(FontAwesomeIcons.prescriptionBottleMedical, 'Add Meds', AppColors.primary),
      ],
    );
  }

  Widget _buildActionButton(IconData icon, String label, Color color) {
    return Expanded(
      child: InkWell(
        onTap: () {},
        borderRadius: BorderRadius.circular(16),
        child: Ink(
          padding: const EdgeInsets.symmetric(vertical: 20),
          decoration: BoxDecoration(
            color: color.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: color.withOpacity(0.2)),
          ),
          child: Column(
            children: [
              FaIcon(icon, color: color, size: 24),
              const SizedBox(height: 12),
              Text(label, style: AppTextStyles.bodyBold.copyWith(color: color)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildConsumptionChart() {
    // Static mockup chart
    final mockData = [0.4, 0.6, 0.5, 0.9, 0.7, 0.8, 0.45];
    final days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(32),
        border: Border.all(color: AppColors.slate100),
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('7-Day Water Intake', style: AppTextStyles.bodyBold),
              Text('Avg: 12.4L', style: AppTextStyles.caption.copyWith(color: Colors.blue)),
            ],
          ),
          const SizedBox(height: 32),
          SizedBox(
            height: 140,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (index) {
                return _buildBarItem(days[index], mockData[index], index == 5);
              }),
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
                heightFactor: factor,
                child: Container(
                  decoration: BoxDecoration(
                    color: highlight ? Colors.blue.shade400 : AppColors.slate100,
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text(label, style: AppTextStyles.caption.copyWith(fontSize: 10, color: highlight ? Colors.blue : AppColors.textMuted)),
        ],
      ),
    );
  }
}
