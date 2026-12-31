import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:intl/intl.dart';
import '../models/api_models.dart';
import '../services/movimentacao_service.dart';
import '../services/cliente_service.dart';
import '../services/api_service.dart';
import 'add_evento_sheet.dart';
import '../screens/admin/event_payments_screen.dart';

/// Exibe detalhes do evento em sheet (mobile) ou dialog (web) com abas Pagamentos e Descrição.
Future<T?> showEventoDetailSheet<T>(BuildContext context, EventApi evento) async {
  final isWide = _isWideScreen(context);

  if (isWide) {
    return showDialog<T>(
      context: context,
      barrierDismissible: true,
      builder: (context) => _EventoDetailDialog(evento: evento),
    );
  } else {
    return showModalBottomSheet<T>(
      context: context,
      isScrollControlled: true,
      isDismissible: true,
      enableDrag: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _EventoDetailSheet(evento: evento),
    );
  }
}

bool _isWideScreen(BuildContext context) {
  if (kIsWeb) {
    return MediaQuery.sizeOf(context).width >= 720;
  }
  return MediaQuery.sizeOf(context).width >= 600;
}

class _EventoDetailDialog extends StatelessWidget {
  final EventApi evento;

  const _EventoDetailDialog({required this.evento});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    return Center(
      child: Material(
        color: Colors.transparent,
        child: Container(
          constraints: BoxConstraints(
            maxWidth: 640,
            maxHeight: MediaQuery.sizeOf(context).height * 0.9,
          ),
          decoration: BoxDecoration(
            color: isDark ? theme.scaffoldBackgroundColor : Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.2),
                blurRadius: 24,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          clipBehavior: Clip.antiAlias,
          child: EventoDetailContent(evento: evento),
        ),
      ),
    );
  }
}

class _EventoDetailSheet extends StatelessWidget {
  final EventApi evento;

  const _EventoDetailSheet({required this.evento});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.sizeOf(context).height * 0.92,
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
      ),
      clipBehavior: Clip.antiAlias,
      child: EventoDetailContent(evento: evento),
    );
  }
}

class EventoDetailContent extends StatefulWidget {
  final EventApi evento;

  const EventoDetailContent({super.key, required this.evento});

  @override
  State<EventoDetailContent> createState() => _EventoDetailContentState();
}

