import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'theme_constants.dart';
import 'providers/feeding_provider.dart';
import 'screens/home_screen.dart';
import 'screens/schedule_screen.dart';
import 'screens/stats_screen.dart';
import 'screens/settings_screen.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => FeedingProvider()),
      ],
      child: const SmartFeedApp(),
    ),
  );
}

class SmartFeedApp extends StatelessWidget {
  const SmartFeedApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SmartFeed Pro',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.cardBackground,
      ),
      home: const MainNavigationShell(),
    );
  }
}

class MainNavigationShell extends StatefulWidget {
  const MainNavigationShell({super.key});

  @override
  State<MainNavigationShell> createState() => _MainNavigationShellState();
}

class _MainNavigationShellState extends State<MainNavigationShell> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    const HomeScreen(),
    const ScheduleScreen(),
    const StatsScreen(),
    const SettingsScreen(),
  ];

  final List<Map<String, dynamic>> _tabs = [
    {'title': 'Home', 'icon': FontAwesomeIcons.house},
    {'title': 'Schedule', 'icon': FontAwesomeIcons.calendarDays},
    {'title': 'Stats', 'icon': FontAwesomeIcons.chartPie},
    {'title': 'Settings', 'icon': FontAwesomeIcons.gear},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true, // Allows body to be visible behind blurred nav
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNav(),
      floatingActionButton: _currentIndex == 1 
        ? FloatingActionButton.extended(
            onPressed: () {
              // We need a way to trigger the dialog in the child screen
              // Or just implement the dialog here since we have context
              _showAddScheduleDialogInShell(context);
            },
            backgroundColor: AppColors.primary,
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text('Add Timer', style: TextStyle(color: Colors.white)),
          )
        : null,
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
    );
  }

  void _showAddScheduleDialogInShell(BuildContext context) {
    // I will move the dialog logic here or trigger it via a GlobalKey
    // But since context is available and provider is accessible, I can just show it here.
    final scheduleScreen = _screens[1] as ScheduleScreen;
    scheduleScreen.showAddDialog(context);
  }

  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.8),
        border: Border(
          top: BorderSide(
            color: AppColors.slate600.withOpacity(0.1),
            width: 1,
          ),
        ),
      ),
      child: ClipRect(
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Padding(
            padding: EdgeInsets.only(
              top: 16,
              bottom: MediaQuery.of(context).padding.bottom + 16,
              left: 24,
              right: 24,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: List.generate(_tabs.length, (index) {
                final isSelected = _currentIndex == index;
                return GestureDetector(
                  onTap: () => setState(() => _currentIndex = index),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FaIcon(
                        _tabs[index]['icon'],
                        size: 20,
                        color: isSelected ? AppColors.primary : AppColors.textMuted,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _tabs[index]['title'],
                        style: AppTextStyles.caption.copyWith(
                          fontSize: 10,
                          color: isSelected ? AppColors.primary : AppColors.textMuted,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}
