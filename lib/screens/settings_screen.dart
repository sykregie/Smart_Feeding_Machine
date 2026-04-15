import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../theme_constants.dart';
import '../providers/feeding_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _urlController;
  bool _saveLogs = false;
  bool _notifications = true;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<FeedingProvider>(context, listen: false);
    _urlController = TextEditingController(text: provider.baseUrl);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _showCalibrationDialog(BuildContext context) {
    final provider = Provider.of<FeedingProvider>(context, listen: false);
    final factorController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Calibration'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Enter the calibration factor for your load cell. Use loadcell_test.ino to find this value.'),
            const SizedBox(height: 16),
            TextField(
              controller: factorController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Factor', hintText: 'e.g. 405.0'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
          ElevatedButton(
            onPressed: () {
              final factor = double.tryParse(factorController.text);
              if (factor != null) {
                // In a real app, we'd send this to the backend
                // For now, let's just log it and simulate success
                provider.tareScale(); // Common first step
                provider.testConnection(); // Refresh
                Navigator.pop(context);
              }
            },
            child: const Text('Apply'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FeedingProvider>(context);
    return Scaffold(
      appBar: _buildAppBar(),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 150),
        child: Column(
          children: [
            _buildServerConfig(context, provider),
            const SizedBox(height: 20),
            _buildSettingsList(context, provider),
            const SizedBox(height: 24),
            _buildTerminalView(context, provider),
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
          Text('Configuration', style: AppTextStyles.subtitle.copyWith(color: AppColors.textMuted)),
          Text('Device Settings', style: AppTextStyles.h2),
        ],
      ),
    );
  }

  Widget _buildServerConfig(BuildContext context, FeedingProvider provider) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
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
          Row(
            children: [
              const FaIcon(FontAwesomeIcons.server, color: AppColors.primary, size: 16),
              const SizedBox(width: 8),
              Text('Backend Connection', style: AppTextStyles.bodyBold),
            ],
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _urlController,
            decoration: InputDecoration(
              labelText: 'API Endpoint URL',
              hintText: 'http://192.168.1.XX:5000/api',
              filled: true,
              fillColor: AppColors.slate50,
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
            ),
            style: AppTextStyles.bodyMedium,
            onSubmitted: (val) => provider.updateBaseUrl(val),
          ),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              onPressed: () async {
                provider.updateBaseUrl(_urlController.text);
                final success = await provider.testConnection();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(success ? 'Successfully connected to backend!' : 'Could not reach server.'),
                    backgroundColor: success ? AppColors.success : AppColors.danger,
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('Connect & Sync'),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSettingsList(BuildContext context, FeedingProvider provider) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.slate100),
      ),
      child: Column(
        children: [
          _buildSettingHeader(
            icon: FontAwesomeIcons.sliders,
            title: 'Hardare Maintenance',
            subtitle: provider.isConnected ? 'Device Online' : 'Device Offline',
            subtitleColor: provider.isConnected ? AppColors.emerald : AppColors.danger,
          ),
          _buildSettingItem(
            title: 'Tare Scale (Set to Zero)',
            icon: FontAwesomeIcons.scaleUnbalanced,
            onTap: () => provider.tareScale(),
          ),
          _buildSettingItem(
            title: 'Calibrate Sensitive',
            icon: FontAwesomeIcons.screwdriverWrench,
            onTap: () => _showCalibrationDialog(context),
          ),
          _buildSettingToggle(
            title: 'Push Notifications',
            value: _notifications,
            onChanged: (val) => setState(() => _notifications = val),
          ),
          _buildSettingToggle(
            title: 'Save Logs to Disk',
            value: _saveLogs,
            onChanged: (val) => setState(() => _saveLogs = val),
            isLast: true,
          ),
        ],
      ),
    );
  }

  Widget _buildTerminalView(BuildContext context, FeedingProvider provider) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('Live Terminal Logs', style: AppTextStyles.bodyBold),
            const FaIcon(FontAwesomeIcons.terminal, size: 14, color: AppColors.textMuted),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          height: 180,
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(16),
          ),
          child: provider.logs.isEmpty 
            ? const Center(child: Text('No logs yet...', style: TextStyle(color: Colors.white24, fontSize: 12)))
            : ListView.builder(
                itemCount: provider.logs.length,
                itemBuilder: (context, index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      provider.logs[index],
                      style: const TextStyle(color: Color(0xFF10B981), fontFamily: 'monospace', fontSize: 11),
                    ),
                  );
                },
              ),
        ),
      ],
    );
  }

  Widget _buildSettingHeader({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color subtitleColor,
  }) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.slate50))),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: AppColors.primary.withOpacity(0.1), shape: BoxShape.circle),
            child: Center(child: FaIcon(icon, color: AppColors.primary, size: 16)),
          ),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: AppTextStyles.bodyBold),
              Text(subtitle, style: AppTextStyles.caption.copyWith(color: subtitleColor, fontSize: 10)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildSettingItem({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: AppColors.slate50))),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
            FaIcon(icon, color: AppColors.slate300, size: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildSettingToggle({
    required String title,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool isLast = false,
  }) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 8, 12, 8),
      decoration: BoxDecoration(border: isLast ? null : Border(bottom: BorderSide(color: AppColors.slate50))),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title, style: AppTextStyles.bodyMedium.copyWith(fontWeight: FontWeight.w600)),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: Colors.white,
            activeTrackColor: AppColors.primary,
            inactiveThumbColor: Colors.white,
            inactiveTrackColor: AppColors.slate200,
          ),
        ],
      ),
    );
  }
}

