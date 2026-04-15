import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme_constants.dart';

class CameraScreen extends StatelessWidget {
  const CameraScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0F172A), // Dark slate for camera view
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackButton(color: Colors.white),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pen 04', style: AppTextStyles.subtitle.copyWith(color: Colors.white54)),
            Text('Live Feed', style: AppTextStyles.h2.copyWith(color: Colors.white)),
          ],
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 20),
          _buildVideoPlayerMockup(),
          const SizedBox(height: 40),
          _buildControlsRow(),
          const Spacer(),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(top: Radius.circular(32)),
            ),
            child: Column(
              children: [
                _buildLogItem('Motion Detected in Pen 04', '2 mins ago', AppColors.warning),
                _buildLogItem('Scheduled Recording Saved', '1 hour ago', AppColors.emerald),
                _buildLogItem('Camera Online', '2 days ago', AppColors.primary),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildVideoPlayerMockup() {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      height: 240,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.black,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: Colors.white24, width: 2),
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          FaIcon(FontAwesomeIcons.video, color: Colors.white.withOpacity(0.2), size: 64),
          Positioned(
            top: 16,
            left: 16,
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(color: Colors.red, shape: BoxShape.circle),
                ),
                const SizedBox(width: 8),
                const Text('LIVE', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
              ],
            ),
          ),
          const Positioned(
            bottom: 16,
            right: 16,
            child: Text('CAM 1 - HD', style: TextStyle(color: Colors.white54, fontSize: 10)),
          ),
        ],
      ),
    );
  }

  Widget _buildControlsRow() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildMediaButton(FontAwesomeIcons.camera, () {}),
        const SizedBox(width: 32),
        _buildMediaButton(FontAwesomeIcons.microphoneLines, () {}, isLarge: true),
        const SizedBox(width: 32),
        _buildMediaButton(FontAwesomeIcons.recordVinyl, () {}, color: Colors.red),
      ],
    );
  }

  Widget _buildMediaButton(IconData icon, VoidCallback onTap, {bool isLarge = false, Color color = Colors.white}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(32),
      child: Container(
        width: isLarge ? 80 : 64,
        height: isLarge ? 80 : 64,
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.1),
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white24),
        ),
        child: Center(child: FaIcon(icon, color: color, size: isLarge ? 28 : 20)),
      ),
    );
  }

  Widget _buildLogItem(String title, String time, Color color) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(title, style: AppTextStyles.bodyBold),
          ),
          Text(time, style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
        ],
      ),
    );
  }
}
