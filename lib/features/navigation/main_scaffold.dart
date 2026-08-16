import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/blob_painter.dart';
import '../dashboard/screens/dashboard_screen.dart';
import '../subjects/screens/subjects_screen.dart';
import '../tasks/screens/kanban_screen.dart';
import '../grades/screens/grades_screen.dart';
import '../schedule/screens/schedule_screen.dart';
import '../ai_hub/screens/ai_hub_screen.dart';

final selectedTabProvider = StateProvider<int>((ref) => 0);

class MainScaffold extends ConsumerWidget {
  const MainScaffold({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final currentTab = ref.watch(selectedTabProvider);

    final List<Widget> screens = [
      const DashboardScreen(),
      const SubjectsScreen(),
      const KanbanScreen(),
      const GradesScreen(),
      const ScheduleScreen(),
    ];

    return Scaffold(
      backgroundColor: AppColors.deepVoid,
      body: RetroGridBackground(
        child: screens[currentTab],
      ),
      floatingActionButton: _buildAIHubFAB(context),
      floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
      bottomNavigationBar: _buildBottomNav(ref, currentTab),
    );
  }

  Widget _buildAIHubFAB(BuildContext context) {
    return GestureDetector(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(builder: (context) => const AIHubScreen()),
        );
      },
      child: Container(
        width: 60,
        height: 60,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: AppColors.magentaPink.withOpacity(0.5),
              blurRadius: 16,
              spreadRadius: 2,
            ),
            BoxShadow(
              color: AppColors.electricBlue.withOpacity(0.6),
              offset: const Offset(-2, -2),
              blurRadius: 10,
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            const MetallicBlobWidget(size: 58, animate: true),
            Container(
              padding: const EdgeInsets.all(10),
              child: const Icon(
                Icons.auto_awesome,
                color: Colors.white,
                size: 26,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBottomNav(WidgetRef ref, int currentTab) {
    final navItems = [
      _NavItem(icon: Icons.dashboard_outlined, activeIcon: Icons.dashboard, label: 'DASHBOARD'),
      _NavItem(icon: Icons.school_outlined, activeIcon: Icons.school, label: 'MATERIAS'),
      _NavItem(icon: Icons.view_kanban_outlined, activeIcon: Icons.view_kanban, label: 'TAREAS'),
      _NavItem(icon: Icons.analytics_outlined, activeIcon: Icons.analytics, label: 'NOTAS'),
      _NavItem(icon: Icons.calendar_today_outlined, activeIcon: Icons.calendar_today, label: 'HORARIO'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceContainerLowest,
        border: Border(
          top: BorderSide(color: Colors.black, width: 2.0),
        ),
        boxShadow: [
          BoxShadow(
            color: AppColors.electricBlue,
            offset: Offset(0, -3),
            blurRadius: 0,
          ),
        ],
      ),
      child: SafeArea(
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(navItems.length, (index) {
              final item = navItems[index];
              final isSelected = currentTab == index;

              return Expanded(
                child: GestureDetector(
                  onTap: () => ref.read(selectedTabProvider.notifier).state = index,
                  behavior: HitTestBehavior.opaque,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(
                          color: isSelected ? AppColors.magentaPink : Colors.transparent,
                          width: 3.0,
                        ),
                      ),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          isSelected ? item.activeIcon : item.icon,
                          color: isSelected ? AppColors.magentaPink : AppColors.onSurfaceVariant,
                          size: 22,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.label,
                          style: AppTypography.labelCaps.copyWith(
                            fontSize: 9,
                            fontWeight: isSelected ? FontWeight.w900 : FontWeight.w500,
                            color: isSelected ? AppColors.magentaPink : AppColors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  _NavItem({required this.icon, required this.activeIcon, required this.label});
}
