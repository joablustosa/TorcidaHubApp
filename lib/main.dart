import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'screens/admin/owner_visits_screen.dart';
import 'screens/gestao/gestao_shell.dart';
import 'screens/marketplace/marketplace_shell.dart';
import 'services/auth_service.dart';
import 'theme/app_themes.dart';

void main() async {
  try {
    WidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('pt_BR', null);

    AuthService? authService;

    try {
      authService = AuthService();

      await authService.initialize();
    } catch (e) {
      authService = AuthService();
    }

    runApp(AgendaDeFestaApp(authService: authService));
  } catch (e) {
    runApp(MaterialApp(
      home: Scaffold(
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error, size: 64, color: Colors.red),
              const SizedBox(height: 16),
              const Text('Erro ao inicializar o aplicativo',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              Text('Erro: $e', textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  main();
                },
                child: const Text('Tentar Novamente'),
              ),
            ],
          ),
        ),
      ),
    ));
  }
}

class AgendaDeFestaApp extends StatefulWidget {
  final AuthService authService;

  const AgendaDeFestaApp({
    super.key,
    required this.authService,
  });

  @override
  State<AgendaDeFestaApp> createState() => _AgendaDeFestaAppState();
}

class _AgendaDeFestaAppState extends State<AgendaDeFestaApp> {
  final GlobalKey<NavigatorState> _navigatorKey = GlobalKey<NavigatorState>();

  @override
  void initState() {
    super.initState();
    widget.authService.setOnTokenInvalidCallback(() {
      _navigateToMarketplace();
    });
  }

  void _navigateToMarketplace() {
    if (_navigatorKey.currentState != null) {
      _navigatorKey.currentState!.pushNamedAndRemoveUntil(
        '/marketplace',
        (route) => false,
      );
    }
  }

  Widget _gestaoRoute(Widget child) {
    return Theme(data: gestaoTheme(), child: child);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EncontraFesta',
      navigatorKey: _navigatorKey,
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [
        Locale('pt', 'BR'),
        Locale('en', 'US'),
      ],
      locale: const Locale('pt', 'BR'),
      theme: marketplaceTheme(),
      initialRoute: '/marketplace',
      routes: {
        '/marketplace': (context) => const MarketplaceShell(),
        '/gestao': (context) => const GestaoShell(),
        '/login': (context) => const GestaoShell(),
        '/home': (context) => const GestaoShell(),
        '/client-home': (context) => const GestaoShell(),
        '/visits': (context) => _gestaoRoute(const OwnerVisitsScreen()),
      },
    );
  }
}
