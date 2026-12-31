import 'package:flutter/material.dart';
import '../../constants/marketplace_colors.dart';
import '../../models/marketplace_models.dart';
import '../../services/public_api_service.dart';
import '../../widgets/marketplace/marketplace_widgets.dart';
import 'marketplace_nav.dart';

class MarketplaceSearchScreen extends StatelessWidget {
  const MarketplaceSearchScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const MarketplaceSearchBody();
  }
}

class MarketplaceSearchBody extends StatefulWidget {
  final String initialQuery;
  final bool showAppBar;

  const MarketplaceSearchBody({
    super.key,
    this.initialQuery = '',
    this.showAppBar = false,
  });

  @override
  State<MarketplaceSearchBody> createState() => _MarketplaceSearchBodyState();
}

class _MarketplaceSearchBodyState extends State<MarketplaceSearchBody> {
  final _api = PublicApiService();
  final _query = TextEditingController();
  VenueFilters? _filters;
  List<PortalAd> _ads = [];
  List<VenueListItem> _venues = [];
  List<OfferItem> _offers = [];
  String _city = '';
  String _category = '';
  String _neighborhood = '';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _query.text = widget.initialQuery;
    _bootstrap();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    try {
      final filters = await _api.venueFilters();
      if (mounted) setState(() => _filters = filters);
    } catch (_) {}
    try {
      final ads = await _api.ads(placement: 'banner_search');
      if (mounted) setState(() => _ads = ads);
    } catch (_) {}
    await _search();
  }

  Future<void> _search() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    var venues = <VenueListItem>[];
    var offers = <OfferItem>[];
    var venueFailed = false;
    var offerFailed = false;
    try {
      venues = (await _api.searchVenues(
        q: _query.text,
        city: _city,
        category: _category,
        neighborhood: _neighborhood,
        size: 20,
      ))
          .items;
    } catch (_) {
      venueFailed = true;
    }
    try {
      offers = (await _api.searchOffers(
        q: _query.text,
        city: _city,
        category: _category,
        neighborhood: _neighborhood,
        size: 20,
      ))
          .items;
    } catch (_) {
      offerFailed = true;
    }
    if (!mounted) return;
    setState(() {
      _venues = venues;
      _offers = offers;
      _loading = false;
      if (venueFailed && offerFailed) {
        _error = 'Não foi possível buscar agora. Tente novamente.';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final neighborhoods = _city.isNotEmpty
        ? (_filters?.neighborhoodsByCity[_city] ?? _filters?.neighborhoods ?? [])
        : (_filters?.neighborhoods ?? []);

    final content = Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            children: [
              MarketplaceSearchField(
                controller: _query,
                hint: 'Buscar casas, serviços e produtos',
                onSubmit: _search,
                autofocus: widget.showAppBar,
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    MarketplaceChip(
                      label: _city.isEmpty ? 'Cidade' : _city,
                      selected: _city.isNotEmpty,
                      onTap: () => _pick(
                        title: 'Cidade',
                        options: _filters?.cities ?? const [],
                        current: _city,
                        onPicked: (value) {
                          setState(() {
                            _city = value;
                            _neighborhood = '';
                          });
                          _search();
                        },
                      ),
                    ),
                    MarketplaceChip(
                      label: _neighborhood.isEmpty ? 'Bairro' : _neighborhood,
                      selected: _neighborhood.isNotEmpty,
                      onTap: () => _pick(
                        title: 'Bairro',
                        options: neighborhoods,
                        current: _neighborhood,
                        onPicked: (value) {
                          setState(() => _neighborhood = value);
                          _search();
                        },
                      ),
                    ),
                    MarketplaceChip(
                      label: _category.isEmpty ? 'Categoria' : _category,
                      selected: _category.isNotEmpty,
                      onTap: () => _pick(
                        title: 'Categoria',
                        options: _filters?.categories ?? const [],
                        current: _category,
                        onPicked: (value) {
                          setState(() => _category = value);
                          _search();
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        AdBannerStrip(
          ads: _ads,
          onTap: (ad) => MarketplaceNav.openAd(context, ad),
        ),
        Expanded(child: _results()),
      ],
    );

    if (!widget.showAppBar) {
      return Scaffold(
        backgroundColor: MarketplaceColors.background,
        body: SafeArea(child: content),
      );
    }

    return Scaffold(
      backgroundColor: MarketplaceColors.background,
      appBar: AppBar(title: const Text('Buscar')),
      body: content,
    );
  }

  Widget _results() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return MarketplaceEmptyState(message: _error!, onReload: _search);
    }
    if (_venues.isEmpty && _offers.isEmpty) {
      return MarketplaceEmptyState(
        message: 'Nenhum resultado para esta busca.',
        onReload: _search,
      );
    }
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        if (_venues.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.only(bottom: 8, top: 8),
            child: Text(
              'Casas de festas',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ),
          ..._venues.map(
            (venue) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: VenueCard(
                venue: venue,
                onTap: () => MarketplaceNav.openVenue(context, venue),
              ),
            ),
          ),
        ],
        if (_offers.isNotEmpty) ...[
          const Padding(
            padding: EdgeInsets.only(bottom: 8, top: 8),
            child: Text(
              'Serviços e produtos',
              style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
            ),
          ),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _offers.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 12,
              crossAxisSpacing: 12,
              childAspectRatio: 0.66,
            ),
            itemBuilder: (_, index) {
              final offer = _offers[index];
              return OfferCard(
                offer: offer,
                onTap: () => MarketplaceNav.openOffer(context, offer),
              );
            },
          ),
        ],
      ],
    );
  }

  Future<void> _pick({
    required String title,
    required List<String> options,
    required String current,
    required ValueChanged<String> onPicked,
  }) async {
    final selected = await showModalBottomSheet<String>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) {
        return SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                child: Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    fontSize: 18,
                    color: MarketplaceColors.text,
                  ),
                ),
              ),
              _filterOption(
                label: 'Todas',
                selected: current.isEmpty,
                onTap: () => Navigator.pop(context, ''),
              ),
              ...options.map(
                (option) => _filterOption(
                  label: option,
                  selected: current == option,
                  onTap: () => Navigator.pop(context, option),
                ),
              ),
            ],
          ),
        );
      },
    );
    if (selected != null) onPicked(selected);
  }

  Widget _filterOption({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      child: Material(
        color: selected ? MarketplaceColors.chipSelected : MarketplaceColors.background,
        borderRadius: BorderRadius.circular(MarketplaceColors.radiusMd),
        child: ListTile(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(MarketplaceColors.radiusMd),
          ),
          title: Text(
            label,
            style: TextStyle(
              fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              color: MarketplaceColors.text,
            ),
          ),
          trailing: selected
              ? const Icon(Icons.check_rounded, color: MarketplaceColors.action)
              : null,
          onTap: onTap,
        ),
      ),
    );
  }
}
