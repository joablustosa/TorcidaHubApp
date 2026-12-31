import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import '../../services/auth_service.dart';
import '../../widgets/brand_logo.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _senhaController = TextEditingController();
  final _trocaFormKey = GlobalKey<FormState>();
  final _novaSenhaController = TextEditingController();
  final _confirmarSenhaController = TextEditingController();
  final _authService = AuthService();
  
  bool _isLoading = false;
  bool _obscurePassword = true;
  bool _rememberMe = false;

  // Troca obrigatória de senha
  String? _changeToken;
  String _changeMessage = '';
  String? _changeError;

  @override
  void initState() {
    super.initState();
    _checkAuthStatus();
    _loadSavedCredentials();
  }

  Future<void> _checkAuthStatus() async {
    await _authService.initialize();
    if (_authService.isAuthenticated) {
      // Aguardar um pouco para garantir que o userType foi carregado
      await Future.delayed(const Duration(milliseconds: 100));
      _navigateToHome();
    }
  }

  Future<void> _loadSavedCredentials() async {
    try {
      final credentials = await _authService.getSavedCredentials();
      if (mounted && credentials['email'] != null) {
        setState(() {
          _emailController.text = credentials['email']!;
          _rememberMe = credentials['rememberMe'] == 'true';
        });
      }
    } catch (e) {
      print('Erro ao carregar credenciais salvas: $e');
    }
  }

  double _getFormMaxWidth(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (kIsWeb && width > 600) return 420;
    return width - 48; // mobile: margens
  }

  @override
  Widget build(BuildContext context) {
    final isWeb = kIsWeb;
    final formMaxWidth = _getFormMaxWidth(context);

    return Scaffold(
      backgroundColor: isWeb ? const Color(0xFFF8FAFC) : const Color(0xFFF8FAFC),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.symmetric(
              horizontal: isWeb ? 24 : 24,
              vertical: 24,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: formMaxWidth),
              child: isWeb
                  ? Material(
                      elevation: 2,
                      shadowColor: Colors.black26,
                      borderRadius: BorderRadius.circular(22),
                      color: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 40,
                          vertical: 48,
                        ),
                        child: _buildFormContent(),
                      ),
                    )
                  : Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: _buildFormContent(),
                    ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFormContent() {
    if (_changeToken != null) return _buildTrocaSenhaForm();
    return Form(
      key: _formKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),

          // Logo
          const Center(
            child: BrandLogo(width: 240),
          ),

          const SizedBox(height: 48),
                  
                  // Campo Email
                  TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                    decoration: InputDecoration(
                      labelText: 'E-mail',
                      labelStyle: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                      prefixIcon: Icon(
                        Icons.person_outline,
                        color: Colors.grey[600],
                        size: 24,
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(
                          color: Colors.grey[300]!,
                          width: 1,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(
                          color: Colors.grey[300]!,
                          width: 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                          width: 2,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(
                          color: Colors.red,
                          width: 1,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(
                          color: Colors.red,
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, insira seu e-mail';
                      }
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 20),
                  
                  // Campo Senha
                  TextFormField(
                    controller: _senhaController,
                    obscureText: _obscurePassword,
                    style: const TextStyle(
                      fontSize: 16,
                      color: Colors.black87,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Senha',
                      labelStyle: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                      prefixIcon: Icon(
                        Icons.lock_outline,
                        color: Colors.grey[600],
                        size: 24,
                      ),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
                          color: Colors.grey[600],
                          size: 24,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(
                          color: Colors.grey[300]!,
                          width: 1,
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(
                          color: Colors.grey[300]!,
                          width: 1,
                        ),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: BorderSide(
                          color: Theme.of(context).colorScheme.primary,
                          width: 2,
                        ),
                      ),
                      errorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(
                          color: Colors.red,
                          width: 1,
                        ),
                      ),
                      focusedErrorBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(18),
                        borderSide: const BorderSide(
                          color: Colors.red,
                          width: 2,
                        ),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 16,
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Por favor, insira sua senha';
                      }
                      // Sem mínimo no login: senhas antigas e curtas levam à troca obrigatória.
                      return null;
                    },
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Checkbox Lembrar-me
                  Row(
                    children: [
                      Checkbox(
                        value: _rememberMe,
                        onChanged: (value) {
                          setState(() {
                            _rememberMe = value ?? false;
                          });
                        },
                        activeColor: Theme.of(context).colorScheme.primary,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                      Text(
                        'Lembrar meu e-mail',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.grey[700],
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 32),
                  
                  // Botão de Login
                  SizedBox(
                    height: 50,
                    child: ElevatedButton(
                      onPressed: _isLoading ? null : _fazerLogin,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        shadowColor: Colors.transparent,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                        disabledBackgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.5),
                      ),
                      child: _isLoading
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                              ),
                            )
                          : const Text(
                              'Entrar',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.5,
                              ),
                            ),
                    ),
                  ),
                  
          const SizedBox(height: 40),
        ],
      ),
    );
  }

  Widget _buildNovaSenhaField({
    required TextEditingController controller,
    required String label,
    required String? Function(String?) validator,
    String? helper,
  }) {
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(18),
          borderSide: BorderSide(color: color, width: width),
        );

    return TextFormField(
      controller: controller,
      obscureText: _obscurePassword,
      autofillHints: const [AutofillHints.newPassword],
      style: const TextStyle(fontSize: 16, color: Colors.black87),
      decoration: InputDecoration(
        labelText: label,
        helperText: helper,
        labelStyle: TextStyle(fontSize: 16, color: Colors.grey[600]),
        prefixIcon: Icon(Icons.lock_outline, color: Colors.grey[600], size: 24),
        suffixIcon: IconButton(
          icon: Icon(
            _obscurePassword
                ? Icons.visibility_outlined
                : Icons.visibility_off_outlined,
            color: Colors.grey[600],
            size: 24,
          ),
          onPressed: () => setState(() => _obscurePassword = !_obscurePassword),
        ),
        filled: true,
        fillColor: Colors.grey[50],
        border: border(Colors.grey[300]!, 1),
        enabledBorder: border(Colors.grey[300]!, 1),
        focusedBorder: border(Theme.of(context).colorScheme.primary, 2),
        errorBorder: border(Colors.red, 1),
        focusedErrorBorder: border(Colors.red, 2),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      ),
      validator: validator,
    );
  }

  Widget _buildTrocaSenhaForm() {
    return Form(
      key: _trocaFormKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(height: 24),
          const Center(
            child: BrandLogo(width: 200),
          ),
          const SizedBox(height: 32),
          const Text(
            'Crie uma nova senha',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w600,
              color: Colors.black87,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _changeMessage,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 14, color: Colors.grey[700]),
          ),
          const SizedBox(height: 24),
          _buildNovaSenhaField(
            controller: _novaSenhaController,
            label: 'Nova senha',
            helper: 'Pelo menos 8 caracteres.',
            validator: (value) {
              if ((value ?? '').trim().length < 8) {
                return 'A senha deve ter pelo menos 8 caracteres';
              }
              return null;
            },
          ),
          const SizedBox(height: 20),
          _buildNovaSenhaField(
            controller: _confirmarSenhaController,
            label: 'Confirme a nova senha',
            validator: (value) {
              if ((value ?? '').trim() != _novaSenhaController.text.trim()) {
                return 'As senhas não coincidem';
              }
              return null;
            },
          ),
          if (_changeError != null) ...[
            const SizedBox(height: 16),
            Text(
              _changeError!,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 14, color: Colors.red),
            ),
          ],
          const SizedBox(height: 24),
          SizedBox(
            height: 50,
            child: ElevatedButton(
              onPressed: _isLoading ? null : _trocarSenha,
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(18),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text(
                      'Salvar e entrar',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                    ),
            ),
          ),
          const SizedBox(height: 12),
          TextButton(
            onPressed: _isLoading ? null : _cancelarTrocaSenha,
            child: const Text('Voltar para o login'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  void _cancelarTrocaSenha() {
    _novaSenhaController.clear();
    _confirmarSenhaController.clear();
    setState(() {
      _changeToken = null;
      _changeError = null;
      _obscurePassword = true;
    });
  }

  Future<void> _concluirLogin() async {
    // Se não está marcado para lembrar, limpar o login salvo
    if (!_rememberMe) {
      await _authService.clearSavedCredentials();
    }
    // Aguardar um pouco para garantir que o userType foi carregado
    await Future.delayed(const Duration(milliseconds: 200));
    if (mounted) _navigateToHome();
  }

  Future<void> _trocarSenha() async {
    final changeToken = _changeToken;
    if (changeToken == null || !_trocaFormKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _changeError = null;
    });

    // O login remove espaços nas pontas, então a nova senha segue a mesma regra.
    final response = await _authService.changeRequiredPassword(
      email: _emailController.text.trim(),
      changeToken: changeToken,
      password: _novaSenhaController.text.trim(),
      repeatPassword: _confirmarSenhaController.text.trim(),
      saveCredentials: _rememberMe,
    );

    if (!mounted) return;
    if (response.autenticado) {
      await _concluirLogin();
    } else {
      setState(() {
        _isLoading = false;
        _changeError = response.mensagem;
      });
    }
  }

  Future<void> _fazerLogin() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
      });

      try {
        final response = await _authService.login(
          _emailController.text.trim(),
          _senhaController.text.trim(),
          saveCredentials: _rememberMe,
        );

        if (mounted) {
          if (response.passwordChangeRequired) {
            _senhaController.clear();
            setState(() {
              _changeToken = response.changeToken;
              _changeMessage = response.mensagem.isNotEmpty
                  ? response.mensagem
                  : 'Por segurança, crie uma nova senha para continuar.';
              _changeError = null;
              _obscurePassword = true;
            });
          } else if (response.autenticado) {
            await _concluirLogin();
          } else {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(response.mensagem),
                backgroundColor: Colors.red,
              ),
            );
          }
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Erro ao fazer login: $e'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            _isLoading = false;
          });
        }
      }
    }
  }

  void _navigateToHome() {
    final userType = _authService.userType;
    String route = '/home'; // padrão admin
    
    if (userType == 2) {
      route = '/client-home';
    } else if (userType == 8) {
      route = '/home';
    }
    
    Navigator.of(context).pushReplacementNamed(route);
  }

  @override
  void dispose() {
    _emailController.dispose();
    _senhaController.dispose();
    _novaSenhaController.dispose();
    _confirmarSenhaController.dispose();
    super.dispose();
  }
}
