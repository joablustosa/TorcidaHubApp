import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import '../../models/evento.dart';
import '../../models/api_models.dart';
import '../../services/evento_service.dart';
import '../../services/cliente_service.dart';
import 'day_details_screen.dart';
import 'help_support_screen.dart';
import 'profile_screen.dart';
import '../../widgets/evento_detail_sheet.dart';

enum ViewMode { day, week, month, agenda }

class CalendarScreen extends StatefulWidget {
  /// Quando false (layout web), não exibe drawer nem ícone de menu; usa barra superior estilo Google.
  final bool? showDrawerButton;
  /// Chamado ao selecionar um dia (abre criação de evento com essa data).
  final void Function(DateTime day)? onDayTapForNewEvent;
  /// Chamado ao clicar em Configurações/Perfil (ex.: no web, troca para aba de configuração).
  final VoidCallback? onOpenConfigPressed;

  const CalendarScreen({
    super.key,
    this.showDrawerButton,
    this.onDayTapForNewEvent,
    this.onOpenConfigPressed,
  });

  bool get _showDrawerButton => showDrawerButton ?? true;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;
  ViewMode _viewMode = ViewMode.month;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();

  final EventoService _eventoService = EventoService();
  final ClienteService _clienteService = ClienteService();
  List<UserApi> _clientes = [];
  List<Evento> _allEventos = [];
  final Map<int, String> _clienteNomesPorId = {};
  bool _isSearchExpanded = false;
  final FocusNode _searchFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _selectedDay = _focusedDay;
    _initializeLocale();
    _loadEvents();
  }

  Future<void> _initializeLocale() async {
    await initializeDateFormatting('pt_BR', null);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadEvents() async {
    try {
      setState(() {});

      await _eventoService.initialize();
      await _clienteService.initialize();

      // Recarregar eventos da API para garantir que estão atualizados no carregamento inicial
      await _eventoService.refreshEventos();

      final clientes = await _clienteService.getClientesApi();
      final eventos = _eventoService.eventos;
      setState(() {
        _clientes = clientes;
        _allEventos = eventos;
      });
      await _carregarNomesClientesFaltantes();
    } catch (e) {
      print('Erro ao carregar eventos: $e');
      setState(() {});
    }
  }

  /// Carrega nome do cliente por ID para eventos cujo cliente não está em _clientes (web e mobile).
  Future<void> _carregarNomesClientesFaltantes() async {
    final idsEventos = _allEventos.map((e) => e.id_cliente).where((id) => id > 0).toSet();
    final idsNaLista = _clientes.map((c) => c.id).toSet();
    final idsFaltantes = idsEventos.difference(idsNaLista);
    if (idsFaltantes.isEmpty) return;
    try {
      await _clienteService.initialize();
      final Map<int, String> nomes = {};
      for (final id in idsFaltantes) {
        final cliente = await _clienteService.getClienteById(id);
        if (cliente != null && cliente.nomeCompleto.isNotEmpty) {
          nomes[id] = cliente.nomeCompleto;
        }
      }
      if (mounted && nomes.isNotEmpty) {
        setState(() {
          _clienteNomesPorId.addAll(nomes);
        });
      }
    } catch (_) {}
  }

  List<Evento> _getEventosForDay(DateTime day) {
    final eventos = _eventoService.getEventosByDate(day);
    return _filterEventos(eventos);
  }

  List<Evento> _filterEventos(List<Evento> eventos) {
    if (_searchQuery.isEmpty) {
      return eventos;
    }
    final query = _searchQuery.toLowerCase();
    return eventos.where((evento) {
      final clienteNome = _getClienteNome(evento.id_cliente).toLowerCase();
      return clienteNome.contains(query);
    }).toList();
  }

  String _getClienteNome(int clienteId) {
    try {
      final cliente = _clientes.firstWhere((c) => c.id == clienteId);
      return cliente.nomeCompleto;
    } catch (e) {
      final nome = _clienteNomesPorId[clienteId];
      return nome != null && nome.isNotEmpty ? nome : 'Cliente #$clienteId';
    }
  }

  String _getClienteEndereco(int clienteId) {
    try {
      final cliente = _clientes.firstWhere((c) => c.id == clienteId);
      return cliente.address ?? '';
    } catch (e) {
      return 'Endereço não encontrado';
    }
  }


  void _changeViewMode(ViewMode mode) {
    setState(() {
      _viewMode = mode;
      if (mode == ViewMode.week) {
        _calendarFormat = CalendarFormat.week;
      } else if (mode == ViewMode.month) {
        _calendarFormat = CalendarFormat.month;
      } else if (mode == ViewMode.day) {
        _calendarFormat = CalendarFormat.week;
      }
    });
    if (widget._showDrawerButton) {
      Navigator.pop(context); // Fechar o drawer
    }
  }

  Future<void> _showMonthYearPicker() async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _focusedDay,
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      locale: const Locale('pt', 'BR'),
      initialDatePickerMode: DatePickerMode.year,
      helpText: 'Selecione o mês e ano',
    );
    if (picked != null) {
      final newDate = DateTime(picked.year, picked.month, 1);
      if (newDate != _focusedDay) {
        setState(() {
          _focusedDay = newDate;
          _selectedDay = newDate;
        });
      }
    }
  }

  Widget _buildEventList() {
    final theme = Theme.of(context);
    final eventosDoDia = _getEventosForDay(_selectedDay!);
    final textPrimary = theme.textTheme.titleMedium?.color ?? theme.colorScheme.onSurface;
    final textSecondary = theme.textTheme.bodySmall?.color ?? Colors.grey;

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _viewMode == ViewMode.day
                        ? (_selectedDay!.isAtSameMomentAs(DateTime.now())
                            ? 'HOJE'
                            : DateFormat('EEEE, dd MMMM', 'pt_BR').format(_selectedDay!))
                        : DateFormat('EEEE, dd MMMM', 'pt_BR').format(_selectedDay!),
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                      color: textPrimary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${eventosDoDia.length} ${eventosDoDia.length == 1 ? 'evento' : 'eventos'}',
                    style: TextStyle(
                      color: textSecondary,
                      fontSize: 14,
                    ),
                  ),
                ],
              ),
              if (_viewMode == ViewMode.day || _viewMode == ViewMode.month)
                TextButton(
                  onPressed: () async {
                    try {
                      final eventosDoDia = await _eventoService.getEventsByDate(_selectedDay!);
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DayDetailsScreen(
                            selectedDay: _selectedDay!,
                            eventos: eventosDoDia,
                          ),
                        ),
                      );
                    } catch (e) {
                      print('Erro ao buscar eventos para o dia: $e');
                      final eventosDoDia = _getEventosForDay(_selectedDay!);
                      final eventosApi = eventosDoDia.map((e) {
                        return EventApi(
                          id: e.id,
                          id_client: e.id_cliente,
                          date_event: e.data_hora_inicio,
                          hour_event: e.data_hora_inicio,
                          hour_end: e.data_hora_fim,
                          total: e.valor,
                          id_user_create: e.id_usuario_criacao,
                          datetime_create: e.data_hora_criacao,
                          status: e.confirmado ? 1 : 0,
                          datetime_status: e.data_hora_confirmado,
                          signal_payment: e.forma_de_pagamento,
                        );
                      }).toList();
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => DayDetailsScreen(
                            selectedDay: _selectedDay!,
                            eventos: eventosApi,
                          ),
                        ),
                      );
                    }
                  },
                  child: Text(
                    'Ver todos',
                    style: TextStyle(color: Theme.of(context).colorScheme.primary),
                  ),
                ),
            ],
          ),
        ),
        Expanded(
          child: eventosDoDia.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.event_busy, size: 64, color: Colors.grey[400]),
                      const SizedBox(height: 16),
                      Text(
                        'Nada agendado. Toque p/ criar.',
                        style: TextStyle(color: Colors.grey[600], fontSize: 16),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: eventosDoDia.length,
                  itemBuilder: (context, index) {
                    return _buildEventCard(eventosDoDia[index]);
                  },
                ),
        ),
      ],
    );
  }

  Widget _buildAgendaView() {
    // Agrupar eventos por data
    final eventosFiltrados = _filterEventos(_allEventos);
    eventosFiltrados.sort((a, b) {
      final dateA = a.data_hora_inicio != null ? DateTime.parse(a.data_hora_inicio!) : DateTime(1970);
      final dateB = b.data_hora_inicio != null ? DateTime.parse(b.data_hora_inicio!) : DateTime(1970);
      return dateA.compareTo(dateB);
    });

    final eventosPorData = <String, List<Evento>>{};
    for (var evento in eventosFiltrados) {
      if (evento.data_hora_inicio != null) {
        try {
          final date = DateTime.parse(evento.data_hora_inicio!);
          final key = DateFormat('yyyy-MM-dd', 'pt_BR').format(date);
          eventosPorData.putIfAbsent(key, () => []).add(evento);
        } catch (e) {
          // Ignorar eventos com data inválida
        }
      }
    }

    final sortedDates = eventosPorData.keys.toList()..sort();

    return sortedDates.isEmpty
        ? Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.event_busy, size: 64, color: Colors.grey[400]),
                const SizedBox(height: 16),
                Text(
                  'Nenhum evento encontrado',
                  style: TextStyle(color: Colors.grey[600], fontSize: 16),
                ),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sortedDates.length,
            itemBuilder: (context, index) {
              final dateKey = sortedDates[index];
              final date = DateTime.parse(dateKey);
              final eventos = eventosPorData[dateKey]!;
              
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: 8.0, top: index > 0 ? 16.0 : 0),
                    child: Text(
                      DateFormat('EEEE, dd MMMM yyyy', 'pt_BR').format(date).toUpperCase(),
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey[600],
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  ...eventos.map((evento) => _buildEventCard(evento)),
                ],
              );
            },
          );
  }

  Widget _buildEventCard(Evento evento) {
    DateTime? dataEvento;
    try {
      if (evento.data_hora_inicio != null) {
        dataEvento = DateTime.parse(evento.data_hora_inicio!);
      }
    } catch (e) {
      dataEvento = null;
    }

    final eventoApi = EventApi(
      id: evento.id,
      id_client: evento.id_cliente,
      date_event: evento.data_hora_inicio,
      hour_event: evento.data_hora_inicio,
      hour_end: evento.data_hora_fim,
      total: evento.valor,
      id_user_create: evento.id_usuario_criacao,
      datetime_create: evento.data_hora_criacao,
      status: evento.confirmado ? 1 : 0,
      datetime_status: evento.data_hora_confirmado,
      signal_payment: evento.forma_de_pagamento,
    );

    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
      ),
      child: InkWell(
        onTap: () async {
          try {
            final full = await _eventoService.getEventApiById(evento.id);
            if (!mounted) return;
            if (full != null) {
              showEventoDetailSheet(context, full);
            } else {
              showEventoDetailSheet(context, eventoApi);
            }
          } catch (e) {
            if (mounted) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text('Erro ao carregar evento: $e'), backgroundColor: Colors.red),
              );
              showEventoDetailSheet(context, eventoApi);
            }
          }
        },
        borderRadius: BorderRadius.circular(8),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            children: [
              if (dataEvento != null)
                Container(
                  width: 60,
                  alignment: Alignment.center,
                  child: Column(
                    children: [
                      Text(
                        DateFormat('HH:mm', 'pt_BR').format(dataEvento),
                        style: const TextStyle(
                          fontWeight: FontWeight.w500,
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                      ),
                    ],
                  ),
                ),
              if (dataEvento != null) const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${_getClienteNome(evento.id_cliente)} · ${_formatCurrency(evento.valor)}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 16,
                        color: Colors.black87,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 4),
                    if (dataEvento != null)
                      Text(
                        DateFormat('dd/MM/yyyy', 'pt_BR').format(dataEvento),
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey[600],
                        ),
                      ),
                    const SizedBox(height: 2),
                    Text(
                      _getClienteEndereco(evento.id_cliente),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right, size: 20, color: Colors.grey[400]),
            ],
          ),
        ),
      ),
    );
  }

  String _getViewModeLabel() {
    switch (_viewMode) {
      case ViewMode.day: return 'Dia';
      case ViewMode.week: return 'Semana';
      case ViewMode.month: return 'Mês';
      case ViewMode.agenda: return 'Agenda';
    }
  }

  static String _formatCurrency(double value) {
    return NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(value);
  }

  EventApi _eventoToEventApi(Evento evento) {
    return EventApi(
      id: evento.id,
      id_client: evento.id_cliente,
      date_event: evento.data_hora_inicio,
      hour_event: evento.data_hora_inicio,
      hour_end: evento.data_hora_fim,
      total: evento.valor,
      id_user_create: evento.id_usuario_criacao,
      datetime_create: evento.data_hora_criacao,
      status: evento.confirmado ? 1 : 0,
      datetime_status: evento.data_hora_confirmado,
      signal_payment: evento.forma_de_pagamento,
    );
  }

  @override
  Widget build(BuildContext context) {
    final isWebStyle = !widget._showDrawerButton;
    final theme = Theme.of(context);
    final primaryColor = theme.colorScheme.primary;
    final primaryLight = primaryColor.withOpacity(0.4);
    final isDark = theme.brightness == Brightness.dark;
    final barColor = isDark ? const Color(0xFF2D2D2D) : Colors.white;
    final textColor = isDark ? Colors.grey.shade200 : Colors.black87;
    final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;

    return Scaffold(
      drawer: widget._showDrawerButton
          ? Drawer(
              child: ListView(
                padding: EdgeInsets.zero,
                children: [
                  DrawerHeader(
                    decoration: BoxDecoration(color: primaryColor),
                    child: Text(
                      'Visualizações',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  ListTile(
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Dia'),
                    selected: _viewMode == ViewMode.day,
                    selectedTileColor: primaryColor.withOpacity(0.12),
                    onTap: () => _changeViewMode(ViewMode.day),
                  ),
                  ListTile(
                    leading: const Icon(Icons.view_week),
                    title: const Text('Semana'),
                    selected: _viewMode == ViewMode.week,
                    selectedTileColor: primaryColor.withOpacity(0.12),
                    onTap: () => _changeViewMode(ViewMode.week),
                  ),
                  ListTile(
                    leading: const Icon(Icons.calendar_month),
                    title: const Text('Mês'),
                    selected: _viewMode == ViewMode.month,
                    selectedTileColor: primaryColor.withOpacity(0.12),
                    onTap: () => _changeViewMode(ViewMode.month),
                  ),
                  ListTile(
                    leading: const Icon(Icons.list),
                    title: const Text('Agenda'),
                    selected: _viewMode == ViewMode.agenda,
                    selectedTileColor: primaryColor.withOpacity(0.12),
                    onTap: () => _changeViewMode(ViewMode.agenda),
                  ),
                ],
              ),
            )
          : null,
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            decoration: BoxDecoration(
              color: barColor,
              border: isWebStyle ? Border(bottom: BorderSide(color: borderColor)) : null,
              boxShadow: isWebStyle ? null : const [
                BoxShadow(
                  color: Colors.black12,
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
            child: SafeArea(
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: isWebStyle ? 24 : 16,
                  vertical: isWebStyle ? 12 : 8,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        if (widget._showDrawerButton)
                          IconButton(
                            icon: const Icon(Icons.menu, color: Colors.grey),
                            onPressed: () => Scaffold.of(context).openDrawer(),
                          ),
                        if (isWebStyle) ...[
                          OutlinedButton(
                            onPressed: () {
                              setState(() {
                                _focusedDay = DateTime.now();
                                _selectedDay = DateTime.now();
                              });
                            },
                            style: OutlinedButton.styleFrom(
                              foregroundColor: textColor,
                              side: BorderSide(color: borderColor),
                              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                            ),
                            child: const Text('Hoje'),
                          ),
                          const SizedBox(width: 8),
                          IconButton(
                            icon: Icon(Icons.chevron_left, color: textColor),
                            onPressed: () {
                              setState(() {
                                _focusedDay = DateTime(_focusedDay.year, _focusedDay.month - 1);
                              });
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.chevron_right, color: textColor),
                            onPressed: () {
                              setState(() {
                                _focusedDay = DateTime(_focusedDay.year, _focusedDay.month + 1);
                              });
                            },
                          ),
                          const SizedBox(width: 16),
                        ],
                        GestureDetector(
                          onTap: _showMonthYearPicker,
                          child: Row(
                            children: [
                              Text(
                                _viewMode == ViewMode.month || _viewMode == ViewMode.week
                                    ? DateFormat('MMMM yyyy', 'pt_BR')
                                        .format(_focusedDay)
                                    : DateFormat('dd MMMM yyyy', 'pt_BR')
                                        .format(_focusedDay),
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: isWebStyle ? 22 : 18,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              Icon(Icons.arrow_drop_down, color: Colors.grey.shade600, size: 24),
                            ],
                          ),
                        ),
                        if (isWebStyle)
                          PopupMenuButton<ViewMode>(
                            padding: EdgeInsets.zero,
                            offset: const Offset(0, 48),
                            onSelected: _changeViewMode,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(horizontal: 8),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    _getViewModeLabel(),
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 14,
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                  Icon(Icons.arrow_drop_down, color: textColor, size: 20),
                                ],
                              ),
                            ),
                            itemBuilder: (context) => [
                              const PopupMenuItem(value: ViewMode.day, child: Text('Dia')),
                              const PopupMenuItem(value: ViewMode.week, child: Text('Semana')),
                              const PopupMenuItem(value: ViewMode.month, child: Text('Mês')),
                              const PopupMenuItem(value: ViewMode.agenda, child: Text('Agenda')),
                            ],
                          ),
                      ],
                    ),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (isWebStyle) ...[
                          IconButton(
                            icon: Icon(Icons.search, color: textColor),
                            tooltip: 'Buscar por nome do cliente',
                            onPressed: () {
                              setState(() => _isSearchExpanded = true);
                              Future.delayed(const Duration(milliseconds: 100), () {
                                _searchFocusNode.requestFocus();
                              });
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.help_outline, color: textColor, size: 22),
                            tooltip: 'Ajuda e Suporte',
                            onPressed: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const HelpSupportScreen(),
                                ),
                              );
                            },
                          ),
                          IconButton(
                            icon: Icon(Icons.settings, color: textColor, size: 22),
                            tooltip: 'Configurações',
                            onPressed: () {
                              if (widget.onOpenConfigPressed != null) {
                                widget.onOpenConfigPressed!();
                              } else {
                                Navigator.of(context).push(
                                  MaterialPageRoute(
                                    builder: (context) => const ProfileScreen(),
                                  ),
                                );
                              }
                            },
                          ),
                          if (_isSearchExpanded)
                            SizedBox(
                              width: 220,
                              child: TextField(
                                controller: _searchController,
                                focusNode: _searchFocusNode,
                                autofocus: true,
                                decoration: InputDecoration(
                                  hintText: 'Buscar por nome do cliente',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                    borderSide: BorderSide.none,
                                  ),
                                  filled: true,
                                  fillColor: isDark ? Colors.grey.shade800 : Colors.grey.shade100,
                                  contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                                  suffixIcon: IconButton(
                                    icon: const Icon(Icons.close, size: 18),
                                    onPressed: () {
                                      setState(() {
                                        _isSearchExpanded = false;
                                        _searchQuery = '';
                                        _searchController.clear();
                                      });
                                    },
                                  ),
                                ),
                                onChanged: (value) => setState(() => _searchQuery = value),
                                onSubmitted: (_) {
                                  setState(() => _isSearchExpanded = false);
                                  _searchFocusNode.unfocus();
                                },
                              ),
                            ),
                        ],
                        if (!isWebStyle)
                          AnimatedContainer(
                            duration: const Duration(milliseconds: 200),
                            width: _isSearchExpanded ? 200 : 48,
                            child: _isSearchExpanded
                                ? TextField(
                                    controller: _searchController,
                                    focusNode: _searchFocusNode,
                                    autofocus: true,
                                    decoration: InputDecoration(
                                      hintText: 'Buscar por nome do cliente',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(24),
                                        borderSide: BorderSide.none,
                                      ),
                                      filled: true,
                                      fillColor: Colors.grey[200],
                                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                                      suffixIcon: IconButton(
                                        icon: const Icon(Icons.close, size: 20),
                                        onPressed: () {
                                          setState(() {
                                            _isSearchExpanded = false;
                                            _searchQuery = '';
                                            _searchController.clear();
                                          });
                                        },
                                      ),
                                    ),
                                    onChanged: (value) => setState(() => _searchQuery = value),
                                    onSubmitted: (_) {
                                      setState(() => _isSearchExpanded = false);
                                      _searchFocusNode.unfocus();
                                    },
                                  )
                                : IconButton(
                                    icon: const Icon(Icons.search, color: Colors.grey),
                                    onPressed: () {
                                      setState(() => _isSearchExpanded = true);
                                      Future.delayed(const Duration(milliseconds: 100), () {
                                        _searchFocusNode.requestFocus();
                                      });
                                    },
                                  ),
                          ),
                        const SizedBox(width: 8),
                        GestureDetector(
                          onTap: () {
                            if (widget.onOpenConfigPressed != null) {
                              widget.onOpenConfigPressed!();
                            } else {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (context) => const ProfileScreen(),
                                ),
                              );
                            }
                          },
                          child: Tooltip(
                            message: 'Configurações',
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: Colors.grey.shade300,
                              child: Icon(Icons.person, color: Colors.grey.shade600, size: 20),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (_viewMode != ViewMode.agenda)
            (isWebStyle
                ? Expanded(
                    child: SizedBox.expand(
                      child: TableCalendar<Evento>(
                firstDay: DateTime.utc(2020, 1, 1),
                lastDay: DateTime.utc(2030, 12, 31),
                focusedDay: _focusedDay,
                calendarFormat: _calendarFormat,
                locale: 'pt_BR',
                shouldFillViewport: true,
                selectedDayPredicate: (day) {
                  return isSameDay(_selectedDay, day);
                },
                onDaySelected: (selectedDay, focusedDay) {
                  setState(() {
                    _selectedDay = selectedDay;
                    _focusedDay = focusedDay;
                  });
                  widget.onDayTapForNewEvent?.call(selectedDay);
                },
                onFormatChanged: (format) {
                  setState(() {
                    _calendarFormat = format;
                  });
                },
                onPageChanged: (focusedDay) {
                  setState(() {
                    _focusedDay = focusedDay;
                  });
                },
                eventLoader: _getEventosForDay,
                calendarBuilders: (isWebStyle && _viewMode == ViewMode.month)
                    ? CalendarBuilders<Evento>(
                        defaultBuilder: (context, day, focusedDay) => Container(
                          decoration: BoxDecoration(
                            border: Border(
                              right: BorderSide(
                                color: Colors.grey.shade300,
                                width: 0.5,
                              ),
                              bottom: BorderSide(
                                color: Colors.grey.shade300,
                                width: 0.5,
                              ),
                            ),
                          ),
                          child: Center(
                            child: Text(
                              '${day.day}',
                              style: TextStyle(
                                color: Colors.grey.shade700,
                                fontSize: 14,
                              ),
                            ),
                          ),
                        ),
                        todayBuilder: (context, day, focusedDay) => Container(
                          decoration: BoxDecoration(
                            border: Border(
                              right: BorderSide(
                                color: Colors.grey.shade300,
                                width: 0.5,
                              ),
                              bottom: BorderSide(
                                color: Colors.grey.shade300,
                                width: 0.5,
                              ),
                            ),
                          ),
                          child: Center(
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: primaryLight,
                                shape: BoxShape.circle,
                                border: Border.all(color: primaryColor, width: 1.5),
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${day.day}',
                                style: TextStyle(
                                  color: primaryColor,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ),
                        selectedBuilder: (context, day, focusedDay) => Container(
                          decoration: BoxDecoration(
                            border: Border(
                              right: BorderSide(
                                color: Colors.grey.shade300,
                                width: 0.5,
                              ),
                              bottom: BorderSide(
                                color: Colors.grey.shade300,
                                width: 0.5,
                              ),
                            ),
                          ),
                          child: Center(
                            child: Container(
                              width: 28,
                              height: 28,
                              decoration: BoxDecoration(
                                color: primaryColor,
                                shape: BoxShape.circle,
                              ),
                              alignment: Alignment.center,
                              child: Text(
                                '${day.day}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ),
                        ),
                        markerBuilder: (context, day, events) {
                          if (events.isEmpty) return null;
                          return Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: events.take(3).map((evento) {
                              return Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Material(
                                  color: Colors.transparent,
                                  child: InkWell(
                                    onTap: () async {
                                      try {
                                        final full = await _eventoService.getEventApiById(evento.id);
                                        if (!mounted) return;
                                        if (full != null) {
                                          showEventoDetailSheet(context, full);
                                        } else {
                                          showEventoDetailSheet(context, _eventoToEventApi(evento));
                                        }
                                      } catch (e) {
                                        if (mounted) {
                                          showEventoDetailSheet(context, _eventoToEventApi(evento));
                                        }
                                      }
                                    },
                                    borderRadius: BorderRadius.circular(4),
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: primaryColor,
                                        borderRadius: BorderRadius.circular(4),
                                      ),
                                      child: Text(
                                        _getClienteNome(evento.id_cliente),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 11,
                                          fontWeight: FontWeight.w500,
                                        ),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      )
                    : const CalendarBuilders<Evento>(),
                calendarStyle: CalendarStyle(
                  selectedDecoration: isWebStyle && _viewMode == ViewMode.month
                      ? const BoxDecoration(color: Colors.transparent)
                      : BoxDecoration(
                          color: primaryColor,
                          shape: BoxShape.circle,
                        ),
                  todayDecoration: isWebStyle && _viewMode == ViewMode.month
                      ? const BoxDecoration(color: Colors.transparent)
                      : BoxDecoration(
                          color: primaryLight,
                          shape: BoxShape.circle,
                          border: Border.all(color: primaryColor, width: 2),
                        ),
                  markerDecoration: isWebStyle && _viewMode == ViewMode.month
                      ? const BoxDecoration(color: Colors.transparent)
                      : BoxDecoration(
                          color: primaryColor,
                          shape: BoxShape.circle,
                        ),
                  outsideDaysVisible: isWebStyle,
                  weekendTextStyle: TextStyle(color: Colors.grey[600]),
                  defaultTextStyle: const TextStyle(color: Colors.black87),
                  selectedTextStyle: const TextStyle(color: Colors.white),
                  todayTextStyle: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
                  cellMargin: isWebStyle && _viewMode == ViewMode.month
                      ? const EdgeInsets.only(top: 4, left: 2, right: 2, bottom: 2)
                      : const EdgeInsets.only(top: 2, left: 2, right: 2, bottom: 2),
                ),
                headerStyle: const HeaderStyle(
                  formatButtonVisible: false,
                  titleCentered: true,
                ),
                daysOfWeekStyle: const DaysOfWeekStyle(
                  weekdayStyle: TextStyle(color: Colors.black87, fontWeight: FontWeight.w500),
                  weekendStyle: TextStyle(color: Colors.black87, fontWeight: FontWeight.w500),
                ),
              ),
                    ),
                )
                : TableCalendar<Evento>(
              firstDay: DateTime.utc(2020, 1, 1),
              lastDay: DateTime.utc(2030, 12, 31),
              focusedDay: _focusedDay,
              calendarFormat: _calendarFormat,
              locale: 'pt_BR',
              selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
              onDaySelected: (selectedDay, focusedDay) {
                setState(() {
                  _selectedDay = selectedDay;
                  _focusedDay = focusedDay;
                });
                widget.onDayTapForNewEvent?.call(selectedDay);
              },
              onFormatChanged: (format) => setState(() => _calendarFormat = format),
              onPageChanged: (focusedDay) => setState(() => _focusedDay = focusedDay),
              eventLoader: _getEventosForDay,
              calendarStyle: CalendarStyle(
                selectedDecoration: BoxDecoration(color: primaryColor, shape: BoxShape.circle),
                todayDecoration: BoxDecoration(
                  color: primaryLight,
                  shape: BoxShape.circle,
                  border: Border.all(color: primaryColor, width: 2),
                ),
                markerDecoration: BoxDecoration(color: primaryColor, shape: BoxShape.circle),
                outsideDaysVisible: isWebStyle,
                weekendTextStyle: TextStyle(color: Colors.grey[600]),
                defaultTextStyle: const TextStyle(color: Colors.black87),
                selectedTextStyle: const TextStyle(color: Colors.white),
                todayTextStyle: TextStyle(color: primaryColor, fontWeight: FontWeight.bold),
              ),
              headerStyle: const HeaderStyle(formatButtonVisible: false, titleCentered: true),
              daysOfWeekStyle: const DaysOfWeekStyle(
                weekdayStyle: TextStyle(color: Colors.black87, fontWeight: FontWeight.w500),
                weekendStyle: TextStyle(color: Colors.black87, fontWeight: FontWeight.w500),
              ),
            )),
          if (!(isWebStyle && _viewMode == ViewMode.month))
        Expanded(
          child: Container(
            color: theme.colorScheme.surface,
            child: _viewMode == ViewMode.agenda
                ? _buildAgendaView()
                : _buildEventList(),
          ),
        ),
        ],
      ),
    );
  }
}
