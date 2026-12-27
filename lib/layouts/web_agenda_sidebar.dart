import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

/// Barra lateral no estilo Google Agenda para layout web.
class WebAgendaSidebar extends StatelessWidget {
  final DateTime focusedDay;
  final ValueChanged<DateTime>? onFocusedDayChanged;
  /// Chamado ao clicar em um dia no mini calendário (abre painel de evento na web).
  final ValueChanged<DateTime>? onDayTapForEvent;
  final VoidCallback onCreatePressed;
  final VoidCallback? onNewClientPressed;
  final ValueChanged<String>? onSearchChanged;
  final String searchHint;
  final int currentNavIndex;
  final ValueChanged<int>? onNavTap;
  final VoidCallback? onMenuPressed;

  const WebAgendaSidebar({
    super.key,
    required this.focusedDay,
    this.onFocusedDayChanged,
    this.onDayTapForEvent,
    required this.onCreatePressed,
    this.onNewClientPressed,
    this.onSearchChanged,
    this.searchHint = 'Pesquisar pessoas',
    this.currentNavIndex = 1,
    this.onNavTap,
    this.onMenuPressed,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final surfaceColor = isDark ? const Color(0xFF2D2D2D) : Colors.white;
    final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
    final textColor = isDark ? Colors.grey.shade200 : Colors.grey.shade800;

    return Material(
      color: surfaceColor,
      child: Container(
        width: 280,
        decoration: BoxDecoration(
          border: Border(right: BorderSide(color: borderColor, width: 1)),
        ),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 16),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  children: [
                    IconButton(
                      icon: Icon(Icons.menu, color: textColor, size: 24),
                      onPressed: onMenuPressed,
                      tooltip: 'Recolher menu',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 28,
                      height: 28,
                      child: Image.asset(
                        'assets/logo_festapro.png',
                        fit: BoxFit.contain,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'FestaPro',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w500,
                          color: textColor,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: PopupMenuButton<String>(
                  onSelected: (value) {
                    if (value == 'evento') {
                      onCreatePressed();
                    } else if (value == 'cliente' && onNewClientPressed != null) {
                      onNewClientPressed!();
                    }
                  },
                  offset: const Offset(0, 48),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  itemBuilder: (context) => [
                    const PopupMenuItem<String>(
                      value: 'evento',
                      child: Row(
                        children: [
                          Icon(Icons.event, size: 20),
                          SizedBox(width: 12),
                          Text('Novo evento'),
                        ],
                      ),
                    ),
                    const PopupMenuItem<String>(
                      value: 'cliente',
                      child: Row(
                        children: [
                          Icon(Icons.person_add, size: 20),
                          SizedBox(width: 12),
                          Text('Novo cliente'),
                        ],
                      ),
                    ),
                  ],
                  child: Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: BoxDecoration(
                      color: surfaceColor,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: borderColor),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.add, size: 20, color: textColor),
                        const SizedBox(width: 8),
                        Text('Criar', style: TextStyle(color: textColor, fontSize: 14)),
                        const SizedBox(width: 4),
                        Icon(Icons.arrow_drop_down, size: 20, color: textColor),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      DateFormat('MMMM yyyy', 'pt_BR').format(focusedDay),
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    TableCalendar(
                      firstDay: DateTime(2020),
                      lastDay: DateTime(2030),
                      focusedDay: focusedDay,
                      calendarFormat: CalendarFormat.month,
                      headerStyle: HeaderStyle(
                        formatButtonVisible: false,
                        titleCentered: true,
                        leftChevronVisible: false,
                        rightChevronVisible: false,
                        headerPadding: EdgeInsets.zero,
                        titleTextFormatter: (date, locale) => '',
                      ),
                      locale: 'pt_BR',
                      availableGestures: AvailableGestures.none,
                      onDaySelected: (selected, _) {
                        onFocusedDayChanged?.call(selected);
                        onDayTapForEvent?.call(selected);
                      },
                      calendarStyle: CalendarStyle(
                        todayDecoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary,
                          shape: BoxShape.circle,
                        ),
                        selectedDecoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                          shape: BoxShape.circle,
                        ),
                        todayTextStyle: TextStyle(color: Colors.white, fontSize: 12),
                        defaultTextStyle: TextStyle(color: textColor, fontSize: 12),
                        weekendTextStyle: TextStyle(color: textColor, fontSize: 12),
                        outsideTextStyle: TextStyle(color: Colors.grey.shade400, fontSize: 12),
                      ),
                      daysOfWeekStyle: DaysOfWeekStyle(
                        weekdayStyle: TextStyle(color: textColor, fontSize: 10),
                        weekendStyle: TextStyle(color: textColor, fontSize: 10),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              if (onNavTap != null) ...[
                _NavItem(
                  icon: Icons.dashboard_outlined,
                  label: 'Visão Geral',
                  selected: currentNavIndex == 0,
                  onTap: () => onNavTap!(0),
                  textColor: textColor,
                ),
                _NavItem(
                  icon: Icons.calendar_today_outlined,
                  label: 'Agenda',
                  selected: currentNavIndex == 1,
                  onTap: () => onNavTap!(1),
                  textColor: textColor,
                ),
                _NavItem(
                  icon: Icons.settings_outlined,
                  label: 'Configurações',
                  selected: currentNavIndex == 2,
                  onTap: () => onNavTap!(2),
                  textColor: textColor,
                ),
                const SizedBox(height: 24),
              ],
              ExpansionTile(
                tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 0),
                childrenPadding: const EdgeInsets.only(left: 16, bottom: 8),
                title: Text(
                  'Minhas agendas',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    color: textColor,
                  ),
                ),
                leading: Icon(Icons.keyboard_arrow_down, size: 20, color: textColor),
                children: [
                  _AgendaChip(label: 'Principal', color: Theme.of(context).colorScheme.primary),
                  _AgendaChip(label: 'Eventos', color: Theme.of(context).colorScheme.primary),
                  _AgendaChip(label: 'Clientes', color: Colors.orange),
                ],
              ),
              const SizedBox(height: 24),
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  'Termos · Privacidade',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color textColor;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? Theme.of(context).colorScheme.primary.withOpacity(0.12) : Colors.transparent,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            children: [
              Icon(
                icon,
                size: 20,
                color: selected ? Theme.of(context).colorScheme.primary : textColor,
              ),
              const SizedBox(width: 12),
              Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                  color: selected ? Theme.of(context).colorScheme.primary : textColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _AgendaChip extends StatelessWidget {
  final String label;
  final Color color;

  const _AgendaChip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(4),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            label,
            style: TextStyle(
              fontSize: 13,
              color: Theme.of(context).brightness == Brightness.dark
                  ? Colors.grey.shade300
                  : Colors.grey.shade800,
            ),
          ),
        ],
      ),
    );
  }
}
