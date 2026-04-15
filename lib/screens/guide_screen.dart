import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import '../theme_constants.dart';

class GuideScreen extends StatelessWidget {
  const GuideScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          backgroundColor: Colors.white,
          elevation: 0,
          leading: const BackButton(color: AppColors.textMain),
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SmartFeed Guide', style: AppTextStyles.subtitle.copyWith(color: AppColors.textMuted)),
              Text('Gabay at Protocols', style: AppTextStyles.h2.copyWith(fontSize: 18)),
            ],
          ),
          bottom: const TabBar(
            labelColor: AppColors.primary,
            unselectedLabelColor: AppColors.textMuted,
            indicatorColor: AppColors.primary,
            isScrollable: true,
            dividerColor: Colors.transparent,
            tabs: [
              Tab(text: 'Growth Stages'),
              Tab(text: 'Sow / Breeding'),
              Tab(text: 'Rules & Terms'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            // Tab 1: Growth Stages
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              physics: const BouncingScrollPhysics(),
              children: [
                _buildQuickCalcMockup(context),
                const SizedBox(height: 24),
                Text('Standard Pigrolac Feeds', style: AppTextStyles.bodyBold),
                const SizedBox(height: 12),
                _buildStageCard('Booster', '5-35 Days', 'Early Wean Immunobooster', '50-70 gramo', AppColors.primary),
                _buildStageCard('Pre-Starter', '36-60 Days', 'Early Wean Super Start', '500-700 gramo', Colors.orange),
                _buildStageCard('Starter', '61-90 Days', 'Pigrolac Premium Hog Starter', '1.0-1.2 kg', Colors.amber.shade700),
                _buildStageCard('Grower', '91-120 Days', 'Pigrolac Premium Hog Grower', '1.7-2.0 kg', Colors.green.shade600),
                _buildStageCard('Finisher', '121-Up Days', 'Pigrolac Premium Hog Finisher', '2.0-2.2 kg', Colors.blue.shade600),
              ],
            ),
            // Tab 2: Sow Breeding
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              physics: const BouncingScrollPhysics(),
              children: [
                Text('Pigrolac - Dumalaga / Inahin', style: AppTextStyles.bodyBold),
                const SizedBox(height: 12),
                _buildDumalagaCard(),
                const SizedBox(height: 24),
                Text('General Sow Gestation & Lactation', style: AppTextStyles.bodyBold),
                const SizedBox(height: 12),
                _buildSowGestationCard(),
                const SizedBox(height: 24),
                Text('Local Sow Feeding Protocol', style: AppTextStyles.bodyBold),
                const SizedBox(height: 12),
                _buildLocalProtocolCard(),
              ],
            ),
            // Tab 3: Rules & Terminology
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 100),
              physics: const BouncingScrollPhysics(),
              children: [
                Text('Crucial Feeding Restrictions', style: AppTextStyles.bodyBold),
                const SizedBox(height: 12),
                _buildRestrictionsList(),
                const SizedBox(height: 24),
                Text('Flushing & Terminology', style: AppTextStyles.bodyBold),
                const SizedBox(height: 12),
                _buildTerminologyCard(),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _showCalculatorDialog(BuildContext context) {
    final ageController = TextEditingController();
    
    showDialog(
      context: context,
      builder: (context) {
        String resultStage = "";
        String resultFeed = "";
        
        return StatefulBuilder(
          builder: (context, setState) {
            void calculateFeed() {
              final ageStr = ageController.text;
              if (ageStr.isEmpty) {
                 resultStage = "";
                 resultFeed = "";
                 setState((){});
                 return;
              }
              final age = int.tryParse(ageStr) ?? 0;
              
              if (age <= 0) {
                 resultStage = "Invalid Age";
                 resultFeed = "N/A";
              } else if (age <= 35) {
                 resultStage = "Booster Stage";
                 resultFeed = "50-70 gramo / day";
              } else if (age <= 60) {
                 resultStage = "Pre-Starter Stage";
                 resultFeed = "500-700 gramo / day";
              } else if (age <= 90) {
                 resultStage = "Starter Stage";
                 resultFeed = "1.0-1.2 kg / day";
              } else if (age <= 120) {
                 resultStage = "Grower Stage";
                 resultFeed = "1.7-2.0 kg / day";
              } else {
                 resultStage = "Finisher Stage";
                 resultFeed = "2.0-2.2 kg / day";
              }
              setState((){});
            }

            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
              title: Text('Feed Calculator', style: AppTextStyles.h2.copyWith(fontSize: 18)),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: ageController,
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Pig Age (in days)',
                      suffixText: 'Days',
                      hintText: 'e.g., 45',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                    ),
                    onChanged: (v) => calculateFeed(),
                  ),
                  if (resultStage.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: AppColors.primary.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AppColors.primary.withOpacity(0.3)),
                      ),
                      child: Column(
                        children: [
                           Text(resultStage, style: AppTextStyles.bodyBold.copyWith(color: AppColors.primary)),
                           const SizedBox(height: 4),
                           Text(resultFeed, style: AppTextStyles.h2.copyWith(color: AppColors.textMain, fontSize: 16)),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              actions: [
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Close')),
              ],
            );
          }
        );
      }
    );
  }

  Widget _buildQuickCalcMockup(BuildContext context) {
    return InkWell(
      onTap: () => _showCalculatorDialog(context),
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.08),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: AppColors.primary.withOpacity(0.2)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: const FaIcon(FontAwesomeIcons.calculator, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Quick Feed Calculator', style: AppTextStyles.bodyBold.copyWith(color: AppColors.primary)),
                  const SizedBox(height: 2),
                  Text('Tap to determine daily feed volume', style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: AppColors.primary),
          ],
        ),
      ),
    );
  }

  Widget _buildStageCard(String stage, String days, String product, String amount, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.slate100),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: BoxDecoration(
            border: Border(left: BorderSide(color: color, width: 6)),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(stage, style: AppTextStyles.h2.copyWith(color: color, fontSize: 20)),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(color: color.withOpacity(0.1), borderRadius: BorderRadius.circular(8)),
                    child: Text(days, style: AppTextStyles.caption.copyWith(color: color)),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: FaIcon(FontAwesomeIcons.sackXmark, size: 16, color: AppColors.textMuted),
                  ),
                  const SizedBox(width: 8),
                  Expanded(child: Text(product, style: AppTextStyles.bodyBold)),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Padding(
                    padding: EdgeInsets.only(top: 2),
                    child: FaIcon(FontAwesomeIcons.weightScale, size: 16, color: AppColors.textMuted),
                  ),
                  const SizedBox(width: 8),
                  Text(amount, style: AppTextStyles.bodyMedium),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDumalagaCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.slate100),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: const BoxDecoration(
            border: Border(left: BorderSide(color: Colors.purple, width: 6)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const FaIcon(FontAwesomeIcons.venus, color: Colors.purple),
                    const SizedBox(width: 12),
                    Text('Mama PRO Series', style: AppTextStyles.h2.copyWith(color: Colors.purple, fontSize: 18)),
                  ],
                ),
              ),
              const Divider(height: 1),
              _buildDumalagaRow('Flushing', '3.0 - 3.5 kg', 'Premium Developer'),
              _buildDumalagaRow('Day 1-7 Pregnancy', '2.0 kg', null),
              _buildDumalagaRow('Day 8-90 Pregnancy', '2.0 - 2.8 kg (to condition)', null),
              _buildDumalagaRow('Day 91-100 Pregnancy', '3.0 kg', null),
              _buildDumalagaRow('Day 101-110 Pregnancy', '3.0 kg', 'Premium Milkmaker'),
              _buildDumalagaRow('3 days before farrowing', 'Reduce to 0-0.5 kg', null),
              _buildDumalagaRow('Day 1-3 Nursing', 'Start 1kg, increase slowly', null),
              _buildDumalagaRow('Day 4 to Weaning', 'Ad libitum', null, isLast: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDumalagaRow(String period, String amount, String? product, {bool isLast = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.slate50)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(period, style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
                if (product != null) ...[
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(color: Colors.purple.withOpacity(0.1), borderRadius: BorderRadius.circular(4)),
                    child: Text(product, style: const TextStyle(fontSize: 9, color: Colors.purple, fontWeight: FontWeight.bold)),
                  ),
                ]
              ],
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 3,
            child: Text(amount, style: AppTextStyles.bodyBold.copyWith(fontSize: 13), textAlign: TextAlign.right),
          ),
        ],
      ),
    );
  }

  Widget _buildSowGestationCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.slate100),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: const BoxDecoration(
            border: Border(left: BorderSide(color: Colors.pinkAccent, width: 6)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const FaIcon(FontAwesomeIcons.baby, color: Colors.pinkAccent),
                    const SizedBox(width: 12),
                    Text('Sow Breeding Schedule', style: AppTextStyles.h2.copyWith(color: Colors.pinkAccent, fontSize: 18)),
                  ],
                ),
              ),
              const Divider(height: 1),
              _buildGestationRow('Lactating', '7 - 10 days before Breeding', '3.0 - 3.5kg/d'),
              _buildGestationRow('Gestating', 'From breeding until Day 4 after Breeding', '2.0 - 2.2kg/d'),
              _buildGestationRow('Gestating', 'Day 4 to Day 30 of Gestation', '2.4 - 2.8kg/d'),
              _buildGestationRow('Gestating', 'Day 30 to Day 80 of Gestation', '2.0 - 2.5kg/d'),
              _buildGestationRow('Gestating', 'Day 80 until 2 days after Farrowing', '2.7 - 3.5kg/d'),
              _buildGestationRow('Lactating', '2 days after Farrowing until Weaning', 'Up to 5.0 - 6.0kg/d', isLast: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildGestationRow(String type, String duration, String intake, {bool isLast = false}) {
    Color typeColor = Colors.teal;
    if (type == 'Gestating') typeColor = Colors.blue;
    if (type == 'Lactating') typeColor = Colors.orange;
    if (type == 'Farrowing') typeColor = Colors.red;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        border: isLast ? null : const Border(bottom: BorderSide(color: AppColors.slate50)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 75,
            padding: const EdgeInsets.symmetric(vertical: 4),
            decoration: BoxDecoration(
              color: typeColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(type, style: AppTextStyles.caption.copyWith(color: typeColor, fontSize: 9), textAlign: TextAlign.center),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(duration, style: AppTextStyles.bodyBold.copyWith(fontSize: 11)),
          ),
          const SizedBox(width: 8),
          Text(intake, style: AppTextStyles.bodyBold.copyWith(color: AppColors.primary, fontSize: 12)),
        ],
      ),
    );
  }

  Widget _buildLocalProtocolCard() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.slate100),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 10, offset: const Offset(0, 4)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Container(
          decoration: const BoxDecoration(
            border: Border(left: BorderSide(color: Colors.teal, width: 6)),
          ),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const FaIcon(FontAwesomeIcons.clipboardList, color: Colors.teal),
                    const SizedBox(width: 12),
                    Text('Stages of Pregnant Sow', style: AppTextStyles.h2.copyWith(color: Colors.teal, fontSize: 18)),
                  ],
                ),
              ),
              const Divider(height: 1),
              _buildGestationRow('Post-Insem', '1 - 21 Days', '2.0 kg / day'),
              _buildGestationRow('Mid-Gestation', '22 - 83 Days', '2.5 kg / day'),
              _buildGestationRow('Late Gestation', '84 - 113 Days', '2.0 kg / day'),
              _buildGestationRow('Farrowing', 'Day 114', 'Water Only (0 kg)', isLast: true),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRestrictionsList() {
    return Column(
      children: [
        _buildRestrictionItem('Moldy Feeds', 'Never feed moldy or rotten feedstuffs. Causes mycotoxicosis, abortion, or weak piglets.', Colors.red),
        _buildRestrictionItem('Excessive Energy', 'Restrict to 2-3kg/day during gestation. Prevents over-fattening and calving difficulties.', Colors.orange),
        _buildRestrictionItem('Low-Fiber Diets', 'Avoid low fiber. High-fiber ingredients recommended around farrowing to prevent constipation.', Colors.amber.shade700),
        _buildRestrictionItem('Sudden Diet Changes', 'Abrupt changes especially in early gestation (first 30 days) can cause stress and embryo loss.', Colors.blue),
      ],
    );
  }

  Widget _buildRestrictionItem(String title, String desc, Color color) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FaIcon(FontAwesomeIcons.circleExclamation, color: color, size: 20),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: AppTextStyles.bodyBold.copyWith(color: color)),
                const SizedBox(height: 4),
                Text(desc, style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTerminologyCard() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.slate100),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildTerm('Flushing', 'Adding additional amount (up to 2.5kg) to recover the health and body of sow preparing for mating. Used for feeding when piglet is separated.'),
          const SizedBox(height: 16),
          _buildTerm('Mating vs Insemination', 'Mating is natural breeding. Insemination is assisting the female using semen (AI).'),
          const SizedBox(height: 16),
          _buildTerm('Dry Feeding', 'Water must be available at all times using a nipple drinker.'),
          const SizedBox(height: 16),
          _buildTerm('Economy Summation', 'Pregnant sow (114 days) uses ~3.5 sacks of feed. 2kg x 30 days = 60kg (1 sack & 10 kilos).'),
          const SizedBox(height: 16),
          _buildTerm('Pen Sizing', 'Farrowing pen: 6ft x 5ft x 7ft. Sow pen space: 8ft(H) x 10ft(W) x 27ft(L).'),
        ],
      ),
    );
  }

  Widget _buildTerm(String title, String desc) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppTextStyles.bodyBold),
        const SizedBox(height: 4),
        Text(desc, style: AppTextStyles.caption.copyWith(color: AppColors.textMuted)),
      ],
    );
  }
}
