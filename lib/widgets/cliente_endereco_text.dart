import 'package:flutter/material.dart';
import '../models/api_models.dart';
import '../services/cliente_service.dart';

/// Mostra o endereço do cliente, buscado no cadastro completo só quando aparece na tela.
class ClienteEnderecoText extends StatefulWidget {
  final int clienteId;
  final String fallback;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;

  const ClienteEnderecoText({
    super.key,
    required this.clienteId,
    this.fallback = '',
    this.style,
    this.maxLines,
    this.overflow,
  });

  @override
  State<ClienteEnderecoText> createState() => _ClienteEnderecoTextState();
}

class _ClienteEnderecoTextState extends State<ClienteEnderecoText> {
  final ClienteService _service = ClienteService();
  late Future<UserApi?> _detalhe;

  @override
  void initState() {
    super.initState();
    _detalhe = _service.getClienteDetalhe(widget.clienteId);
  }

  @override
  void didUpdateWidget(ClienteEnderecoText oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.clienteId != widget.clienteId) {
      _detalhe = _service.getClienteDetalhe(widget.clienteId);
    }
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<UserApi?>(
      key: ValueKey(widget.clienteId),
      future: _detalhe,
      initialData: _service.detalheEmCache(widget.clienteId),
      builder: (context, snapshot) {
        final carregando = snapshot.data == null &&
            snapshot.connectionState != ConnectionState.done;
        final endereco = snapshot.data?.address?.trim() ?? '';
        final texto = carregando
            ? ''
            : (endereco.isNotEmpty ? endereco : widget.fallback);
        if (texto.isEmpty && widget.fallback.isEmpty) {
          return const SizedBox.shrink();
        }
        return Text(
          texto,
          style: widget.style,
          maxLines: widget.maxLines,
          overflow: widget.overflow,
        );
      },
    );
  }
}
