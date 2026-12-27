import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../models/api_models.dart';
import '../services/cliente_service.dart';

/// Sheet para adicionar cliente (usado na sidebar "Novo cliente" e onde mais precisar).
class AddClienteSheet extends StatefulWidget {
  final void Function(UserApi? cliente)? onClienteSaved;

  const AddClienteSheet({super.key, this.onClienteSaved});

  @override
  State<AddClienteSheet> createState() => _AddClienteSheetState();

  static void show(
    BuildContext context, {
    void Function(UserApi? cliente)? onClienteSaved,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => AddClienteSheet(onClienteSaved: onClienteSaved),
    );
  }
}

class _AddClienteSheetState extends State<AddClienteSheet> {
  final _formKey = GlobalKey<FormState>();
  final _nomeController = TextEditingController();
  final _emailController = TextEditingController();
  final _enderecoController = TextEditingController();
  final _telefoneController = TextEditingController();
  final ClienteService _clienteService = ClienteService();
  bool _isSaving = false;
  bool _isReady = false;

  @override
  void initState() {
    super.initState();
    _prepareSheet();
  }

  /// Garante que o ClienteService/API esteja pronto antes de permitir salvar.
  Future<void> _prepareSheet() async {
    try {
      await _clienteService.initialize();
      if (mounted) setState(() => _isReady = true);
    } catch (e) {
      if (mounted) setState(() => _isReady = true);
    }
  }

  Future<void> _salvarCliente() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _isSaving = true);
    try {
      final nomeParts = _nomeController.text.trim().split(' ');
      final firstName = nomeParts.isNotEmpty ? nomeParts[0] : '';
      final lastName =
          nomeParts.length > 1 ? nomeParts.sublist(1).join(' ') : '';

      final userApi = UserApi(
        id: 0,
        usuarioLogin: _emailController.text.trim(),
        chaveDeAcesso: '',
        firstName: firstName,
        lastName: lastName.isNotEmpty ? lastName : null,
        email: _emailController.text.trim(),
        contact: _telefoneController.text.trim(),
        address: _enderecoController.text.trim(),
        userType: 2,
        status: 1,
        userStatus: 1,
      );

      final novoCliente = await _clienteService.createCliente(userApi);
      if (novoCliente != null && mounted) {
        _formKey.currentState!.reset();
        _nomeController.clear();
        _emailController.clear();
        _enderecoController.clear();
        _telefoneController.clear();
        Navigator.of(context).pop(novoCliente);
        widget.onClienteSaved?.call(novoCliente);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Cliente cadastrado com sucesso!'),
            backgroundColor: AppColors.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao cadastrar cliente: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _emailController.dispose();
    _enderecoController.dispose();
    _telefoneController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.85,
        minChildSize: 0.5,
        maxChildSize: 0.95,
        expand: false,
        builder: (context, scrollController) {
          if (!_isReady) {
            return Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(
                  'Carregando...',
                  style: TextStyle(color: Colors.grey[600]),
                ),
              ],
            );
          }
          return Form(
            key: _formKey,
            child: Column(
              children: [
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 12),
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey[300],
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Novo Cliente',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: SingleChildScrollView(
                    controller: scrollController,
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _buildTextField(
                          controller: _nomeController,
                          label: 'Nome completo',
                          icon: Icons.person,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Insira o nome';
                            if (v.length < 3) return 'Nome com pelo menos 3 caracteres';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _emailController,
                          label: 'E-mail',
                          icon: Icons.email,
                          keyboardType: TextInputType.emailAddress,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Insira o e-mail';
                            if (!v.contains('@') || !v.contains('.')) return 'E-mail válido';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _enderecoController,
                          label: 'Endereço',
                          icon: Icons.location_on,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Insira o endereço';
                            if (v.length < 10) return 'Endereço com pelo menos 10 caracteres';
                            return null;
                          },
                        ),
                        const SizedBox(height: 16),
                        _buildTextField(
                          controller: _telefoneController,
                          label: 'Telefone',
                          icon: Icons.phone,
                          keyboardType: TextInputType.phone,
                          validator: (v) {
                            if (v == null || v.isEmpty) return 'Insira o telefone';
                            if (v.length < 10) return 'Telefone com pelo menos 10 dígitos';
                            return null;
                          },
                        ),
                        const SizedBox(height: 32),
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _isSaving ? null : _salvarCliente,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: _isSaving
                                ? const SizedBox(
                                    width: 24,
                                    height: 24,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation(Colors.white),
                                    ),
                                  )
                                : const Text('Salvar cliente'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      keyboardType: keyboardType,
      validator: validator,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, color: AppColors.primary),
        border: const OutlineInputBorder(),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.primary, width: 2),
        ),
      ),
    );
  }
}
