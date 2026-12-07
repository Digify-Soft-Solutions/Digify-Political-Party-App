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
      MyRppTabScreen(onOpenDrawer: _openDrawer),
      LiveEventsScreen(onOpenDrawer: _openDrawer),
      AccountHubScreen(onOpenDrawer: _openDrawer),
    ];

    final navItems = [
      (Icons.home_outlined, Icons.home_rounded, AppStrings.t(context, 'होम', 'Home')),
      (Icons.play_circle_outline_rounded, Icons.play_circle_rounded, AppStrings.t(context, 'वीडियो', 'Video')),
      (Icons.person_pin_outlined, Icons.person_pin_rounded, AppStrings.t(context, 'मेरा RPP', 'My RPP')),
      (Icons.live_tv_outlined, Icons.live_tv_rounded, AppStrings.t(context, 'लाइव', 'Live')),
      (Icons.apps_outlined, Icons.apps_rounded, AppStrings.t(context, 'मेनू', 'More')),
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
        decoration: const BoxDecoration(
          color: AppColors.background,
          border: Border(top: BorderSide(color: AppColors.border, width: 1)),
        ),
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 60,
            child: Row(
              children: List.generate(navItems.length, (i) {
                final item = navItems[i];
                final active = i == _currentIndex;
                return Expanded(
                  child: GsapScaleTap(
                    onTap: () => _selectTab(i),
                    scaleDown: 0.94,
                    child: Column(
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          curve: kGsapEaseOut,
                          height: 2.5,
                          width: active ? 32 : 0,
                          color: AppColors.primary,
                        ),
                        const Spacer(),
                        Icon(
                          active ? item.$2 : item.$1,
                          size: 22,
                          color: active
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                        const SizedBox(height: 3),
                        Text(
                          item.$3,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 10.5,
                            fontWeight:
                                active ? FontWeight.w700 : FontWeight.w500,
                            color: active
                                ? AppColors.primary
                                : AppColors.textSecondary,
                          ),
                        ),
                        const Spacer(),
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

