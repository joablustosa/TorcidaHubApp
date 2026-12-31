import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'web_agenda_sidebar.dart';
import '../constants/app_colors.dart';

/// Layout no estilo Google Agenda para web: barra lateral fixa + área principal.
class WebAgendaLayout extends StatefulWidget {
  final Widget child;
  final VoidCallback onCreatePressed;
  final VoidCallback? onNewClientPressed;
  final ValueChanged<String>? onSearchChanged;
  final int currentNavIndex;
  final ValueChanged<int>? onNavTap;
  final VoidCallback? onRefresh;
  /// Chamado ao clicar em um dia no mini calendário da sidebar (abre sheet de novo evento).
  final void Function(DateTime day)? onSidebarDaySelected;

  const WebAgendaLayout({
    super.key,
    required this.child,
    required this.onCreatePressed,
    this.onNewClientPressed,
    this.onSearchChanged,
    this.currentNavIndex = 1,
    this.onNavTap,
    this.onRefresh,
    this.onSidebarDaySelected,
  });

  static bool shouldUseWebLayout(BuildContext context) {
    if (!kIsWeb) return false;
    return MediaQuery.sizeOf(context).width >= 720;
  }

  @override
  State<WebAgendaLayout> createState() => _WebAgendaLayoutState();
}

class _WebAgendaLayoutState extends State<WebAgendaLayout> {
  DateTime _sidebarFocusedDay = DateTime.now();
  bool _sidebarExpanded = true;

  void _toggleSidebar() {
    setState(() => _sidebarExpanded = !_sidebarExpanded);
  }

  void _onSidebarDaySelected(DateTime day) {
    setState(() => _sidebarFocusedDay = day);
    widget.onSidebarDaySelected?.call(day);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final surfaceColor = isDark ? const Color(0xFF2D2D2D) : Colors.white;
    final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;
    final textColor = isDark ? Colors.grey.shade200 : Colors.grey.shade800;
    final sidebarWidth = _sidebarExpanded ? 280.0 : 56.0;

    return Scaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            alignment: Alignment.centerLeft,
            child: SizedBox(
              width: sidebarWidth,
              child: ClipRect(
                clipBehavior: Clip.hardEdge,
                child: Stack(
                  clipBehavior: Clip.hardEdge,
                  children: [
                    Positioned(
                      left: 0,
                      top: 0,
                      bottom: 0,
                      width: 280,
                      child: WebAgendaSidebar(
                        focusedDay: _sidebarFocusedDay,
                        onFocusedDayChanged: (day) {
                          setState(() => _sidebarFocusedDay = day);
                        },
                        onDayTapForEvent: _onSidebarDaySelected,
                        onCreatePressed: widget.onCreatePressed,
                        onNewClientPressed: widget.onNewClientPressed,
                        onSearchChanged: widget.onSearchChanged,
                        searchHint: 'Pesquisar pessoas',
                        currentNavIndex: widget.currentNavIndex,
                        onNavTap: widget.onNavTap,
                        onMenuPressed: _toggleSidebar,
                      ),
                    ),
                    if (!_sidebarExpanded)
                      Positioned(
                        left: 0,
                        top: 0,
                        bottom: 0,
                        width: 56,
                        child: Material(
                          color: surfaceColor,
                          child: Container(
                            decoration: BoxDecoration(
                              border: Border(
                                right: BorderSide(color: borderColor, width: 1),
                              ),
                            ),
                            alignment: Alignment.centerLeft,
                            child: IconButton(
                              icon: Icon(Icons.menu, color: textColor, size: 24),
                              onPressed: _toggleSidebar,
                              tooltip: 'Expandir menu',
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Expanded(
            child: Material(
              color: Theme.of(context).brightness == Brightness.dark
                  ? AppColors.dark
                  : AppColors.surface,
              child: SizedBox.expand(
                child: widget.child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
