import 'package:flutter/material.dart';
import 'calendar_screen.dart';
import 'dashboard_screen.dart';
import 'profile_screen.dart';
import '../../widgets/add_evento_sheet.dart';
import '../../widgets/add_cliente_sheet.dart';
import '../../layouts/web_agenda_layout.dart';
import '../../constants/app_colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _currentIndex = 1;

  List<Widget> _getScreens(BuildContext context) {
    return [
      const DashboardScreen(),
      CalendarScreen(
        showDrawerButton: true,
        onDayTapForNewEvent: (day) => _showAddEventoDialog(context, day),
      ),
      const ProfileScreen(),
    ];
  }

  List<Widget> _getWebScreens(BuildContext context) {
    return [
      const DashboardScreen(),
      CalendarScreen(
        showDrawerButton: false,
        onDayTapForNewEvent: (day) => _showAddEventoDialog(context, day),
        onOpenConfigPressed: () => setState(() => _currentIndex = 2),
      ),
      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    final useWebLayout = WebAgendaLayout.shouldUseWebLayout(context);

    if (useWebLayout) {
      return WebAgendaLayout(
        currentNavIndex: _currentIndex,
        onNavTap: (index) => setState(() => _currentIndex = index),
        onCreatePressed: () => _showAddEventoDialog(context),
        onNewClientPressed: () {
          AddClienteSheet.show(
            context,
            onClienteSaved: (_) => setState(() {}),
          );
        },
        onRefresh: () => setState(() {}),
        onSidebarDaySelected: (day) => _showAddEventoDialog(context, day),
        child: _getWebScreens(context)[_currentIndex],
      );
    }

    return Scaffold(
      body: _getScreens(context)[_currentIndex],
      floatingActionButton: _currentIndex == 1
          ? FloatingActionButton(
              onPressed: () {
                _showAddEventoDialog(context);
              },
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const Icon(Icons.add, color: Colors.white),
            )
          : FloatingActionButton(
              onPressed: () {
                setState(() {
                  _currentIndex = 1;
                });
              },
              backgroundColor: Theme.of(context).colorScheme.primary,
              child: const Icon(Icons.calendar_today, color: Colors.white),
              tooltip: 'Voltar à Agenda',
            ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked,
      bottomNavigationBar: Padding(
        padding: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: AppColors.cardShadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: BottomAppBar(
              color: Colors.white,
              elevation: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildNavItem(0, Icons.dashboard_rounded, 'Visão Geral'),
                  const SizedBox(width: 40),
                  _buildNavItem(2, Icons.settings_rounded, 'Configurações'),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(int index, IconData icon, String label) {
    return InkWell(
      onTap: () {
        setState(() {
          _currentIndex = index;
        });
      },
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: _currentIndex == index ? Theme.of(context).colorScheme.primary : Colors.grey,
          ),
          Text(
            label,
            style: TextStyle(
              color: _currentIndex == index ? Theme.of(context).colorScheme.primary : Colors.grey,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  void _showAddEventoDialog(BuildContext context, [DateTime? initialDate]) {
    AddEventoSheet.show(
      context,
      initialDate: initialDate,
      onEventoSaved: (evento) {
        setState(() {});
      },
      onRefresh: () {
        setState(() {});
      },
    );
  }
}
