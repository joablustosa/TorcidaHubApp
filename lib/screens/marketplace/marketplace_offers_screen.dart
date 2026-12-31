import 'package:flutter/material.dart';
import '../../constants/marketplace_colors.dart';
import '../../models/marketplace_models.dart';
import '../../services/public_api_service.dart';
import '../../widgets/marketplace/marketplace_widgets.dart';
import 'marketplace_nav.dart';

class MarketplaceOffersScreen extends StatefulWidget {
  final String initialKind;
  final String initialCategory;

  const MarketplaceOffersScreen({
    super.key,
    this.initialKind = '',
    this.initialCategory = '',
  });

  @override
  State<MarketplaceOffersScreen> createState() => MarketplaceOffersScreenState();
}

class MarketplaceOffersScreenState extends State<MarketplaceOffersScreen> {
  final _api = PublicApiService();
  final _query = TextEditingController();
  OfferCatalog? _catalog;
  List<OfferItem> _items = [];
  String _kind = '';
  String _category = '';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _kind = widget.initialKind;
    _category = widget.initialCategory;
    _bootstrap();
  }

  @override
  void didUpdateWidget(covariant MarketplaceOffersScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.initialKind != widget.initialKind ||
        oldWidget.initialCategory != widget.initialCategory) {
      applyFilters(kind: widget.initialKind, category: widget.initialCategory);
    }
  }

  void applyFilters({String kind = '', String category = ''}) {
    setState(() {
      _kind = kind;
      _category = category;
    });
    _search();
  }

  @override
  void dispose() {
    _query.dispose();
    super.dispose();
  }

  Future<void> _bootstrap() async {
    try {
      final catalog = await _api.offerCatalog();
      if (mounted) setState(() => _catalog = catalog);
    } catch (_) {}
    await _search();
  }

  Future<void> _search() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final page = await _api.searchOffers(
        q: _query.text,
        kind: _kind,
        category: _category,
        size: 40,
      );
      if (!mounted) return;
      setState(() {
        _items = page.items;
        _loading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = e.toString();
        _items = [];
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final categories = (_catalog?.categories ?? [])
        .where((c) => _kind.isEmpty || c.defaultKind == _kind || c.key == 'outros')
        .toList();

    return Scaffold(
      backgroundColor: MarketplaceColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ofertas',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: MarketplaceColors.text,
                    ),
                  ),
                  const SizedBox(height: 12),
                  MarketplaceSearchField(
                    controller: _query,
                    hint: 'Buscar produto ou serviço',
                    onSubmit: _search,
                  ),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        MarketplaceChip(
                          label: 'Tudo',
                          selected: _kind.isEmpty,
                          onTap: () {
                            setState(() {
                              _kind = '';
                              _category = '';
                            });
                            _search();
                          },
                        ),
                        MarketplaceChip(
                          label: 'Serviços',
                          selected: _kind == 'service',
                          onTap: () {
                            setState(() {
                              _kind = 'service';
                              _category = '';
                            });
                            _search();
                          },
                        ),
                        MarketplaceChip(
                          label: 'Produtos',
                          selected: _kind == 'product',
                          onTap: () {
                            setState(() {
                              _kind = 'product';
                              _category = '';
                            });
                            _search();
                          },
                        ),
                      ],
                    ),
                  ),
                  if (categories.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            MarketplaceChip(
                              label: 'Todas as categorias',
                              selected: _category.isEmpty,
                              onTap: () {
                                setState(() => _category = '');
                                _search();
                              },
                            ),
                            ...categories.map(
                              (category) => MarketplaceChip(
                                label: category.name,
                                selected: _category == category.key,
                                onTap: () {
                                  setState(() => _category = category.key);
                                  _search();
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(child: _body()),
          ],
        ),
      ),
    );
  }

  Widget _body() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_error != null) {
      return MarketplaceEmptyState(message: _error!, onReload: _search);
    }
    if (_items.isEmpty) {
      return MarketplaceEmptyState(
        message: 'Nenhuma oferta encontrada.',
        onReload: _search,
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _items.length,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        mainAxisSpacing: 12,
        crossAxisSpacing: 12,
        childAspectRatio: 0.66,
      ),
      itemBuilder: (_, index) {
        final offer = _items[index];
        return OfferCard(
          offer: offer,
          onTap: () => MarketplaceNav.openOffer(context, offer),
        );
      },
    );
  }
}
