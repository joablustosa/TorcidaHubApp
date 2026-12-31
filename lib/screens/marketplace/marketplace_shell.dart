import 'package:flutter/material.dart';
import '../../constants/marketplace_colors.dart';
import 'marketplace_home_screen.dart';
import 'marketplace_nav.dart';
import 'marketplace_offers_screen.dart';
import 'marketplace_profile_screen.dart';
import 'marketplace_search_screen.dart';

class MarketplaceShell extends StatefulWidget {
  const MarketplaceShell({super.key});

  @override
  State<MarketplaceShell> createState() => _MarketplaceShellState();
}

class _MarketplaceShellState extends State<MarketplaceShell> {
  int _index = 0;
  String _offersKind = '';
  String _offersCategory = '';
  final _offersKey = GlobalKey<MarketplaceOffersScreenState>();

  void _openOffers({String kind = '', String category = ''}) {
    setState(() {
      _index = 3;
      _offersKind = kind;
      _offersCategory = category;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _offersKey.currentState?.applyFilters(kind: kind, category: category);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MarketplaceColors.background,
      body: IndexedStack(
        index: _index == 2 ? 0 : _index,
        children: [
          MarketplaceHomeScreen(
            onOpenOffers: ({String kind = '', String category = ''}) =>
                _openOffers(kind: kind, category: category),
          ),
          const MarketplaceSearchScreen(),
          const SizedBox.shrink(),
          MarketplaceOffersScreen(
            key: _offersKey,
            initialKind: _offersKind,
            initialCategory: _offersCategory,
          ),
          const MarketplaceProfileScreen(),
        ],
      ),
      bottomNavigationBar: SafeArea(
        minimum: const EdgeInsets.fromLTRB(12, 0, 12, 10),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: MarketplaceColors.white,
            borderRadius: BorderRadius.circular(28),
            boxShadow: MarketplaceColors.navShadow,
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: NavigationBar(
              selectedIndex: _index,
              backgroundColor: MarketplaceColors.white,
              indicatorColor: MarketplaceColors.chipSelected,
              onDestinationSelected: (index) {
                if (index == 2) {
                  MarketplaceNav.openGestao(context);
                  return;
                }
                setState(() => _index = index);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded, color: MarketplaceColors.action),
                  label: 'Início',
                ),
                NavigationDestination(
                  icon: Icon(Icons.search_rounded),
                  selectedIcon: Icon(Icons.search_rounded, color: MarketplaceColors.action),
                  label: 'Buscar',
                ),
                NavigationDestination(
                  icon: Icon(Icons.storefront_outlined),
                  selectedIcon: Icon(Icons.storefront_rounded, color: MarketplaceColors.action),
                  label: 'Gestão',
                ),
                NavigationDestination(
                  icon: Icon(Icons.local_offer_outlined),
                  selectedIcon: Icon(Icons.local_offer_rounded, color: MarketplaceColors.action),
                  label: 'Ofertas',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded, color: MarketplaceColors.action),
                  label: 'Perfil',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
