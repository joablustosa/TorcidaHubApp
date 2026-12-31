import 'package:flutter/material.dart';
import '../../constants/app_colors.dart';
import '../../services/auth_service.dart';
import '../../theme/app_themes.dart';
import '../admin/home_screen.dart';
import '../admin/login_screen.dart';
import '../admin/owner_visits_screen.dart';
import '../client/client_home_screen.dart';

class GestaoShell extends StatefulWidget {
  const GestaoShell({super.key});

  @override
  State<GestaoShell> createState() => _GestaoShellState();
}

class _GestaoShellState extends State<GestaoShell> {
  static final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();
  OverlayEntry? _exitBar;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _insertExitBar());
  }

  @override
  void dispose() {
    _removeExitBar();
    super.dispose();
  }

  void _insertExitBar() {
    if (!mounted || _exitBar != null) return;
    final overlay = Overlay.maybeOf(context, rootOverlay: true);
    if (overlay == null) return;
    _exitBar = OverlayEntry(
      builder: (overlayContext) {
        final top = MediaQuery.paddingOf(overlayContext).top;
        return Positioned(
          top: 0,
          left: 0,
          right: 0,
          child: Material(
            color: AppColors.primary,
            borderRadius: const BorderRadius.vertical(bottom: Radius.circular(18)),
            child: Padding(
              padding: EdgeInsets.only(top: top),
              child: SizedBox(
                height: 44,
                child: Row(
                  children: [
                    IconButton(
                      tooltip: 'Voltar ao EncontraFesta',
                      onPressed: _exit,
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const Expanded(
                      child: Text(
                        'Gestão Festa Pro',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: _exit,
                      child: const Text(
                        'Sair',
                        style: TextStyle(color: Colors.white),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
    overlay.insert(_exitBar!);
  }

  void _removeExitBar() {
    _exitBar?.remove();
    _exitBar = null;
  }

  String _initialRoute() {
    final auth = AuthService();
    if (!auth.isAuthenticated) return '/login';
    if (auth.userType == 2) return '/client-home';
    return '/home';
  }

  void _exit() {
    _removeExitBar();
    if (!mounted) return;
    final root = Navigator.of(context, rootNavigator: true);
    if (root.canPop()) {
      root.pop();
    } else {
      root.pushNamedAndRemoveUntil('/marketplace', (_) => false);
    }
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case '/login':
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const LoginScreen(),
        );
      case '/client-home':
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const ClientHomeScreen(),
        );
      case '/visits':
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const OwnerVisitsScreen(),
        );
      case '/home':
      default:
        return MaterialPageRoute(
          settings: settings,
          builder: (_) => const HomeScreen(),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final topInset = MediaQuery.paddingOf(context).top + 44;
    return Theme(
      data: gestaoTheme(),
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, result) {
          if (didPop) return;
          final nested = navigatorKey.currentState;
          if (nested != null && nested.canPop()) {
            nested.pop();
            return;
          }
          _exit();
        },
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: Padding(
            padding: EdgeInsets.only(top: topInset),
            child: Navigator(
              key: navigatorKey,
              initialRoute: _initialRoute(),
              onGenerateRoute: _onGenerateRoute,
            ),
          ),
        ),
      ),
    );
  }
}