class _EventoDetailContentState extends State<EventoDetailContent>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  String? _clienteNome;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadClienteNome();
  }

  Future<void> _loadClienteNome() async {
    if (widget.evento.id_client <= 0) return;
    try {
      final clienteService = ClienteService();
      await clienteService.initialize();
      final cliente = await clienteService.getClienteById(widget.evento.id_client);
      if (mounted) {
        setState(() {
          _clienteNome = cliente?.nomeCompleto;
        });
      }
    } catch (_) {}
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  void _close([dynamic result]) {
    if (Navigator.canPop(context)) {
      Navigator.pop(context, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isWide = _isWideScreen(context);
    final nf = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final valorFormatado = nf.format(widget.evento.total);
    final titulo = _clienteNome != null && _clienteNome!.isNotEmpty
        ? '$_clienteNome · $valorFormatado'
        : 'Evento';

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        title: Text(
          titulo,
          style: TextStyle(
            color: theme.colorScheme.onPrimary,
            fontSize: isWide ? 20 : 18,
            fontWeight: FontWeight.w600,
          ),
          overflow: TextOverflow.ellipsis,
        ),
        backgroundColor: theme.colorScheme.primary,
        foregroundColor: theme.colorScheme.onPrimary,
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => _close(),
          tooltip: 'Fechar',
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: _editarEvento,
            tooltip: 'Editar evento',
          ),
          PopupMenuButton<String>(
            icon: Icon(Icons.more_vert, color: theme.colorScheme.onPrimary),
            onSelected: (value) async {
              if (value == 'edit') {
                _editarEvento();
              } else if (value == 'delete') {
                await _deletarEvento();
              }
            },
            itemBuilder: (context) => [
              PopupMenuItem(
                value: 'edit',
                child: Row(
                  children: [
                    Icon(Icons.edit, color: Theme.of(context).colorScheme.primary),
                    const SizedBox(width: 8),
                    const Text('Editar'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete',
                child: Row(
                  children: [
                    Icon(Icons.delete, color: Colors.red),
                    SizedBox(width: 8),
                    Text('Excluir evento'),
                  ],
                ),
              ),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: theme.colorScheme.onPrimary,
          labelColor: theme.colorScheme.onPrimary,
          unselectedLabelColor: theme.colorScheme.onPrimary.withOpacity(0.7),
          tabs: const [
            Tab(icon: Icon(Icons.payments_outlined), text: 'Pagamentos'),
            Tab(icon: Icon(Icons.description_outlined), text: 'Descrição'),
            Tab(icon: Icon(Icons.receipt_long_outlined), text: 'Custos'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _PaymentsTab(evento: widget.evento, onClose: _close),
          _DescricaoTab(evento: widget.evento, onEdit: _editarEvento),
          _CostsTab(evento: widget.evento),
        ],
      ),
    );
  }

  bool _isWideScreen(BuildContext context) {
    if (kIsWeb) return MediaQuery.sizeOf(context).width >= 720;
    return MediaQuery.sizeOf(context).width >= 600;
  }

  Future<void> _editarEvento() async {
    AddEventoSheet.showForEdit(
      context,
      evento: widget.evento,
      onEventoUpdated: () => setState(() {}),
      onRefresh: () => setState(() {}),
    );
  }

  Future<void> _deletarEvento() async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar exclusão'),
        content: const Text(
          'Deseja realmente excluir este evento? Esta ação não pode ser desfeita.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );

    if (confirmar == true && mounted) {
      try {
        final apiService = ApiService();
        await apiService.initialize();
        final sucesso = await apiService.deleteEvent(widget.evento.id);
        if (sucesso && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: const Text('Evento excluído com sucesso.'),
              backgroundColor: Theme.of(context).colorScheme.primary,
            ),
          );
          _close(true);
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erro ao excluir: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      }
    }
  }
}

/// Aba de pagamentos: mesma informação da tela de pagamentos do evento.
class _PaymentsTab extends StatefulWidget {
  final EventApi evento;
  final void Function([dynamic]) onClose;

  const _PaymentsTab({required this.evento, required this.onClose});

  @override
  State<_PaymentsTab> createState() => _PaymentsTabState();
}

class _PaymentsTabState extends State<_PaymentsTab> {
  final MovimentacaoService _movimentacaoService = MovimentacaoService();
  final ClienteService _clienteService = ClienteService();
  List<MovimentacaoApi> _movimentacoes = [];
  bool _isLoading = true;
  String? _clienteNome;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);
    try {
      await _movimentacaoService.initialize();
      await _clienteService.initialize();
      final apiService = ApiService();
      await apiService.initialize();
      final payments = await apiService.getPaymentEventsByEvent(widget.evento.id);
      final movimentacoes = payments.map((p) => MovimentacaoApi(
            id: p.id,
            nome: p.description ?? p.payment_method ?? p.firstName ?? 'Pagamento',
            id_item: widget.evento.id,
            valor: p.value ?? 0.0,
            data_hora_criacao: p.date_payment ??
                p.date_vigency ??
                p.datetime_created ??
                p.last_payment,
            deletado: p.status == 0,
          )).toList();
      final cliente = await _clienteService.getClienteById(widget.evento.id_client);
      if (mounted) {
        setState(() {
          _movimentacoes = movimentacoes;
          _clienteNome = cliente?.nomeCompleto ?? 'Cliente';
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  /// Sinal (entrada) do evento conta como primeiro pagamento.
  double get _sinalEvento => widget.evento.signalOne > 0 ? widget.evento.signalOne : 0.0;
  double get _totalPago =>
      _sinalEvento + _movimentacoes.where((m) => !m.deletado).fold(0.0, (sum, m) => sum + m.valor);
  double get _valorEvento => widget.evento.total;
  double get _progresso =>
      _valorEvento == 0 ? 0.0 : (_totalPago / _valorEvento).clamp(0.0, 1.0);
  bool get _temSinal => _sinalEvento > 0;
  bool get _temOutrosPagamentos =>
      _movimentacoes.any((m) => !m.deletado);
  bool get _listaVazia => !_temSinal && !_temOutrosPagamentos;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nf = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                theme.colorScheme.primary,
                theme.colorScheme.primary.withOpacity(0.85),
              ],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                _clienteNome ?? 'Cliente',
                style: TextStyle(
                  color: theme.colorScheme.onPrimary,
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Valor total: ${nf.format(_valorEvento)}',
                style: TextStyle(
                  color: theme.colorScheme.onPrimary.withOpacity(0.9),
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Total pago: ${nf.format(_totalPago)}',
                    style: TextStyle(
                      color: theme.colorScheme.onPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Text(
                    '${(_progresso * 100).toStringAsFixed(1)}%',
                    style: TextStyle(
                      color: theme.colorScheme.onPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: LinearProgressIndicator(
                  value: _progresso,
                  minHeight: 8,
                  backgroundColor: theme.colorScheme.onPrimary.withOpacity(0.3),
                  valueColor: AlwaysStoppedAnimation(theme.colorScheme.onPrimary),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: _listaVazia
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.payment, size: 56, color: Colors.grey[400]),
                      const SizedBox(height: 12),
                      Text(
                        'Nenhum pagamento registrado',
                        style: TextStyle(fontSize: 16, color: Colors.grey[600]),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Toque no botão + para adicionar',
                        style: TextStyle(fontSize: 14, color: Colors.grey[500]),
                      ),
                    ],
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    // Sinal (entrada) do evento sempre como primeiro pagamento
                    if (_temSinal)
                      Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
              backgroundColor: theme.colorScheme.primary,
              child: Icon(Icons.payments, color: theme.colorScheme.onPrimary),
                          ),
                          title: Text(
                            'Sinal (entrada)${widget.evento.signal_payment != null && widget.evento.signal_payment!.isNotEmpty ? ' · ${widget.evento.signal_payment}' : ''}',
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: const Text(
                            'Pagamento do evento',
                            style: TextStyle(
                              color: Colors.grey,
                              fontSize: 13,
                            ),
                          ),
                          trailing: Text(
                            nf.format(_sinalEvento),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ..._movimentacoes.where((m) => !m.deletado).map((m) {
                      DateTime? data;
                      if (m.data_hora_criacao != null) {
                        try {
                          data = DateTime.parse(m.data_hora_criacao!);
                        } catch (_) {}
                      }
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          leading: CircleAvatar(
              backgroundColor: theme.colorScheme.primary,
              child: Icon(Icons.payments, color: theme.colorScheme.onPrimary),
                          ),
                          title: Text(
                            m.nome,
                            style: const TextStyle(
                              fontWeight: FontWeight.w500,
                              fontSize: 15,
                            ),
                          ),
                          subtitle: data != null
                              ? Text(
                                  DateFormat('dd/MM/yyyy HH:mm', 'pt_BR')
                                      .format(data),
                                  style: TextStyle(
                                    color: Colors.grey[600],
                                    fontSize: 13,
                                  ),
                                )
                              : null,
                          trailing: Text(
                            nf.format(m.valor),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      );
                    }),
                  ],
                ),
        ),
        SafeArea(
          child: Padding(
            padding: EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () => _openAddPayment(),
                icon: const Icon(Icons.add),
                label: const Text('Adicionar pagamento'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _openAddPayment() async {
    await EventPaymentsScreen.openAddPaymentDialog(context, widget.evento);
    _loadData();
  }
}

/// Aba Descrição: dados do evento + botão Editar.
class _DescricaoTab extends StatelessWidget {
  final EventApi evento;
  final VoidCallback onEdit;

  const _DescricaoTab({required this.evento, required this.onEdit});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nf = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
    final dateFormat = DateFormat('dd/MM/yyyy', 'pt_BR');
    final timeFormat = DateFormat('HH:mm', 'pt_BR');

    String? formatDateTime(String? iso) {
      if (iso == null || iso.isEmpty) return null;
      try {
        final d = DateTime.parse(iso);
        return '${dateFormat.format(d)} às ${timeFormat.format(d)}';
      } catch (_) {
        return iso;
      }
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _SectionCard(
            title: 'Data e horário',
            icon: Icons.calendar_today_rounded,
            children: [
              _InfoRow('Início', formatDateTime(evento.hour_event) ?? '-'),
              _InfoRow('Fim', formatDateTime(evento.hour_end) ?? '-'),
              if (evento.week_day != null && evento.week_day!.isNotEmpty)
                _InfoRow('Dia da semana', evento.week_day!),
            ],
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: 'Valores',
            icon: Icons.attach_money_rounded,
            children: [
              _InfoRow('Valor total', nf.format(evento.total)),
              if (evento.signalOne > 0)
                _InfoRow('Sinal', nf.format(evento.signalOne)),
              if (evento.signal_payment != null && evento.signal_payment!.isNotEmpty)
                _InfoRow('Forma de pagamento', evento.signal_payment!),
            ],
          ),
          const SizedBox(height: 12),
          _SectionCard(
            title: 'Aniversariante',
            icon: Icons.cake_rounded,
            children: [
              if (evento.birthday_person_one != null &&
                  evento.birthday_person_one!.isNotEmpty)
                _InfoRow('Nome', evento.birthday_person_one!),
              if (evento.age_birthday_person_one > 0)
                _InfoRow('Idade', '${evento.age_birthday_person_one} anos'),
              if (evento.birthday_person_two != null &&
                  evento.birthday_person_two!.isNotEmpty)
                _InfoRow('Segundo aniversariante', evento.birthday_person_two!),
            ],
          ),
          if ((evento.theme != null && evento.theme!.isNotEmpty) ||
              (evento.theme_description != null &&
                  evento.theme_description!.isNotEmpty)) ...[
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Tema e decoração',
              icon: Icons.palette_rounded,
              children: [
                if (evento.theme != null && evento.theme!.isNotEmpty)
                  _InfoRow('Tema', evento.theme!),
                if (evento.theme_description != null &&
                    evento.theme_description!.isNotEmpty)
                  _InfoRow('Descrição', evento.theme_description!),
                if (evento.color_balloons != null &&
                    evento.color_balloons!.isNotEmpty)
                  _InfoRow('Cores dos balões', evento.color_balloons!),
              ],
            ),
          ],
          if ((evento.cake != null && evento.cake!.isNotEmpty) ||
              (evento.filling != null && evento.filling!.isNotEmpty) ||
              (evento.music != null && evento.music!.isNotEmpty)) ...[
            const SizedBox(height: 12),
            _SectionCard(
              title: 'Detalhes do evento',
              icon: Icons.celebration_rounded,
              children: [
                if (evento.cake != null && evento.cake!.isNotEmpty)
                  _InfoRow('Bolo', evento.cake!),
                if (evento.filling != null && evento.filling!.isNotEmpty)
                  _InfoRow('Recheio', evento.filling!),
                if (evento.music != null && evento.music!.isNotEmpty)
                  _InfoRow('Música', evento.music!),
                if (evento.package != null && evento.package!.isNotEmpty)
                  _InfoRow('Pacote', evento.package!),
                if (evento.father_name != null && evento.father_name!.isNotEmpty)
                  _InfoRow('Nome do pai', evento.father_name!),
                if (evento.mother_name != null && evento.mother_name!.isNotEmpty)
                  _InfoRow('Nome da mãe', evento.mother_name!),
              ],
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onEdit,
              icon: const Icon(Icons.edit_rounded),
              label: const Text('Editar evento'),
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
                foregroundColor: theme.colorScheme.onPrimary,
                padding: const EdgeInsets.symmetric(vertical: 14),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

/// Aba Custos: adicionar e listar custos do evento (transações tipo saída).
class _CostsTab extends StatefulWidget {
  final EventApi evento;

  const _CostsTab({required this.evento});

  @override
  State<_CostsTab> createState() => _CostsTabState();
}

class _CostsTabState extends State<_CostsTab> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _valueController = TextEditingController();
  final _descriptionController = TextEditingController();
  List<TransactionApi> _costs = [];
  bool _isLoading = true;
  bool _isSaving = false;
  final ApiService _apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _loadCosts();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _valueController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _loadCosts() async {
    setState(() => _isLoading = true);
    try {
      await _apiService.initialize();
      final list = await _apiService.getTransactions();
      if (mounted) {
        setState(() {
          _costs = list.where((t) => t.id_input_type == widget.evento.id).toList();
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _costs = [];
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _addCost() async {
    if (!_formKey.currentState!.validate()) return;
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final valueStr = _valueController.text.replaceAll(',', '.');
    final value = double.tryParse(valueStr) ?? 0.0;
    if (value <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Informe um valor maior que zero.'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    setState(() => _isSaving = true);
    try {
      final transaction = TransactionApi(
        id_input_type: widget.evento.id,
        id_sub_ibput_type: 0,
        id_output_type: 1,
        id_sub_output_type: 1,
        title: title.isEmpty ? null : title,
        description: description.isEmpty ? null : description,
        value: value,
        status: 1,
        provider_id: 0,
      );
      await _apiService.initialize();
      await _apiService.createTransaction(transaction);
      if (mounted) {
        _titleController.clear();
        _valueController.clear();
        _descriptionController.clear();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('Custo adicionado com sucesso.'),
            backgroundColor: Theme.of(context).colorScheme.primary,
          ),
        );
        _loadCosts();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao adicionar custo: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final nf = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              elevation: 0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
                side: BorderSide(color: Colors.grey.shade300),
              ),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.receipt_long, size: 22, color: theme.colorScheme.primary),
                        const SizedBox(width: 10),
                        Text(
                          'Adicionar custo',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _titleController,
                      decoration: InputDecoration(
                        labelText: 'Título *',
                        hintText: 'Ex: Buffet, Decoração',
                        border: const OutlineInputBorder(),
                        prefixIcon: Icon(Icons.title, color: theme.colorScheme.primary),
                      ),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Informe o título';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _valueController,
                      decoration: InputDecoration(
                        labelText: 'Valor (R\$) *',
                        hintText: '0,00',
                        border: const OutlineInputBorder(),
                        prefixIcon: Icon(Icons.attach_money, color: theme.colorScheme.primary),
                      ),
                      keyboardType: TextInputType.numberWithOptions(decimal: true),
                      validator: (v) {
                        if (v == null || v.trim().isEmpty) {
                          return 'Informe o valor';
                        }
                        final n = double.tryParse(v.replaceAll(',', '.'));
                        if (n == null || n <= 0) return 'Valor inválido';
                        return null;
                      },
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _descriptionController,
                      decoration: InputDecoration(
                        labelText: 'Descrição',
                        hintText: 'Detalhes do custo',
                        border: const OutlineInputBorder(),
                        prefixIcon: Icon(Icons.description_outlined, color: theme.colorScheme.primary),
                      ),
                      maxLines: 2,
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        onPressed: _isSaving ? null : _addCost,
                        icon: _isSaving
                            ? SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: theme.colorScheme.onPrimary,
                                ),
                              )
                            : const Icon(Icons.add),
                        label: Text(_isSaving ? 'Salvando...' : 'Adicionar custo'),
                        style: FilledButton.styleFrom(
                          backgroundColor: theme.colorScheme.primary,
                          foregroundColor: theme.colorScheme.onPrimary,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(20),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Icon(Icons.list, size: 22, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Text(
                  'Custos do evento',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (_isLoading)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: CircularProgressIndicator(),
                ),
              )
            else if (_costs.isEmpty)
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Nenhum custo registrado. Use o formulário acima para adicionar.',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 14,
                    ),
                  ),
                ),
              )
            else
              ..._costs.map((t) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                  side: BorderSide(color: Colors.grey.shade300),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  leading: CircleAvatar(
                    backgroundColor: theme.colorScheme.primary.withOpacity(0.2),
                    child: Icon(Icons.receipt_long, color: theme.colorScheme.primary),
                  ),
                  title: Text(
                    t.title ?? t.description ?? 'Custo',
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  subtitle: t.description != null && t.description!.isNotEmpty && t.title != null
                      ? Text(t.description!, style: TextStyle(fontSize: 12, color: Colors.grey[600]))
                      : null,
                  trailing: Text(
                    nf.format(t.value),
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ),
              )),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final List<Widget> children;

  const _SectionCard({
    required this.title,
    required this.icon,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 22, color: theme.colorScheme.primary),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  final String label;
  final String value;

  const _InfoRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
