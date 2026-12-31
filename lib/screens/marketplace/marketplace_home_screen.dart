import 'package:flutter/material.dart';
import '../../constants/marketplace_colors.dart';
import '../../models/marketplace_models.dart';
import '../../services/public_api_service.dart';
import '../../widgets/marketplace/marketplace_widgets.dart';
import 'marketplace_nav.dart';
import 'marketplace_search_screen.dart';
import 'venue_list_screen.dart';

class MarketplaceHomeScreen extends StatefulWidget {
  final void Function({String kind, String category}) onOpenOffers;

  const MarketplaceHomeScreen({
    super.key,
    required this.onOpenOffers,
  });

  @override
  State<MarketplaceHomeScreen> createState() => _MarketplaceHomeScreenState();
}

class _MarketplaceHomeScreenState extends State<MarketplaceHomeScreen> {
  final _api = PublicApiService();
  final _query = TextEditingController();

  List<VenueListItem> _venues = [];
  List<OfferItem> _services = [];
  List<OfferItem> _products = [];
  List<OfferCategory> _categories = [];
  List<PortalAd> _ads = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    var venues = <VenueListItem>[];
    var services = <OfferItem>[];
    var products = <OfferItem>[];
    var categories = <OfferCategory>[];
    var ads = <PortalAd>[];
    var failures = 0;

    Future<void> guard(Future<void> Function() task) async {
      try {
        await task();
      } catch (_) {
        failures += 1;
      }
    }

    await Future.wait([
      guard(() async => venues = await _api.featuredVenues(limit: 8)),
      guard(() async => services = await _api.featuredOffers(kind: 'service', limit: 8)),
      guard(() async => products = await _api.featuredOffers(kind: 'product', limit: 8)),
      guard(() async => categories = (await _api.offerCatalog()).categories),
      guard(() async => ads = await _api.ads(placement: 'banner_home')),
    ]);

    if (!mounted) return;
    setState(() {
      _venues = venues;
      _services = services;
      _products = products;
      _categories = categories;
      _ads = ads;
      _loading = false;
      if (failures >= 4 && venues.isEmpty && services.isEmpty && products.isEmpty) {
        _error = 'Não foi possível carregar o EncontraFesta. Tente novamente.';
      }
    });
  }

  void _submitSearch() {
    final q = _query.text.trim();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => MarketplaceSearchPage(initialQuery: q),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MarketplaceColors.background,
      body: SafeArea(
        child: RefreshIndicator(
          color: MarketplaceColors.action,
          onRefresh: _load,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _header()),
              if (_loading)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                SliverFillRemaining(
                  child: MarketplaceEmptyState(
                    message: _error!,
                    onReload: _load,
                  ),
                )
              else ...[
                SliverToBoxAdapter(
                  child: AdBannerStrip(
                    ads: _ads,
                    onTap: (ad) => MarketplaceNav.openAd(context, ad),
                  ),
                ),
                SliverToBoxAdapter(child: _chips()),
                SliverToBoxAdapter(
                  child: SectionHeader(
                    title: 'Casas em destaque',
                    onSeeAll: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const VenueListScreen()),
                      );
                    },
                  ),
                ),
                SliverToBoxAdapter(child: _venueCarousel()),
                SliverToBoxAdapter(
                  child: SectionHeader(
                    title: 'Serviços para a festa',
                    onSeeAll: () => widget.onOpenOffers(kind: 'service'),
                  ),
                ),
                _offerGrid(_services, 'Nenhum serviço publicado ainda.'),
                SliverToBoxAdapter(
                  child: SectionHeader(
                    title: 'Produtos para a festa',
                    onSeeAll: () => widget.onOpenOffers(kind: 'product'),
                  ),
                ),
                _offerGrid(_products, 'Nenhum produto publicado ainda.'),
                const SliverToBoxAdapter(child: SizedBox(height: 24)),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _header() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: const TextSpan(
              style: TextStyle(
                fontFamily: 'Montserrat',
                fontSize: 26,
                fontWeight: FontWeight.w700,
                color: MarketplaceColors.text,
              ),
              children: [
                TextSpan(text: 'Encontra'),
                TextSpan(
                  text: 'Festa',
                  style: TextStyle(color: MarketplaceColors.action),
                ),
              ],
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            'Casas, serviços e produtos para a sua festa',
            style: TextStyle(
              fontSize: 13,
              color: MarketplaceColors.textSecondary,
            ),
          ),
          const SizedBox(height: 14),
          MarketplaceSearchField(
            controller: _query,
            hint: 'Buscar casa, buffet, decoração...',
            onSubmit: _submitSearch,
          ),
        ],
      ),
    );
  }

  Widget _chips() {
    final chips = <Widget>[
      MarketplaceChip(
        label: 'Casas',
        onTap: () {
          Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => const VenueListScreen()),
          );
        },
      ),
      MarketplaceChip(
        label: 'Serviços',
        onTap: () => widget.onOpenOffers(kind: 'service'),
      ),
      MarketplaceChip(
        label: 'Produtos',
        onTap: () => widget.onOpenOffers(kind: 'product'),
      ),
      ..._categories.take(8).map(
            (category) => MarketplaceChip(
              label: category.name,
              onTap: () => widget.onOpenOffers(
                kind: category.defaultKind,
                category: category.key,
              ),
            ),
          ),
    ];
    return SizedBox(
      height: 48,
      child: ListView(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        children: chips,
      ),
    );
  }

  Widget _venueCarousel() {
    if (_venues.isEmpty) {
      return const Padding(
        padding: EdgeInsets.fromLTRB(16, 0, 16, 8),
        child: Text(
          'Nenhuma casa em destaque no momento.',
          style: TextStyle(color: MarketplaceColors.textSecondary),
        ),
      );
    }
    return SizedBox(
      height: 278,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: _venues.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (_, index) {
          final venue = _venues[index];
          return VenueCard(
            venue: venue,
            width: 220,
            onTap: () => MarketplaceNav.openVenue(context, venue),
          );
        },
      ),
    );
  }

  Widget _offerGrid(List<OfferItem> items, String empty) {
    if (items.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: Text(
            empty,
            style: const TextStyle(color: MarketplaceColors.textSecondary),
          ),
        ),
      );
    }
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
      sliver: SliverGrid(
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 0.66,
        ),
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final offer = items[index];
            return OfferCard(
              offer: offer,
              onTap: () => MarketplaceNav.openOffer(context, offer),
            );
          },
          childCount: items.length,
        ),
      ),
    );
  }
}

/// Página de busca empilhada a partir da home (sem bottom nav).
class MarketplaceSearchPage extends StatelessWidget {
  final String initialQuery;

  const MarketplaceSearchPage({super.key, this.initialQuery = ''});

  @override
  Widget build(BuildContext context) {
    return MarketplaceSearchBody(initialQuery: initialQuery, showAppBar: true);
  }
}
