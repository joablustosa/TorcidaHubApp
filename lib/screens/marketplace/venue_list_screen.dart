import 'package:flutter/material.dart';
import '../../models/marketplace_models.dart';
import '../../services/public_api_service.dart';
import '../../widgets/marketplace/marketplace_widgets.dart';
import 'marketplace_nav.dart';

class VenueListScreen extends StatefulWidget {
  final String? initialQuery;

  const VenueListScreen({super.key, this.initialQuery});

  @override
  State<VenueListScreen> createState() => _VenueListScreenState();
}

class _VenueListScreenState extends State<VenueListScreen> {
  final _api = PublicApiService();
  final _query = TextEditingController();
  List<VenueListItem> _items = [];
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _query.text = widget.initialQuery ?? '';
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
    try {
      final page = await _api.searchVenues(q: _query.text, size: 40);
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
    return Scaffold(
      appBar: AppBar(title: const Text('Casas de festas')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
            child: MarketplaceSearchField(
              controller: _query,
              hint: 'Buscar casa, cidade ou bairro',
              onSubmit: _load,
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _error != null
                    ? MarketplaceEmptyState(message: _error!, onReload: _load)
                    : _items.isEmpty
                        ? MarketplaceEmptyState(
                            message: 'Nenhuma casa encontrada.',
                            onReload: _load,
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: _items.length,
                            separatorBuilder: (_, __) => const SizedBox(height: 12),
                            itemBuilder: (_, index) {
                              final venue = _items[index];
                              return VenueCard(
                                venue: venue,
                                onTap: () => MarketplaceNav.openVenue(context, venue),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
