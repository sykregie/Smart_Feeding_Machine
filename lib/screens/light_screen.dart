import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme_constants.dart';

class LightScreen extends StatefulWidget {
  const LightScreen({super.key});

  @override
  State<LightScreen> createState() => _LightScreenState();
}

class _LightScreenState extends State<LightScreen> {
  double _intensity = 0.7;
  bool _isHeatLampOn = true;
  bool _isDaylightMode = true;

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
            Text('Pen Environment', style: AppTextStyles.subtitle.copyWith(color: AppColors.textMuted)),
            Text('Light Control', style: AppTextStyles.h2),
          ],
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 100),
        child: Column(
          children: [
            _buildMainSlider(),
            const SizedBox(height: 24),
            _buildToggleCard(
              'Heat Lamp',
              'Maintains optimal temp for piglets',
              FontAwesomeIcons.temperatureArrowUp,
              Colors.red.shade400,
              _isHeatLampOn,
              (v) => setState(() => _isHeatLampOn = v),
            ),
            const SizedBox(height: 16),
            _buildToggleCard(
              'Daylight Simulation',
              'Auto dims based on time of day',
              FontAwesomeIcons.sun,
              Colors.amber.shade500,
              _isDaylightMode,
              (v) => setState(() => _isDaylightMode = v),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMainSlider() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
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
          FaIcon(FontAwesomeIcons.lightbulb, color: Colors.amber.shade400, size: 48),
          const SizedBox(height: 20),
          Text('${(_intensity * 100).toInt()}%', style: AppTextStyles.h1.copyWith(fontSize: 40)),
          Text('MAIN ILLUMINATION', style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
          const SizedBox(height: 24),
          Slider(
            value: _intensity,
            activeColor: Colors.amber,
            inactiveColor: AppColors.slate100,
            onChanged: (val) => setState(() => _intensity = val),
          ),
          const Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              FaIcon(Icons.brightness_low, color: AppColors.textMuted, size: 16),
              FaIcon(Icons.brightness_high, color: Colors.amber, size: 16),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildToggleCard(String title, String subtitle, IconData icon, Color color, bool value, ValueChanged<bool> onChanged) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.slate100),
      ),
      child: Row(
        children: [
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Center(child: FaIcon(icon, color: color, size: 20)),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyBold),
                Text(subtitle, style: AppTextStyles.caption.copyWith(fontSize: 10, color: AppColors.textMuted)),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: color,
            inactiveTrackColor: AppColors.slate200,
            inactiveThumbColor: Colors.white,
          ),
        ],
      ),
    );
  }
}
