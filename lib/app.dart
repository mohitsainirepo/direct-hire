import 'package:material_ui/material_ui.dart';

import 'core/theme/app_theme.dart';
import 'screens/auth_screen.dart';
import 'screens/home_shell.dart';
import 'state/direct_hire_controller.dart';

class DirectHireApp extends StatefulWidget {
  const DirectHireApp({super.key});

  @override
  State<DirectHireApp> createState() => _DirectHireAppState();
}

class _DirectHireAppState extends State<DirectHireApp> {
  final DirectHireController _controller = DirectHireController();

  @override
  void initState() {
    super.initState();
    _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DirectHireScope(
      controller: _controller,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          return MaterialApp(
            title: 'DirectHire',
            debugShowCheckedModeBanner: false,
            themeMode: _controller.themeMode,
            theme: AppTheme.build(AppPalette.light, Brightness.light),
            darkTheme: AppTheme.build(AppPalette.dark, Brightness.dark),
            home: _controller.isBooting
                ? const Scaffold(
                    body: Center(child: CircularProgressIndicator()),
                  )
                : _controller.isAuthenticated
                    ? const HomeShell()
                    : const AuthScreen(),
          );
        },
      ),
    );
  }
}
