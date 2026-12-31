import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:intl/intl.dart';
import '../../models/evento.dart';
import '../../models/api_models.dart';
import '../../services/cliente_service.dart';
import '../../services/evento_service.dart';
import '../../services/api_service.dart';
import '../../widgets/evento_detail_sheet.dart';
import '../../constants/app_colors.dart';

enum DashboardFilter { todos, esteMes, estaSemana }

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final EventoService _eventoService = EventoService();
  final ClienteService _clienteService = ClienteService();
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  List<TransactionApi> _transactions = [];
  List<EventApi> _eventsApi = [];
  DashboardFilter _filter = DashboardFilter.esteMes;

  @override
  void initState() {
    super.initState();
    _initializeData();
  }

  Future<void> _initializeData() async {
    try {
      await _apiService.initialize();
      await _eventoService.initialize();
      await _clienteService.initialize();

      final transactions = await _apiService.getTransactions();
      final eventsApi = await _eventoService.getEventsApi();

      setState(() {
        _transactions = transactions;
        _eventsApi = eventsApi;
        _isLoading = false;
      });
    } catch (e) {
      print('Erro ao inicializar dashboard: $e');
      setState(() {
        _isLoading = false;
      });
    }
  }

  bool get _isWideScreen {
    if (kIsWeb) {
      return MediaQuery.sizeOf(context).width >= 720;
    }
    return MediaQuery.sizeOf(context).width >= 600;
  }

  /// Início da semana (segunda-feira 00:00:00)
  static DateTime _startOfWeek(DateTime date) {
    final weekday = date.weekday;
    final daysFromMonday = weekday - 1;
    return DateTime(date.year, date.month, date.day - daysFromMonday);
  }

  /// Fim da semana (domingo 23:59:59.999)
  static DateTime _endOfWeek(DateTime date) {
    final start = _startOfWeek(date);
    return start.add(const Duration(days: 7)).subtract(const Duration(milliseconds: 1));
  }

  List<Evento> get _filteredEventos {
    final now = DateTime.now();
    return _eventoService.eventos.where((e) {
      if (e.data_hora_inicio == null) return false;
      try {
        final d = DateTime.parse(e.data_hora_inicio!);
        switch (_filter) {
          case DashboardFilter.todos:
            return true;
          case DashboardFilter.esteMes:
            return d.year == now.year && d.month == now.month;
          case DashboardFilter.estaSemana:
            final start = _startOfWeek(now);
            final end = _endOfWeek(now);
            return !d.isBefore(start) && !d.isAfter(end);
        }
      } catch (_) {
        return false;
      }
    }).toList();
  }

  List<TransactionApi> get _filteredTransactions {
    final now = DateTime.now();
    return _transactions.where((t) {
      final dateStr = t.datetime_created ?? t.datetime_status;
      if (dateStr == null || dateStr.isEmpty) return true;
      try {
        final d = DateTime.parse(dateStr);
        switch (_filter) {
          case DashboardFilter.todos:
            return true;
          case DashboardFilter.esteMes:
            return d.year == now.year && d.month == now.month;
          case DashboardFilter.estaSemana:
            final start = _startOfWeek(now);
            final end = _endOfWeek(now);
            return !d.isBefore(start) && !d.isAfter(end);
        }
      } catch (_) {
        return false;
      }
    }).toList();
  }

  /// Eventos no formato API (para acessar signalOne) filtrados pelo período.
  List<EventApi> get _filteredEventosApi {
    final now = DateTime.now();
    return _eventsApi.where((e) {
      final dateStr = e.date_event ?? e.hour_event ?? e.datetime_create;
      if (dateStr == null || dateStr.isEmpty) return true;
      try {
        final d = DateTime.parse(dateStr);
        switch (_filter) {
          case DashboardFilter.todos:
            return true;
          case DashboardFilter.esteMes:
            return d.year == now.year && d.month == now.month;
          case DashboardFilter.estaSemana:
            final start = _startOfWeek(now);
            final end = _endOfWeek(now);
            return !d.isBefore(start) && !d.isAfter(end);
        }
      } catch (_) {
        return false;
      }
    }).toList();
  }

  /// Total recebido = transações de entrada + sinais (entradas) dos eventos do período.
  double get _totalRecebido {
    final deTransacoes = _filteredTransactions
        .where((t) => t.id_sub_ibput_type == 1)
        .fold(0.0, (sum, t) => sum + t.value);
    final sinaisEventos =
        _filteredEventosApi.fold(0.0, (sum, e) => sum + (e.signalOne > 0 ? e.signalOne : 0.0));
    return deTransacoes + sinaisEventos;
  }

  double get _totalValorEventos {
    return _filteredEventos.fold(0.0, (sum, e) => sum + e.valor);
  }

  double get _totalPendente => _totalValorEventos - _totalRecebido;

  /// Custo total = transações de saída (custos dos eventos) no período.
  double get _totalCusto =>
      _filteredTransactions
          .where((t) => t.id_output_type == 1)
          .fold(0.0, (sum, t) => sum + t.value);

  /// Lucro temporário = valor total dos eventos - custo total.
  double get _lucroTemporario => _totalValorEventos - _totalCusto;

  /// Próximos eventos (pendentes) do período filtrado, ordenados por data (mais próximos primeiro).
  List<EventApi> get _proximosEventosApi {
    final pendentes = _filteredEventosApi.where((e) => e.status != 1).toList();
    pendentes.sort((a, b) {
      final da = _parseEventApiDate(a);
      final db = _parseEventApiDate(b);
      return da.compareTo(db);
    });
    return pendentes;
  }

  static DateTime _parseEventApiDate(EventApi e) {
    final s = e.hour_event ?? e.date_event ?? e.datetime_create ?? '';
    if (s.isEmpty) return DateTime(1970);
    try {
      return DateTime.parse(s);
    } catch (_) {
      return DateTime(1970);
    }
  }

  String _formatCurrency(double value) {
    return NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$').format(value);
  }

  String get _filterLabel {
    switch (_filter) {
      case DashboardFilter.todos:
        return 'Todos';
      case DashboardFilter.esteMes:
        return 'Este mês';
      case DashboardFilter.estaSemana:
        return 'Esta semana';
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final isWide = _isWideScreen;

    if (_isLoading) {
      return Scaffold(
        body: SizedBox.expand(
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Carregando visão geral...',
                  style: TextStyle(color: (theme.textTheme.bodySmall?.color ?? Colors.grey[600])),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final totalValue = _totalValorEventos;
    final pendingValue = _totalPendente;
    final totalEventos = _filteredEventos.length;

    return Scaffold(
      body: SafeArea(
        child: SizedBox.expand(
          child: RefreshIndicator(
            onRefresh: _initializeData,
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: EdgeInsets.fromLTRB(
                isWide ? 24 : 16,
                16,
                isWide ? 24 : 16,
                24,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header com título e filtro
                  _buildHeader(theme, isDark, isWide),
                  SizedBox(height: isWide ? 28 : 20),

                  // Chips de filtro
                  _buildFilterChips(theme, isWide),
                  const SizedBox(height: 24),

                  // Cards de resumo (horizontal no web, grid no mobile)
                  _buildSummaryCards(
                    theme,
                    isDark,
                    isWide,
                    totalValue,
                    pendingValue,
                    totalEventos,
                  ),
                  const SizedBox(height: 24),

                  // Custo e Lucro
                  _buildCustoLucroCard(theme, isDark, isWide),
                  const SizedBox(height: 24),

                  // Próximos eventos
                  _buildProximosEventosCard(theme, isDark, isWide),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(ThemeData theme, bool isDark, bool isWide) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isWide ? 24 : 20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            theme.colorScheme.primary,
            theme.colorScheme.primary.withOpacity(0.85),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(isWide ? 20 : 16),
        boxShadow: [
          BoxShadow(
            color: theme.colorScheme.primary.withOpacity(0.3),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Visão Geral',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: theme.colorScheme.onPrimary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Resumo dos eventos e pagamentos',
                      style: TextStyle(
                        color: theme.colorScheme.onPrimary.withOpacity(0.9),
                        fontSize: 14,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () {
                  Navigator.of(context).popUntil((route) => route.isFirst);
                },
                icon: Icon(
                  Icons.calendar_today,
                  color: theme.colorScheme.onPrimary,
                  size: 28,
                ),
                tooltip: 'Voltar à Agenda',
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            _filter == DashboardFilter.esteMes
                ? DateFormat('MMMM yyyy', 'pt_BR').format(DateTime.now())
                : _filterLabel,
            style: TextStyle(
              color: theme.colorScheme.onPrimary.withOpacity(0.85),
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChips(ThemeData theme, bool isWide) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        FilterChip(
          label: const Text('Todos'),
          selected: _filter == DashboardFilter.todos,
          onSelected: (_) =>
              setState(() => _filter = DashboardFilter.todos),
          selectedColor: theme.colorScheme.primary.withOpacity(0.2),
          checkmarkColor: theme.colorScheme.primary,
        ),
        FilterChip(
          label: const Text('Este mês'),
          selected: _filter == DashboardFilter.esteMes,
          onSelected: (_) =>
              setState(() => _filter = DashboardFilter.esteMes),
          selectedColor: theme.colorScheme.primary.withOpacity(0.2),
          checkmarkColor: theme.colorScheme.primary,
        ),
        FilterChip(
          label: const Text('Esta semana'),
          selected: _filter == DashboardFilter.estaSemana,
          onSelected: (_) =>
              setState(() => _filter = DashboardFilter.estaSemana),
          selectedColor: theme.colorScheme.primary.withOpacity(0.2),
          checkmarkColor: theme.colorScheme.primary,
        ),
      ],
    );
  }

  Widget _buildSummaryCards(
    ThemeData theme,
    bool isDark,
    bool isWide,
    double totalValue,
    double pendingValue,
    int totalEventos,
  ) {
    final cards = [
      _SummaryCardData(
        'Total',
        _formatCurrency(totalValue),
        Icons.attach_money_rounded,
        theme.colorScheme.primary,
      ),
      _SummaryCardData(
        'Recebido',
        _formatCurrency(_totalRecebido),
        Icons.payments_rounded,
        AppColors.success,
      ),
      _SummaryCardData(
        'A receber',
        _formatCurrency(pendingValue),
        Icons.pending_actions_rounded,
        AppColors.warning,
      ),
      _SummaryCardData(
        'Eventos',
        '$totalEventos',
        Icons.event_rounded,
        theme.colorScheme.primary,
      ),
    ];

    if (isWide) {
      return IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (int i = 0; i < cards.length; i++) ...[
              if (i > 0) const SizedBox(width: 16),
              Expanded(
                child: _buildSummaryCard(
                  theme,
                  isDark,
                  title: cards[i].title,
                  value: cards[i].value,
                  icon: cards[i].icon,
                  color: cards[i].color,
                  compact: false,
                ),
              ),
            ],
          ],
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                theme,
                isDark,
                title: cards[0].title,
                value: cards[0].value,
                icon: cards[0].icon,
                color: cards[0].color,
                compact: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                theme,
                isDark,
                title: cards[1].title,
                value: cards[1].value,
                icon: cards[1].icon,
                color: cards[1].color,
                compact: true,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _buildSummaryCard(
                theme,
                isDark,
                title: cards[2].title,
                value: cards[2].value,
                icon: cards[2].icon,
                color: cards[2].color,
                compact: true,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _buildSummaryCard(
                theme,
                isDark,
                title: cards[3].title,
                value: cards[3].value,
                icon: cards[3].icon,
                color: cards[3].color,
                compact: true,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSummaryCard(
    ThemeData theme,
    bool isDark, {
    required String title,
    required String value,
    required IconData icon,
    required Color color,
    required bool compact,
  }) {
    final cardColor = isDark
        ? theme.cardColor
        : Colors.white;
    return Container(
      padding: EdgeInsets.all(compact ? 16 : 20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? null : Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: color, size: compact ? 24 : 28),
          ),
          SizedBox(height: compact ? 12 : 16),
          Text(
            value,
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
              fontSize: compact ? 18 : 22,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: (theme.textTheme.bodySmall?.color ?? Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCustoLucroCard(
    ThemeData theme,
    bool isDark,
    bool isWide,
  ) {
    final cardColor = isDark ? theme.cardColor : Colors.white;
    final nf = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isWide ? 24 : 20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? null : Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.receipt_long_rounded,
                  color: theme.colorScheme.primary, size: 24),
              const SizedBox(width: 10),
              Text(
                'Custo e Lucro',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Custo total',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: (theme.textTheme.bodySmall?.color ?? Colors.grey[600]),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      nf.format(_totalCusto),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: AppColors.warning,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Lucro temporário',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: (theme.textTheme.bodySmall?.color ?? Colors.grey[600]),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      nf.format(_lucroTemporario),
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: _lucroTemporario >= 0 ? AppColors.success : Colors.red,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'Lucro = Valor total dos eventos − Custo total',
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 12,
              color: (theme.textTheme.bodySmall?.color ?? Colors.grey[600]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProximosEventosCard(
    ThemeData theme,
    bool isDark,
    bool isWide,
  ) {
    final cardColor = isDark ? theme.cardColor : Colors.white;
    final pendentes = _proximosEventosApi.take(5).toList();

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isWide ? 24 : 20),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(16),
        border: isDark ? null : Border.all(color: Colors.grey.shade200),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(isDark ? 0.2 : 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.event_available_rounded,
                  color: theme.colorScheme.primary, size: 24),
              const SizedBox(width: 10),
              Text(
                'Próximos Eventos',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (pendentes.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 20),
              child: Center(
                child: Text(
                  _filter == DashboardFilter.todos
                      ? 'Nenhum evento pendente'
                      : 'Nenhum evento pendente no período',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: (theme.textTheme.bodySmall?.color ?? Colors.grey[600]),
                  ),
                ),
              ),
            )
          else
            ...pendentes.map((evento) => _buildNextEventoItem(evento)),
        ],
      ),
    );
  }

  Widget _buildNextEventoItem(EventApi evento) {
    return FutureBuilder<List<UserApi>>(
      future: _clienteService.getClientesApi(),
      builder: (context, snapshot) {
        final clientes = snapshot.data ?? [];
        UserApi? cliente;
        try {
          cliente = clientes.firstWhere((c) => c.id == evento.id_client);
        } catch (e) {
          cliente = null;
        }

        final dataEvento = _parseEventApiDate(evento);
        final theme = Theme.of(context);
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () {
              showEventoDetailSheet(context, evento);
            },
            borderRadius: BorderRadius.circular(12),
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.cardColor.withOpacity(0.8),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Colors.grey.shade300,
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 24,
                    backgroundColor: theme.colorScheme.primary.withOpacity(0.2),
                    child: Icon(
                      Icons.person_rounded,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          cliente?.nomeCompleto ?? 'Cliente',
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Row(
                          children: [
                            Icon(Icons.schedule_rounded,
                                size: 14, color: (theme.textTheme.bodySmall?.color ?? Colors.grey[600])),
                            const SizedBox(width: 4),
                            Text(
                              dataEvento.year > 1970
                                  ? DateFormat('dd/MM/yyyy HH:mm', 'pt_BR')
                                      .format(dataEvento)
                                  : 'Sem data',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: (theme.textTheme.bodySmall?.color ?? Colors.grey[600]),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _formatCurrency(evento.total),
                        style: theme.textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      Icon(
                        Icons.arrow_forward_ios_rounded,
                        size: 14,
                        color: (theme.textTheme.bodySmall?.color ?? Colors.grey[600]),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

class _SummaryCardData {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  _SummaryCardData(this.title, this.value, this.icon, this.color);
}
