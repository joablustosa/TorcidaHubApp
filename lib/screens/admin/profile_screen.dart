import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:url_launcher/url_launcher.dart';
import 'edit_profile_screen.dart';
import 'privacy_security_screen.dart';
import 'help_support_screen.dart';
import 'cadastrar_cliente_screen.dart';
import 'about_screen.dart';
import '../../services/auth_service.dart';
import '../../services/api_service.dart';
import '../../services/evento_service.dart';
import '../../services/cliente_service.dart';
import '../../services/usuario_service.dart';
import '../../models/api_models.dart';
import '../../widgets/settings_modal.dart';
import '../../widgets/brand_logo.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final EventoService _eventoService = EventoService();
  final ClienteService _clienteService = ClienteService();
  final UsuarioService _usuarioService = UsuarioService();
  final AuthService _authService = AuthService();

  int _totalEventos = 0;
  int _totalClientes = 0;
  double _avaliacaoMedia = 0.0;
  bool _isLoading = true;
  UsuarioApi? _usuario;

  @override
  void initState() {
    super.initState();
    _carregarDados();
  }

  Future<void> _carregarDados() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Carregar dados em paralelo
      await Future.wait([
        _carregarUsuario(),
        _carregarEstatisticas(),
      ]);
    } catch (e) {
      print('❌ Erro ao carregar dados: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao carregar dados: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _carregarUsuario() async {
    try {
      // Inicializar serviço
      await _usuarioService.initialize();

      final userId = _authService.userId;
      if (userId == null) {
        throw Exception('Usuário não autenticado');
      }

      final usuario = await _usuarioService.getUsuarioById(userId);
      setState(() {
        _usuario = usuario;
      });

      print('✅ Dados do usuário carregados: ${usuario.nome}');
    } catch (e) {
      print('❌ Erro ao carregar usuário: $e');
      // Usar dados padrão em caso de erro
      setState(() {
        _usuario = UsuarioApi(
          id: 0,
          deletado: false,
          id_usuario_criacao: 0,
          nome: 'Usuário',
          email: 'usuario@email.com',
          telefone: '(11) 99999-9999',
          senha: '',
        );
      });
    }
  }

  Future<void> _carregarEstatisticas() async {
    try {
      // Carregar estatísticas em paralelo
      await Future.wait([
        _carregarTotalEventos(),
        _carregarTotalClientes(),
        _carregarAvaliacaoMedia(),
      ]);
    } catch (e) {
      print('❌ Erro ao carregar estatísticas: $e');
    }
  }

  Future<void> _carregarTotalEventos() async {
    try {
      await _eventoService.refreshEventos();
      setState(() {
        _totalEventos = _eventoService.eventos.length;
      });
      print('✅ Total de eventos carregado: $_totalEventos');
    } catch (e) {
      print('❌ Erro ao carregar total de eventos: $e');
      setState(() {
        _totalEventos = 0;
      });
    }
  }

  Future<void> _carregarTotalClientes() async {
    try {
      final clientes = await _clienteService.getClientes();
      setState(() {
        _totalClientes = clientes.length;
      });
      print('✅ Total de clientes carregado: $_totalClientes');
    } catch (e) {
      print('❌ Erro ao carregar total de clientes: $e');
      setState(() {
        _totalClientes = 0;
      });
    }
  }

  Future<void> _carregarAvaliacaoMedia() async {
    try {
      // Por enquanto usando valor padrão, mas pode ser implementado com API real
      // quando houver endpoint de avaliações
      setState(() {
        _avaliacaoMedia = 4.8; // Valor padrão até implementar API de avaliações
      });
      print('✅ Avaliação média carregada: $_avaliacaoMedia');
    } catch (e) {
      print('❌ Erro ao carregar avaliação média: $e');
      setState(() {
        _avaliacaoMedia = 0.0;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _carregarDados,
          child: SingleChildScrollView(
            child: Column(
              children: [
                // Header do perfil
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.primary],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: Column(
                    children: [
                      const Row(
                        children: [
                          Expanded(
                            child: Column(
                              children: [
                                CircleAvatar(
                                  radius: 50,
                                  backgroundColor: Colors.white,
                                  child: ClipOval(
                                    child: BrandLogo(
                                      variant: BrandLogoVariant.iconSquare,
                                      width: 94,
                                      height: 94,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                ),
                                SizedBox(height: 16),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildProfileStat(
                              'Eventos', _isLoading ? '...' : '$_totalEventos'),
                          _buildProfileStat('Clientes',
                              _isLoading ? '...' : '$_totalClientes'),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Opções do perfil (cards responsivos: ListTile no mobile, Card na web)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      _buildProfileOption(
                        context,
                        icon: Icons.language,
                        title: 'Site da casa',
                        subtitle: 'Abrir o site personalizado e a gestão',
                        onTap: () async {
                          try {
                            final access = await ApiService().getPlatformAccess();
                            final slug = (access['slug'] ?? '').toString();
                            final local = Uri.base.host == 'localhost' || Uri.base.host == '127.0.0.1';
                            final url = local && slug.isNotEmpty
                                ? 'http://localhost:4300/#/$slug'
                                : (access['site_url'] ?? access['siteUrl'] ?? '').toString();
                            if (url.isEmpty) return;
                            await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
                          } catch (_) {}
                        },
                      ),
                      _buildProfileOption(
                        context,
                        icon: Icons.event_available,
                        title: 'Visitas da casa',
                        subtitle: 'Confirmar visitas vindas do portal e do site',
                        onTap: () {
                          Navigator.of(context).pushNamed('/visits');
                        },
                      ),
                      _buildProfileOption(
                        context,
                        icon: Icons.person_add,
                        title: 'Cadastrar Cliente',
                        subtitle: 'Adicionar novo cliente ao sistema',
                        onTap: () async {
                          await showSettingsModal<void>(
                            context,
                            const CadastrarClienteScreen(),
                          );
                          await _carregarEstatisticas();
                        },
                      ),
                      _buildProfileOption(
                        context,
                        icon: Icons.person_outline,
                        title: 'Editar Perfil',
                        subtitle: 'Alterar informações pessoais',
                        onTap: () {
                          showSettingsModal<void>(
                            context,
                            const EditProfileScreen(),
                          );
                        },
                      ),
                      _buildProfileOption(
                        context,
                        icon: Icons.security,
                        title: 'Privacidade e Segurança',
                        subtitle: 'Configurações de conta',
                        onTap: () {
                          showSettingsModal<void>(
                            context,
                            const PrivacySecurityScreen(),
                          );
                        },
                      ),
                      _buildProfileOption(
                        context,
                        icon: Icons.help_outline,
                        title: 'Ajuda e Suporte',
                        subtitle: 'Central de ajuda e contato',
                        onTap: () {
                          showSettingsModal<void>(
                            context,
                            const HelpSupportScreen(),
                          );
                        },
                      ),
                      _buildProfileOption(
                        context,
                        icon: Icons.info_outline,
                        title: 'Sobre o App',
                        subtitle: 'Versão ${AboutScreen.version}',
                        onTap: () {
                          showSettingsModal<void>(
                            context,
                            const AboutScreen(),
                          );
                        },
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 24),

                // Botão de logout
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        _showLogoutDialog(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                      ),
                      child: const Text(
                        'Sair da Conta',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildProfileStat(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  bool get _isWideScreen {
    if (kIsWeb) {
      return MediaQuery.sizeOf(context).width >= 720;
    }
    return MediaQuery.sizeOf(context).width >= 600;
  }

  Widget _buildProfileOption(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    final isWide = _isWideScreen;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final cardColor = isDark ? theme.cardTheme.color ?? theme.cardColor : Colors.white;
    final surfaceColor = isDark ? const Color(0xFF2D2D2D) : Colors.white;
    final borderColor = isDark ? Colors.grey.shade700 : Colors.grey.shade300;

    if (isWide) {
      // Web/tablet: card mais destacado com padding e sombra
      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Material(
          color: cardColor,
          borderRadius: BorderRadius.circular(20),
          elevation: 1,
          shadowColor: Colors.black.withOpacity(0.08),
          child: InkWell(
            onTap: onTap,
            borderRadius: BorderRadius.circular(20),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 24),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(Icons.arrow_forward_ios, color: Colors.grey[400], size: 16),
                ],
              ),
            ),
          ),
        ),
      );
    }

    // Mobile: ListTile dentro de Card
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor.withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.06),
            spreadRadius: 0,
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: CircleAvatar(
          backgroundColor: Theme.of(context).colorScheme.primary.withOpacity(0.12),
          child: Icon(icon, color: Theme.of(context).colorScheme.primary, size: 22),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 15,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: Colors.grey[600],
            fontSize: 13,
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: Colors.grey,
          size: 24,
        ),
        onTap: onTap,
      ),
    );
  }

  void _showLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Sair da Conta'),
          content: const Text(
            'Tem certeza que deseja sair da sua conta?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Cancelar'),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.of(context).pop();

                // Fazer logout
                await AuthService().logout();

                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Logout realizado com sucesso!'),
                    backgroundColor: Theme.of(context).colorScheme.primary,
                  ),
                );

                // Navegar para tela de login
                Navigator.of(context).pushNamedAndRemoveUntil(
                  '/login',
                  (route) => false,
                );
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              child: const Text('Sair'),
            ),
          ],
        );
      },
    );
  }
}
