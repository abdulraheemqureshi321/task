import 'package:flutter/material.dart';
import '../../utils/app_theme.dart';
import '../../utils/responsive.dart';
import '../news/news_screen.dart';
import '../summaries/summaries_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _idx = 0;

  final _screens = const [NewsScreen(), SummariesScreen()];
  final _labels  = const ['News', 'Summaries'];
  final _icons   = const [Icons.newspaper_rounded, Icons.summarize_rounded];

  @override
  Widget build(BuildContext context) {
    final r = R(context);

    // Tablet / Desktop → side rail
    if (!r.isMobile) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Row(
          children: [
            NavigationRail(
              backgroundColor: AppColors.surface,
              selectedIndex: _idx,
              onDestinationSelected: (i) => setState(() => _idx = i),
              labelType: NavigationRailLabelType.all,
              selectedIconTheme: const IconThemeData(color: AppColors.primary, size: 26),
              selectedLabelTextStyle: const TextStyle(color: AppColors.primary, fontWeight: FontWeight.bold),
              unselectedIconTheme: const IconThemeData(color: AppColors.textSecondary, size: 24),
              unselectedLabelTextStyle: const TextStyle(color: AppColors.textSecondary),
              destinations: List.generate(_labels.length, (i) =>
                NavigationRailDestination(icon: Icon(_icons[i]), label: Text(_labels[i]))),
            ),
            const VerticalDivider(width: 1, thickness: 1, color: AppColors.border),
            Expanded(child: _screens[_idx]),
          ],
        ),
      );
    }

    // Mobile → bottom nav
    return Scaffold(
      backgroundColor: AppColors.background,
      body: _screens[_idx],
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: AppColors.surface,
          border: Border(top: BorderSide(color: AppColors.border, width: 0.5)),
        ),
        child: BottomNavigationBar(
          currentIndex: _idx,
          backgroundColor: Colors.transparent,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textSecondary,
          elevation: 0,
          onTap: (i) => setState(() => _idx = i),
          items: List.generate(_labels.length, (i) =>
            BottomNavigationBarItem(icon: Icon(_icons[i]), label: _labels[i])),
        ),
      ),
    );
  }
}