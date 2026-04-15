import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme_constants.dart';
import '../providers/feeding_provider.dart';
import '../widgets/glass_card.dart';
import 'water_screen.dart';
import 'light_screen.dart';
import 'camera_screen.dart';
import 'guide_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late TextEditingController _weightController;

  @override
  void initState() {
    super.initState();
    final provider = Provider.of<FeedingProvider>(context, listen: false);
    _weightController = TextEditingController(text: provider.targetWeight.toInt().toString());
  }

  @override
  void dispose() {
    _weightController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FeedingProvider>(context);
    // Keep controller in sync with provider if target weight changes externally (but here it's mostly internal)
    if (_weightController.text != provider.targetWeight.toInt().toString()) {
       _weightController.text = provider.targetWeight.toInt().toString();
    }
    
    return Scaffold(
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Column(
          children: [
            _buildHeader(),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 150),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildLiveStatusCard(context),
                  const SizedBox(height: 20),
                  _buildInputGrid(context),
                  const SizedBox(height: 20),
                  _buildManualFeedButton(context),
                  const SizedBox(height: 28),
                  Text('System Telemetry', style: AppTextStyles.bodyBold),
                  const SizedBox(height: 12),
                  _buildTelemetryGrid(context),
                  const SizedBox(height: 28),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Features & Environment', style: AppTextStyles.bodyBold),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(color: AppColors.slate100, borderRadius: BorderRadius.circular(8)),
                        child: Text('MOCKUP', style: AppTextStyles.caption.copyWith(color: AppColors.textMuted, fontSize: 9)),
                      )
                    ],
                  ),
                  const SizedBox(height: 12),
                  _buildEnvironmentGrid(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(24, 60, 24, 32),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: AppColors.primaryGradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black26,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Livestock Pen #04', style: AppTextStyles.subtitle),
              const SizedBox(height: 4),
              Text('SmartFeed Pro', style: AppTextStyles.h1),
            ],
          ),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white24),
            ),
            child: const Center(
              child: FaIcon(
                FontAwesomeIcons.piggyBank,
                color: Colors.white,
                size: 20,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLiveStatusCard(BuildContext context) {
    final provider = Provider.of<FeedingProvider>(context);
    return GlassCard(
      padding: const EdgeInsets.all(24),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: provider.isFeeding ? AppColors.warning : AppColors.slate300,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Live Status',
                    style: AppTextStyles.bodyBold.copyWith(
                      color: AppColors.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: provider.isFeeding ? const Color(0xFFFFF7ED) : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  provider.isFeeding ? 'DISPENSING...' : 'SYSTEM IDLE',
                  style: AppTextStyles.caption.copyWith(
                    color: provider.isFeeding ? const Color(0xFFD97706) : AppColors.textMuted,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Current', style: AppTextStyles.bodyBold.copyWith(color: AppColors.textMuted, fontSize: 12)),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        provider.currentWeight.toStringAsFixed(1),
                        style: AppTextStyles.h1.copyWith(
                          fontSize: 48,
                          color: AppColors.textMain,
                          letterSpacing: -2,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8, left: 4),
                        child: Text(
                          'g',
                          style: AppTextStyles.bodyBold.copyWith(color: AppColors.textMuted, fontSize: 20),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text('Target', style: AppTextStyles.bodyBold.copyWith(color: AppColors.textMuted, fontSize: 12)),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '${provider.targetWeight.toInt()}',
                        style: AppTextStyles.h2.copyWith(
                          fontSize: 28,
                          color: AppColors.primary,
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 4, left: 2),
                        child: Text(
                          'g',
                          style: AppTextStyles.bodyBold.copyWith(color: AppColors.primary.withOpacity(0.6), fontSize: 16),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: provider.progress,
              minHeight: 12,
              backgroundColor: AppColors.slate200,
              valueColor: const AlwaysStoppedAnimation<Color>(AppColors.primary),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInputGrid(BuildContext context) {
    final provider = Provider.of<FeedingProvider>(context);
    
    // Find next feed time
    String nextFeedTime = "--:--";
    if (provider.schedules.isNotEmpty) {
      final now = DateTime.now();
      final nowTime = now.hour * 60 + now.minute;
      
      final enabledSchedules = provider.schedules.where((s) => s.isEnabled).toList();
      if (enabledSchedules.isNotEmpty) {
        enabledSchedules.sort((a,b) => a.time.compareTo(b.time));
        
        var next = enabledSchedules.firstWhere(
          (s) {
            final parts = s.time.split(':');
            final sTime = int.parse(parts[0]) * 60 + int.parse(parts[1]);
            return sTime > nowTime;
          },
          orElse: () => enabledSchedules.first
        );
        
        final parts = next.time.split(':');
        final tod = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
        nextFeedTime = tod.format(context);
      }
    }

    return Row(
      children: [
        Expanded(
          child: GlassCard(
            borderRadius: 24,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('SET WEIGHT', style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        enabled: !provider.isFeeding,
                        keyboardType: TextInputType.number,
                        style: AppTextStyles.bodyBold.copyWith(fontSize: 24),
                        decoration: const InputDecoration(
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                          border: InputBorder.none,
                        ),
                        onChanged: (val) {
                          provider.setWeight(double.tryParse(val) ?? 0);
                        },
                        controller: _weightController,
                      ),
                    ),
                    Text('g', style: AppTextStyles.bodyBold.copyWith(color: AppColors.textMuted)),
                  ],
                ),
                Container(height: 2, color: AppColors.slate200),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: GlassCard(
            borderRadius: 24,
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('NEXT FEED', style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
                const SizedBox(height: 8),
                Text(nextFeedTime, style: AppTextStyles.bodyBold.copyWith(fontSize: 24)),
                const SizedBox(height: 2),
                Container(height: 2, color: AppColors.slate200),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildManualFeedButton(BuildContext context) {
    // No changes needed here, keeping for context
    final provider = Provider.of<FeedingProvider>(context);
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () => provider.toggleFeeding(),
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 18),
          decoration: BoxDecoration(
            color: provider.isFeeding ? AppColors.danger : AppColors.primary,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: (provider.isFeeding ? AppColors.danger : AppColors.primary).withOpacity(0.4),
                blurRadius: 20,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              FaIcon(
                provider.isFeeding ? FontAwesomeIcons.stop : FontAwesomeIcons.powerOff,
                color: Colors.white,
                size: 18,
              ),
              const SizedBox(width: 12),
              Text(
                provider.isFeeding ? 'STOP DISPENSING' : 'START MANUAL FEED',
                style: AppTextStyles.bodyBold.copyWith(color: Colors.white, letterSpacing: 1),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTelemetryGrid(BuildContext context) {
    final provider = Provider.of<FeedingProvider>(context);
    return Row(
      children: [
        _buildTelemetryItem(
          icon: FontAwesomeIcons.database,
          iconColor: Colors.blue,
          label: 'MAIN HOPPER',
          value: provider.hopperLevel.toInt().toString(),
          unit: '%',
        ),
        const SizedBox(width: 12),
        _buildTelemetryItem(
          icon: FontAwesomeIcons.weightScale,
          iconColor: AppColors.emerald,
          label: 'FED TODAY',
          value: provider.totalFedToday.toStringAsFixed(2),
          unit: 'kg',
        ),
      ],
    );
  }

  Widget _buildTelemetryItem({
    required IconData icon,
    required Color iconColor,
    required String label,
    required String value,
    required String unit,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.slate100),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.02),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: iconColor.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: Center(child: FaIcon(icon, color: iconColor, size: 16)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(label, style: AppTextStyles.caption.copyWith(color: AppColors.textMuted, fontSize: 8)),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(value, style: AppTextStyles.telemetryValue),
                      Padding(
                        padding: const EdgeInsets.only(bottom: 2, left: 2),
                        child: Text(unit, style: AppTextStyles.caption.copyWith(color: AppColors.textMuted, fontSize: 10)),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEnvironmentGrid(BuildContext context) {
    return Column(
      children: [
        Row(
          children: [
            _buildEnvCard(context, 'Water\nMonitor', FontAwesomeIcons.droplet, Colors.blue, const WaterScreen()),
            const SizedBox(width: 12),
            _buildEnvCard(context, 'Light\nControl', FontAwesomeIcons.lightbulb, Colors.amber.shade500, const LightScreen()),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            _buildEnvCard(context, 'Camera\nFeed', FontAwesomeIcons.video, Colors.red.shade400, const CameraScreen()),
            const SizedBox(width: 12),
            _buildEnvCard(context, 'Feeding\nGuide', FontAwesomeIcons.bookOpen, AppColors.primary, const GuideScreen()),
          ],
        ),
      ],
    );
  }

  Widget _buildEnvCard(BuildContext context, String title, IconData icon, Color color, Widget destination) {
    return Expanded(
      child: InkWell(
        onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => destination)),
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: AppColors.slate100),
            boxShadow: [
              BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10, offset: const Offset(0, 4)),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(color: color.withOpacity(0.1), shape: BoxShape.circle),
                child: Center(child: FaIcon(icon, color: color, size: 16)),
              ),
              const SizedBox(height: 16),
              Text(title, style: AppTextStyles.bodyBold.copyWith(height: 1.2)),
            ],
          ),
        ),
      ),
    );
  }
}
