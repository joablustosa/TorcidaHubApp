import 'package:flutter/material.dart';
import '../../constants/marketplace_colors.dart';
import '../../services/auth_service.dart';
import 'marketplace_help_screen.dart';
import 'marketplace_nav.dart';

class MarketplaceProfileScreen extends StatelessWidget {
  const MarketplaceProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    final loggedIn = auth.isAuthenticated;

    return Scaffold(
      backgroundColor: MarketplaceColors.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const SizedBox(height: 8),
            const Text(
              'Perfil',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: MarketplaceColors.text,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              loggedIn
                  ? 'Você já tem uma sessão da gestão neste aparelho.'
                  : 'Explore o EncontraFesta ou entre na gestão da sua casa.',
              style: const TextStyle(color: MarketplaceColors.textSecondary),
            ),
            const SizedBox(height: 20),
            _tile(
              icon: Icons.dashboard_customize_outlined,
              title: 'Entrar na gestão',
              subtitle: loggedIn
                  ? 'Abrir a gestão Festa Pro'
                  : 'Login da casa, clientes e agenda',
              onTap: () => MarketplaceNav.openGestao(context),
            ),
            _tile(
              icon: Icons.help_outline,
              title: 'Ajuda',
              subtitle: 'Como buscar, falar no WhatsApp e gerenciar',
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (_) => const MarketplaceHelpScreen()),
                );
              },
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: MarketplaceColors.white,
                borderRadius: BorderRadius.circular(MarketplaceColors.radiusLg),
                boxShadow: MarketplaceColors.cardShadow,
              ),
              child: const Text(
                'O EncontraFesta mostra casas, serviços e produtos. Não há carrinho nem pagamento pelo aplicativo: o contato é feito pelo WhatsApp do anunciante.',
                style: TextStyle(
                  color: MarketplaceColors.textSecondary,
                  height: 1.4,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: MarketplaceColors.white,
        borderRadius: BorderRadius.circular(MarketplaceColors.radiusMd),
        boxShadow: MarketplaceColors.cardShadow,
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: Container(
          width: 42,
          height: 42,
          decoration: const BoxDecoration(
            color: MarketplaceColors.chipSelected,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: MarketplaceColors.action),
        ),
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.w700)),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: onTap,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(MarketplaceColors.radiusMd),
        ),
      ),
    );
  }
}
