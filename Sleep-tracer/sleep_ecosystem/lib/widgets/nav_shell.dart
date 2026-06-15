import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import '../theme/app_theme.dart';
import '../providers/app_state_provider.dart';
import '../screens/dashboard_screen.dart';
import '../screens/mindfulness_screen.dart';
import '../screens/analytics_screen.dart';
import '../screens/settings_screen.dart';

class NavShell extends StatefulWidget {
  const NavShell({super.key});

  @override
  State<NavShell> createState() => _NavShellState();
}

class _NavShellState extends State<NavShell> with TickerProviderStateMixin {
  late AnimationController _indicatorController;
  late Animation<double> _indicatorAnim;
  int _prevIndex = 0;

  static const List<_NavTab> _tabs = [
    _NavTab(icon: Icons.grid_view_outlined, activeIcon: Icons.grid_view_rounded, label: 'Home'),
    _NavTab(icon: Icons.bedtime_outlined, activeIcon: Icons.bedtime_rounded, label: 'Wind Down'),
    _NavTab(icon: Icons.bar_chart_outlined, activeIcon: Icons.bar_chart_rounded, label: 'Insights'),
    _NavTab(icon: Icons.settings_outlined, activeIcon: Icons.settings_rounded, label: 'Settings'),
  ];

  @override
  void initState() {
    super.initState();
    _indicatorController = AnimationController(
      duration: const Duration(milliseconds: 300),
      vsync: this,
    );
    _indicatorAnim = CurvedAnimation(
      parent: _indicatorController,
      curve: Curves.easeOutCubic,
    );
    _indicatorController.value = 1.0;
  }

  @override
  void dispose() {
    _indicatorController.dispose();
    super.dispose();
  }

  void _onTabTap(int index, AppStateProvider appState) {
    if (index == appState.currentTabIndex) return;
    HapticFeedback.lightImpact();
    setState(() => _prevIndex = appState.currentTabIndex);
    appState.setTabIndex(index);
    _indicatorController
      ..reset()
      ..forward();
  }

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppStateProvider>();
    final currentIndex = appState.currentTabIndex;
    final screenWidth = MediaQuery.of(context).size.width;
    final itemWidth = screenWidth / _tabs.length;

    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: const [
          DashboardScreen(),
          MindfulnessScreen(),
          AnalyticsScreen(),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: context.isDark ? const Color(0xFF090E1F) : AppTheme.lightCard,
          border: Border(
            top: BorderSide(color: context.border, width: 0.5),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(context.isDark ? 0.5 : 0.1),
              blurRadius: 24,
              offset: const Offset(0, -6),
            ),
          ],
        ),
        child: SafeArea(
          child: SizedBox(
            height: 64,
            child: Stack(
              children: [
                // Animated floating pill indicator
                AnimatedBuilder(
                  animation: _indicatorAnim,
                  builder: (context, child) {
                    final fromX = _prevIndex * itemWidth + itemWidth / 2;
                    final toX = currentIndex * itemWidth + itemWidth / 2;
                    final pillX = fromX + (toX - fromX) * _indicatorAnim.value;
                    const pillW = 56.0;
                    const pillH = 34.0;
                    return Positioned(
                      top: 8,
                      left: pillX - pillW / 2,
                      child: Container(
                        width: pillW,
                        height: pillH,
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              AppTheme.royalBlue.withOpacity(0.28),
                              AppTheme.brightCyan.withOpacity(0.16),
                            ],
                          ),
                          borderRadius: BorderRadius.circular(AppTheme.radiusFull),
                          border: Border.all(
                            color: AppTheme.royalBlue.withOpacity(0.45),
                            width: 1,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: AppTheme.royalBlue.withOpacity(0.25),
                              blurRadius: 14,
                              spreadRadius: -2,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                // Tab items
                Row(
                  children: List.generate(_tabs.length, (index) {
                    final isActive = currentIndex == index;
                    final tab = _tabs[index];
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => _onTabTap(index, appState),
                        behavior: HitTestBehavior.opaque,
                        child: AnimatedBuilder(
                          animation: _indicatorAnim,
                          builder: (context, child) {
                            return Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                AnimatedSwitcher(
                                  duration: const Duration(milliseconds: 200),
                                  transitionBuilder: (child, anim) =>
                                      ScaleTransition(scale: anim, child: child),
                                  child: Icon(
                                    isActive ? tab.activeIcon : tab.icon,
                                    key: ValueKey(isActive),
                                    size: 22,
                                    color: isActive
                                        ? AppTheme.royalBlue
                                        : context.textMuted,
                                  ),
                                ),
                                const SizedBox(height: 3),
                                AnimatedDefaultTextStyle(
                                  duration: const Duration(milliseconds: 200),
                                  style: TextStyle(
                                    fontFamily: 'Inter',
                                    fontSize: 9.5,
                                    fontWeight: isActive
                                        ? FontWeight.w700
                                        : FontWeight.w400,
                                    color: isActive
                                        ? AppTheme.royalBlue
                                        : context.textMuted,
                                  ),
                                  child: Text(tab.label),
                                ),
                              ],
                            );
                          },
                        ),
                      ),
                    );
                  }),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavTab {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const _NavTab({required this.icon, required this.activeIcon, required this.label});
}
