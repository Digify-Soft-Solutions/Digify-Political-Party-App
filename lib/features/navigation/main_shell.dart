import 'package:material_ui/material_ui.dart';
import '../../core/animations/gsap_animations.dart';
import '../../core/localization/app_strings.dart';
import '../../core/theme/app_theme.dart';
import '../account/account_screens.dart';
import '../home/home_dashboard_screen.dart';
import '../media/media_screens.dart';
import '../membership/membership_screens.dart';
import 'app_drawer.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  int _currentIndex = 0;

  void _openDrawer() => _scaffoldKey.currentState?.openDrawer();

  void _selectTab(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      HomeDashboardScreen(onSwitchTab: _selectTab, onOpenDrawer: _openDrawer),
      VideoGalleryScreen(onOpenDrawer: _openDrawer),
      AccountHubScreen(onOpenDrawer: _openDrawer),
      MyRppTabScreen(onOpenDrawer: _openDrawer),
    ];

    final navItems = [
      (Icons.home_outlined, Icons.home_rounded, AppStrings.t(context, 'होम', 'Home')),
      (Icons.play_circle_outline_rounded, Icons.play_circle_rounded, AppStrings.t(context, 'वीडियो', 'Videos')),
      (Icons.apps_outlined, Icons.apps_rounded, AppStrings.t(context, 'मेनू', 'Menu')),
      (Icons.person_add_alt_1_outlined, Icons.person_add_alt_1_rounded, AppStrings.t(context, 'जुड़ें', 'Join')),
    ];

    return Scaffold(
      key: _scaffoldKey,
      drawer: AppDrawer(onSelectTab: _selectTab),
      body: AnimatedSwitcher(
        duration: shouldReduceMotion(context)
            ? Duration.zero
            : const Duration(milliseconds: 240),
        switchInCurve: kGsapEaseOut,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.02),
              end: Offset.zero,
            ).animate(animation),
            child: child,
          ),
        ),
        child: KeyedSubtree(
          key: ValueKey(_currentIndex),
          child: pages[_currentIndex],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.background,
          border: const Border(
            top: BorderSide(color: AppColors.borderLight, width: 0.9),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.05),
              blurRadius: 14,
              offset: const Offset(0, -3),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 62,
            child: Row(
              children: List.generate(navItems.length, (i) {
                final item = navItems[i];
                final active = i == _currentIndex;
                return Expanded(
                  child: GsapScaleTap(
                    onTap: () => _selectTab(i),
                    scaleDown: 0.94,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          curve: kGsapEaseOut,
                          padding: EdgeInsets.symmetric(
                            horizontal: active ? 16 : 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: active
                                ? AppColors.primarySoft
                                : Colors.transparent,
                            borderRadius: BorderRadius.circular(AppRadius.pill),
                          ),
                          child: Icon(
                            active ? item.$2 : item.$1,
                            size: 22,
                            color: active
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.$3,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight:
                                active ? FontWeight.w700 : FontWeight.w500,
                            color: active
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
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

