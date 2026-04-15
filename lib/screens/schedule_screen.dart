import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';
import '../theme_constants.dart';
import '../providers/feeding_provider.dart';
import '../models/models.dart';

class ScheduleScreen extends StatelessWidget {
  const ScheduleScreen({super.key});

  void showAddDialog(BuildContext context) {
    final provider = Provider.of<FeedingProvider>(context, listen: false);
    final weightController = TextEditingController();
    final labelController = TextEditingController();
    TimeOfDay selectedTime = TimeOfDay.now();

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          title: Text('New Schedule', style: AppTextStyles.h2.copyWith(fontSize: 20)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                ListTile(
                  title: Text('Feeding Time: ${selectedTime.format(context)}'),
                  trailing: const Icon(Icons.access_time, color: AppColors.primary),
                  onTap: () async {
                    final time = await showTimePicker(context: context, initialTime: selectedTime);
                    if (time != null) setState(() => selectedTime = time);
                  },
                ),
                TextField(
                  controller: weightController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Amount (grams)', suffixText: 'g'),
                ),
                TextField(
                  controller: labelController,
                  decoration: const InputDecoration(labelText: 'Label (e.g. Breakfast)'),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(weightController.text) ?? 0;
                if (amount > 0) {
                  final timeStr = "${selectedTime.hour.toString().padLeft(2, '0')}:${selectedTime.minute.toString().padLeft(2, '0')}";
                  provider.addSchedule(FeedingSchedule(
                    id: DateTime.now().millisecondsSinceEpoch.toString(),
                    time: timeStr,
                    amount: amount,
                    label: labelController.text.isEmpty ? 'Scheduled Feed' : labelController.text,
                  ));
                  Navigator.pop(context);
                }
              },
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary, foregroundColor: Colors.white),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = Provider.of<FeedingProvider>(context);
    final schedules = provider.schedules;

    return Scaffold(
      backgroundColor: Colors.transparent, // Let background show
      appBar: _buildAppBar(),
      body: schedules.isEmpty 
        ? _buildEmptyState(context)
        : ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 150), // Added bottom padding for nav bar
            itemCount: schedules.length,
            separatorBuilder: (context, index) => const SizedBox(height: 16),
            itemBuilder: (context, index) {
              final sch = schedules[index];
              return _buildScheduleItem(context, sch);
            },
          ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(FontAwesomeIcons.calendarCheck, size: 64, color: AppColors.slate200),
          const SizedBox(height: 16),
          Text('No schedules found', style: AppTextStyles.bodyBold.copyWith(color: AppColors.textMuted)),
          const SizedBox(height: 8),
          Text('Tap the button below to add one', style: AppTextStyles.caption),
        ],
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
          Text('Manage Timers', style: AppTextStyles.subtitle.copyWith(color: AppColors.textMuted)),
          Text('Feeding Schedule', style: AppTextStyles.h2),
        ],
      ),
    );
  }

  Widget _buildScheduleItem(BuildContext context, FeedingSchedule sch) {
    final provider = Provider.of<FeedingProvider>(context, listen: false);
    
    // Parse HH:mm to AM/PM for display
    final parts = sch.time.split(':');
    final tod = TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
    final displayTime = tod.format(context);

    return Dismissible(
      key: Key(sch.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        decoration: BoxDecoration(color: AppColors.danger, borderRadius: BorderRadius.circular(24)),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => provider.removeSchedule(sch.id),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(
            color: sch.isEnabled ? AppColors.primary.withOpacity(0.3) : AppColors.slate100,
            width: 2,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(displayTime, style: AppTextStyles.h2.copyWith(fontSize: 18)),
                Text('${sch.label} • ${sch.amount.toInt()}g', style: AppTextStyles.bodyMedium.copyWith(fontSize: 12)),
              ],
            ),
            Row(
              children: [
                Switch(
                  value: sch.isEnabled,
                  onChanged: (_) => provider.toggleSchedule(sch.id),
                  activeColor: Colors.white,
                  activeTrackColor: AppColors.primary,
                  inactiveThumbColor: Colors.white,
                  inactiveTrackColor: AppColors.slate200,
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                  onPressed: () => provider.removeSchedule(sch.id),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

