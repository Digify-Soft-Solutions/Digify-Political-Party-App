import 'dart:async';
import 'package:material_ui/material_ui.dart';
import 'core/config/brand_config.dart';
import 'core/config/supabase_config.dart';
import 'core/data/supabase_repository.dart';
import 'core/localization/app_strings.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/splash_screen.dart';
import 'features/navigation/main_shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseConfig.initialize();
  RppSupabaseRepository.instance.bindAuthListener();
  unawaited(RppSupabaseRepository.instance.ensureHomeLoaded());
  if (RppSupabaseRepository.instance.isAuthenticated) {
    unawaited(RppSupabaseRepository.instance.refreshMemberData());
  }
  runApp(const RppApp());
}

class RppApp extends StatefulWidget {
  const RppApp({super.key});

  @override
  State<RppApp> createState() => _RppAppState();
}

class _RppAppState extends State<RppApp> with WidgetsBindingObserver {
  final LocaleController _localeController = LocaleController();
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      unawaited(RppSupabaseRepository.instance.ensureHomeLoaded(force: true));
      if (RppSupabaseRepository.instance.isAuthenticated) {
        unawaited(RppSupabaseRepository.instance.refreshMemberData());
      }
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _localeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppLocaleScope(
      controller: _localeController,
      child: AnimatedBuilder(
        animation: _localeController,
        builder: (context, _) {
          return MaterialApp(
            title: BrandConfig.appTitle,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            home: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              child: _showSplash
                  ? SplashScreen(
                      key: const ValueKey('splash'),
                      onFinished: () => setState(() => _showSplash = false),
                    )
                  : const MainShell(key: ValueKey('main')),
            ),
          );
        },
      ),
    );
  }
}
