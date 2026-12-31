import 'package:flutter/material.dart';
import '../../constants/marketplace_colors.dart';
import 'marketplace_nav.dart';

class MarketplaceHelpScreen extends StatefulWidget {
  const MarketplaceHelpScreen({super.key});

  @override
  State<MarketplaceHelpScreen> createState() => _MarketplaceHelpScreenState();
}

class _MarketplaceHelpScreenState extends State<MarketplaceHelpScreen> {
  static const _faqs = [
    (
      'Como encontro uma casa de festas?',
      'Use a busca ou a lista de casas, filtre por cidade e categoria e abra o anúncio para ver fotos, capacidade e contato.',
    ),
    (
      'Como falo com a empresa?',
      'Abra a casa ou a oferta e toque em Falar no WhatsApp. O EncontraFesta não tem carrinho nem checkout: o contato é direto com o anunciante.',
    ),
    (
      'Onde gerencio a minha casa?',
      'Toque em Gestão na barra inferior. O login e a agenda continuam no Festa Pro. Depois de sair da gestão, você volta ao EncontraFesta.',
    ),
    (
      'Como publico serviços e produtos?',
      'Entre na gestão da sua empresa e publique as ofertas no catálogo. Elas aparecem neste aplicativo para quem busca festa.',
    ),
  ];

  int? _openIndex;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajuda')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Central de ajuda do EncontraFesta',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w700,
              color: MarketplaceColors.text,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tire suas dúvidas sobre busca, contato e gestão.',
            style: TextStyle(color: MarketplaceColors.textSecondary),
          ),
          const SizedBox(height: 16),
          ...List.generate(_faqs.length, (index) {
            final faq = _faqs[index];
            final open = _openIndex == index;
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Material(
                color: MarketplaceColors.white,
                elevation: 0,
                borderRadius: BorderRadius.circular(MarketplaceColors.radiusMd),
                child: InkWell(
                  borderRadius: BorderRadius.circular(MarketplaceColors.radiusMd),
                  onTap: () => setState(() => _openIndex = open ? null : index),
                  child: Ink(
                    decoration: BoxDecoration(
                      color: MarketplaceColors.white,
                      borderRadius: BorderRadius.circular(MarketplaceColors.radiusMd),
                      boxShadow: MarketplaceColors.cardShadow,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 14, 12, 14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  faq.$1,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14,
                                    color: MarketplaceColors.text,
                                  ),
                                ),
                              ),
                              Icon(
                                open ? Icons.expand_less_rounded : Icons.expand_more_rounded,
                                color: MarketplaceColors.action,
                              ),
                            ],
                          ),
                          if (open) ...[
                            const SizedBox(height: 10),
                            Text(
                              faq.$2,
                              style: const TextStyle(
                                color: MarketplaceColors.textSecondary,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => MarketplaceNav.openGestao(context),
            child: const Text('Entrar na gestão'),
          ),
        ],
      ),
    );
  }
}
